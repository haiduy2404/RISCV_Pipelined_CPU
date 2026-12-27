module execute (
    // From D/E register
    input  logic [31:0] i_pcE,
    input  logic [31:0] i_rd1E,
    input  logic [31:0] i_rd2E,
    input  logic [31:0] i_imm_extE,

    input  logic        i_opa_selE,
    input  logic        i_opb_selE,
    input  logic [3:0]  i_alu_opE,

    input  logic        i_branchE,
    input  logic        i_jumpE,
    input  logic        i_jalrE,
    input  logic        i_br_unE,
    input  logic [2:0]  i_funct3E,

    // From hazard/forwarding unit
    input  logic [1:0]  i_forwardAE,
    input  logic [1:0]  i_forwardBE,

    // Forwarding data
    input  logic [31:0] i_alu_outM,
    input  logic [31:0] i_resultW,

    // To E/M register
    output logic [31:0] o_alu_resultE,
    output logic [31:0] o_write_dataE,

    // To Fetch/Hazard
    output logic        o_pc_srcE,
    output logic [31:0] o_pc_targetE
);

    logic [31:0] srcA_forwarded;
    logic [31:0] srcB_forwarded;

    logic [31:0] alu_srcA;
    logic [31:0] alu_srcB;

    logic        br_equalE;
    logic        br_lessE;
    logic        branch_takenE;

    // Forwarding mux A
    always_comb begin
        case (i_forwardAE)
            2'b00: srcA_forwarded = i_rd1E;
            2'b01: srcA_forwarded = i_resultW;
            2'b10: srcA_forwarded = i_alu_outM;
            default: srcA_forwarded = i_rd1E;
        endcase
    end

    // Forwarding mux B
    always_comb begin
        case (i_forwardBE)
            2'b00: srcB_forwarded = i_rd2E;
            2'b01: srcB_forwarded = i_resultW;
            2'b10: srcB_forwarded = i_alu_outM;
            default: srcB_forwarded = i_rd2E;
        endcase
    end

    // Store data is rs2 after forwarding
    assign o_write_dataE = srcB_forwarded;

    // ALU input select
    // opa_sel = 1 -> PC, opa_sel = 0 -> rs1
    // opb_sel = 1 -> imm, opb_sel = 0 -> rs2
    assign alu_srcA = i_opa_selE ? i_pcE      : srcA_forwarded;
    assign alu_srcB = i_opb_selE ? i_imm_extE : srcB_forwarded;

    alu u_alu (
        .i_alu_op    (i_alu_opE),
        .i_operand_a (alu_srcA),
        .i_operand_b (alu_srcB),
        .o_alu_data  (o_alu_resultE)
    );

    // Branch compare uses the forwarded data
    brc u_brc (
        .rs1_data   (srcA_forwarded),
        .rs2_data   (srcB_forwarded),
        .i_br_un    (i_br_unE),
        .o_br_equal (br_equalE),
        .o_br_less  (br_lessE)
    );

    always_comb begin
        branch_takenE = 1'b0;

        case (i_funct3E)
            3'b000: branch_takenE = br_equalE;              // beq
            3'b001: branch_takenE = !br_equalE;             // bne
            3'b100: branch_takenE = br_lessE;               // blt
            3'b101: branch_takenE = !br_lessE | br_equalE;  // bge
            3'b110: branch_takenE = br_lessE;               // bltu
            3'b111: branch_takenE = !br_lessE | br_equalE;  // bgeu
            default: branch_takenE = 1'b0;
        endcase
    end

    // Redirect the PC on a jump or a taken branch
    assign o_pc_srcE = i_jumpE | (i_branchE & branch_takenE);

    // branch/jal target = PC + imm
    // jalr target = (rs1 + imm) & ~1
    assign o_pc_targetE = i_jalrE ? {o_alu_resultE[31:1], 1'b0}
                                  : o_alu_resultE;

endmodule