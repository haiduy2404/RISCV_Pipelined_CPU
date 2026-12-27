module fetch #(
    parameter int IMEM_ADDR_WIDTH = 8,
    parameter int IMEM_DEPTH      = 256
)(
    input  logic        clock,
    input  logic        rst_n,
    input  logic        i_en,

    input  logic        i_stallF,
    input  logic        i_pc_sel,
    input  logic [31:0] i_pc_target,

    output logic [31:0] o_pcF,
    output logic [31:0] o_pc_plus4F,
    output logic [31:0] o_instrF
);

    logic [31:0] pc_current;
    logic [31:0] pc_plus4;
    logic [31:0] pc_next;
    logic        fetch_en;

    assign fetch_en = i_en && !i_stallF;

    incr4 u_incr4 (
        .old_pc (pc_current),
        .next_pc(pc_plus4)
    );

    mux2to1 u_pc_mux (
        .a  (pc_plus4),
        .b  (i_pc_target),
        .sel(i_pc_sel),
        .y  (pc_next)
    );

    register_32bit #(
        .WIDTH(32)
    ) u_pc_reg (
        .rst_n (rst_n),
        .clock (clock),
        .en    (fetch_en),
        .d     (pc_next),
        .q     (pc_current)
    );

    instrmem #(
        .ADDR_WIDTH(IMEM_ADDR_WIDTH),
        .DEPTH     (IMEM_DEPTH)
    ) u_instrmem (
        .clock  (clock),
        .rst_n  (rst_n),
        .en     (fetch_en),
        .flush  (i_pc_sel),
        .address(pc_current[9:2]),
        .q      (o_instrF)
    );

    register_32bit #(
        .WIDTH(32)
    ) u_pcF_delay (
        .rst_n (rst_n),
        .clock (clock),
        .en    (fetch_en),
        .d     (pc_current),
        .q     (o_pcF)
    );

    register_32bit #(
        .WIDTH(32)
    ) u_pc_plus4F_delay (
        .rst_n (rst_n),
        .clock (clock),
        .en    (fetch_en),
        .d     (pc_plus4),
        .q     (o_pc_plus4F)
    );

endmodule