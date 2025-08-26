`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: BIT Renjie Liu 
// 
// Create Date: 2025/08/21 10:45:55
// Design Name: 
// Module Name: tb_CDC_Slow2Fast_1bit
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

module tb_CDC_Slow2Fast_1bit;
  // clocks
  reg CLK_fast = 0;   // 100 MHz -> 10 ns
  reg CLK_slow = 0;   // ~27 MHz -> 37 ns

  // IO
  reg  pluse_slow = 0;
  wire pluse_fast;

  // DUT (用你给的模块名和接口)
  CDC_Slow2Fast_1bit dut (
    .CLK_fast (CLK_fast),
    .CLK_slow (CLK_slow),
    .pluse_slow (pluse_slow),
    .pluse_fast (pluse_fast)
  );

  // 产生异步时钟
  always #5   CLK_fast = ~CLK_fast;  // 10ns 周期
  always #18.5 CLK_slow = ~CLK_slow; // 37ns 周期

  // 统计输入/输出脉冲个数，做自检
  integer in_cnt  = 0;
  integer out_cnt = 0;

  // 检测 slow 侧脉冲上升沿（理想输入）
  reg pluse_slow_d;
  always @(posedge CLK_slow) pluse_slow_d <= pluse_slow;
  wire pluse_slow_posedge = pluse_slow & ~pluse_slow_d;
  always @(posedge CLK_slow) if (pluse_slow_posedge) in_cnt <= in_cnt + 1;

  // 检测 fast 侧输出脉冲（DUT 输出）
  reg pluse_fast_d;
  always @(posedge CLK_fast) pluse_fast_d <= pluse_fast;
  wire pluse_fast_posedge = pluse_fast & ~pluse_fast_d;
  always @(posedge CLK_fast) if (pluse_fast_posedge) out_cnt <= out_cnt + 1;

  // 任务：在 slow 时钟域打一拍脉冲（保证脉冲宽度=1个 slow 周期）
  task send_slow_pulse;
    begin
      @(posedge CLK_slow);
      pluse_slow <= 1'b1;
      @(posedge CLK_slow);
      pluse_slow <= 1'b0;
    end
  endtask

  // 波形
  initial begin
    $dumpfile("cdc_tb.vcd");
    $dumpvars(0, tb_CDC_Slow2Fast_1bit);
  end

  // 主流程：打若干个随机间隔的 slow 脉冲
  integer i, gap;
  initial begin
    // 初始稳定一会
    repeat (10) @(posedge CLK_fast);

    // 发 20 个脉冲，间隔为 0~5 个 slow 周期
    for (i = 0; i < 20; i = i + 1) begin
      gap = $urandom_range(0, 5);
      repeat (gap) @(posedge CLK_slow);
      send_slow_pulse();
    end

    // 等待跨域同步完成
    repeat (200) @(posedge clk_fast);

    // 自检结果
    $display("[TB] in_cnt=%0d, out_cnt=%0d", in_cnt, out_cnt);
    if (out_cnt == in_cnt) begin
      $display("[TB] PASS: 输出脉冲数与输入一致。");
    end else begin
      $error("[TB] FAIL: 输出脉冲数(%0d) != 输入脉冲数(%0d)。", out_cnt, in_cnt);
    end

    $finish;
  end

endmodule
