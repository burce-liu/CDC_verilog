`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/05/23 16:19:37
// Design Name: 
// Module Name: dual_port_ram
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


module dual_port_ram
#(
    parameter data_depth = 16,
    parameter addr_width = 4,
    parameter data_width = 8
)
(
    input  wire                     CLK_rd      ,
    input  wire                     CLK_wr      ,
    input  wire                     RST_n       ,
    input  wire [data_width-1:0]    wr_data     ,
    input  wire [addr_width-1:0]    wr_addr     ,
    input  wire [addr_width-1:0]    rd_addr     ,
    input  wire                     wr_request  ,
    input  wire                     rd_request  ,
    input  wire                     cs          , //high en
    output wire [data_width-1:0]    rd_data
    
    );
    integer i;
    reg [data_width-1:0] ram_data [0:data_depth-1];
    reg [data_width-1:0] wr_data_reg;  
    reg [data_width-1:0] rd_data_reg;
    always @(posedge CLK_rd or negedge RST_n)begin
        if(~RST_n) begin
            
            rd_data_reg <= {data_width{1'b0}};      // 推荐，完全匹配宽度

        end
        else if( cs && rd_request ) begin
            rd_data_reg <= ram_data[rd_addr];
        
        end
      
    
    
    end
    
    always @(posedge CLK_wr or negedge RST_n)begin
        if(~RST_n) begin
            for (i = 0 ; i< data_depth; i = i+1) begin
                ram_data[i] <= {data_width{1'b0}};
            end
            
        end
        else begin
            if( cs && wr_request ) begin
                ram_data[wr_addr] <= wr_data;
            end
        end

    end
    
    assign rd_data = rd_data_reg;
    
endmodule
