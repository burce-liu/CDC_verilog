`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/06 10:20:07
// Design Name: 
// Module Name: async_fifo_tb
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
`timescale 1ns / 1ps

module async_fifo_tb;

    parameter data_width = 8;
    parameter addr_width = 4;
    parameter data_depth = 1 << addr_width;

    reg CLK_wr, CLK_rd, RST_n;
    reg [data_width-1:0] wr_data;
    reg wr_en, rd_en;
    wire [data_width-1:0] rd_data;

    // DUT
    async_fifo #(
        .data_depth(data_depth),
        .addr_width(addr_width),
        .data_width(data_width)
    ) uut (
        .CLK_rd(CLK_rd),
        .CLK_wr(CLK_wr),
        .RST_n(RST_n),
        .wr_data(wr_data),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .rd_data(rd_data)
    );

    // clocks
    initial CLK_wr = 0;
    always #10 CLK_wr = ~CLK_wr; // 50MHz

    initial CLK_rd = 0;
    always #20 CLK_rd = ~CLK_rd; // 25MHz

    initial begin
        RST_n = 0;
        wr_en = 0;
        rd_en = 0;
        wr_data = 0;

        #100;
        RST_n = 1;

        // 写入数据
        repeat (data_depth + 1) begin
            @(posedge CLK_wr);
            wr_data <= $random % 256;
            wr_en <= 1;
        end
        wr_en <= 0;

        // 等待一段时间后读取
        #200;
        repeat (data_depth + 1) begin
            @(posedge CLK_rd);
            rd_en <= 1;
        end
        rd_en <= 0;

        #500;
        $finish;
    end

endmodule

