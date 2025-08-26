`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/05 11:05:57
// Design Name: 
// Module Name: gray_cdc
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
module gray_cdc(
    input   wire       CLK_fast,CLK_slow,RST_n,
    input   wire [2:0] addr_slow ,
    output  wire [2:0] addr_fast 
    );
    wire [2:0] gary_addr_slow;
    assign gary_addr_slow = addr_slow ^ (addr_slow>>1);
    
    reg [2:0] addr_fast_r1,addr_fast_r2;
    always @(posedge CLK_fast or negedge RST_n)begin
        if(~RST_n) begin
            addr_fast_r1 <= 0;
            addr_fast_r2 <= 0;
        end
        else  begin
            
            addr_fast_r1 <= gary_addr_slow;
            addr_fast_r2 <= addr_fast_r1;

        end
    end 
    reg [2:0] addr_fast_r3;
    always @(*) begin
        addr_fast_r3[2] =  addr_fast_r2[2];
        addr_fast_r3[1] =  addr_fast_r3[2] ^addr_fast_r2[1] ;
        addr_fast_r3[0] =  addr_fast_r3[1] ^addr_fast_r2[0] ;
     end
    assign addr_fast = addr_fast_r3;
    
    
endmodule
