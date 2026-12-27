module incr4(
input logic [31:0] old_pc,
output logic [31:0] next_pc
);

assign next_pc = old_pc + 32'd4;

endmodule