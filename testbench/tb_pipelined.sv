`timescale 1ns/1ps

module tb_pipelined;

    logic        i_clk;
    logic        i_rst_n;
    logic        i_en;
    logic        spi_clk;

    logic [31:0] o_pc_debug;
    logic        o_insn_vld;
    logic [31:0] o_io_ledr;
    logic [31:0] o_io_spi;
    logic [31:0] w_instr;
    logic [23:0] o_io_hex;
    logic        w_newd;

    // DUT
    pipelined dut (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_en       (i_en),
        .spi_clk    (spi_clk),

        .o_pc_debug (o_pc_debug),
        .o_insn_vld (o_insn_vld),
        .o_io_ledr  (o_io_ledr),
        .o_io_spi   (o_io_spi),
        .w_instr    (w_instr),
        .o_io_hex   (o_io_hex),
        .w_newd     (w_newd)
    );

    // Clock 100 MHz: period 10 ns
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // SPI clock
    initial begin
        spi_clk = 1'b0;
        forever #20 spi_clk = ~spi_clk;
    end

    // Reset + enable
    initial begin
        i_rst_n = 1'b0;
        i_en    = 1'b0;

        repeat (5) @(posedge i_clk);

        i_rst_n = 1'b1;
        i_en    = 1'b1;

        // Run long enough to finish the program
        repeat (200) @(posedge i_clk);

        $display("======================================");
        $display("Simulation finished");
        $display("PC        = %h", o_pc_debug);
        $display("Instr     = %h", w_instr);
        $display("InsnVld   = %b", o_insn_vld);
        $display("LEDR      = %h", o_io_ledr);
        $display("HEX       = %h", o_io_hex);
        $display("SPI       = %h", o_io_spi);
        $display("NEWD      = %b", w_newd);
        $display("======================================");

        $finish;
    end

    // Print the state every cycle
    always_ff @(posedge i_clk) begin
        if (i_rst_n && i_en) begin
            $display(
                "T=%0t | PC=%h | Instr=%h | VLD=%b | LEDR=%h | HEX=%h | SPI=%h | NEWD=%b",
                $time,
                o_pc_debug,
                w_instr,
                o_insn_vld,
                o_io_ledr,
                o_io_hex,
                o_io_spi,
                w_newd
            );
        end
    end

    // Safety timeout
    initial begin
        #10000;
        $display("ERROR: Simulation timeout");
        $stop;
    end

endmodule