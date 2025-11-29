`timescale 1ns/1ps

module tb_instruction_decoder;

  // Signals
  logic         clk;
  logic         reset;
  logic [20:0] col;
  logic         finish;

  // DUT
  instruction_decoder uut (
    .clk   (clk),
    .reset (reset),
    .col   (col),
    .finish(finish)
  );

   initial begin
  $fsdbDumpfile("waves.fsdb");
  $fsdbDumpvars(0, tb_instruction_decoder); 
end

  // Clock: 10ns period
  initial clk = 1'b0;
  always  #5 clk = ~clk;

  // Three run cycles: reset -> wait for finish
  initial begin
    // Cycle 1
    reset = 1'b1; #40; reset = 1'b0;
    wait (finish == 1'b1); #20;

    // Cycle 2
    reset = 1'b1; #40; reset = 1'b0;
    wait (finish == 1'b1); #20;

    // Cycle 3
    reset = 1'b1; #40; reset = 1'b0;
    wait (finish == 1'b1); #20;

    $finish;
  end

endmodule

