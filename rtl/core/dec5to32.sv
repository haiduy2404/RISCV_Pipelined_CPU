module dec5to32 (
    input  logic [4:0]  a_5to32,
    input  logic        en,
    output logic [31:0] b_5to32
);

    logic [3:0] group_en;

    dec2to4 u_dec2to4 (
        .a_2to4(a_5to32[4:3]),
        .b_2to4(group_en)
    );

    dec3to8 u_dec3to8_0 (
        .a_3to8(a_5to32[2:0]),
        .en(en & group_en[0]),
        .b_3to8(b_5to32[7:0])
    );

    dec3to8 u_dec3to8_1 (
        .a_3to8(a_5to32[2:0]),
        .en(en & group_en[1]),
        .b_3to8(b_5to32[15:8])
    );

    dec3to8 u_dec3to8_2 (
        .a_3to8(a_5to32[2:0]),
        .en(en & group_en[2]),
        .b_3to8(b_5to32[23:16])
    );

    dec3to8 u_dec3to8_3 (
        .a_3to8(a_5to32[2:0]),
        .en(en & group_en[3]),
        .b_3to8(b_5to32[31:24])
    );

endmodule