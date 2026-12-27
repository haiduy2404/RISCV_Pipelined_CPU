module dec2to4(
input logic [1:0] a_2to4,
output logic [3:0] b_2to4
);

assign b_2to4[0] =  (~a_2to4[1]) & (~a_2to4[0]);
assign b_2to4[1] =  (~a_2to4[1]) & ( a_2to4[0]);
assign b_2to4[2] =  ( a_2to4[1]) & (~a_2to4[0]);
assign b_2to4[3] =  ( a_2to4[1]) & ( a_2to4[0]);

endmodule