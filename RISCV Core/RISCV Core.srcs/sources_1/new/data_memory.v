`timescale 1ns / 1ps

module d_flip_flop(clk, rst, we,  d, q);

    input clk, rst, d, we;
    output reg q;
    
    always @(posedge clk) begin
        if (rst) q <= 1'b0;
        else if (we) q <= d;
    end
   
endmodule

module word(clk, rst, we, d, q);

    input clk, rst, we;
    input [31:0] d;
    output [31:0] q;
    
    genvar i;
    
    generate 
        for (i = 0; i < 32; i = i + 1) begin
            d_flip_flop dff(
                .clk(clk),
                .rst(rst),
                .we(we),
                .d(d[i]),
                .q(q[i])
            );
        end
    endgenerate
    
endmodule

module data_memory(clk, rst, we, re, addr, write_data, read_data);
    
    input clk, rst, we, re;
    input [31:0] addr;
    input [31:0] write_data;
    output [31:0] read_data;
    
    wire [31:0] memory [31:0];
    wire [4:0] mem_addr;
    assign mem_addr = addr[6:2];
    
    genvar i;
    
    generate 
        for (i = 0; i < 32; i = i + 1) begin
            word w(
                .clk(clk),
                .rst(rst),
                .we(we & (i == mem_addr)),
                .d(write_data),
                .q(memory[i])
            );
        end
    endgenerate
    
    assign read_data = re ? memory[mem_addr] : 32'b0;

endmodule
