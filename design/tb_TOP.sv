`timescale 1ns/1ps

module tb_TOP;

  logic         clk;
  logic         reset_global;
  logic [31:0]  instr;
  logic         new_instr_in;

  logic [511:0] col_out;
  logic         finish_out;
  logic [1:0]   rows [511:0];


  TOP DUT (
    .clk(clk),
    .reset_global(reset_global),
    .instr(instr),
    .new_instr_in(new_instr_in),
    .col_out(col_out),
    .finish_out(finish_out),
    .rows(rows)
  );


  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end


  initial begin
    $fsdbDumpfile("waves.fsdb");
    $fsdbDumpvars(0, tb_TOP);
  end


  localparam logic [3:0] OPC_OR      = 4'b0000;
  localparam logic [3:0] OPC_AND     = 4'b0001;
  localparam logic [3:0] OPC_XOR     = 4'b0010;
  localparam logic [3:0] OPC_NOT     = 4'b0011;
  localparam logic [3:0] OPC_NOR     = 4'b0100;
  localparam logic [3:0] OPC_NAND    = 4'b0101;
  localparam logic [3:0] OPC_XNOR    = 4'b0110;
  localparam logic [3:0] OPC_MAX     = 4'b0111;
  localparam logic [3:0] OPC_MIN     = 4'b1000;
  localparam logic [3:0] OPC_FULLSUB = 4'b1001;
  localparam logic [3:0] OPC_FULLADD = 4'b1010;

  localparam logic [6:0] N_VAL = 7'd3;

  initial begin
    // reset
    reset_global = 1'b1;
    instr        = 32'hx;
    new_instr_in = 1'b0;
    repeat (3) @(posedge clk);
    reset_global = 1'b0;
    repeat (2) @(posedge clk);

    // 1) OR
    instr[31:29]=3'b000; instr[28:20]=9'd18; instr[19:11]=9'd12; instr[10:4]=N_VAL; instr[3:0]=OPC_OR;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 2) AND #1
    instr[31:29]=3'b000; instr[28:20]=9'd21; instr[19:11]=9'd15; instr[10:4]=N_VAL; instr[3:0]=OPC_AND;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 3) AND #2 
    instr[31:29]=3'b000; instr[28:20]=9'd30; instr[19:11]=9'd24; instr[10:4]=N_VAL; instr[3:0]=OPC_AND;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 4) XOR
    instr[31:29]=3'b000; instr[28:20]=9'd24; instr[19:11]=9'd18; instr[10:4]=N_VAL; instr[3:0]=OPC_XOR;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 5) NOT
    instr[31:29]=3'b000; instr[28:20]=9'd33; instr[19:11]=9'd27; instr[10:4]=N_VAL; instr[3:0]=OPC_NOT;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 6) NOR
    instr[31:29]=3'b000; instr[28:20]=9'd36; instr[19:11]=9'd30; instr[10:4]=N_VAL; instr[3:0]=OPC_NOR;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 7) NAND
    instr[31:29]=3'b000; instr[28:20]=9'd39; instr[19:11]=9'd33; instr[10:4]=N_VAL; instr[3:0]=OPC_NAND;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 8) XNOR 
    instr[31:29]=3'b000; instr[28:20]=9'd42; instr[19:11]=9'd36; instr[10:4]=N_VAL; instr[3:0]=OPC_XNOR;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);
    
    // 9) MAX
    instr[31:29]=3'b000; instr[28:20]=9'd45; instr[19:11]=9'd39; instr[10:4]=N_VAL; instr[3:0]=OPC_MAX;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 10) MIN
    instr[31:29]=3'b000; instr[28:20]=9'd48; instr[19:11]=9'd42; instr[10:4]=N_VAL; instr[3:0]=OPC_MIN;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 11) FULLSUB
    instr[31:29]=3'b000; instr[28:20]=9'd51; instr[19:11]=9'd45; instr[10:4]=N_VAL; instr[3:0]=OPC_FULLSUB;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    // 12) FULLADD
    instr[31:29]=3'b000; instr[28:20]=9'd54; instr[19:11]=9'd48; instr[10:4]=N_VAL; instr[3:0]=OPC_FULLADD;
    new_instr_in = 1'b1; @(posedge clk); new_instr_in = 1'b0;
    @(posedge clk); wait (finish_out); wait(!finish_out); repeat(2) @(posedge clk);

    $display("DONE. Open waves.fsdb in Verdi.");
    $finish;
  end

endmodule

