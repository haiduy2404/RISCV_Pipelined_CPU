module regfile (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,

    input  logic [4:0]  i_rs1_addr,
    input  logic [4:0]  i_rs2_addr,

    input  logic [4:0]  i_rd_addr,
    input  logic [31:0] i_rd_data,
    input  logic        i_rd_wren,

    output logic [31:0] o_rs1_data,
    output logic [31:0] o_rs2_data
);

    logic [31:0] rd_decode;
    logic [31:0] reg_write_en;
    logic [31:0] rf_q [31:0];

    assign rf_q[0] = 32'b0;

    dec5to32 u_dec5to32 (
        .a_5to32(i_rd_addr),
        .en     (i_en & i_rd_wren &(i_rd_addr != 5'd0)),
        .b_5to32(rd_decode)
    );


    assign reg_write_en[0] = 1'b0;

    genvar i;
    generate
        for (i = 1; i < 32; i = i + 1) begin : gen_regfile
            assign reg_write_en[i] = rd_decode[i];

            register_32bit #(
                .WIDTH(32)
            ) u_reg (
                .rst_n (i_rst_n),
                .clock (i_clk),
                .en    (reg_write_en[i]),
                .d     (i_rd_data),
                .q     (rf_q[i])
            );
        end
    endgenerate

    // Reading the register that is being written returns the new data
    logic bypass_rs1;
    logic bypass_rs2;

    assign bypass_rs1 = i_rd_wren && (i_rd_addr != 5'd0) && (i_rd_addr == i_rs1_addr);
    assign bypass_rs2 = i_rd_wren && (i_rd_addr != 5'd0) && (i_rd_addr == i_rs2_addr);

    assign o_rs1_data = bypass_rs1 ? i_rd_data : rf_q[i_rs1_addr];
    assign o_rs2_data = bypass_rs2 ? i_rd_data : rf_q[i_rs2_addr];

endmodule