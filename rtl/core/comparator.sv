module comparator (
    input  logic        i_op_a_msb,
    input  logic        i_op_b_msb,
    input  logic        i_result_msb,
    input  logic        i_cout,
    input  logic        i_signed, // 1 if SLT, 0 if SLTU
    output logic [31:0] o_comp // 1 if a<b is true
);

logic less;

always_comb
begin
    if (i_signed)
    begin
        less = i_result_msb ^ ((i_op_a_msb ^ i_op_b_msb) & (i_op_a_msb ^ i_result_msb)); // Overflow is handled
    end
    else
    begin
        less = !i_cout;
    end
end

    assign o_comp = {31'd0,less};

endmodule									