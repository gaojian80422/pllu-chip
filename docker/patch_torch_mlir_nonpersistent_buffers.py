#!/usr/bin/env python3
"""给 torch-mlir 的 fx_importer 打兼容补丁。

背景:
  torch-mlir nightly 20260803 之后的提交 (#4658 "Always lift buffers when
  importing frozen programs") 无条件从 ExportedProgram.state_dict 取 buffer。
  但 HuggingFace 的 Qwen2/Llama 等模型把 RoPE inv_freq 注册为
  persistent=False 的 buffer, torch.export 会把它放进 prog.constants 而不放进
  state_dict -> torch-mlir 抛 "Could not find state mapping for buffer"。

  本工程历史环境用的是 2026-08 之前的 torch-mlir nightly (那时 buffers 只在
  ExportedProgram 没有 constants 属性时才 lift), 因此不存在该问题。

修复: state_dict 里找不到的 buffer 回退到 prog.constants。
用法: python /opt/pllu-env/patch_torch_mlir_nonpersistent_buffers.py
"""
import pathlib
import re
import sys

OLD = """        # Always lift buffers.
        for input_name, state_name in sig.inputs_to_buffers.items():
            try:
                state_value = state_dict[state_name]
            except KeyError as e:
                raise AssertionError("Could not find state mapping for buffer") from e
            arg_replacements[input_name] = state_value
"""

NEW = """        # Always lift buffers.
        for input_name, state_name in sig.inputs_to_buffers.items():
            try:
                state_value = state_dict[state_name]
            except KeyError as e:
                # Non-persistent buffers (persistent=False) are not part of
                # ExportedProgram.state_dict; torch stores them in
                # ExportedProgram.constants instead. Fall back to that table.
                _constants = getattr(prog, "constants", None)
                if _constants is not None and state_name in _constants:
                    state_value = _constants[state_name]
                else:
                    raise AssertionError(
                        "Could not find state mapping for buffer"
                    ) from e
            arg_replacements[input_name] = state_value
"""


def main() -> int:
    import importlib.util
    spec = importlib.util.find_spec("torch_mlir")
    if spec is None or not spec.submodule_search_locations:
        print("torch_mlir 未安装, 跳过", file=sys.stderr)
        return 1
    root = pathlib.Path(list(spec.submodule_search_locations)[0])
    path = root / "extras" / "fx_importer.py"
    text = path.read_text()
    if NEW in text:
        print(f"已打补丁: {path}")
        return 0
    if OLD not in text:
        print(f"未找到目标代码块, 需要人工检查: {path}", file=sys.stderr)
        return 2
    path.write_text(text.replace(OLD, NEW))
    print(f"已打补丁: {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
