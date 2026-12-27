module instrmem #(
    parameter int ADDR_WIDTH = 8,
    parameter int DEPTH      = 256
)(
    input  logic                  clock,
    input  logic                  rst_n,
    input  logic                  en,
    input  logic                  flush,   // 1: drop the fetched instruction and output a NOP
    input  logic [ADDR_WIDTH-1:0] address,
    output logic [31:0]           q
);

    (* ramstyle = "M9K" *) logic [31:0] mem [0:DEPTH-1];

    initial begin
        for (int i = 0; i < DEPTH; i++) begin
            mem[i] = 32'h00000013; // nop
        end

        $readmemh("mem/instr_mem.hex", mem);
    end

    always_ff @(posedge clock or negedge rst_n) begin
        if (!rst_n) begin
            q <= 32'h00000013;
        end
        else if (en) begin
            q <= flush ? 32'h00000013 : mem[address];
        end
    end

endmodule