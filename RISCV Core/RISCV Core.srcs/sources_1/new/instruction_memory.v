`timescale 1ns / 1ps

module instruction_memory(pc, instruction);

    input [31:0] pc;
    output [31:0] instruction;
    
    reg [31:0] memory [255:0];
    
    initial begin
        memory[0] = 32'h008002EF;    // jal  x5, 8       -> PC = 8,   x5 = 4
        memory[1] = 32'h06300093;    // addi x1, x0, 99  -> skipped
        memory[2] = 32'h00C00093;    // addi x1, x0, 12
        memory[3] = 32'h008082E7;    // jalr x5, x1, 8   -> PC = 20,  x5 = 16
        memory[4] = 32'h06300113;    // addi x2, x0, 99  -> skipped
        memory[5] = 32'h02A00113;    // addi x2, x0, 42
    end
    
    assign instruction = memory[pc[9:2]];
    
endmodule