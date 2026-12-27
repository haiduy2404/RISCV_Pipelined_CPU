module dmem #(
    parameter int ADDR_WIDTH = 8,
    parameter int DEPTH      = 256
)(
    input  logic        i_clk,
    input  logic        i_reset_n,
    input  logic        i_en,

    input  logic [31:0] i_addr,
    input  logic [31:0] i_wdata,
    input  logic        i_wren,

    output logic [31:0] o_rdata
);

    (* ramstyle = "M9K" *) logic [31:0] mem [0:DEPTH-1];

    logic [ADDR_WIDTH-1:0] word_addr;

    assign word_addr = i_addr[ADDR_WIDTH+1:2];

    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = 32'h0000_0000;
        end

        $readmemh("mem/instr_mem.hex", mem);
    end

    always_ff @(posedge i_clk or negedge i_reset_n) begin
        if (!i_reset_n) begin
            o_rdata <= 32'b0;
        end
        else if (i_en) begin
            // synchronous read
            o_rdata <= mem[word_addr];

            // synchronous write
            if (i_wren) begin
                mem[word_addr] <= i_wdata;
            end
        end
    end

endmodule