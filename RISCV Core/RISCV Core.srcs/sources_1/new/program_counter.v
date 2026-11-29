`timescale 1ns / 1ps

module program_counter(clk, rst, pc, branch_taken, jal_taken, jalr_taken, imm, rs1_data);

    input clk, rst, branch_taken, jal_taken, jalr_taken;
    input [31:0] imm, rs1_data;
    output reg [31:0] pc;
    
    always @(posedge clk) begin
        if (rst) pc <= 32'b0;
        else begin
            if (branch_taken || jal_taken) pc <= pc + imm;
            else if (jalr_taken) pc <= (rs1_data + imm) & 32'hFFFFFFFE;
            else pc <= pc + 4;
        end
    end
    
endmodule