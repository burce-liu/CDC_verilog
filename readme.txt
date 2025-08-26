CDC 代码与测试集

本目录收集了跨时钟域（Clock Domain Crossing, CDC）常见处理方案及其简单测试（tb）。包含快到慢/慢到快单比特同步、脉冲展宽、Gray 码同步、异步 FIFO、双口 RAM 等基础模块，便于学习与复用。

目录结构
cdc_code/
├─ tb/                             # 各模块的简单 testbench
├─ async_fifo.v                    # 异步 FIFO（独立读/写时钟）
├─ CDC_Fast2Slow_1bit_pulse_broaden.v  # 快->慢：脉冲展宽后同步
├─ CDC_Fast2Slow_1bit_toggle.v     # 快->慢：toggle 边沿编码同步
├─ CDC_Slow2Fast_1bit.v            # 慢->快：单比特双触发同步
├─ Data_driver_cdc.v               # 发送侧示例（源域数据/握手）
├─ Data_receiver_cdc.v             # 接收侧示例（目的域采样/握手）
├─ dual_port_ram.v                 # 简单双口 RAM（异步 FIFO 依赖）
└─ gray_cdc.v                      # Gray 码计数/同步（指针跨域）

各文件简述

tb/
各模块的最小化仿真工程与激励，便于快速观察波形与验证时序关系。

异步FIFO：
async_fifo.v
经典异步 FIFO：读/写指针使用 Gray 码 跨域同步，带空/满判断，适合跨时钟批量数据搬运。
dual_port_ram.v
简单双口 RAM（可异步时钟），为 FIFO/缓冲示例提供存储载体。

CDC_Fast2Slow_1bit_pulse_broaden.v
快时钟 → 慢时钟 的单拍脉冲同步。通过在源域进行脉冲展宽确保目的域至少采到 1 拍。

CDC_Fast2Slow_1bit_toggle.v
快时钟 → 慢时钟 的事件同步。利用 toggle 翻转位 编码事件，目的域对翻转沿做检测，不依赖脉冲宽度。

CDC_Slow2Fast_1bit.v
慢时钟 → 快时钟 的单比特同步。采用两级或多级打拍，降低亚稳态传播概率，适用于电平/慢变信号。

异步握手：
Data_driver_cdc.v
发送侧参考实现：在源时钟域产生数据/有效信号，配合 CDC 模块输出到目的域。
Data_receiver_cdc.v
接收侧参考实现：在目的时钟域对跨域信号进行采样、译码与有效期控制，可与 Data_driver_cdc.v 搭配演示握手流程。



gray_cdc.v
Gray 码计数与同步示例：只允许相邻计数切换 1 位，跨域后再转回二进制，常用于 FIFO 指针同步。

快速仿真

打开你常用的仿真器（Vivado ）。

新建工程并加入需要验证的 模块 + 对应 tb 下的测试文件。

设定合适的 timescale，运行仿真并观察跨域信号在目的域的稳定采样情况（重点关注：脉冲丢失/重复、满/空边界）。

提示：验证 Fast→Slow 脉冲时，故意缩短源域脉冲宽度，比较 “展宽法” 与 “toggle 法” 在不同时钟比下的可靠性。

