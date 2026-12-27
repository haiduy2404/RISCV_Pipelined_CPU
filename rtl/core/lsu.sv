module lsu (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic [31:0] i_lsu_addr,
    input  logic [31:0] i_st_data,
    input  logic        i_lsu_wren,

    output logic [31:0] o_io_spi,
    output logic        o_io_newd,
    output logic [31:0] o_ld_data,
    output logic [31:0] o_io_ledr,
    output logic [23:0] o_io_hex
);

    logic [15:0] eff_addr;
    logic [31:0] dmem_rdata;
    logic        dmem_wren;
    logic        is_dmem;
    logic        is_led;
    logic        is_hex;
    logic        is_spi;

    assign eff_addr = i_lsu_addr[15:0];

    assign is_dmem = (eff_addr >= 16'h0000) && (eff_addr <= 16'h03FF);
    assign is_led  = (eff_addr >= 16'h7000) && (eff_addr <= 16'h700F);
    assign is_hex  = (eff_addr >= 16'h7010) && (eff_addr <= 16'h701F);
    assign is_spi  = (eff_addr >= 16'h7020) && (eff_addr <= 16'h702F);

    assign dmem_wren = i_lsu_wren && is_dmem;

    dmem #(
        .ADDR_WIDTH(8),
        .DEPTH(256)
    ) u_dmem (
        .i_clk     (i_clk),
        .i_reset_n (i_rst_n),
        .i_en      (i_en),
        .i_addr    (i_lsu_addr),
        .i_wdata   (i_st_data),
        .i_wren    (dmem_wren),
        .o_rdata   (dmem_rdata)
    );

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_io_ledr <= 32'b0;
            o_io_hex  <= 24'b0;
            o_io_spi  <= 32'b0;
            o_io_newd <= 1'b0;
        end
        else if (i_en) begin
            o_io_newd <= 1'b0;

            if (i_lsu_wren) begin
                if (is_led) begin
                    o_io_ledr <= i_st_data;
                end
                else if (is_hex) begin
                    o_io_hex <= i_st_data[23:0];
                end
                else if (is_spi) begin
                    o_io_spi  <= i_st_data;
                    o_io_newd <= 1'b1;
                end
            end
        end
    end

    // dmem returns data one cycle later, so the select signal and the I/O data
    // are delayed by one cycle to line up in the W stage
    logic        is_dmem_q;
    logic [31:0] io_rdata_q;

    always_ff @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            is_dmem_q  <= 1'b0;
            io_rdata_q <= 32'b0;
        end
        else if (i_en) begin
            is_dmem_q <= is_dmem;

            if (is_led)      io_rdata_q <= o_io_ledr;
            else if (is_hex) io_rdata_q <= {8'b0, o_io_hex};
            else if (is_spi) io_rdata_q <= o_io_spi;
            else             io_rdata_q <= 32'b0;
        end
    end

    assign o_ld_data = is_dmem_q ? dmem_rdata : io_rdata_q;

endmodule