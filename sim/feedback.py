"""PLLU-T1 反馈总线仿真: 4:4 mux 128-bit

hardware_spec.md:
- SET_ROUTE配置: R[src1]低8位, 每2bit选一个源
  [1:0]=MAC_in源, [3:2]=VEC_in源, [5:4]=LUT_in源, [7:6]=Reduce_in源
  每2bit: 00=MAC_out, 01=VEC_out, 10=LUT_out, 11=Reduce_out
"""
import numpy as np


class FeedbackBus:
    """4:4 反馈总线 mux"""

    SRC_MAC = 0
    SRC_VEC = 1
    SRC_LUT = 2
    SRC_REDUCE = 3

    def __init__(self):
        self.routes = [0, 1, 2, 3]  # 默认直通
        self.outputs = {i: np.zeros(8, dtype=np.float16) for i in range(4)}

    def configure(self, config: int):
        """SET_ROUTE: 设置路由"""
        self.routes[0] = config & 0x3
        self.routes[1] = (config >> 2) & 0x3
        self.routes[2] = (config >> 4) & 0x3
        self.routes[3] = (config >> 6) & 0x3

    def set_output(self, src: int, data: np.ndarray):
        """设置某个源的输出数据"""
        self.outputs[src] = np.asarray(data, dtype=np.float16)[:8]

    def get_input(self, dest: int) -> np.ndarray:
        """获取某个目标的输入数据(经过mux路由)"""
        return self.outputs[self.routes[dest]].copy()
