module hazard_unit (
    input  logic [4:0] Rs1D,
    input  logic [4:0] Rs2D,

    input  logic [4:0] Rs1E,
    input  logic [4:0] Rs2E,
    input  logic [4:0] RdE,
    input  logic [4:0] RdM,
    input  logic [4:0] RdW,

    input  logic       RegWriteE,
    input  logic       RegWriteM,
    input  logic       RegWriteW,

    input  logic [1:0] WBSelE,
    input  logic       PCSrcE,

    output logic [1:0] ForwardAE,
    output logic [1:0] ForwardBE,

    output logic       StallF,
    output logic       StallD,
    output logic       FlushD,
    output logic       FlushE
);

    logic LoadE;
    logic LoadUseStall;

    // WBSel = 2'b00 means the instruction in E is a load
    assign LoadE = RegWriteE && (WBSelE == 2'b00);

    assign LoadUseStall =
        LoadE &&
        (RdE != 5'd0) &&
        ((RdE == Rs1D) || (RdE == Rs2D));

    // Forward A
    always_comb begin
        if (RegWriteM && (RdM != 5'd0) && (RdM == Rs1E)) begin
            ForwardAE = 2'b10;
        end
        else if (RegWriteW && (RdW != 5'd0) && (RdW == Rs1E)) begin
            ForwardAE = 2'b01;
        end
        else begin
            ForwardAE = 2'b00;
        end
    end

    // Forward B
    always_comb begin
        if (RegWriteM && (RdM != 5'd0) && (RdM == Rs2E)) begin
            ForwardBE = 2'b10;
        end
        else if (RegWriteW && (RdW != 5'd0) && (RdW == Rs2E)) begin
            ForwardBE = 2'b01;
        end
        else begin
            ForwardBE = 2'b00;
        end
    end

    // Stall for load-use
    assign StallF = LoadUseStall;
    assign StallD = LoadUseStall;

    // Flush when a branch/jump changes the PC, or to insert a load-use bubble
    assign FlushD = PCSrcE;
    assign FlushE = LoadUseStall | PCSrcE;

endmodule