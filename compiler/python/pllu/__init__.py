"""PLLU MLIR Dialect Python 包"""


def register_pllu_dialects(ctx):
    """在 MLIR Context 中启用 PLLU dialects（允许未注册的 dialect）"""
    ctx.allow_unregistered_dialects = True
