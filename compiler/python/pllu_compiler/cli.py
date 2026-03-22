"""PLLU-T1 编译器 CLI 入口

用法:
    pllu-compile --input model.gguf --output ./output/ [--quant w4a4] [--num-tiles 1]

支持的输入格式:
    .gguf  — GGUF 量化模型（Phase 1 骨架实现）

输出:
    model.pllu          — PLLU 微程序 + 权重二进制
    deploy.json         — 部署配置（多 Tile 或指定输出目录时生成）
"""
import argparse
import json
import sys
from pathlib import Path


def main() -> None:
    """CLI 主入口"""
    parser = argparse.ArgumentParser(
        description="PLLU-T1 编译器 — 将 LLM 模型编译为 .pllu 二进制",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--input",
        required=True,
        metavar="FILE",
        help="输入模型文件（支持 .gguf）",
    )
    parser.add_argument(
        "--output",
        required=True,
        metavar="PATH",
        help="输出路径（目录 或 .pllu 文件路径）",
    )
    parser.add_argument(
        "--quant",
        default="w4a4",
        choices=["w4a4", "w4a8", "fp16"],
        help="量化类型（默认: w4a4）",
    )
    parser.add_argument(
        "--num-tiles",
        type=int,
        default=1,
        metavar="N",
        help="目标 Tile 数量，用于 Pipeline Parallel（默认: 1）",
    )
    parser.add_argument(
        "--max-seq-len",
        type=int,
        default=4096,
        metavar="N",
        help="最大序列长度（默认: 4096）",
    )
    parser.add_argument(
        "--target",
        default="asic",
        choices=["asic", "fpga"],
        help="目标平台（默认: asic）",
    )

    args = parser.parse_args()

    input_path = Path(args.input)
    output_path = Path(args.output)

    # --- 导入模型 ---
    if input_path.suffix == ".gguf":
        from pllu_compiler.frontend.gguf_importer import GgufImporter
        try:
            model = GgufImporter.import_model(input_path)
        except ValueError as e:
            print(f"[错误] 导入 GGUF 失败: {e}", file=sys.stderr)
            sys.exit(1)
    else:
        print(
            f"[错误] 不支持的输入格式: {input_path.suffix!r}（目前仅支持 .gguf）",
            file=sys.stderr,
        )
        sys.exit(1)

    # --- 确定输出路径 ---
    # output_path 若已存在且是目录，或不含扩展名，则视为目录输出
    is_dir_output = output_path.is_dir() or output_path.suffix == ""
    if is_dir_output:
        output_path.mkdir(parents=True, exist_ok=True)
        pllu_output = output_path / "model.pllu"
    else:
        # 单文件输出：确保父目录存在
        output_path.parent.mkdir(parents=True, exist_ok=True)
        pllu_output = output_path

    # --- 写出 .pllu ---
    from pllu_compiler.backend.pllu_writer import PlluWriter
    try:
        PlluWriter.write(model, pllu_output)
        print(f"[完成] .pllu 已写出: {pllu_output}")
    except Exception as e:
        print(f"[错误] 写出 .pllu 失败: {e}", file=sys.stderr)
        sys.exit(1)

    # --- 写出 deploy.json（多 Tile 或目录输出时生成）---
    should_write_deploy = args.num_tiles > 1 or is_dir_output
    if should_write_deploy:
        from pllu_compiler.backend.deploy_gen import generate_deploy_config

        deploy_dir = pllu_output.parent
        config = generate_deploy_config(
            model_name=model.header.model_name,
            num_tiles=args.num_tiles,
            num_layers=max(model.header.num_layers, 1),  # 至少 1 层，防止 0
            quant_type=args.quant,
            max_seq_len=args.max_seq_len,
        )

        deploy_path = deploy_dir / "deploy.json"
        try:
            with deploy_path.open("w", encoding="utf-8") as f:
                json.dump(config, f, indent=2, ensure_ascii=False)
            print(f"[完成] deploy.json 已写出: {deploy_path}")
        except Exception as e:
            print(f"[错误] 写出 deploy.json 失败: {e}", file=sys.stderr)
            sys.exit(1)


if __name__ == "__main__":
    main()
