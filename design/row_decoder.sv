module row_decoder #(

  parameter logic [1:0] FLOAT   = 2'bzz,
  parameter logic [1:0] ISOLATE = 2'b10
) (
  input  logic        clk,
  input  logic        rst,          
  input  logic        start,        
  input  logic        finish,       
  input  logic [8:0]  begin_row,
  input  logic [8:0]  end_row,
  output logic [1:0]  rows [511:0]
);

  typedef enum logic {IDLE, ACTIVE} state_t;
  state_t state, next;


  logic [8:0] low_q, high_q;


  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      state  <= IDLE;
      low_q  <= '0;
      high_q <= '0;
    end else begin
      state <= next;


      if (state==IDLE && start) begin
        if (begin_row <= 9'd511 && end_row <= 9'd511 && end_row >= begin_row) begin
          low_q  <= begin_row;
          high_q <= end_row;
        end
      end
    end
  end


  always_comb begin
    next = state;
    unique case (state)
      IDLE:   if (start
                  && begin_row <= 9'd511
                  && end_row   <= 9'd511
                  && end_row   >= begin_row) next = ACTIVE;
      ACTIVE: if (finish) next = IDLE;
      default: next = IDLE;
    endcase
  end

// - In IDLE or after FINISH → all rows are FLOAT (inactive)
  // - In ACTIVE → rows within [low_q, high_q] are FLOAT (active),
  //               all others are ISOLATE (inactive but driven)
  integer i;
  always_comb begin
    for (i = 0; i < 512; i++) begin
      if (state == ACTIVE) begin
        rows[i] = ((i >= low_q) && (i <= high_q)) ? FLOAT : ISOLATE;
      end else begin
        rows[i] = FLOAT;
      end
    end
  end

endmodule

