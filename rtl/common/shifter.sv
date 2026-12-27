module shifter (
    input  logic [31:0] i_op_a,
    input  logic [4:0]  i_imm,
    input  logic [1:0]  i_type,
    output logic [31:0] o_shifted
);

    logic [31:0] sll_data;
    logic [31:0] srl_data;
    logic [31:0] sra_data;

    sll u_sll (
        .i_data  (i_op_a),
        .i_shiftl (i_imm),
        .o_data  (sll_data)
    );

    srl u_srl (
        .i_data  (i_op_a),
        .i_shiftr (i_imm),
        .o_data  (srl_data)
    );

    sra u_sra (
        .i_data  (i_op_a),
        .i_shiftra (i_imm),
        .o_data  (sra_data)
    );

    always_comb begin
        case (i_type)
            2'b00: o_shifted = sll_data;
            2'b01: o_shifted = srl_data;
            2'b10: o_shifted = sra_data;
            default: o_shifted = 32'b0;
        endcase
    end

endmodule

module sll(
input logic [31:0] i_data,
input logic  [4:0] i_shiftl,

output logic [31:0] o_data
);

logic [31:0] s1;
logic [31:0] s2;
logic [31:0] s4;
logic [31:0] s8;
logic [31:0] s16;

assign s1 = i_shiftl[0] ? {i_data[30:0],1'b0} : i_data;
assign s2 = i_shiftl[1] ? {s1[29:0],2'b0} : s1;
assign s4 = i_shiftl[2] ? {s2[27:0],4'b0} : s2;
assign s8 = i_shiftl[3] ? {s4[23:0],8'b0} : s4;
assign s16 = i_shiftl[4] ? {s8[15:0],16'b0} : s8;

assign o_data = s16;

endmodule

module srl(
input logic [31:0] i_data,
input logic  [4:0] i_shiftr,

output logic [31:0] o_data
);

logic [31:0] s1;
logic [31:0] s2;
logic [31:0] s4;
logic [31:0] s8;
logic [31:0] s16;

assign s1 = i_shiftr[0] ? {1'b0,i_data[31:1]} : i_data;
assign s2 = i_shiftr[1] ? {2'b0,s1[31:2]} : s1;
assign s4 = i_shiftr[2] ? {4'b0,s2[31:4]} : s2;
assign s8 = i_shiftr[3] ? {8'b0,s4[31:8]} : s4;
assign s16 = i_shiftr[4] ? {16'b0,s8[31:16]} : s8;

assign o_data = s16;

endmodule

module sra(
    input  logic [31:0] i_data,
    input  logic [4:0]  i_shiftra,
    output logic [31:0] o_data
);

    logic [31:0] s1;
    logic [31:0] s2;
    logic [31:0] s4;
    logic [31:0] s8;
    logic [31:0] s16;

    assign s1  = i_shiftra[0] ? {i_data[31],       i_data[31:1]} : i_data;
    assign s2  = i_shiftra[1] ? {{2{s1[31]}},      s1[31:2]}     : s1;
    assign s4  = i_shiftra[2] ? {{4{s2[31]}},      s2[31:4]}     : s2;
    assign s8  = i_shiftra[3] ? {{8{s4[31]}},      s4[31:8]}     : s4;
    assign s16 = i_shiftra[4] ? {{16{s8[31]}},     s8[31:16]}    : s8;

    assign o_data = s16;

endmodule
