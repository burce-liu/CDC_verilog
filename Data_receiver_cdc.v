`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/22 15:54:23
// Design Name: 
// Module Name: Data_receiver_cdc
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
module Data_receiver_cdc(
 input   wire       clk_b,
    input   wire       rst_n,
    output  wire       ack,
    input wire       req,
    input  wire [1:0] data_in
    );
    reg [1:0]data_r1,data_r2;
    reg ack_r;
    reg req_r1,req_r2;
    wire req_posedge,req_negedge;
    
    always @ (posedge clk_b or negedge rst_n) begin
        if(!rst_n) begin
            data_r1 <= 0;
            data_r2 <= 0;
        end
        // ack 下降沿代表此次传输结束,下次传输开始
        else begin
            if(req_posedge) begin
                data_r1 <= data_in;
            end
            data_r2 <= data_r1;
        end
    end
    
    always @ (posedge clk_b or negedge rst_n) begin
        if(!rst_n) begin
            req_r1 <= 0;
            req_r2 <= 0;
        end
        // ack 下降沿代表此次传输结束,下次传输开始
        else begin
            req_r1 <= req;
            req_r2 <= req_r1;
        end
    end
        always @ (posedge clk_b or negedge rst_n) begin
        if(!rst_n) begin
            ack_r <= 0;
        end
        // ack 下降沿代表此次传输结束,下次传输开始
        else if(req_posedge)begin
            ack_r <= 1;
        end
        // ack 上升沿代表此次传输接收方已收到,拉低req
        else if(req_negedge) begin
            ack_r <= 0;
        end
    end
    assign req_posedge = req_r1 & ~req_r2;
    assign req_negedge = ~req_r1 & req_r2;
    assign ack = ack_r;
endmodule