module mw_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic [31:0] i_alu_outM,
    input  logic [31:0] i_pc_plus4M,
    input  logic [4:0]  i_rdM,

    input  logic        i_reg_writeM,
    input  logic [1:0]  i_wb_selM,
    input  logic        i_insn_vldM,

    output logic [31:0] o_alu_outW,
    output logic [31:0] o_pc_plus4W,
    output logic [4:0]  o_rdW,

    output logic        o_reg_writeW,
    output logic [1:0]  o_wb_selW,
    output logic        o_insn_vldW
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_alu_outW     <= 32'b0;
            o_pc_plus4W    <= 32'b0;
            o_rdW          <= 5'b0;

            o_reg_writeW   <= 1'b0;
            o_wb_selW      <= 2'b01;
            o_insn_vldW    <= 1'b0;
        end
        else if (i_en) begin
            o_alu_outW     <= i_alu_outM;
            o_pc_plus4W    <= i_pc_plus4M;
            o_rdW          <= i_rdM;

            o_reg_writeW   <= i_reg_writeM;
            o_wb_selW      <= i_wb_selM;
            o_insn_vldW    <= i_insn_vldM;
        end
    end

endmodule