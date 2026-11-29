`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.07.2026 18:52:53
// Design Name: 
// Module Name: register_file_tb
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


module register_file_tb;

    reg clk, rst, we;
    reg [4:0] rd_addr, rs1_addr, rs2_addr;
    reg [31:0] rd_data;
    wire [31:0] rs1_data, rs2_data;
    
    register_file dut (
        .clk(clk),
        .rst(rst),
        .rd_addr(rd_addr),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .we(we)
    );
    
    initial begin
        @(negedge rst)
        rd_addr = 5;
        rd_data = 32'h12345678;
        we = 1'b1;
        @(posedge clk)
        rs1_addr = 5;
        rd_addr = 12;
        rd_data = 32'hCAFEBABE;
        we = 1'b1;
        @(posedge clk);
        rs2_addr = 12;
        #5
        $display("RS1_ADDR = %h | RS2_ADDR = %h", rs1_addr, rs2_addr);
    end
    
endmodule
