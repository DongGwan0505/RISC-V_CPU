`timescale 1ns / 1ps

module RX32I_TOP(
    input logic clk,
    input logic rst
);

    logic [31:0] instr_code, instr_rAddr;
    logic [31:0] dAddr, dWdata, dRdata;
    logic d_wr_en;
    logic [2:0] d_funct3;

    RV32I_Core U_RV32I_CPU(
        .*,
        .dRdata(dRdata)
    );

    instr_mem  U_Instr_Mem(.*);

    data_mem U_Data_Mem(
        .clk(clk),
        .d_wr_en(d_wr_en),
        .d_funct3(d_funct3),
        .dAddr(dAddr),
        .dWdata(dWdata),
        .dRdata(dRdata)
    );

endmodule

module RV32I_Core (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr_code,
    input  logic [31:0] dRdata,
    output logic [31:0] instr_rAddr,
    output logic        d_wr_en,
    output logic [31:0] dAddr,
    output logic [31:0] dWdata,
    output logic [ 2:0] d_funct3
);
    logic [3:0] alu_controls;
    logic       reg_wr_en;
    logic       w_aluSrcMuxsel;
    logic       branch;
    logic [2:0] w_RegWdataSel;
    logic       jal;
    logic       jarl;

    control_unit U_Control_Unit(
        .instr_code  (instr_code),
        .alu_controls(alu_controls),
        .aluSrcMuxSel(w_aluSrcMuxsel),
        .reg_wr_en   (reg_wr_en),
        .d_wr_en     (d_wr_en),
        .d_funct3    (d_funct3),
        .RegWdataSel (w_RegWdataSel),
        .branch      (branch),
        .jal         (jal),
        .jarl        (jarl)
    );

    datapath U_Data_path(
        .clk          (clk),
        .rst          (rst),
        .instr_code   (instr_code),
        .alu_controls (alu_controls),
        .reg_wr_en    (reg_wr_en),
        .aluSrcMuxSel (w_aluSrcMuxsel),
        .RegWdataSel  (w_RegWdataSel),
        .branch       (branch),
        .jal          (jal),
        .jarl         (jarl),
        .dRdata       (dRdata),
        .instr_rAddr  (instr_rAddr),
        .dAddr        (dAddr),
        .dWdata       (dWdata)
    );

endmodule