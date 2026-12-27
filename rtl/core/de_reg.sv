module de_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic        i_flushE,

    input  logic [31:0] i_pcD,
    input  logic [31:0] i_pc_plus4D,
    input  logic [31:0] i_rd1D,
    input  logic [31:0] i_rd2D,
    input  logic [31:0] i_imm_extD,

    input  logic [4:0]  i_rs1D,
    input  logic [4:0]  i_rs2D,
    input  logic [4:0]  i_rdD,
    input  logic [2:0]  i_funct3D,

    input  logic        i_br_unD,
    input  logic        i_branchD,
    input  logic        i_jumpD,
    input  logic        i_jalrD,
    input  logic        i_opa_selD,
    input  logic        i_opb_selD,
    input  logic [3:0]  i_alu_opD,
    input  logic [1:0]  i_wb_selD,
    input  logic        i_reg_writeD,
    input  logic        i_mem_writeD,
    input  logic        i_insn_vldD,

    output logic [31:0] o_pcE,
    output logic [31:0] o_pc_plus4E,
    output logic [31:0] o_rd1E,
    output logic [31:0] o_rd2E,
    output logic [31:0] o_imm_extE,

    output logic [4:0]  o_rs1E,
    output logic [4:0]  o_rs2E,
    output logic [4:0]  o_rdE,
    output logic [2:0]  o_funct3E,

    output logic        o_br_unE,
    output logic        o_branchE,
    output logic        o_jumpE,
    output logic        o_jalrE,
    output logic        o_opa_selE,
    output logic        o_opb_selE,
    output logic [3:0]  o_alu_opE,
    output logic [1:0]  o_wb_selE,
    output logic        o_reg_writeE,
    output logic        o_mem_writeE,
    output logic        o_insn_vldE
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_pcE          <= 32'b0;
            o_pc_plus4E    <= 32'b0;
            o_rd1E         <= 32'b0;
            o_rd2E         <= 32'b0;
            o_imm_extE     <= 32'b0;

            o_rs1E         <= 5'b0;
            o_rs2E         <= 5'b0;
            o_rdE          <= 5'b0;
            o_funct3E      <= 3'b0;

            o_br_unE       <= 1'b0;
            o_branchE      <= 1'b0;
            o_jumpE        <= 1'b0;
            o_jalrE        <= 1'b0;
            o_opa_selE     <= 1'b0;
            o_opb_selE     <= 1'b0;
            o_alu_opE      <= 4'b0;
            o_wb_selE      <= 2'b01;
            o_reg_writeE   <= 1'b0;
            o_mem_writeE   <= 1'b0;
            o_insn_vldE    <= 1'b0;
        end
        else if (i_en) begin
            if (i_flushE) begin
                o_pcE          <= 32'b0;
                o_pc_plus4E    <= 32'b0;
                o_rd1E         <= 32'b0;
                o_rd2E         <= 32'b0;
                o_imm_extE     <= 32'b0;

                o_rs1E         <= 5'b0;
                o_rs2E         <= 5'b0;
                o_rdE          <= 5'b0;
                o_funct3E      <= 3'b0;

                o_br_unE       <= 1'b0;
                o_branchE      <= 1'b0;
                o_jumpE        <= 1'b0;
                o_jalrE        <= 1'b0;
                o_opa_selE     <= 1'b0;
                o_opb_selE     <= 1'b0;
                o_alu_opE      <= 4'b0;
                o_wb_selE      <= 2'b01;
                o_reg_writeE   <= 1'b0;
                o_mem_writeE   <= 1'b0;
                o_insn_vldE    <= 1'b0;
            end
            else begin
                o_pcE          <= i_pcD;
                o_pc_plus4E    <= i_pc_plus4D;
                o_rd1E         <= i_rd1D;
                o_rd2E         <= i_rd2D;
                o_imm_extE     <= i_imm_extD;

                o_rs1E         <= i_rs1D;
                o_rs2E         <= i_rs2D;
                o_rdE          <= i_rdD;
                o_funct3E      <= i_funct3D;

                o_br_unE       <= i_br_unD;
                o_branchE      <= i_branchD;
                o_jumpE        <= i_jumpD;
                o_jalrE        <= i_jalrD;
                o_opa_selE     <= i_opa_selD;
                o_opb_selE     <= i_opb_selD;
                o_alu_opE      <= i_alu_opD;
                o_wb_selE      <= i_wb_selD;
                o_reg_writeE   <= i_reg_writeD;
                o_mem_writeE   <= i_mem_writeD;
                o_insn_vldE    <= i_insn_vldD;
            end
        end
    end

endmodule