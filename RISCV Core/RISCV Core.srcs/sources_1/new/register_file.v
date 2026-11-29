`timescale 1ns / 1ps

module d_flip_flop(clk, rst, d, q, we);

    input clk, rst, d, we;
    output reg q;
    
    always @(posedge clk) begin
        if (rst) q <= 0;
        else if (we) q <= d;
    end
    
endmodule

module register(clk, rst, d, q, we);
    
    input clk, rst, we;
    input [31:0] d;
    output  [31:0] q;
    
    genvar i;
    
    generate 
        for (i = 0; i < 32; i = i + 1) begin
            d_flip_flop dff(
                .clk(clk),
                .rst(rst),
                .d(d[i]),
                .q(q[i]),
                .we(we)
            );
        end
    endgenerate 
    
endmodule 

module register_file(clk, rst, rd_addr, rd_data, rs1_addr, rs2_addr, rs1_data, rs2_data, we);
    
    input clk, rst, we;
    input [4:0] rs1_addr, rs2_addr, rd_addr;
    input [31:0] rd_data;
    output [31:0] rs1_data, rs2_data;
    
    wire [31:0] reg_out [31:0];
    
    genvar i;
    
    generate 
        for (i = 0; i < 32; i = i + 1) begin
            register r(
                .clk(clk),
                .rst(rst),
                .d(rd_data),
                .q(reg_out[i]),
                .we(we & (i == rd_addr) & (i != 0))
            );
        end
    endgenerate 
    
    assign rs1_data = reg_out[rs1_addr];
    assign rs2_data = reg_out[rs2_addr];
    
endmodule