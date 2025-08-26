`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/21 15:05:15
// Design Name: 
// Module Name: CDC_Fast2Slow_1bit_toggle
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


// Engineer:  BIT Liu Renjie
module CDC_Fast2Slow_1bit_toggle(
    input   wire       clk_fast,clk_slow,
    input   wire       pulse_fast,
    output  wire       pulse_slow
    );
    // fast clock domain     
    reg pulse_fast_r1;
    
    always @(posedge clk_fast) begin
    // pulse toggle
    if(pulse_fast)
     pulse_fast_r1 <= ~pulse_fast_r1;
    end
    
    // slow clock domain 2 reg
    reg pulse_slow_r1,pulse_slow_r2;
    always @(posedge clk_slow) begin
    
    pulse_slow_r1 <= pulse_fast_r1;
    pulse_slow_r2 <= pulse_slow_r1;

    end
    //edge detect
    assign pulse_slow =  pulse_slow_r1 ^ pulse_slow_r2;
endmodule

