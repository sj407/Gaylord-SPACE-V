`timescale 1ns / 1ps

module full_adder(a, b, c_in, s, c_out);

    input a, b, c_in;
    output s, c_out;
    
    assign s = a ^ b ^ c_in;
    assign c_out = (a & b) | (b & c_in) | (a & c_in);
    
endmodule

module adder_subtractor(a, b, m, carry, overflow, r);

    input [31:0] a, b;
    input m;
    output [31:0] r;
    output carry, overflow;
    
    wire [32:0] sub_carry;
    assign sub_carry[0] = m;
    
    genvar i;
    
    generate
        for (i = 0; i < 32; i = i + 1) begin
            full_adder fa(
                .a(a[i]),
                .b(b[i] ^ m),
                .c_in(sub_carry[i]),
                .s(r[i]),
                .c_out(sub_carry[i + 1])
            );
        end
    endgenerate 
    
    assign carry = sub_carry[32];
    assign overflow = sub_carry[32] ^ sub_carry[31];
    
endmodule
    
module unsigned_comparator(a, b, g, e, l);
    
    input [31:0] a, b;
    output reg g, e, l;
    
    integer i;
    reg found;
    
    always @(*) begin
        g = 0;
        e = 1;
        l = 0;
        found = 0;
        for (i = 31; i >= 0; i = i - 1) begin
            if (!found) begin
                if (a[i] > b[i]) begin
                    g = 1;
                    e = 0;
                    l = 0;
                    found = 1;
                end else if (a[i] < b[i]) begin
                    g = 0;
                    e = 0;
                    l = 1;
                    found = 1;
                end
            end
        end
    end
             
endmodule 

module signed_comparator(a, b, g, e, l);

    input [31:0] a, b;
    output reg g, e, l;
    
    integer i;
    reg found;
    
    always @(*) begin
        g = 0;
        e = 1;
        l = 0;
        found = 0;
        if (a[31] != b[31]) begin
            if (a[31] == 1 && b[31] == 0) begin
                g = 0;
                e = 0;
                l = 1;
                found = 1;
            end else if (a[31] == 0 && b[31] == 1) begin
                g = 1;
                e = 0;
                l = 0;
                found = 1;
            end
        end else begin
            for (i = 30; i >= 0; i = i - 1) begin
                if (!found) begin
                    if (a[i] > b[i]) begin
                        g = 1;
                        e = 0;
                        l = 0;
                        found = 1;
                    end else if (a[i] < b[i]) begin 
                        g = 0;
                        e = 0;
                        l = 1;
                        found = 1;
                    end
                end
            end
        end
    end
       
endmodule

module alu(a, b, opcode, r, c, o, n, z, g, e, l);

    input [31:0] a, b;
    input [3:0] opcode;
    output reg [31:0] r;
    output reg c, o, n, z, g, e, l;
    
    wire [31:0] sum, diff;
    wire sum_carry, diff_carry, sum_overflow, diff_overflow;
    adder_subtractor as0(a, b, 0, sum_carry, sum_overflow, sum);
    adder_subtractor as1(a, b, 1, diff_carry, diff_overflow, diff);
    
    wire ugreater, uequal, ulesser, greater, equal, lesser;
    signed_comparator sc(a, b, greater, equal, lesser);
    unsigned_comparator uc(a, b, ugreater, uequal, ulesser);
    
    localparam ADD = 4'b0000;
    localparam SUB = 4'b0001;
    localparam AND = 4'b0010;
    localparam OR = 4'b0011;
    localparam XOR = 4'b0100;
    localparam SLL = 4'b0101;
    localparam SRL = 4'b0110;
    localparam SRA = 4'b0111;
    localparam SLT = 4'b1000;
    localparam SLTU = 4'b1001;
    
    always @(*) begin
        l = 0;
        case (opcode)
            ADD: begin
                r = sum;
                c = sum_carry;
                o = sum_overflow;
            end
            SUB: begin
                r = diff;
                c = diff_carry;
                o = diff_overflow;
            end
            AND: begin
                r = a & b;
                c = 0;
                o = 0;
            end
            OR: begin
                r = a | b;
                c = 0;
                o = 0;
            end
            XOR: begin
                r = a ^ b;
                c = 0;
                o = 0;
            end
            SLL: begin
                r = a << b[4:0]; 
                c = 0;
                o = 0;
            end
            SRL: begin
                r = a >> b[4:0];
                c = 0;
                o = 0;
            end
            SRA: begin
                r = $signed(a) >>> b[4:0];
                c = 0;
                o = 0;
            end
            SLT: begin 
                l = lesser;
                r = 0;
                c = 0;
                o = 0;
            end
            SLTU: begin
                l = ulesser;
                r = 0;
                c = 0;
                o = 0;
            end
        endcase
        n = r[31];
        z = (r == 32'b0);
    end
    
endmodule