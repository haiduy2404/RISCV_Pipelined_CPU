module dec3to8(
input logic [2:0] a_3to8,
input logic en,
output logic [7:0] b_3to8
);

assign b_3to8[0] = en & (~a_3to8[2]) & (~a_3to8[1]) & (~a_3to8[0]);
assign b_3to8[1] = en & (~a_3to8[2]) & (~a_3to8[1]) & ( a_3to8[0]);
assign b_3to8[2] = en & (~a_3to8[2]) & ( a_3to8[1]) & (~a_3to8[0]);
assign b_3to8[3] = en & (~a_3to8[2]) & ( a_3to8[1]) & ( a_3to8[0]);
assign b_3to8[4] = en & ( a_3to8[2]) & (~a_3to8[1]) & (~a_3to8[0]);
assign b_3to8[5] = en & ( a_3to8[2]) & (~a_3to8[1]) & ( a_3to8[0]);
assign b_3to8[6] = en & ( a_3to8[2]) & ( a_3to8[1]) & (~a_3to8[0]);
assign b_3to8[7] = en & ( a_3to8[2]) & ( a_3to8[1]) & ( a_3to8[0]);

endmodule

