`timescale 1ns / 1ps
/*
module data_mem(
    input  logic clk,
    input  logic d_wr_en,
    input  logic [2:0] d_funct3,   
    input  logic [31:0] dAddr,
    input  logic [31:0] dWdata,
    output logic [31:0] dRdata
);

    logic [31:0] data_mem [0:399]; 

    // Write
    always_ff @(posedge clk) begin
        if (d_wr_en) begin
            case (d_funct3)
                3'b000: data_mem[dAddr[7:2]][7:0]  <= dWdata[7:0];   // SB
                3'b001: data_mem[dAddr[7:2]][15:0] <= dWdata[15:0];  // SH
                3'b010: data_mem[dAddr[7:2]]       <= dWdata;        // SW
                default: ;
            endcase
        end
    end

    // Read
    always_comb begin
        case (d_funct3)
            3'b000: dRdata = {{24{data_mem[dAddr[7:2]][7]}}, data_mem[dAddr[7:2]][7:0]}; // LB
            3'b001: dRdata = {{16{data_mem[dAddr[7:2]][15]}}, data_mem[dAddr[7:2]][15:0]};// LH
            3'b010: dRdata = data_mem[dAddr[7:2]];  // LW
            3'b100: dRdata = {24'b0, data_mem[dAddr[7:2]][7:0]};  // LBU
            3'b101: dRdata = {16'b0, data_mem[dAddr[7:2]][15:0]}; // LHU
            default: dRdata = 32'b0;
        endcase
    end
    
endmodule
*/

/*
module data_mem(
    input  logic clk,
    input  logic d_wr_en,
    input  logic [2:0] d_funct3,   
    input  logic [31:0] dAddr,
    input  logic [31:0] dWdata,
    output logic [31:0] dRdata
);

    logic [31:0] data_mem [0:399];  // 400 words = 1600 bytes

    // Write
    always_ff @(posedge clk) begin
        if (d_wr_en) begin
            case (d_funct3)
                3'b000: data_mem[dAddr >> 2][7:0]   <= dWdata[7:0];    // SB
                3'b001: data_mem[dAddr >> 2][15:0]  <= dWdata[15:0];   // SH
                3'b010: data_mem[dAddr >> 2]        <= dWdata;         // SW
                default: ;
            endcase
        end
    end

    // Read
    always_comb begin
        case (d_funct3)
            3'b000: dRdata = {{24{data_mem[dAddr >> 2][7]}},  data_mem[dAddr >> 2][7:0]};   // LB
            3'b001: dRdata = {{16{data_mem[dAddr >> 2][15]}}, data_mem[dAddr >> 2][15:0]};  // LH
            3'b010: dRdata = data_mem[dAddr >> 2];                                           // LW
            3'b100: dRdata = {24'b0, data_mem[dAddr >> 2][7:0]};                             // LBU
            3'b101: dRdata = {16'b0, data_mem[dAddr >> 2][15:0]};                            // LHU
            default: dRdata = 32'b0;
        endcase
    end

endmodule
*/

module data_mem(
    input  logic clk,
    input  logic d_wr_en,
    input  logic [2:0] d_funct3,   
    input  logic [31:0] dAddr,
    input  logic [31:0] dWdata,
    output logic [31:0] dRdata
);

    logic [31:0] data_mem [0:99];  // 400 words = 1600 bytes

    // Write
    always_ff @(posedge clk) begin
        if (d_wr_en) begin
            data_mem[dAddr[31:2]] <=dWdata;
        end
    end

    assign dRdata = data_mem[dAddr[31:2]];

    
endmodule