module carryadder32bit(
input logic  [31:0] rs1,
input logic  [31:0] rs2,
input logic        CIN,
output logic [31:0] Result,
output logic       Cout
);

logic [30:0] cout;
logic [31:0] rs2_xor;

assign rs2_xor = rs2 ^ {32{CIN}};

fulladder1bit u0(.a(rs1[0]), .b(rs2_xor[0]), .cin(CIN), .s(Result[0]), .cout(cout[0]));
fulladder1bit u1(.a(rs1[1]), .b(rs2_xor[1]), .cin(cout[0]), .s(Result[1]), .cout(cout[1]));
fulladder1bit u2(.a(rs1[2]), .b(rs2_xor[2]), .cin(cout[1]), .s(Result[2]), .cout(cout[2]));
fulladder1bit u3(.a(rs1[3]), .b(rs2_xor[3]), .cin(cout[2]), .s(Result[3]), .cout(cout[3]));
fulladder1bit u4(.a(rs1[4]), .b(rs2_xor[4]), .cin(cout[3]), .s(Result[4]), .cout(cout[4]));
fulladder1bit u5(.a(rs1[5]), .b(rs2_xor[5]), .cin(cout[4]), .s(Result[5]), .cout(cout[5]));
fulladder1bit u6(.a(rs1[6]), .b(rs2_xor[6]), .cin(cout[5]), .s(Result[6]), .cout(cout[6]));
fulladder1bit u7(.a(rs1[7]), .b(rs2_xor[7]), .cin(cout[6]), .s(Result[7]), .cout(cout[7]));
fulladder1bit u8(.a(rs1[8]), .b(rs2_xor[8]), .cin(cout[7]), .s(Result[8]), .cout(cout[8]));
fulladder1bit u9(.a(rs1[9]), .b(rs2_xor[9]), .cin(cout[8]), .s(Result[9]), .cout(cout[9]));
fulladder1bit u10(.a(rs1[10]), .b(rs2_xor[10]), .cin(cout[9]),  .s(Result[10]), .cout(cout[10]));
fulladder1bit u11(.a(rs1[11]), .b(rs2_xor[11]), .cin(cout[10]), .s(Result[11]), .cout(cout[11]));
fulladder1bit u12(.a(rs1[12]), .b(rs2_xor[12]), .cin(cout[11]), .s(Result[12]), .cout(cout[12]));
fulladder1bit u13(.a(rs1[13]), .b(rs2_xor[13]), .cin(cout[12]), .s(Result[13]), .cout(cout[13]));
fulladder1bit u14(.a(rs1[14]), .b(rs2_xor[14]), .cin(cout[13]), .s(Result[14]), .cout(cout[14]));
fulladder1bit u15(.a(rs1[15]), .b(rs2_xor[15]), .cin(cout[14]), .s(Result[15]), .cout(cout[15]));
fulladder1bit u16(.a(rs1[16]), .b(rs2_xor[16]), .cin(cout[15]), .s(Result[16]), .cout(cout[16]));
fulladder1bit u17(.a(rs1[17]), .b(rs2_xor[17]), .cin(cout[16]), .s(Result[17]), .cout(cout[17]));
fulladder1bit u18(.a(rs1[18]), .b(rs2_xor[18]), .cin(cout[17]), .s(Result[18]), .cout(cout[18]));
fulladder1bit u19(.a(rs1[19]), .b(rs2_xor[19]), .cin(cout[18]), .s(Result[19]), .cout(cout[19]));
fulladder1bit u20(.a(rs1[20]), .b(rs2_xor[20]), .cin(cout[19]), .s(Result[20]), .cout(cout[20]));
fulladder1bit u21(.a(rs1[21]), .b(rs2_xor[21]), .cin(cout[20]), .s(Result[21]), .cout(cout[21]));
fulladder1bit u22(.a(rs1[22]), .b(rs2_xor[22]), .cin(cout[21]), .s(Result[22]), .cout(cout[22]));
fulladder1bit u23(.a(rs1[23]), .b(rs2_xor[23]), .cin(cout[22]), .s(Result[23]), .cout(cout[23]));
fulladder1bit u24(.a(rs1[24]), .b(rs2_xor[24]), .cin(cout[23]), .s(Result[24]), .cout(cout[24]));
fulladder1bit u25(.a(rs1[25]), .b(rs2_xor[25]), .cin(cout[24]), .s(Result[25]), .cout(cout[25]));
fulladder1bit u26(.a(rs1[26]), .b(rs2_xor[26]), .cin(cout[25]), .s(Result[26]), .cout(cout[26]));
fulladder1bit u27(.a(rs1[27]), .b(rs2_xor[27]), .cin(cout[26]), .s(Result[27]), .cout(cout[27]));
fulladder1bit u28(.a(rs1[28]), .b(rs2_xor[28]), .cin(cout[27]), .s(Result[28]), .cout(cout[28]));
fulladder1bit u29(.a(rs1[29]), .b(rs2_xor[29]), .cin(cout[28]), .s(Result[29]), .cout(cout[29]));
fulladder1bit u30(.a(rs1[30]), .b(rs2_xor[30]), .cin(cout[29]), .s(Result[30]), .cout(cout[30]));
fulladder1bit u31(.a(rs1[31]), .b(rs2_xor[31]), .cin(cout[30]), .s(Result[31]), .cout(Cout));

endmodule