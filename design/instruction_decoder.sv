module instruction_decoder (
  input  logic        clk,
  input  logic        rst_n,       
  input  logic        finish_in,    
  input  logic [31:0] instr,        
  input  logic        new_instr_in, 

  output logic [3:0]  opcode,
  output logic [6:0]  N,
  output logic [8:0]  begin_row,
  output logic [8:0]  end_row,
  output logic [11:0] RESET,
  output logic [3:0]  SELECT,
  output logic        start         
);


  assign opcode    = instr[3:0];
  assign N         = instr[10:4];
  assign begin_row = instr[19:11];
  assign end_row   = instr[28:20];

  // OPCODES
  localparam logic [3:0]
    OPC_OR      = 4'b0000,
    OPC_AND     = 4'b0001,
    OPC_XOR     = 4'b0010,
    OPC_NOT     = 4'b0011,
    OPC_NOR     = 4'b0100,
    OPC_NAND    = 4'b0101,
    OPC_XNOR    = 4'b0110,
    OPC_MAX     = 4'b0111,
    OPC_MIN     = 4'b1000,
    OPC_FULLSUB = 4'b1001,
    OPC_FULLADD = 4'b1010,
    OPC_MUX     = 4'b1011;


  always_comb begin
    unique case (opcode)
      OPC_OR:      begin RESET = 12'b0111_1111_1111; SELECT = 4'b0000; end
      OPC_AND:     begin RESET = 12'b1011_1111_1111; SELECT = 4'b0001; end
      OPC_XOR:     begin RESET = 12'b1101_1111_1111; SELECT = 4'b0010; end
      OPC_NOT:     begin RESET = 12'b1110_1111_1111; SELECT = 4'b0011; end
      OPC_NOR:     begin RESET = 12'b1111_0111_1111; SELECT = 4'b0100; end
      OPC_NAND:    begin RESET = 12'b1111_1011_1111; SELECT = 4'b0101; end
      OPC_XNOR:    begin RESET = 12'b1111_1101_1111; SELECT = 4'b0110; end
      OPC_MAX:     begin RESET = 12'b1111_1110_1111; SELECT = 4'b0111; end
      OPC_MIN:     begin RESET = 12'b1111_1111_0111; SELECT = 4'b1000; end
      OPC_FULLSUB: begin RESET = 12'b1111_1111_1011; SELECT = 4'b1001; end
      OPC_FULLADD: begin RESET = 12'b1111_1111_1101; SELECT = 4'b1010; end
      OPC_MUX:     begin RESET = 12'b1111_1111_1110; SELECT = 4'b1011; end
      default:     begin RESET = 12'b1111_1111_1111; SELECT = 4'b0000; end
    endcase
  end


  logic start_dly;
  // When a new instruction arrives (new_instr_in = 1),
  // we delay the 'start' signal by one clock cycle.
  // This ensures that the ROWS start updating exactly
  // at the same time as the COL_OUT signals begin to update.
  // Without this one-cycle delay, START would be asserted too early,
  // causing unnecessary energy consumption since ROWS would start
  // updating before COL_OUT is ready.
  always_ff @(posedge clk or posedge rst_n) begin
    if (rst_n) begin
      start_dly <= 1'b0;
      start     <= 1'b0;
    end else begin
      start_dly <= new_instr_in;  
      start     <= start_dly;     
    end
  end

endmodule
