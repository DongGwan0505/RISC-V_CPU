`timescale 1ns / 1ps

`include "define.sv"

module datapath(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr_code,
    input  logic [ 3:0] alu_controls,
    input  logic        reg_wr_en,
    input  logic        aluSrcMuxSel,
    input  logic [ 2:0] RegWdataSel,
    input  logic [31:0] dRdata,
    input  logic        branch,
    input  logic        jal,
    input  logic        jarl,
    output logic [31:0] instr_rAddr,
    output logic [31:0] dAddr,
    output logic [31:0] dWdata
);

    logic [31:0] w_regfile_rd1, w_regfile_rd2, w_alu_result;
    logic [31:0] w_imm_Ext, w_aluSrcMux_out, RegWdataout, w_pc_MuxOut, w_adder_a, w_adder_b, w_jarl_mux_out;
    logic pc_MuxSel, btaken;

    assign dAddr     = w_alu_result;
    assign dWdata    = w_regfile_rd2; 
    assign pc_MuxSel = branch & btaken; 
    assign or_result = pc_MuxSel | jal;

    register_file U_REG_FILE(
        //input
        .clk        (clk),
        .RA1        (instr_code[19:15]),   //read address 1
        .RA2        (instr_code[24:20]),   //read address 2
        .WA         (instr_code[11: 7]),   //write address
        .reg_wr_en  (reg_wr_en),                 //write enable
        .wdata      (RegWdataout),          //write data
        //output
        .RD1        (w_regfile_rd1),   //read data 1
        .RD2        (w_regfile_rd2)    //read data 2
    );

    ALU U_ALU(
        .a            (w_regfile_rd1),
        .b            (w_aluSrcMux_out),
        .alu_controls (alu_controls),
        .alu_result   (w_alu_result),
        .btaken       (btaken)
    );

    program_counter U_PC(
        .clk     (clk),
        .rst     (rst),
        .pc_Next (w_pc_MuxOut),
        .pc      (instr_rAddr)
    );

    extend U_Extend(
        .instr_code (instr_code),
        .imm_Ext    (w_imm_Ext)
    );

    mux_2x1 U_ALUSrc_Mux(
        .sel(aluSrcMuxSel),
        .x0 (w_regfile_rd2),   //0 : register R2
        .x1 (w_imm_Ext),       //1 : imm [31:0]
        .y  (w_aluSrcMux_out)  //to ALU R2
    );

    mux_5x1 U_RegWdata_Mux(
        .sel(RegWdataSel),
        .x0 (w_alu_result), //0 : register R2
        .x1 (dRdata),       //1 : imm [31:0]
        .x2 (w_imm_Ext),
        .x3 (w_adder_a),    //3 : AUIPC
        .x4 (w_adder_b),    //4 : J-type
        .y  (RegWdataout)   //to ALU R2
    );

    mux_2x1 U_PC_MUX(
        .sel(or_result),
        .x0 (w_adder_b), //0 : 4
        .x1 (w_adder_a), //1 : imm_Ext
        .y  (w_pc_MuxOut)  
    );

    mux_2x1 U_MUX_for_JARL(
        .sel(jarl),
        .x0 (instr_rAddr),     //0 : pc
        .x1 (w_regfile_rd1),   //1 : rd1
        .y  (w_jarl_mux_out)  
    );

    pc_adder U_ADDER_A(
        .a  (w_imm_Ext),
        .b  (w_jarl_mux_out),
        .sum(w_adder_a)
    );

    pc_adder U_ADDER_B(
        .a  (instr_rAddr),
        .b  (32'd4),
        .sum(w_adder_b)
    );

endmodule

module program_counter (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc_Next,
    output logic [31:0] pc
);

    register U_PC_REG(
        .clk(clk),
        .rst(rst),
        .d  (pc_Next),
        .q  (pc)
    );

endmodule

module register (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] d,
    output logic [31:0] q
);
    
    always_ff @( posedge clk, posedge rst ) begin
        if (rst) begin
            q <= 0;
        end else begin
            q <= d;
        end
    end
endmodule

