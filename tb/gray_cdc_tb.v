`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/05 14:21:24
// Design Name: 
// Module Name: gray_cdc_tb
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


`timescale 1ns / 1ps

module gray_cdc_tb;

reg CLK_fast, CLK_slow, RST_n;
reg [2:0] addr_slow;
wire [2:0] addr_fast;

gray_cdc uut (
    .CLK_fast(CLK_fast),
    .CLK_slow(CLK_slow),
    .RST_n(RST_n),
    .addr_slow(addr_slow),
    .addr_fast(addr_fast)
);

// 50MHz fast clock
initial CLK_fast = 0;
always #10 CLK_fast = ~CLK_fast;

// 10MHz slow clock
initial CLK_slow = 0;
always #50 CLK_slow = ~CLK_slow;

initial begin
    RST_n = 0;
    addr_slow = 3'd0;
    #100;
    RST_n = 1;

    // 每个慢时钟变化 addr_slow
    repeat(8) begin
        @(posedge CLK_slow);
        addr_slow = addr_slow + 1;
    end

    #500;
    $finish;
end

endmodule

