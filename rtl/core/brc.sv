module brc(
input logic [31:0] rs1_data,
input logic [31:0] rs2_data,
input logic  		 i_br_un,

output logic       o_br_equal,
output logic       o_br_less
);

logic [31:0] sub_result;
logic        cout_result;
logic [31:0] comp_result;

carryadder32bit u0(
.rs1(rs1_data),
.rs2(rs2_data),
.CIN(1'b1),
.Result(sub_result),
.Cout(cout_result)
);

comparator u1(
.i_op_a_msb(rs1_data[31]),
.i_op_b_msb(rs2_data[31]),
.i_result_msb(sub_result[31]),
.i_cout(cout_result),
.i_signed(!i_br_un),
.o_comp(comp_result)
);

assign o_br_equal = (rs1_data == rs2_data);
assign o_br_less = (comp_result == 32'd1);

endmodule
