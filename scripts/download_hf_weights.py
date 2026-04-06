#!/usr/bin/env python3
"""下载 HuggingFace 模型权重文件，支持续传与本地状态检查。"""

from __future__ import annotations

import argparse
import getpass
import os
from pathlib import Path
from urllib import request, error as urlerror
from huggingface_hub import hf_hub_download, snapshot_download


def _fmt_bytes(num_bytes: int) -> str:
    value = float(num_bytes)
    units = ["B", "KB", "MB", "GB", "TB"]
    for unit in units:
        if value < 1024.0 or unit == units[-1]:
            if unit == "B":
                return f"{int(value)}{unit}"
            return f"{value:.1f}{unit}"
        value /= 1024.0
    return f"{num_bytes}B"


def _model_cache_root(model_id: str) -> Path:
    slug = "models--" + model_id.replace("/", "--")
    return Path.home() / ".cache" / "huggingface" / "hub" / slug


def _print_local_state(model_id: str) -> None:
    cache_root = _model_cache_root(model_id)
    print(f"[info] 缓存目录: {cache_root}")
    if not cache_root.exists():
        print("[info] 本地缓存不存在")
        return

    incomplete = sorted(cache_root.rglob("*.incomplete"))
    if incomplete:
        print("[info] 未完成下载文件:")
        for path in incomplete:
            print(f"  - {path.name}: {_fmt_bytes(path.stat().st_size)}")
    else:
        print("[info] 未发现 .incomplete 文件")

    snapshots = sorted((cache_root / "snapshots").glob("*")) if (cache_root / "snapshots").exists() else []
    if snapshots:
        print("[info] 已有 snapshots:")
        for snap in snapshots:
            files = list(snap.glob("*"))
            print(f"  - {snap.name}: {len(files)} files")


def _resolve_token(args) -> str:
    token = os.getenv(args.token_env)
    if token:
        print(f"[info] 使用环境变量 {args.token_env}")
        return token

    if args.token_file:
        token = Path(args.token_file).read_text(encoding="utf-8").strip()
        if token:
            print(f"[info] 使用 token 文件 {args.token_file}")
            return token

    if args.prompt_token:
        token = getpass.getpass("请输入 HF token（输入隐藏）: ").strip()
        if token:
            print("[info] 使用交互式输入 token")
            return token

    raise SystemExit(
        f"未找到 HF token。请设置环境变量 {args.token_env}，"
        "或使用 --token-file / --prompt-token。"
    )


def _snapshot_path(model_id: str, filename: str, revision: str | None) -> Path | None:
    if revision is not None:
        return None
    cache_root = _model_cache_root(model_id)
    ref_main = cache_root / "refs" / "main"
    if not ref_main.exists():
        return None
    snap = ref_main.read_text(encoding="utf-8").strip()
    if not snap:
        return None
    return cache_root / "snapshots" / snap / filename


def _single_incomplete_path(model_id: str) -> Path | None:
    cache_root = _model_cache_root(model_id)
    incomplete = sorted(cache_root.rglob("*.incomplete"))
    if len(incomplete) == 1:
        return incomplete[0]
    return None


def _download_single_file(args, token: str) -> Path:
    print(f"[download] repo={args.model_id}")
    print(f"[download] file={args.filename}")
    path = hf_hub_download(
        repo_id=args.model_id,
        filename=args.filename,
        revision=args.revision,
        token=token,
        local_dir=args.local_dir,
        cache_dir=args.cache_dir,
        local_dir_use_symlinks=False,
        force_download=args.force_download,
    )
    return Path(path)


def _resolve_direct_paths(args) -> tuple[Path, Path]:
    if args.output_file:
        final_path = Path(args.output_file).expanduser().resolve()
    else:
        snapshot_path = _snapshot_path(args.model_id, args.filename, args.revision)
        if snapshot_path is not None:
            final_path = snapshot_path
        else:
            final_path = (Path.cwd() / args.filename).resolve()

    incomplete_path = _single_incomplete_path(args.model_id)
    if incomplete_path is not None and not final_path.exists():
        temp_path = incomplete_path
    elif final_path.suffix:
        temp_path = final_path.with_suffix(final_path.suffix + ".part")
    else:
        temp_path = final_path.with_name(final_path.name + ".part")

    return final_path, temp_path


