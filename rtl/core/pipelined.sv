module pipelined (
    input  logic        i_clk,
    input  logic        i_rst_n,
    input  logic        i_en,       // 1 Hz tick on the board, 1'b1 in simulation
    input  logic        spi_clk,

    output logic [31:0] o_pc_debug,
    output logic        o_insn_vld,
    output logic [31:0] o_io_ledr,
    output logic [31:0] o_io_spi,
    output logic [31:0] w_instr,
    output logic [23:0] o_io_hex,
    output logic        w_newd
);

    // ============================================================
    // Global pipeline enable
    // ============================================================
    logic pipe_en;
    assign pipe_en = i_en;

    // ============================================================
    // Hazard / control signals
    // ============================================================
    logic StallF;
    logic StallD;
    logic FlushD;
    logic FlushE;

    logic PCSrcE;
    logic [31:0] PCTargetE;

    // ============================================================
    // F stage
    // ============================================================
    logic [31:0] PCF;
    logic [31:0] PCPlus4F;
    logic [31:0] InstrF;

    fetch #(
        .IMEM_ADDR_WIDTH(8),
        .IMEM_DEPTH     (256)
    ) u_fetch (
        .clock       (i_clk),
        .rst_n       (i_rst_n),
        .i_en        (pipe_en),

        .i_stallF    (StallF),
        .i_pc_sel    (PCSrcE),
        .i_pc_target (PCTargetE),

        .o_pcF       (PCF),
        .o_pc_plus4F (PCPlus4F),
        .o_instrF    (InstrF)
    );

    assign w_instr = InstrF;

    // ============================================================
    // F/D signals
    // ============================================================
    logic [31:0] InstrD;
    logic [31:0] PCD;
    logic [31:0] PCPlus4D;
    logic        InsnVldD;

    fd_reg u_fd_reg (
        .i_clk        (i_clk),
        .i_rst_n      (i_rst_n),
        .i_en         (pipe_en),

        .i_stallD     (StallD),
        .i_flushD     (FlushD),

        .i_instrF     (InstrF),
        .i_pcF        (PCF),
        .i_pc_plus4F  (PCPlus4F),

        .o_instrD     (InstrD),
        .o_pcD        (PCD),
        .o_pc_plus4D  (PCPlus4D),
        .o_insn_vldD  (InsnVldD)
    );

    // ============================================================
    // D stage
    // ============================================================
    logic [4:0]  Rs1D;
    logic [4:0]  Rs2D;
    logic [4:0]  RdD;
    logic [2:0]  Funct3D;

    logic [31:0] RD1D;
    logic [31:0] RD2D;
    logic [31:0] ImmExtD;

    logic        BrUnD;
    logic        InsnVldDecodeD;
    logic        BranchD;
    logic        JumpD;
    logic        JalrD;
    logic [2:0]  ImmSelD;
    logic        OpaSelD;
    logic        OpbSelD;
    logic [3:0]  ALUOpD;
    logic [1:0]  WBSelD;
    logic        RegWriteD;
    logic        MemWriteD;

    assign Rs1D    = InstrD[19:15];
    assign Rs2D    = InstrD[24:20];
    assign RdD     = InstrD[11:7];
    assign Funct3D = InstrD[14:12];

    decoder u_decoder (
        .i_instr    (InstrD),

        .o_br_un    (BrUnD),
        .o_insn_vld (InsnVldDecodeD),

        .o_branch   (BranchD),
        .o_jump     (JumpD),
        .o_jalr     (JalrD),

        .o_imm_sel  (ImmSelD),
        .o_opa_sel  (OpaSelD),
        .o_opb_sel  (OpbSelD),
        .o_alu_op   (ALUOpD),
        .o_wb_sel   (WBSelD),
        .o_reg_wren (RegWriteD),
        .o_mem_wren (MemWriteD)
    );

    // W stage feedback to regfile
    logic [4:0]  RdW;
    logic [31:0] ResultW;
    logic        RegWriteW;

    regfile u_regfile (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_en       (pipe_en),

        .i_rs1_addr (Rs1D),
        .i_rs2_addr (Rs2D),
        .o_rs1_data (RD1D),
        .o_rs2_data (RD2D),

        .i_rd_addr  (RdW),
        .i_rd_data  (ResultW),
        .i_rd_wren  (RegWriteW)
    );

    imm_gen u_imm_gen (
        .instr    (InstrD[31:7]),
        .immsrc   (ImmSelD),
        .extended (ImmExtD)
    );

    // ============================================================
    // D/E signals
    // ============================================================
    logic [31:0] PCE;
    logic [31:0] PCPlus4E;
    logic [31:0] RD1E;
    logic [31:0] RD2E;
    logic [31:0] ImmExtE;

    logic [4:0]  Rs1E;
    logic [4:0]  Rs2E;
    logic [4:0]  RdE;
    logic [2:0]  Funct3E;

    logic        BrUnE;
    logic        BranchE;
    logic        JumpE;
    logic        JalrE;
    logic        OpaSelE;
    logic        OpbSelE;
    logic [3:0]  ALUOpE;
    logic [1:0]  WBSelE;
    logic        RegWriteE;
    logic        MemWriteE;
    logic        InsnVldE;

    de_reg u_de_reg (
        .i_clk          (i_clk),
        .i_rst_n        (i_rst_n),
        .i_en           (pipe_en),

        .i_flushE       (FlushE),

        .i_pcD          (PCD),
        .i_pc_plus4D    (PCPlus4D),
        .i_rd1D         (RD1D),
        .i_rd2D         (RD2D),
        .i_imm_extD     (ImmExtD),

        .i_rs1D         (Rs1D),
        .i_rs2D         (Rs2D),
        .i_rdD          (RdD),
        .i_funct3D      (Funct3D),

        .i_br_unD       (BrUnD),
        .i_branchD      (BranchD),
        .i_jumpD        (JumpD),
        .i_jalrD        (JalrD),
        .i_opa_selD     (OpaSelD),
        .i_opb_selD     (OpbSelD),
        .i_alu_opD      (ALUOpD),
        .i_wb_selD      (WBSelD),
        .i_reg_writeD   (RegWriteD),
        .i_mem_writeD   (MemWriteD),
        .i_insn_vldD    (InsnVldD & InsnVldDecodeD),

        .o_pcE          (PCE),
        .o_pc_plus4E    (PCPlus4E),
        .o_rd1E         (RD1E),
        .o_rd2E         (RD2E),
        .o_imm_extE     (ImmExtE),

        .o_rs1E         (Rs1E),
        .o_rs2E         (Rs2E),
        .o_rdE          (RdE),
        .o_funct3E      (Funct3E),

        .o_br_unE       (BrUnE),
        .o_branchE      (BranchE),
        .o_jumpE        (JumpE),
        .o_jalrE        (JalrE),
        .o_opa_selE     (OpaSelE),
        .o_opb_selE     (OpbSelE),
        .o_alu_opE      (ALUOpE),
        .o_wb_selE      (WBSelE),
        .o_reg_writeE   (RegWriteE),
        .o_mem_writeE   (MemWriteE),
        .o_insn_vldE    (InsnVldE)
    );

    // ============================================================
    // E stage
    // ============================================================
    logic [1:0]  ForwardAE;
    logic [1:0]  ForwardBE;

    logic [31:0] ALUResultE;
    logic [31:0] WriteDataE;

    logic [31:0] ALUOutM;

    execute u_execute (
        .i_pcE          (PCE),
        .i_rd1E         (RD1E),
        .i_rd2E         (RD2E),
        .i_imm_extE     (ImmExtE),

        .i_opa_selE     (OpaSelE),
        .i_opb_selE     (OpbSelE),
        .i_alu_opE      (ALUOpE),

        .i_branchE      (BranchE),
        .i_jumpE        (JumpE),
        .i_jalrE        (JalrE),
        .i_br_unE       (BrUnE),
        .i_funct3E      (Funct3E),

        .i_forwardAE    (ForwardAE),
        .i_forwardBE    (ForwardBE),

        .i_alu_outM     (ALUOutM),
        .i_resultW      (ResultW),

        .o_alu_resultE  (ALUResultE),
        .o_write_dataE  (WriteDataE),

        .o_pc_srcE      (PCSrcE),
        .o_pc_targetE   (PCTargetE)
    );

    // ============================================================
    // E/M signals
    // ============================================================
    logic [31:0] WriteDataM;
    logic [31:0] PCPlus4M;
    logic [4:0]  RdM;
    logic [2:0]  Funct3M;

    logic        RegWriteM;
    logic        MemWriteM;
    logic [1:0]  WBSelM;
    logic        InsnVldM;

    em_reg u_em_reg (
        .i_clk          (i_clk),
        .i_rst_n        (i_rst_n),
        .i_en           (pipe_en),

        .i_alu_resultE  (ALUResultE),
        .i_write_dataE  (WriteDataE),
        .i_pc_plus4E    (PCPlus4E),
        .i_rdE          (RdE),
        .i_funct3E      (Funct3E),

        .i_reg_writeE   (RegWriteE),
        .i_mem_writeE   (MemWriteE),
        .i_wb_selE      (WBSelE),
        .i_insn_vldE    (InsnVldE),

        .o_alu_outM     (ALUOutM),
        .o_write_dataM  (WriteDataM),
        .o_pc_plus4M    (PCPlus4M),
        .o_rdM          (RdM),
        .o_funct3M      (Funct3M),

        .o_reg_writeM   (RegWriteM),
        .o_mem_writeM   (MemWriteM),
        .o_wb_selM      (WBSelM),
        .o_insn_vldM    (InsnVldM)
    );

    // ============================================================
    // M stage
    // ============================================================
    logic [31:0] LoadDataM;

    memory #(
        .DMEM_ADDR_WIDTH(8),
        .DMEM_DEPTH     (256)
    ) u_memory (
        .i_clk         (i_clk),
        .i_rst_n       (i_rst_n),
        .i_en          (pipe_en),

        .i_alu_outM    (ALUOutM),
        .i_write_dataM (WriteDataM),
        .i_mem_writeM  (MemWriteM),

        .o_load_dataM  (LoadDataM),

        .o_io_spi      (o_io_spi),
        .o_io_newd     (w_newd),
        .o_io_ledr     (o_io_ledr),
        .o_io_hex      (o_io_hex)
    );

    // ============================================================
    // M/W signals
    // ============================================================
    logic [31:0] ALUOutW;
    logic [31:0] PCPlus4W;
    logic [1:0]  WBSelW;
    logic        InsnVldW;

    mw_reg u_mw_reg (
        .i_clk          (i_clk),
        .i_rst_n        (i_rst_n),
        .i_en           (pipe_en),

        .i_alu_outM     (ALUOutM),
        .i_pc_plus4M    (PCPlus4M),
        .i_rdM          (RdM),

        .i_reg_writeM   (RegWriteM),
        .i_wb_selM      (WBSelM),
        .i_insn_vldM    (InsnVldM),

        .o_alu_outW     (ALUOutW),
        .o_pc_plus4W    (PCPlus4W),
        .o_rdW          (RdW),

        .o_reg_writeW   (RegWriteW),
        .o_wb_selW      (WBSelW),
        .o_insn_vldW    (InsnVldW)
    );

    // ============================================================
    // W stage
    // ============================================================
    always_comb begin
        case (WBSelW)
            2'b00: ResultW = LoadDataM;
            2'b01: ResultW = ALUOutW;
            2'b10: ResultW = PCPlus4W;
            default: ResultW = ALUOutW;
        endcase
    end

    // ============================================================
    // Hazard + Forwarding Unit
    // ============================================================
    hazard_unit u_hazard_unit (
        .Rs1D       (Rs1D),
        .Rs2D       (Rs2D),

        .Rs1E       (Rs1E),
        .Rs2E       (Rs2E),
        .RdE        (RdE),
        .RdM        (RdM),
        .RdW        (RdW),

        .RegWriteE  (RegWriteE),
        .RegWriteM  (RegWriteM),
        .RegWriteW  (RegWriteW),

        .WBSelE     (WBSelE),
        .PCSrcE     (PCSrcE),

        .ForwardAE  (ForwardAE),
        .ForwardBE  (ForwardBE),

        .StallF     (StallF),
        .StallD     (StallD),
        .FlushD     (FlushD),
        .FlushE     (FlushE)
    );

    // ============================================================
    // Debug outputs
    // ============================================================
    assign o_pc_debug = PCF;
    assign o_insn_vld = InsnVldW;

endmodule