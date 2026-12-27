module decoder (
    input  logic [31:0] i_instr,

    output logic        o_br_un,
    output logic        o_insn_vld,

    output logic        o_branch,
    output logic        o_jump,
    output logic        o_jalr,

    output logic [2:0]  o_imm_sel,
    output logic        o_opa_sel,
    output logic        o_opb_sel,
    output logic [3:0]  o_alu_op,
    output logic [1:0]  o_wb_sel,
    output logic        o_reg_wren,
    output logic        o_mem_wren
);

    logic [6:2] op;
    logic [2:0] funct3;
    logic       funct7b5;
    logic [1:0] alu_op_type;

    assign op       = i_instr[6:2];
    assign funct3   = i_instr[14:12];
    assign funct7b5 = i_instr[30];

    assign o_insn_vld = (i_instr[1:0] == 2'b11);

    always_comb begin
        // default = NOP / safe
        o_br_un     = 1'b0;
        o_branch    = 1'b0;
        o_jump      = 1'b0;
        o_jalr      = 1'b0;
        o_imm_sel   = 3'b000;
        o_opa_sel   = 1'b0;
        o_opb_sel   = 1'b0;
        alu_op_type = 2'b00;
        o_wb_sel    = 2'b01;
        o_reg_wren  = 1'b0;
        o_mem_wren  = 1'b0;

        case (op)

            5'b00000: begin
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b000; // I-type
                o_opa_sel   = 1'b0;   // rs1
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // add address
                o_wb_sel    = 2'b00;  // memory data
                o_mem_wren  = 1'b0;
            end

            5'b01000: begin
                o_reg_wren  = 1'b0;
                o_imm_sel   = 3'b001; // S-type
                o_opa_sel   = 1'b0;   // rs1
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // add address
                o_wb_sel    = 2'b00;
                o_mem_wren  = 1'b1;
            end

            5'b01100: begin
                // R-type
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b000;
                o_opa_sel   = 1'b0;   // rs1
                o_opb_sel   = 1'b0;   // rs2
                alu_op_type = 2'b10;
                o_wb_sel    = 2'b01;  // ALU result
                o_mem_wren  = 1'b0;
            end

            5'b00100: begin
                // I-type ALU: addi, slti, sltiu, xori, ori, andi, slli, srli, srai
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b000; // I-type
                o_opa_sel   = 1'b0;   // rs1
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b10;
                o_wb_sel    = 2'b01;  // ALU result
                o_mem_wren  = 1'b0;
            end

            5'b11000: begin
                o_branch    = 1'b1;
                o_reg_wren  = 1'b0;
                o_imm_sel   = 3'b010; // B-type
                o_opa_sel   = 1'b1;   // PC
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // PC + imm target
                o_wb_sel    = 2'b00;
                o_mem_wren  = 1'b0;

                case (funct3)
                    3'b110,
                    3'b111: o_br_un = 1'b1; // bltu, bgeu
                    default: o_br_un = 1'b0; // beq,bne,blt,bge
                endcase
            end

            5'b11011: begin
                o_jump      = 1'b1;
                o_jalr      = 1'b0;
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b011; // J-type
                o_opa_sel   = 1'b1;   // PC
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // PC + imm target
                o_wb_sel    = 2'b10;  // PC + 4
                o_mem_wren  = 1'b0;
            end

            5'b11001: begin
                // JALR
                o_jump      = 1'b1;
                o_jalr      = 1'b1;
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b000; // I-type
                o_opa_sel   = 1'b0;   // rs1
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // rs1 + imm target
                o_wb_sel    = 2'b10;  // PC + 4
                o_mem_wren  = 1'b0;
            end

            5'b01101: begin
                // LUI
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b100; // U-type
                o_opa_sel   = 1'b0;
                o_opb_sel   = 1'b1;
                alu_op_type = 2'b11;  // pass B
                o_wb_sel    = 2'b01;  // ALU result
                o_mem_wren  = 1'b0;
            end

            5'b00101: begin
                // AUIPC
                o_reg_wren  = 1'b1;
                o_imm_sel   = 3'b100; // U-type
                o_opa_sel   = 1'b1;   // PC
                o_opb_sel   = 1'b1;   // imm
                alu_op_type = 2'b00;  // PC + imm
                o_wb_sel    = 2'b01;  // ALU result
                o_mem_wren  = 1'b0;
            end

            default: begin
                // safe NOP
                o_br_un     = 1'b0;
                o_branch    = 1'b0;
                o_jump      = 1'b0;
                o_jalr      = 1'b0;
                o_imm_sel   = 3'b000;
                o_opa_sel   = 1'b0;
                o_opb_sel   = 1'b0;
                alu_op_type = 2'b00;
                o_wb_sel    = 2'b01;
                o_reg_wren  = 1'b0;
                o_mem_wren  = 1'b0;
            end
        endcase
    end

    always_comb begin
        o_alu_op = 4'b0000;

        case (alu_op_type)
            2'b00: begin
                o_alu_op = 4'b0000; // ADD
            end

            2'b11: begin
                o_alu_op = 4'b1111; // PASS B, used by LUI
            end

            2'b10: begin
                case (funct3)
                    3'b000: begin
                        if ((op == 5'b01100) && funct7b5) begin
                            o_alu_op = 4'b0001; // SUB
                        end
                        else begin
                            o_alu_op = 4'b0000; // ADD / ADDI
                        end
                    end

                    3'b001: o_alu_op = 4'b0010; // SLL / SLLI
                    3'b010: o_alu_op = 4'b0011; // SLT / SLTI
                    3'b011: o_alu_op = 4'b0100; // SLTU / SLTIU
                    3'b100: o_alu_op = 4'b0101; // XOR / XORI

                    3'b101: begin
                        if (funct7b5) begin
                            o_alu_op = 4'b0110; // SRA / SRAI
                        end
                        else begin
                            o_alu_op = 4'b0111; // SRL / SRLI
                        end
                    end

                    3'b110: o_alu_op = 4'b1000; // OR / ORI
                    3'b111: o_alu_op = 4'b1001; // AND / ANDI

                    default: o_alu_op = 4'b0000;
                endcase
            end

            default: begin
                o_alu_op = 4'b0000;
            end
        endcase
    end

endmodule