`timescale 1ns / 1ps

module risc_v_top_tb;

    reg clk, rst;
    
    risc_v_top dut (
        .clk(clk),
        .rst(rst)
    );
    
    initial begin
        clk = 0;
        rst = 1;
        #20
        rst = 0;
    end
    
    always begin
        #5 clk = ~clk;
    end
    
    always @(clk) begin
        $display("---------------------------------------------");
        $display("PC          = %h", dut.pc);
        $display("Instruction = %h", dut.instruction);
        $display("Opcode      = %b", dut.opcode);
        $display("rs1         = %d", dut.rs1);
        $display("rs2         = %d", dut.rs2);
        $display("rd          = %d", dut.rd);
        $display("rs1_data    = %h", dut.rs1_data);
        $display("rs2_data    = %h", dut.rs2_data);
        $display("ALU OP      = %b", dut.alu_opcode);
        $display("ALU Result  = %h", dut.r);
        $display("Reg Write   = %b", dut.reg_write);
        
        if (dut.instruction == 32'h008002EF) begin
            $display("PC = %b", dut.pc);
            $display("imm = %b", dut.ig.imm);
            $display("JAL Taken = %b", dut.prog_cnt.jal_taken);
            $display("PC + imm = %b", dut.pc + dut.ig.imm);
        end
        
    end
    
endmodule