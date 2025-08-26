`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 

// 
// Create Date: 2025/08/21 14:42:56
// Design Name: 
// Module Name: CDC_Fast2Slow_1bit_pulse_broaden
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
module CDC_Fast2Slow_1bit_pulse_broaden
#(
    parameter Broaden_Width = 3
)
(
    input   wire       clk_fast,clk_slow,
    input   wire       pulse_fast,
    output  wire       pulse_slow
    );
        // // fast clock domain  
    reg  [Broaden_Width-1 : 0] pulse_fast_r1;
    reg pulse_fast_r2;
    always @(posedge clk_fast) begin
    // pulse broaden
    pulse_fast_r1 <= {pulse_fast_r1[Broaden_Width-2 : 0],pulse_fast};
    pulse_fast_r2 <= |pulse_fast_r1;

    end
    // slow clock domain  
    reg pulse_slow_r1,pulse_slow_r2;
    always @(posedge clk_slow) begin
    // 2 reg
    pulse_slow_r1 <= pulse_fast_r2;
    pulse_slow_r2 <= pulse_slow_r1;

    end
    assign pulse_slow =  pulse_slow_r2;
endmodule
