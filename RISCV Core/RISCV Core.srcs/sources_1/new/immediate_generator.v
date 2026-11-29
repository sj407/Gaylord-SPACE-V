`timescale 1ns / 1ps

module immediate_generator(instruction, imm);

    input [31:0] instruction;
    output reg [31:0] imm;
    
    always @(*) begin
        case (instruction[6:0])
            7'b0100011: begin
                imm = {{20{instruction[31]}},
                   instruction[31:25],
                   instruction[11:7]};
            end
            7'b1100011: begin
                imm = {{19{instruction[31]}},
                        instruction[31],
                        instruction[7],
                        instruction[30:25],
                        instruction[11:8],
                    1'b0};
            end
            7'b1101111: begin
                imm = {{12{instruction[31]}},
                        instruction[19:12],
                        instruction[20],
                        instruction[30:21],
                        1'b0};
            end
            default: begin
                imm = {{20{instruction[31]}}, instruction[31:20]};
            end
        endcase
    end 
            
    
endmodule
