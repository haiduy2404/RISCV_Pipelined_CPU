module fd_reg (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic        i_stallD,
    input  logic        i_flushD,

    input  logic [31:0] i_instrF,
    input  logic [31:0] i_pcF,
    input  logic [31:0] i_pc_plus4F,

    output logic [31:0] o_instrD,
    output logic [31:0] o_pcD,
    output logic [31:0] o_pc_plus4D,
    output logic        o_insn_vldD
);

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_instrD     <= 32'h00000013; // NOP
            o_pcD        <= 32'b0;
            o_pc_plus4D  <= 32'b0;
            o_insn_vldD  <= 1'b0;
        end
        else if (i_en) begin
            if (i_flushD) begin
                o_instrD     <= 32'h00000013;
                o_pcD        <= 32'b0;
                o_pc_plus4D  <= 32'b0;
                o_insn_vldD  <= 1'b0;
            end
            else if (!i_stallD) begin
                o_instrD     <= i_instrF;
                o_pcD        <= i_pcF;
                o_pc_plus4D  <= i_pc_plus4F;
                o_insn_vldD  <= 1'b1;
            end
        end
    end

endmodule