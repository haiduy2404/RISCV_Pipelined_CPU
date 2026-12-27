module em_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic [31:0] i_alu_resultE,
    input  logic [31:0] i_write_dataE,
    input  logic [31:0] i_pc_plus4E,
    input  logic [4:0]  i_rdE,
    input  logic [2:0]  i_funct3E,

    input  logic        i_reg_writeE,
    input  logic        i_mem_writeE,
    input  logic [1:0]  i_wb_selE,
    input  logic        i_insn_vldE,

    output logic [31:0] o_alu_outM,
    output logic [31:0] o_write_dataM,
    output logic [31:0] o_pc_plus4M,
    output logic [4:0]  o_rdM,
    output logic [2:0]  o_funct3M,

    output logic        o_reg_writeM,
    output logic        o_mem_writeM,
    output logic [1:0]  o_wb_selM,
    output logic        o_insn_vldM
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_alu_outM     <= 32'b0;
            o_write_dataM  <= 32'b0;
            o_pc_plus4M    <= 32'b0;
            o_rdM          <= 5'b0;
            o_funct3M      <= 3'b0;

            o_reg_writeM   <= 1'b0;
            o_mem_writeM   <= 1'b0;
            o_wb_selM      <= 2'b01;
            o_insn_vldM    <= 1'b0;
        end
        else if (i_en) begin
            o_alu_outM     <= i_alu_resultE;
            o_write_dataM  <= i_write_dataE;
            o_pc_plus4M    <= i_pc_plus4E;
            o_rdM          <= i_rdE;
            o_funct3M      <= i_funct3E;

            o_reg_writeM   <= i_reg_writeE;
            o_mem_writeM   <= i_mem_writeE;
            o_wb_selM      <= i_wb_selE;
            o_insn_vldM    <= i_insn_vldE;
        end
    end

endmodule