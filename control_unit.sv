`timescale 1ns / 1ps

`include "define.sv"

module control_unit(
    input  logic [31:0] instr_code,
    output logic [ 3:0] alu_controls,
    output logic        aluSrcMuxSel,
    output logic        reg_wr_en,
    output logic        d_wr_en,
    output logic [ 2:0] d_funct3,
    output logic [ 2:0] RegWdataSel,
    output logic        branch,
    output logic        jal,
    output logic        jarl
);

    wire  [6:0] funct7 = instr_code [31:25];
    wire  [2:0] funct3 = instr_code [14:12];
    wire  [6:0] opcode = instr_code [6:0];

    logic [8:0] controls;

    assign d_funct3 = funct3;

    assign {jal, jarl, RegWdataSel, aluSrcMuxSel, reg_wr_en, d_wr_en, branch} = controls;

    always_comb begin
        case (opcode)
                        //jal, jarl, RegWdataSel, aluSrcMuxSel, reg_wr_en, d_wr_en, branch
            `OP_R_TYPE  : controls = 9'b000000100; //R-type //
            `OP_S_TYPE  : controls = 9'b000001010; //S-type
            `OP_IL_TYPE : controls = 9'b000011100; //IL-type, L-type
            `OP_I_TYPE  : controls = 9'b000001100; //I-type //
            `OP_B_TYPE  : controls = 9'b000000001; //B-type
            `OP_U_TYPE  : controls = 9'b000100100; //U-type
            `OP_AU_TYPE : controls = 9'b000110100; //AU-type
            `OP_J_TYPE :  controls = 9'b101000100; //J-type
            `OP_JR_TYPE : controls = 9'b111000100; //JR-type
            default:     controls = 9'b000000000;
        endcase
    end

    always_comb begin
        case (opcode)
            `OP_R_TYPE :  alu_controls = {funct7[5], funct3}; //R-type
            `OP_S_TYPE :  alu_controls = `ADD;                //S-type
            `OP_IL_TYPE:  alu_controls = `ADD;                //IL-type
            `OP_I_TYPE :  begin
                if ({funct7[5],funct3} == 4'b1101) alu_controls = {1'b1, funct3};
                else  alu_controls = {1'b0, funct3};
            end
            `OP_B_TYPE :  alu_controls = {1'b0, funct3};
            `OP_U_TYPE :  alu_controls = 4'bx;
            `OP_AU_TYPE : alu_controls = 4'bx;
            `OP_J_TYPE  : alu_controls = 4'bx;
            `OP_JR_TYPE : alu_controls = 4'bx;
            default:    alu_controls = 4'bx;
        endcase
    end

endmodule
