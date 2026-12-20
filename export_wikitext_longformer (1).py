"""Generate genuine Longformer attention-head matrices for the FPGA MAC test.

Colab installation:
    !pip -q install transformers torch scipy datasets

Then upload this script and run:
    !python export_wikitext_longformer.py

All hex memory files contain one word per line, without prefixes.
"""
from pathlib import Path
import json
import shutil
import numpy as np
from scipy.sparse import csc_matrix
from scipy.io import savemat

MODEL_NAME = "allenai/longformer-base-4096"
DATASET_NAME = "Salesforce/wikitext"
DATASET_CONFIG = "wikitext-2-raw-v1"
SPLIT = "test"
START_LINE = 0
N = 2048
LAYER = 0
HEAD = 0
FRAC = 16
# A true Longformer head has 64 value columns. Enable only if the
# testbench needs a square 2048 x 2048 Value input memory.
PAD_VALUE_TO_SQUARE = False
OUT = Path("wikitext2_mac_data")


def q16_16(x):
    q = np.rint(np.asarray(x, dtype=np.float64) * (1 << FRAC))
    if not np.all(np.isfinite(q)):
        raise ValueError("Non-finite fixed-point input")
    if np.any(q < -(1 << 31)) or np.any(q > (1 << 31) - 1):
        raise OverflowError("Input is outside the signed Q16.16 range")
    return q.astype(np.int64)


def write_hex(path, values, bits):
    dtype = np.uint32 if bits == 32 else np.uint64
    unsigned = np.asarray(values).astype(dtype).ravel(order="C")
    np.savetxt(path, unsigned, fmt=f"%0{bits // 4}X")


def extract():
    import torch
    from datasets import load_dataset
    from transformers import AutoTokenizer, AutoModel

    dataset = load_dataset(DATASET_NAME, DATASET_CONFIG, split=SPLIT)
    # Consecutive lines from the real WikiText-2 test split.
    text = "\n".join(dataset[START_LINE:]["text"])
    tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
    inputs = tokenizer(text, return_tensors="pt", truncation=True, max_length=N)
    assert inputs["input_ids"].shape == (1, N), "Not enough tokens"

    device = "cuda" if torch.cuda.is_available() else "cpu"
    print("Device:", device)
    if device == "cuda":
        torch.backends.cuda.matmul.allow_tf32 = False
    model = AutoModel.from_pretrained(MODEL_NAME).to(device).eval()
    tokens = inputs["input_ids"][0].numpy().copy()
    inputs = {k: v.to(device) for k, v in inputs.items()}
    global_mask = torch.zeros((1, N), dtype=torch.long, device=device)

    attention = model.encoder.layer[LAYER].attention.self
    head_dim = model.config.hidden_size // model.config.num_attention_heads
    first = HEAD * head_dim
    last = first + head_dim
    half = model.config.attention_window[LAYER] // 2

    captured = {}

    def capture_value(module, args, output):
        captured["value"] = output.detach().cpu().float().numpy()

    def capture_context(module, args, output):
        tensor = output[0] if isinstance(output, (tuple, list)) else output
        captured["context"] = tensor.detach().cpu().float().numpy()

    value_hook = attention.value.register_forward_hook(capture_value)
    context_hook = attention.register_forward_hook(capture_context)
    try:
        with torch.no_grad():
            result = model(
                **inputs,
                global_attention_mask=global_mask,
                output_attentions=True,
                return_dict=True,
            )
    finally:
        value_hook.remove()
        context_hook.remove()

    def token_matrix(x):
        # The value linear projection is normally sequence-first.
        # The self-attention context output is batch-first.
        if x.shape[:2] == (N, 1):
            return x[:, 0, :]
        if x.shape[:2] == (1, N):
            return x[0, :, :]
        raise ValueError(f"Unexpected projection/context shape {x.shape}")

    A_local = result.attentions[LAYER][0, HEAD].detach().cpu().float().numpy()
    assert half == 256
    assert A_local.shape == (N, 2 * half + 1), A_local.shape
    V = token_matrix(captured["value"])[:, first:last].copy()
    context = token_matrix(captured["context"])[:, first:last].copy()
    assert V.shape == (N, head_dim)

    provenance = {
        "dataset": DATASET_NAME,
        "config": DATASET_CONFIG,
        "split": SPLIT,
        "start_line": START_LINE,
        "model": MODEL_NAME,
        "layer_zero_based": LAYER,
        "head_zero_based": HEAD,
        "tokenizer_special_tokens_included": True,
    }
    return A_local, V, context, tokens, provenance


