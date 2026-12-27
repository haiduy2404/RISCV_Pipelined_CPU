module top_de10_lite (
    input  logic        CLOCK_50,
    input  logic [1:0]  KEY,

    output logic [9:0]  LEDR,
    output logic [6:0]  HEX0,
    output logic [6:0]  HEX1,
    output logic [6:0]  HEX2,
    output logic [6:0]  HEX3,
    output logic [6:0]  HEX4,
    output logic [6:0]  HEX5,

    output logic [4:0]  GPIO
);

logic cpu_en;

logic [31:0] w_pc_debug;
logic        w_insn_vld;
logic [31:0] w_ledr;
logic [23:0] w_hex;
logic [31:0] w_spi;
logic [31:0] w_instr;
logic        w_newd;


enable_clock1hz #(
    .COUNT_MAX(50_000_000)
) cpu_tick (
    .clk  (CLOCK_50),
    .rstn (KEY[0]),
    .en   (cpu_en)
);


pipelined u_cpu (
    .i_clk      (CLOCK_50),
    .spi_clk    (CLOCK_50),
    .i_rst_n    (KEY[0]),
    .i_en       (cpu_en),

    .o_pc_debug (w_pc_debug),
    .w_instr    (w_instr),
    .o_insn_vld (w_insn_vld),
    .o_io_ledr  (w_ledr),
    .w_newd     (w_newd),
    .o_io_spi   (w_spi),
    .o_io_hex   (w_hex)
);



spi_master spi_communicate (
    .clk  (CLOCK_50),
    .rstn (KEY[0]),
    .newd (w_newd),
    .din  (w_spi),
    .sclk (GPIO[0]),
    .cs   (GPIO[2]),
    .mosi (GPIO[4])
);


assign LEDR[8:0] = w_ledr[8:0];
assign LEDR[9]   = w_insn_vld;

hex7seg h0 (.data(w_hex[ 3: 0]), .seg(HEX0));
hex7seg h1 (.data(w_hex[ 7: 4]), .seg(HEX1));
hex7seg h2 (.data(w_hex[11: 8]), .seg(HEX2));
hex7seg h3 (.data(w_hex[15:12]), .seg(HEX3));
hex7seg h4 (.data(w_hex[19:16]), .seg(HEX4));
hex7seg h5 (.data(w_hex[23:20]), .seg(HEX5));

endmodule