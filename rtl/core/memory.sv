module memory #(
    parameter int DMEM_ADDR_WIDTH = 8,
    parameter int DMEM_DEPTH      = 256
)(
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    // From E/M pipeline register
    input  logic [31:0] i_alu_outM,
    input  logic [31:0] i_write_dataM,
    input  logic        i_mem_writeM,

    // To Writeback stage
    output logic [31:0] o_load_dataM,

    // I/O outputs
    output logic [31:0] o_io_spi,
    output logic        o_io_newd,
    output logic [31:0] o_io_ledr,
    output logic [23:0] o_io_hex
);

    lsu u_lsu (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_en       (i_en),

        .i_lsu_addr (i_alu_outM),
        .i_st_data  (i_write_dataM),
        .i_lsu_wren (i_mem_writeM),

        .o_io_spi   (o_io_spi),
        .o_io_newd  (o_io_newd),
        .o_ld_data  (o_load_dataM),
        .o_io_ledr  (o_io_ledr),
        .o_io_hex   (o_io_hex)
    );

endmodule