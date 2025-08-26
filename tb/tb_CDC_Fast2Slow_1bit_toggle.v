`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/21 15:16:10
// Design Name: 
// Module Name: tb_CDC_Fast2Slow_1bit_toggle

// Engineer:  BIT Liu Renjie

`timescale 1ns/1ps

module tb_CDC_Fast2Slow_1bit_toggle;

  // ==== clocks: fast=100MHz(10ns), slow=25MHz(40ns) ====
  reg clk_fast = 0;
  reg clk_slow = 0;
  always #5  clk_fast = ~clk_fast;   // 10ns
  always #20 clk_slow = ~clk_slow;   // 40ns

  // ==== IO ====
  reg  pulse_fast = 0;
  wire pulse_slow;

  // ==== DUT ====
  CDC_Fast2Slow_1bit_toggle dut (
    .clk_fast   (clk_fast),
    .clk_slow   (clk_slow),
    .pulse_fast (pulse_fast),
    .pulse_slow (pulse_slow)
  );

  // （仿真专用）初始化 DUT 内部 toggle 寄存器，防止 X 传播
  initial begin
    // 等待 #1 以确保层次路径有效
    #1;
    force dut.pulse_fast_r1 = 1'b0;
    // 若你改了 DUT 给 reg 加了初始值/复位，这两行可以删掉
    #1 release dut.pulse_fast_r1;
  end

  // ==== 统计 I/O 脉冲（用于自检）====
  integer in_cnt  = 0;
  integer out_cnt = 0;

  // fast 域：输入脉冲（按上升沿计数）
  reg pulse_fast_d = 0;
  always @(posedge clk_fast) begin
    pulse_fast_d <= pulse_fast;
    if (pulse_fast & ~pulse_fast_d) in_cnt <= in_cnt + 1;
  end

  // slow 域：输出为 1 个 slow 周期脉冲（XOR）
  reg pulse_slow_d = 0;
  always @(posedge clk_slow) begin
    pulse_slow_d <= pulse_slow;
    if (pulse_slow & ~pulse_slow_d) out_cnt <= out_cnt + 1;
  end

  // ==== 任务：发送 1 个 fast 域单拍脉冲 ====
  task send_fast_pulse;
    begin
      @(posedge clk_fast);
      pulse_fast <= 1'b1;
      @(posedge clk_fast);
      pulse_fast <= 1'b0;
      #60;
    end
  endtask

  // ==== 波形 ====
  initial begin
    $dumpfile("cdc_toggle_tb.vcd");
    $dumpvars(0, tb_CDC_Fast2Slow_1bit_toggle);
  end

  // ==== 主流程 ====
  integer i, gap_slow_cycles;
  initial begin
    // 稳定一会
    repeat (10) @(posedge clk_fast);

    // 发送 40 个事件；注意：toggle 法要求相邻事件至少间隔 ≥ 2 个 slow 周期
    for (i = 0; i < 40; i = i + 1) begin
      // 在 2~6 个 slow 周期之间随机间隔，确保不会"偶数次切换被同一采样吞掉"
      gap_slow_cycles = $urandom_range(2, 6);
      repeat (gap_slow_cycles) @(posedge clk_slow);
      send_fast_pulse();
    end

    // 等待同步"尾巴"跑完
    repeat (50) @(posedge clk_slow);

    // 自检
    $display("[TB] in_cnt=%0d, out_cnt=%0d", in_cnt, out_cnt);
    if (out_cnt == in_cnt) begin
      $display("[TB] PASS: 输出事件数与输入一致。");
    end else begin
      $error("[TB] FAIL: 输出(%0d) != 输入(%0d)。若你缩短了事件间隔，请确保相邻事件間隔 >= 2*Tslow。", out_cnt, in_cnt);
    end

    $finish;
  end

endmodule