def _download_single_file_direct(args, token: str) -> Path:
    final_path, temp_path = _resolve_direct_paths(args)
    final_path.parent.mkdir(parents=True, exist_ok=True)
    temp_path.parent.mkdir(parents=True, exist_ok=True)

    url = f"https://huggingface.co/{args.model_id}/resolve/{args.revision or 'main'}/{args.filename}"
    headers = {"Authorization": f"Bearer {token}"}

    resume_from = 0 if args.force_download else (temp_path.stat().st_size if temp_path.exists() else 0)
    if args.force_download and temp_path.exists():
        temp_path.unlink()

    if resume_from > 0:
        headers["Range"] = f"bytes={resume_from}-"

    print(f"[download] repo={args.model_id}")
    print(f"[download] file={args.filename}")
    print(f"[download] mode=direct")
    print(f"[download] final={final_path}")
    print(f"[download] temp={temp_path}")
    print(f"[download] resume_from={_fmt_bytes(resume_from)}")

    req = request.Request(url, headers=headers)
    try:
        with request.urlopen(req, timeout=60) as resp:
            status = getattr(resp, "status", 200)
            if status not in (200, 206):
                raise SystemExit(f"直接下载失败: HTTP {status}")

            total_bytes = None
            content_range = resp.headers.get("content-range")
            content_length = resp.headers.get("content-length")
            if content_range and "/" in content_range:
                total_bytes = int(content_range.rsplit("/", 1)[1])
            elif content_length:
                total_bytes = resume_from + int(content_length)

            mode = "ab" if resume_from > 0 and status == 206 else "wb"
            downloaded = resume_from if mode == "ab" else 0
            last_report = downloaded

            report_step = 8 * 1024 * 1024
            chunk_size = 1 * 1024 * 1024
            with temp_path.open(mode) as f:
                while True:
                    chunk = resp.read(chunk_size)
                    if not chunk:
                        break
                    f.write(chunk)
                    downloaded += len(chunk)
                    if downloaded - last_report >= report_step:
                        if total_bytes:
                            print(
                                f"[progress] {_fmt_bytes(downloaded)} / {_fmt_bytes(total_bytes)}",
                                flush=True,
                            )
                        else:
                            print(f"[progress] {_fmt_bytes(downloaded)}", flush=True)
                        last_report = downloaded
    except urlerror.HTTPError as e:
        raise SystemExit(f"直接下载失败: HTTP {e.code}") from e

    if total_bytes is not None and temp_path.stat().st_size != total_bytes:
        raise SystemExit(
            f"下载未完成: 当前 {_fmt_bytes(temp_path.stat().st_size)} / 期望 {_fmt_bytes(total_bytes)}"
        )

    if temp_path != final_path:
        if final_path.exists():
            final_path.unlink()
        temp_path.replace(final_path)

    return final_path


def _download_snapshot(args, token: str) -> Path:
    print(f"[download] repo={args.model_id}")
    print("[download] mode=snapshot")
    path = snapshot_download(
        repo_id=args.model_id,
        revision=args.revision,
        token=token,
        local_dir=args.local_dir,
        cache_dir=args.cache_dir,
        local_dir_use_symlinks=False,
        allow_patterns=args.allow_patterns or None,
        ignore_patterns=args.ignore_patterns or None,
        force_download=args.force_download,
    )
    return Path(path)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="下载 HuggingFace 模型权重文件（支持续传与本地缓存检查）"
    )
    parser.add_argument(
        "--model-id",
        default="TinyLlama/TinyLlama-1.1B-Chat-v1.0",
        help="HuggingFace 模型 ID（默认: TinyLlama/TinyLlama-1.1B-Chat-v1.0）",
    )
    parser.add_argument(
        "--filename",
        default="model.safetensors",
        help="下载单个文件名（默认: model.safetensors）",
    )
    parser.add_argument(
        "--revision",
        default=None,
        help="可选 revision / branch / commit",
    )
    parser.add_argument(
        "--token-env",
        default="HF_TOKEN",
        help="读取 token 的环境变量名（默认: HF_TOKEN）",
    )
    parser.add_argument(
        "--token-file",
        default=None,
        help="从文件读取 token（内容只含 token 本身）",
    )
    parser.add_argument(
        "--prompt-token",
        action="store_true",
        help="若环境变量不存在，则交互式隐藏输入 token",
    )
    parser.add_argument(
        "--cache-dir",
        default=None,
        help="可选 HuggingFace cache 目录",
    )
    parser.add_argument(
        "--local-dir",
        default=None,
        help="可选目标目录；不指定则使用 HuggingFace 默认缓存",
    )
    parser.add_argument(
        "--snapshot",
        action="store_true",
        help="下载整个 snapshot，而不是单个文件",
    )
    parser.add_argument(
        "--direct",
        action="store_true",
        help="绕过 huggingface_hub 缓存锁，直接 HTTP 续传下载单个文件",
    )
    parser.add_argument(
        "--output-file",
        default=None,
        help="direct 模式下目标文件路径；不指定则优先写入本地 snapshot 路径",
    )
    parser.add_argument(
        "--allow-pattern",
        dest="allow_patterns",
        action="append",
        default=[],
        help="snapshot 模式下允许的 glob（可重复）",
    )
    parser.add_argument(
        "--ignore-pattern",
        dest="ignore_patterns",
        action="append",
        default=[],
        help="snapshot 模式下忽略的 glob（可重复）",
    )
    parser.add_argument(
        "--force-download",
        action="store_true",
        help="强制重新下载，而不是使用现有缓存",
    )
    parser.add_argument(
        "--check-only",
        action="store_true",
        help="只打印本地缓存状态，不发起下载",
    )
    args = parser.parse_args()

    _print_local_state(args.model_id)
    if args.check_only:
        return

    token = _resolve_token(args)

    if args.snapshot and args.direct:
        raise SystemExit("--snapshot 与 --direct 不能同时使用")

    if args.snapshot:
        out_path = _download_snapshot(args, token)
    elif args.direct:
        out_path = _download_single_file_direct(args, token)
    else:
        out_path = _download_single_file(args, token)

    print(f"[done] 输出路径: {out_path}")
    if out_path.is_file():
        print(f"[done] 文件大小: {_fmt_bytes(out_path.stat().st_size)}")

    print("[done] 下载后本地状态:")
    _print_local_state(args.model_id)


if __name__ == "__main__":
    main()
