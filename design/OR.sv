module OR ( // OR(A,B) = NOT[NOR(A,B)]
    input  logic        clk,
    input  logic        reset,
    input  int unsigned N,          // N מגיע מבחוץ
    output logic [511:0] col,
    output logic        finish
);
// ALWAYS THE FINAL RESULT IS FROM 3N TO 4N

    localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;

    initial begin
        if (4*N > 512) begin
            $display("Error: N is too large. 4*N = %0d exceeds 512.", 4*N);
            $finish;
        end
    end

    typedef enum logic [1:0] { S0 = 2'd0, NOR_S = 2'd1, NOT_S = 2'd2, DONE = 2'd3 } state_t;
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
                    state <= NOR_S;
                end

                NOR_S: begin : NOR_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j]       <= VG;
                    col[j + N]   <= VG;
                    col[j + 3*N] <= GND;

                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOT_S;
                    end else begin
                        j <= j + 1;
                    end
                end

                NOT_S: begin : NOT_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[3*N + j] <= VG;
                    col[2*N + j] <= GND;

                    if (j == N-1) begin
                        finish <= 1'b1;
                        state  <= DONE;
                    end else begin
                        j <= j + 1;
                    end
                end

                DONE: begin
                    col[3*N + j] <= FLOAT;
                    col[2*N + j] <= FLOAT;
                    j      <= 0;
                    finish <= 1'b0;
                    state  <= DONE;
                end

                default: state <= S0;
            endcase
        end
    end
endmodule
