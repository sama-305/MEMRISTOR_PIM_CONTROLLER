`timescale 1ns/1ps
module NAND ( // NAND(A,B) = NOT{NOR[NOT(A),NOT(B)]}
    input  logic        clk,
    input  logic        reset,
    input  int unsigned N,  
    output logic [511:0] col,
    output logic        finish
);

    localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;

    initial begin
        if (6*N > 512) begin
            $display("Error: N is too large. 6*N = %0d exceeds 512.", 6*N);
            $finish;
        end
    end

typedef enum logic [2:0] { S0=3'd0, NOTA_S=3'd1, NOTB_S=3'd2,NOR_S=3'd3,NOT_S=3'd4, DONE=3'd5 } state_t;  
state_t state;

    integer i;
    integer j;

   always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 512; i++) begin
                col[i] <= FLOAT;
            end
            j      <= 0;
            finish <= 1'b0;  
            state  <= S0;
        end else begin
            case (state)
               S0: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    j     <= 0;
                    state <= NOTA_S;
                end
  NOTA_S: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j]         <= VG;
                    col[j + 3*N]   <= GND;
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOTB_S;
                    end else begin
                        j <= j + 1;
                    end
                end
  NOTB_S: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    col[j+N]         <= VG;
                    col[j + 4*N]   <= GND;
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR_S;
                    end else begin
                        j <= j + 1;
                    end
                end

  NOR_S: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[3*N + j] <= VG;
  		    col[4*N + j] <= VG;
                    col[j + 5*N] <= GND;

                    if (j == N-1) begin
                      //  finish <= 1'b1;
                        j     <= 0;
                        state  <= NOT_S;
                    end else begin
                        j <= j + 1;
                    end
                end

 NOT_S: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[5*N + j] <= VG;
                    col[j + 2*N] <= GND;

                    if (j == N-1) begin
                        finish <= 1'b1;
                        state  <= DONE;
                    end else begin
                        j <= j + 1;
                    end
                end



        DONE: begin
                    col[5*N + j] <= FLOAT;
                    col[j + 2*N] <= FLOAT;
		    j<= 0;
                   finish <= 1'b0;
                    state <= DONE;
                end

                default: state <= S0;
            endcase
        end
    end

endmodule



