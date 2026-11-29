`timescale 1ns / 1ps


module risc_v_top(clk, rst, pc_out, alu_output, inst_out, reg_wire_data_out);

    input clk, rst;
    output [31:0] pc_out, alu_output, inst_out, reg_wire_data_out;
    
    wire [31:0] pc;
    wire [31:0] instruction;
    wire [6:0] opcode, funct7;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire we;
    wire [4:0] rs1_addr, rs2_addr, rd_addr;
    wire [31:0] rd_data;
    wire [31:0] rs1_data, rs2_data;
    wire [3:0] alu_opcode;
    wire reg_write, mem_rd, mem_write, branch, jmp, jalr, bne, blt, bge, bltu, bgeu, alu_src;
    wire [1:0] mem_to_reg;
    wire [31:0] r;
    wire c, o, n, z, g, e, l;
    wire [31:0] imm;
    wire [31:0] alu_b;
    wire [31:0] memory_read_data;
    wire branch_taken, jal_taken, jalr_taken;
    
    reg [31:0] mux_output;
    
    assign rs1_addr = rs1;
    assign rs2_addr = rs2;
    assign rd_addr = rd;
    assign we = reg_write;
    assign alu_b = alu_src ? imm : rs2_data;
    
    //assign rd_data = mem_to_reg ? memory_read_data : r;
    always @(*) begin
        case (mem_to_reg)
            2'b00: mux_output = r;
            2'b01: mux_output = memory_read_data;
            2'b10: mux_output = pc_out + 4;
        endcase
    end
    assign rd_data = mux_output;
    
    assign branch_taken = (branch && z) || (bne && !z) || (blt && l) || (bge && !l) || (bltu && l) || (bgeu && !l);
    assign pc_out = pc;
    assign inst_out = instruction;
    assign alu_output = r;
    assign reg_wire_data_out = rd_data;
    
    program_counter prog_cnt(
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .branch_taken(branch_taken),
        .jal_taken(jmp),
        .jalr_taken(jalr),
        .rs1_data(rs1_data),
        .imm(imm)
    );
    
    instruction_memory im(
        .pc(pc),
        .instruction(instruction)
    );
    
    immediate_generator ig(
        .instruction(instruction),
        .imm(imm)
    );
    
    instruction_decoder id(
        .inst(instruction),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7)
    );
    
    control_unit cu(
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .mem_to_reg(mem_to_reg),
        .mem_rd(mem_rd),
        .mem_write(mem_write),
        .branch(branch),
        .jmp(jmp),
        .jalr(jalr),
        .alu_src(alu_src),
        .alu_opcode(alu_opcode),
        .bne(bne),
        .blt(blt),
        .bge(bge),
        .bltu(bltu),
        .bgeu(bgeu)
    );
    
    register_file rf0(
        .clk(clk),
        .rst(rst),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .we(reg_write)
    );
    
    data_memory dm(
        .clk(clk),
        .rst(rst),
        .we(mem_write),
        .re(mem_rd),
        .addr(r),
        .write_data(rs2_data),
        .read_data(memory_read_data)
    );
    
    alu a(
        .a(rs1_data),
        .b(alu_b),
        .opcode(alu_opcode),
        .r(r),
        .c(c),
        .o(o),
        .n(n),
        .z(z),
        .g(g),
        .e(e),
        .l(l)
    );

endmodule
