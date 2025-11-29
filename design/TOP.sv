module TOP (
    input  logic         clk,
    input  logic         reset_global,       // Active-HIGH
    input  logic [31:0]  instr,
    input  logic         new_instr_in,

    output logic [511:0] col_out,
    output logic         finish_out,
    output logic [1:0]   rows [511:0]
);
    // ---------- decoded control ----------
    logic [3:0]  opcode;
    logic [6:0]  N7;
    logic [8:0]  begin_row, end_row;
    logic [11:0] RESET_vec;    // 1=held, 0=released (decoded)
    logic [3:0]  SELECT;
    logic        decoder_start;   // 1-cycle pulse from instruction_decoder

    // feedback to decoder
    logic finish_selected;

    // ---------- Instruction decoder ----------
    instruction_decoder u_dec (
        .clk         (clk),
        .rst_n       (reset_global),     // active-HIGH reset in your code
        .finish_in   (finish_selected),
        .instr       (instr),
        .new_instr_in(new_instr_in),

        .opcode      (opcode),
        .N           (N7),
        .begin_row   (begin_row),
        .end_row     (end_row),
        .RESET       (RESET_vec),
        .SELECT      (SELECT),
        .start       (decoder_start)     // 1-cycle pulse when new instr accepted
    );

    // ---------- Row decoder ----------
    // We'll delay "start" one extra cycle (see below)
    logic start_rows;

    row_decoder u_rows (
        .clk       (clk),
        .rst       (reset_global),
        .start     (start_rows),
        .finish    (finish_selected),
        .begin_row (begin_row),
        .end_row   (end_row),
        .rows      (rows)
    );

    // ---------- N7 to int ----------
    int unsigned N_int;
    always_comb N_int = int'(N7);

    // ---------- operator outputs ----------
    logic [511:0] col_or, col_and, col_xor, col_not;
    logic [511:0] col_nor, col_nand, col_xnor, col_max;
    logic [511:0] col_min, col_fsub, col_fadd, col_muxop;

    logic finish_or, finish_and, finish_xor, finish_not;
    logic finish_nor, finish_nand, finish_xnor, finish_max;
    logic finish_min, finish_fsub, finish_fadd, finish_muxop;

    // ===== New: per-instruction reset spacer =====
    // kick=1 for one cycle right AFTER decoder_start is seen
    logic kick, kick_dly;
    always_ff @(posedge clk or posedge reset_global) begin
      if (reset_global) begin
        kick    <= 1'b0;
        kick_dly<= 1'b0;
      end else begin
        kick    <= decoder_start;   // 1-cycle pulse
        kick_dly<= kick;            // one more cycle delay
      end
    end

    // During 'kick' cycle -> ALL 1s (hold every block in reset)
    // Next cycle -> decoded vector (selected bit = 0 => release edge)
    logic [11:0] RESET_eff;
    always_comb begin
      RESET_eff = (kick ? 12'hFFF : RESET_vec);
    end

    // Start rows one cycle AFTER the spacer, i.e., when release happens
    always_ff @(posedge clk or posedge reset_global) begin
      if (reset_global) start_rows <= 1'b0;
      else              start_rows <= kick_dly; // assert after spacer
    end

    // ---------- instantiate ops (use RESET_eff[]) ----------
    OR      u_or    (.clk(clk), .reset(RESET_eff[11]), .N(N_int), .col(col_or),    .finish(finish_or));
    AND     u_and   (.clk(clk), .reset(RESET_eff[10]), .N(N_int), .col(col_and),   .finish(finish_and));
    XOR     u_xor   (.clk(clk), .reset(RESET_eff[9]),  .N(N_int), .col(col_xor),   .finish(finish_xor));
    NOT     u_not   (.clk(clk), .reset(RESET_eff[8]),  .N(N_int), .col(col_not),   .finish(finish_not));
    NOR     u_nor   (.clk(clk), .reset(RESET_eff[7]),  .N(N_int), .col(col_nor),   .finish(finish_nor));
    NAND    u_nand  (.clk(clk), .reset(RESET_eff[6]),  .N(N_int), .col(col_nand),  .finish(finish_nand));
    XNOR    u_xnor  (.clk(clk), .reset(RESET_eff[5]),  .N(N_int), .col(col_xnor),  .finish(finish_xnor));
    MAX     u_max   (.clk(clk), .reset(RESET_eff[4]),  .N(N_int), .col(col_max),   .finish(finish_max));
    MIN     u_min   (.clk(clk), .reset(RESET_eff[3]),  .N(N_int), .col(col_min),   .finish(finish_min));
    FULLSUBTRACTOR u_fsub  (.clk(clk), .reset(RESET_eff[2]), .N(N_int), .col(col_fsub), .finish(finish_fsub));
    FULLADDER      u_fadd  (.clk(clk), .reset(RESET_eff[1]), .N(N_int), .col(col_fadd), .finish(finish_fadd));

    // No MUX op implemented
    assign col_muxop    = '0;
    assign finish_muxop = 1'b0;

    // ---------- Output MUX ----------
    logic [511:0] col_selected;

    MUX12 u_mux12 (
        .in_or      (col_or),
        .in_and     (col_and),
        .in_xor     (col_xor),
        .in_not     (col_not),
        .in_nor     (col_nor),
        .in_nand    (col_nand),
        .in_xnor    (col_xnor),
        .in_max     (col_max),
        .in_min     (col_min),
        .in_fullsub (col_fsub),
        .in_fulladd (col_fadd),
        .in_mux     (col_muxop),
        .SELECT     (SELECT),
        .y          (col_selected)
    );

    // ---------- finish select ----------
    always_comb begin
      unique case (SELECT)
        4'b0000: finish_selected = finish_or;
        4'b0001: finish_selected = finish_and;
        4'b0010: finish_selected = finish_xor;
        4'b0011: finish_selected = finish_not;
        4'b0100: finish_selected = finish_nor;
        4'b0101: finish_selected = finish_nand;
        4'b0110: finish_selected = finish_xnor;
        4'b0111: finish_selected = finish_max;
        4'b1000: finish_selected = finish_min;
        4'b1001: finish_selected = finish_fsub;
        4'b1010: finish_selected = finish_fadd;
        4'b1011: finish_selected = finish_muxop;
        default: finish_selected = 1'b0;
      endcase
    end

    // Outputs
    assign col_out    = col_selected;
    assign finish_out = finish_selected;

endmodule
