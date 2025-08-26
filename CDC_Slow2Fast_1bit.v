`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: BIT Renjie Liu 
// 
// Create Date: 2025/08/21 10:34:43
// Design Name: 
// Module Name: CDC_Slow2Fast_1bit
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

// Engineer: BIT Renjie Liu 
module CDC_Slow2Fast_1bit(
    input   wire       clk_fast,clk_slow,
    input   wire       pluse_slow,
    output  wire       pluse_fast
    );
    // 2 reg
    reg  pluse_fast_r1,pluse_fast_r2,pluse_fast_r3;
    always @(posedge clk_fast) begin
        pluse_fast_r1 <= pluse_slow;
        pluse_fast_r2 <= pluse_fast_r1;
        //  posedge detect
        pluse_fast_r3 <= pluse_fast_r1 && ~pluse_fast_r2;
    end
    
    
    assign pluse_fast = pluse_fast_r3;
    
    
endmodule
