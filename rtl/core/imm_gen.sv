module imm_gen (
    input  logic [31:7] instr,
    input  logic [2:0]  immsrc,
    output logic [31:0] extended
);

always_comb
begin
    case (immsrc)
       3'b000 : begin // I-Type
        extended = {{20{instr[31]}},instr[31:20]};
       end
       3'b001 : begin // S-Type
        extended = {{20{instr[31]}},instr[31:25],instr[11:7]};
       end
       3'b010 : begin // B-Type
        extended = {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0};
       end
       3'b011 : begin // J-Type
        extended = {{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};
       end
       3'b100 : begin // U-Type
        extended = {instr[31:12], 12'b0};
       end
       default : extended = 32'b0;
    endcase
end

endmodule