`timescale 1ns / 1ps

module control_unit(opcode, funct3, funct7, reg_write, mem_rd, mem_to_reg, mem_write, branch, jmp, jalr, alu_src, bne, blt, bge, bltu, bgeu, alu_opcode);

    input [6:0] opcode, funct7;
    input [2:0] funct3;
    output reg [3:0] alu_opcode;
    output reg reg_write, mem_rd, mem_write, branch, jmp, jalr, bne, blt, bge, bltu, bgeu, alu_src;
    output reg [1:0] mem_to_reg;
    
    always @(*) begin
        alu_opcode = 4'b0000;
        reg_write = 1'b0;
        mem_to_reg = 2'b00;
        mem_rd = 1'b0;
        mem_write = 1'b0;
        branch = 1'b0;
        jmp = 1'b0;
        alu_src = 1'b0;
        bne = 1'b0;
        blt = 1'b0;
        bge = 1'b0;
        bltu = 1'b0;
        bgeu = 1'b0;
        case (opcode) 
            7'b0110011: begin
                reg_write = 1'b1;
                case (funct3)
                    3'b000: begin
                        case (funct7)
                            7'b0000000: alu_opcode = 4'b0000;
                            7'b0100000: alu_opcode = 4'b0001;
                            default: alu_opcode = 4'b1111;
                        endcase 
                    end
                    3'b111: alu_opcode = 4'b0010;
                    3'b110: alu_opcode = 4'b0011;
                    3'b100: alu_opcode = 4'b0100;
                    3'b001: alu_opcode = 4'b0101;
                    3'b101: begin
                        case (funct7)
                            7'b0000000: alu_opcode = 4'b0110;
                            7'b0100000: alu_opcode = 4'b0111;
                            default: alu_opcode = 4'b1111;
                        endcase 
                    end
                    3'b010: alu_opcode = 4'b1000;
                    3'b011: alu_opcode = 4'b1001;
                    default: alu_opcode = 4'b1111;
                endcase
            end
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src = 1'b1;
                case (funct3)
                    3'b000: begin
                        alu_opcode = 4'b0000;
                    end
                endcase
            end
            7'b0000011: begin
                reg_write = 1'b1;
                mem_rd = 1'b1;
                mem_to_reg = 2'b01;
                alu_src = 1'b1;
                alu_opcode = 4'b0000;
            end
            7'b0100011: begin
                mem_write = 1'b1;
                alu_src = 1'b1;
                alu_opcode = 4'b0000;
            end
            7'b1100011: begin
                case (funct3)
                    3'b000: begin
                        branch = 1'b1;
                        alu_opcode = 4'b0001;
                    end
                    3'b001: begin
                        bne = 1'b1;
                        alu_opcode = 4'b0001;
                    end
                    3'b100: begin
                        blt = 1'b1;
                        alu_opcode = 4'b1000;
                    end
                    3'b101: begin
                        bge = 1'b1;
                        alu_opcode = 4'b1000;
                    end
                    3'b110: begin
                        bltu = 1'b1;
                        alu_opcode = 4'b1001;
                    end
                    3'b111: begin
                        bgeu = 1'b1;
                        alu_opcode = 4'b1001;
                    end
                endcase
            end
            7'b1101111: begin
                reg_write = 1'b1;
                mem_to_reg = 2'b10;
                jmp = 1'b1;
            end
            7'b1100111: begin
                reg_write = 1'b1;
                mem_to_reg = 2'b10;
                jalr = 1'b1;
                alu_src = 1'b1;
                alu_opcode = 4'b0000;
            end
        endcase
    end
                    
endmodule