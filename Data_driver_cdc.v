`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/22 15:38:10
// Design Name: 
// Module Name: Data_driver_cdc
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
module Data_driver_cdc(
    input   wire       clk_a,
    input   wire       rst_n,
    input   wire       ack,
    output  wire       req,
    output  wire [1:0] data_out
    );
    reg [1:0]data;
    reg req_r;
    wire ack_posedge,ack_negedge;
    reg ack_r1,ack_r2;
    always @ (posedge clk_a or negedge rst_n) begin
        if(!rst_n) begin
            data <= 0;
        end
        // ack 下降沿代表此次传输结束,下次传输开始
        else if(ack_negedge)begin
            data <= data + 1;
        end
    end
        // 简单 4 相握手（req↑ → ack↑ → req↓ → ack↓）
    // 规则：
    // - 在 ack 下降沿表示对端完成上次传输，准备好下一次，则 req 拉高、数据准备好
    // - 在 ack 上升沿表示对端已采到数据，req 拉低
    // - 复位后若处于空闲（ack=0 且 req=0），主动发起首帧（否则永远等不到 ack 的下降沿）
    always @ (posedge clk_a or negedge rst_n) begin
        if(!rst_n) begin
            req_r <= 0;
        end
        // ack 下降沿代表此次传输结束,下次传输开始
        else if(ack_negedge)begin
            req_r <= 1;
        end
        // ack 上升沿代表此次传输接收方已收到,拉低req
        else if(ack_posedge) begin
            req_r <= 0;
        end
        else if (!req_r && !ack_r2) begin
            // 复位后首帧启动（系统空闲且未在传输）
            req_r <= 1'b1;
        end
    end
    always @ (posedge clk_a or negedge rst_n) begin
        if(!rst_n) begin
            ack_r1 <= 0;
            ack_r2 <= 0;
        end

        else begin
            ack_r1 <= ack;
            ack_r2 <= ack_r1;
        end
    end
    assign ack_posedge = ack_r1 & ~ack_r2;
    assign ack_negedge = ~ack_r1 & ack_r2;
    assign req = req_r;
    assign data_out = data;
endmodule
