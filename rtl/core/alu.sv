module alu(
input logic [3:0] i_alu_op,
input logic [31:0] i_operand_a,
input logic [31:0] i_operand_b,

output logic [31:0] o_alu_data
);

logic [31:0] w_result;
logic 		 addsub_sel;
logic        w_cout;
logic        w_is_signed;
logic [1:0]  w_type;
logic [31:0] w_shifted;
logic [31:0] w_comp;

always_comb begin
		w_type = 2'b00;
		addsub_sel = 1'b0;
		w_is_signed  = 1'b0;
		case (i_alu_op)
		4'b0000:
			begin
				addsub_sel = 1'b0; //add
				o_alu_data = w_result;
			end
		4'b0001:
			begin
				addsub_sel = 1'b1; //sub
				o_alu_data = w_result;
			end
		4'b0010:
			begin //sll
				w_type = 2'b00;
				o_alu_data = w_shifted;
			end
		4'b0011:
			begin //slt
				addsub_sel = 1'b1;
				w_is_signed      = 1'b1;
				o_alu_data = w_comp;
			end
		4'b0100:
			begin //sltu
				addsub_sel = 1'b1;
				w_is_signed      = 1'b0;
				o_alu_data = w_comp;
			end
		4'b0101: //xor
			o_alu_data = i_operand_a ^ i_operand_b;
		4'b0110: //sra
			begin
				w_type = 2'b10;
				o_alu_data = w_shifted;
			end
		4'b0111:
			begin //srl
				w_type = 2'b01;
				o_alu_data = w_shifted;
			end
		4'b1000: //or
			o_alu_data = i_operand_a | i_operand_b;
		4'b1001: //and
			o_alu_data = i_operand_a & i_operand_b;
		4'b1111:
			o_alu_data = i_operand_b;
		default:
			o_alu_data = 32'b0;
		endcase
	end

carryadder32bit u0(
	.rs1(i_operand_a),
	.rs2(i_operand_b),
	.CIN(addsub_sel),
	.Result(w_result),
	.Cout(w_cout)
);

comparator u1(
	.i_op_a_msb(i_operand_a[31]),
	.i_op_b_msb(i_operand_b[31]),
	.i_result_msb(w_result[31]),
	.i_cout(w_cout),
	.i_signed(w_is_signed),
	.o_comp(w_comp)
);

shifter u2(
	.i_op_a(i_operand_a),
	.i_imm(i_operand_b[4:0]),
	.i_type(w_type),
	.o_shifted(w_shifted)
);

	
endmodule
		
		
		
		