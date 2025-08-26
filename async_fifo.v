`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/06 09:28:16
// Design Name: 
// Module Name: async_fifo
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
module async_fifo#(
    parameter data_depth = 16,
    parameter addr_width = 4,
    parameter data_width = 8
)
(
    input  wire                     CLK_rd      ,
    input  wire                     CLK_wr      ,
    input  wire                     RST_n       ,
    input  wire [data_width-1:0]    wr_data     ,
    input  wire                     wr_en       ,
    input  wire                     rd_en       ,
    output wire [data_width-1:0]    rd_data
    
    );
    wire fifo_empty,fifo_full;
    reg [addr_width:0] rd_addr,wr_addr;
    //gray addr
    wire [addr_width:0] rd_addr_gray,wr_addr_gray;
    assign rd_addr_gray = rd_addr ^ (rd_addr>>1);
    assign wr_addr_gray = wr_addr ^ (wr_addr>>1);
    // cdc 2 reg
    reg [addr_width:0] wr2rd_addr_r1,wr2rd_addr_r2;
    reg [addr_width:0] rd2wr_addr_r1,rd2wr_addr_r2;
    //--------
    // rd clk
    //--------
       always @(posedge CLK_rd or negedge RST_n)begin
        if(~RST_n) begin
            
            wr2rd_addr_r1 <= 0;      
            wr2rd_addr_r2 <= 0;
        end
        else  begin
            wr2rd_addr_r1 <= wr_addr_gray;
            wr2rd_addr_r2 <= wr2rd_addr_r1;
        end
    end
           always @(posedge CLK_rd or negedge RST_n)begin
        if(~RST_n) begin
            
            rd_addr <= 0;     
        end
        else if(rd_en && !fifo_empty )  begin
            rd_addr <= rd_addr + 1;
            
        end
    end
    //--------
    // wr clk
    //--------
       always @(posedge CLK_wr or negedge RST_n)begin
        if(~RST_n) begin
            
            wr_addr <= 0;     
        end
        else if(wr_en && !fifo_full )  begin
            wr_addr <= wr_addr + 1;
            
        end
    end
   always @(posedge CLK_wr or negedge RST_n)begin
        if(~RST_n) begin
            
            rd2wr_addr_r1 <= 0;      
            rd2wr_addr_r2 <= 0;
        end
        else  begin
            rd2wr_addr_r1 <= rd_addr_gray;
            rd2wr_addr_r2 <= rd2wr_addr_r1;
        end
    end
    assign fifo_empty = wr2rd_addr_r2 == rd_addr_gray;
    assign fifo_full = (rd2wr_addr_r2[addr_width:addr_width - 1] == (~wr_addr_gray[addr_width:addr_width - 1]) )&&(rd2wr_addr_r2[addr_width-2:0] == wr_addr_gray[addr_width-2:0]);
   dual_port_ram #(
   .data_depth (data_depth) ,
   .addr_width (addr_width) ,
   .data_width (data_width)
) uut
(
  .CLK_rd    (CLK_rd    ) ,
  .CLK_wr    (CLK_wr    ) ,
  .RST_n     (RST_n     ) ,
  .wr_data   (wr_data   ) ,
  .wr_addr   (wr_addr[addr_width-1:0]   ) ,
  .rd_addr   (rd_addr[addr_width-1:0]  ) ,
  .wr_request(wr_en && !fifo_full) ,
  .rd_request(rd_en && !fifo_empty) ,
  .cs        (1'b1        ) , //high en
  .rd_data   (rd_data   )
    
    ); 
    
    
endmodule