def export(A_local, V, context, tokens, provenance, out, pad_to_square=False):
    out.mkdir(parents=True, exist_ok=True)
    n, width = A_local.shape
    half = (width - 1) // 2
    assert width == 2 * half + 1 and half % 2 == 0
    assert V.shape[0] == n
    d_real = V.shape[1]

    # Offsets -256 through +256 (diagonal index 256).
    offsets = np.arange(-half, half + 1)
    col = np.arange(n)[:, None] + offsets[None, :]
    valid = (col >= 0) & (col < n)
    assert np.allclose(A_local[~valid], 0, atol=1e-8)
    np.testing.assert_allclose(A_local.sum(axis=1), 1, atol=1e-5, rtol=1e-5)

    A_local = np.where(valid, A_local, 0)
    row = np.broadcast_to(np.arange(n)[:, None], col.shape)
    A_eff = csc_matrix((A_local[valid], (row[valid], col[valid])), shape=(n, n))
    A_eff.eliminate_zeros()

    # Float reference: verifies correct head, diagonal and offset alignment
    # directly against the pre-output-projection Longformer context.
    R_float = A_eff.astype(np.float64) @ V.astype(np.float64)
    np.testing.assert_allclose(R_float, context, atol=2e-5, rtol=2e-4)
    print("Reconstructed A @ V matches Longformer context.")
    print("Float max difference:", np.max(np.abs(R_float - context)))

    A_q = q16_16(A_local)
    V_q = q16_16(V)

    # DIRECT MAC INPUT: 513 consecutive 32-bit words per sparse row.
    # lower[0:256], diag, upper[0:256]
    write_hex(out / "sparse_q16_16.mem", A_q, 32)

    # OPTIONAL EXISTING SPARSE PACKER INPUT:
    # 128 lower pairs, one {zero, diagonal} word, 128 upper pairs.
    # For each ordinary pair, first coefficient is in bits [63:32].
    bits = A_q.astype(np.uint32).astype(np.uint64)
    pair_count = half // 2
    packed = np.zeros((n, 2 * pair_count + 1), dtype=np.uint64)
    packed[:, :pair_count] = (bits[:, :half:2] << np.uint64(32)) | bits[:, 1:half:2]
    packed[:, pair_count] = bits[:, half]
    packed[:, pair_count + 1:] = (
        (bits[:, half + 1::2] << np.uint64(32)) | bits[:, half + 2::2]
    )
    write_hex(out / "sparse_packed64.mem", packed, 64)

    # DIRECT MAC VALUE MEMORY: column-major, address = column*n + row.
    # Use only the selected head's real values for the evaluation.
    V_hw = V_q
    if pad_to_square:
        assert d_real <= n
        V_hw = np.pad(V_q, ((0, 0), (0, n - d_real)))
    d_hw = V_hw.shape[1]
    write_hex(out / "value_q16_16.mem", V_hw.T, 32)

    # Bit-exact candidate references for common fixed-point MAC conventions.
    # Signed 32 x 32 -> signed 64, summing 513 products.
    # Guard the worst-case accumulation before using np.int64.
    bound = int(np.max(np.abs(A_q))) * int(np.max(np.abs(V_q))) * width
    if bound > np.iinfo(np.int64).max:
        raise OverflowError("The fixed-point reference may overflow signed 64 bits")
    R_raw = np.empty((n, d_real), dtype=np.int64)
    R_shift_each = np.empty_like(R_raw)
    for i in range(n):
        mask = valid[i]
        products = A_q[i, mask, None] * V_q[col[i, mask], :]
        R_raw[i] = products.sum(axis=0, dtype=np.int64)
        R_shift_each[i] = (products >> FRAC).sum(axis=0, dtype=np.int64)
    R_shift_sum = R_raw >> FRAC

    # References include only genuine head columns, in row-major order.
    # Address = output_row*d_real + output_column.
    write_hex(out / "result_q32_32.mem", R_raw, 64)
    write_hex(out / "result_q16_16_sumshift.mem", R_shift_sum, 64)
    write_hex(out / "result_q16_16_productshift.mem", R_shift_each, 64)

    R_fixed = R_raw.astype(np.float64) / (1 << (2 * FRAC))
    err = R_fixed - R_float
    metrics = {
        "float_context_max_abs_difference": float(np.max(np.abs(R_float - context))),
        "fixed_point_mae": float(np.mean(np.abs(err))),
        "fixed_point_rmse": float(np.sqrt(np.mean(err ** 2))),
        "fixed_point_max_abs_error": float(np.max(np.abs(err))),
    }
    savemat(out / "longformer_wikitext2.mat", {
        "N": n, "w": 2 * half, "layer": provenance.get("layer_zero_based", 0),
        "head": provenance.get("head_zero_based", 0),
        "A_eff": A_eff, "A_local": A_local, "V": V, "R_float": R_float,
        "A_q16_16": A_q.astype(np.int32), "V_q16_16": V_q.astype(np.int32),
        "R_q32_32": R_raw, "R_q16_16_sumshift": R_shift_sum,
        "R_q16_16_productshift": R_shift_each, "R_fixed": R_fixed,
        "token_ids": tokens, **metrics,
    }, do_compression=True)

    metadata = {
        **provenance, "sequence_length": n, "band_width": width,
        "diagonal_index": half, "actual_value_columns": d_real,
        "hardware_value_columns": d_hw, "padded_value_columns": d_hw - d_real,
        "fractional_bits": FRAC, "quantisation": "nearest, ties to even",
        "sparse_layout": "row-major; coefficients from negative to positive offset",
        "packed_sparse_layout": "row-major; pairs high-half first; diagonal low-half",
        "packed_sparse_row_stride_words": packed.shape[1],
        "value_layout": "column-major; col*N+row",
        "result_layout": "row-major over actual head columns; row*d_real+col",
        "files": {
            "sparse_q16_16.mem": {"word_bits": 32, "words": int(A_q.size)},
            "sparse_packed64.mem": {"word_bits": 64, "words": int(packed.size)},
            "value_q16_16.mem": {"word_bits": 32, "words": int(V_hw.size)},
            "result_q32_32.mem": {"word_bits": 64, "words": int(R_raw.size)},
            "result_q16_16_sumshift.mem": {"word_bits": 64, "words": int(R_raw.size)},
            "result_q16_16_productshift.mem": {"word_bits": 64, "words": int(R_raw.size)},
        }, **metrics,
    }
    (out / "metadata.json").write_text(json.dumps(metadata, indent=2))

    print("\nEXPORT COMPLETE")
    print("Sparse band:", A_q.shape, "Value head:", V_q.shape)
    print("Value memory:", V_hw.shape, "Reference result:", R_raw.shape)
    for name, info in metadata["files"].items():
        print(f"{name}: {info['words']:,} words of {info['word_bits']} bits")
    print("Fixed-point reference errors (float units):", metrics)
    return metadata


if __name__ == "__main__":
    export(*extract(), OUT, pad_to_square=PAD_VALUE_TO_SQUARE)
    archive = shutil.make_archive(OUT.name, "zip", root_dir=OUT)
    print("Download:", archive)
