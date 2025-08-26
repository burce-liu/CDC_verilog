`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/21 14:53:57
// Design Name: 
// Module Name: tb_CDC_Fast2Slow_1bit_pulse_broaden
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

// Engineer:  BIT Liu Renjie
module tb_CDC_Fast2Slow_1bit_pulse_broaden;

  // clocks: fast=100MHz(10ns), slow=25MHz(40ns)
  reg clk_fast = 0;
  reg clk_slow = 0;
  always #5  clk_fast = ~clk_fast;   // 10ns
  always #20 clk_slow = ~clk_slow;   // 40ns

  // IO
  reg  pulse_fast = 0;
  wire pulse_slow;

  // === DUT ===
  // 注意：请在你的 DUT 中加入：
  // assign pulse_slow = pulse_slow_r1 & ~pulse_slow_r2;
  CDC_Fast2Slow_1bit_pulse_broaden #(
    .Broaden_Width(6) // 建议 >= ceil(Tslow/Tfast)+2，这里 40/10=4，取6更稳
  ) dut (
    .clk_fast   (clk_fast),
    .clk_slow   (clk_slow),
    .pulse_fast (pulse_fast),
    .pulse_slow (pulse_slow)
  );

  // ==== 输入/输出脉冲计数（用于自检） ====
  integer in_cnt  = 0;
  integer out_cnt = 0;

  // fast 域：统计输入脉冲（按上升沿计 1 个）
  reg pulse_fast_d = 0;
  always @(posedge clk_fast) begin
    pulse_fast_d <= pulse_fast;
    if (pulse_fast & ~pulse_fast_d) in_cnt <= in_cnt + 1;
  end

  // slow 域：统计输出脉冲（输出按 1 个 slow 周期的脉冲设计）
  reg pulse_slow_d = 0;
  always @(posedge clk_slow) begin
    pulse_slow_d <= pulse_slow;
    if (pulse_slow & ~pulse_slow_d) out_cnt <= out_cnt + 1;
  end

  // 发送一个 fast 域 1-cycle 脉冲
  task send_fast_pulse;
    begin
      @(posedge clk_fast);
      pulse_fast <= 1'b1;
      @(posedge clk_fast);

      pulse_fast <= 1'b0;
      #80;
    end
  endtask

  // 波形
  initial begin
    $dumpfile("cdc_fast2slow_tb.vcd");
    $dumpvars(0, tb_CDC_Fast2Slow_1bit_pulse_broaden);
  end

  // 主流程：随机间隔发送若干快速脉冲
  integer i, gap_fast_cycles;
  initial begin
    // 复位稳定期（无显式复位，这里仅等待）
    repeat (10) @(posedge clk_fast);

    // 发 50 个脉冲，每个脉冲之间间隔 0~7 个 fast 周期
    for (i = 0; i < 50; i = i + 1) begin
      gap_fast_cycles = $urandom_range(0, 7);
      repeat (gap_fast_cycles) @(posedge clk_fast);
      send_fast_pulse();
    end

    // 等待所有跨域同步完成
    repeat (500) @(posedge clk_fast);

    // 自检
    $display("[TB] in_cnt=%0d, out_cnt=%0d", in_cnt, out_cnt);
    if (out_cnt == in_cnt) begin
      $display("[TB] PASS: 输出脉冲数与输入一致。");
    end else begin
      $error("[TB] FAIL: 输出(%0d) != 输入(%0d)。建议增大 Broaden_Width 或检查输出脉冲定义。", out_cnt, in_cnt);
    end

    $finish;
  end

endmodule