module register_file (
    input  logic        clk,
    input  logic [4:0]  RA1,   //read address 1
    input  logic [4:0]  RA2,   //read address 2
    input  logic [4:0]  WA,    //write address
    input  logic        reg_wr_en,    //write enable
    input  logic [31:0] wdata, //write data
    output logic [31:0] RD1,   //read data 1
    output logic [31:0] RD2    //read data 2
);
    
    logic [31:0] reg_file [0:31]; //32bit 32개

    
    initial begin
        reg_file[0] = 32'd0;
        reg_file[1] = 32'd1;
        reg_file[2] = 32'd2;
        reg_file[3] = 32'd3;
        reg_file[4] = 32'd4;
        reg_file[5] = 32'd5;
        reg_file[6] = 32'h1234_5678; /*32'h1234_5678; // for load test*/
    
        reg_file[7] = /*32'd7;*/ 32'b1111_0000_1111_0000_1111_0000_1111_0000; // for store test;
        reg_file[8] = 32'd8;
        reg_file[9] = 32'd9;
        reg_file[17] =32'hFFFF_FFFF; //(-1)
    end
    

    always_ff @( posedge clk ) begin
        if (reg_wr_en) begin
            reg_file[WA] <= wdata;

        end
    end

    assign RD1 = (RA1 != 0) ? reg_file[RA1]: 0;
    assign RD2 = (RA2 != 0) ? reg_file[RA2]: 0;

endmodule

module ALU (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [ 3:0] alu_controls,
    output logic [31:0] alu_result,
    output logic        btaken
);

    always_comb begin
        case (alu_controls)
            `ADD: alu_result = a + b;
            `SUB: alu_result = a - b;
            `SLL: alu_result = a << b  [4:0];           //RS1,2가 5bits라 [4:0]으로 설정
            `SRL: alu_result = a >> b  [4:0];           // 0으로 extend
            `SRA: alu_result = $signed(a) >>> b [4:0];  // [31] extend by signed bit
            `SLT: alu_result = $signed(a) < $signed(b) ? 1:0;
            `SLTU:alu_result = (a < b) ? 32'h1:32'h0;   //unsigned SLT
            `XOR: alu_result = a ^ b;
            `OR : alu_result = a | b;
            `AND: alu_result = a & b;
            default: alu_result = 32'bx;
        endcase
    end
    //branch
    always_comb begin
        case (alu_controls[2:0])
            `BEQ:  btaken = ($signed(a) == $signed(b));
            `BNE:  btaken = ($signed(a) != $signed(b));
            `BLT:  btaken = ($signed(a)  < $signed(b));
            `BGE:  btaken = ($signed(a) >= $signed(b));
            `BLTU: btaken = ($unsigned(a)  < $unsigned(b));
            `BGEU: btaken = ($unsigned(a) >= $unsigned(b));
            default: btaken = 1'b0; //기본적으로는 PC가 4씩 증가
        endcase
    end
endmodule

module extend (
    input  logic [31:0] instr_code,
    output logic [31:0] imm_Ext
);

    wire [6:0] opcode = instr_code [6:0];
    wire [2:0] funct3 = instr_code [14:12];
    wire funct7 = instr_code[30];
    
    always_comb begin
        case (opcode)
            `OP_R_TYPE : imm_Ext = 32'bx;
            `OP_S_TYPE : imm_Ext = {{20{instr_code[31]}}, instr_code[31:25], instr_code[11:7]};
            `OP_IL_TYPE: imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            `OP_I_TYPE : imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            `OP_B_TYPE : imm_Ext = {{20{instr_code[31]}}, instr_code[7], instr_code[30:25], instr_code[11:8], 1'b0};
            `OP_U_TYPE : imm_Ext = {instr_code[31:12], 12'b0};
            `OP_AU_TYPE :imm_Ext = {instr_code[31:12], 12'b0};
            `OP_J_TYPE : imm_Ext = {{12{instr_code[31]}}, instr_code[19:12], instr_code[20], instr_code[30:21], 1'b0};
            `OP_JR_TYPE :imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            default:     imm_Ext = 32'bx;
        endcase
    end
endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] x0, //0 : register R2
    input  logic [31:0] x1, //1 : imm [31:0]
    output logic [31:0] y   //to ALU R2
);
    assign y = sel ? x1: x0;
endmodule

module mux_5x1 (
    input  logic [ 2:0] sel,
    input  logic [31:0] x0, //0 : register R2
    input  logic [31:0] x1, //1 : imm [31:0]
    input  logic [31:0] x2,
    input  logic [31:0] x3,
    input  logic [31:0] x4,
    output logic [31:0] y   //to ALU R2
);
    always_comb begin
        case (sel)
            3'b000: y = x0;
            3'b001: y = x1;
            3'b010: y = x2;
            3'b011: y = x3;
            3'b100: y = x4;
        endcase
    end
endmodule

module pc_adder (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] sum
);
    assign sum = a + b;
endmodule