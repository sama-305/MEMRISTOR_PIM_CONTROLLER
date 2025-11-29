module XOR( // XOR(A,B) = NOT( (A NOR (A NOR B)) NOR (B NOR (A NOR B)) )
    input  logic        clk,
    input  logic        reset,
    input  int unsigned N,  
    output logic [511:0] col,
    output logic        finish
);
//ALWAYS THE FINAL RESULT IS FROM 3N TO 4N

    localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;


    initial begin
        if (7*N > 512) begin
            $display("Error: N is too large. 7*N = %0d exceeds 512.", 7*N);
            $finish;
        end
    end

        typedef enum logic [2:0] {
        S0       = 3'd0,
        NOR1_S   = 3'd1,
        NOR2_S   = 3'd2,
        NOR3_S   = 3'd3,
        NOR4_S   = 3'd4,
         NOT_S    = 3'd5,
         DONE     = 3'd6
        } state_t;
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
                    state <= NOR1_S;
                end

                NOR1_S: begin : NOR1_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j]         <= VG;
                    col[j + N]     <= VG;
                    col[j + 3*N]   <= GND;

                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR2_S;
                    end else begin
                        j <= j + 1;
                    end
                end

                NOR2_S: begin : NOR2_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j]         <= VG;
                    col[j + 3*N]     <= VG;
                    col[j + 4*N]   <= GND;

                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR3_S;
                    end else begin
                        j <= j + 1;
                    end
                end

                NOR3_S: begin : NOR3_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j+N]         <= VG;
                    col[j + 3*N]     <= VG;
                    col[j + 5*N]   <= GND;

                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR4_S;
                    end else begin
                        j <= j + 1;
                    end
                end

                NOR4_S: begin : NOR4_GATE
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end

                    col[j+4*N]         <= VG;
                    col[j + 5*N]     <= VG;
                    col[j + 6*N]   <= GND;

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

                    col[6*N + j] <= VG;
                    col[j + 2*N] <= GND;

                    if (j == N-1) begin
                      //  j      <= 0;
                        finish <= 1'b1;  
                        state  <= DONE;   
                    end else begin
                        j <= j + 1;
                    end
                end


    DONE: begin
                    col[6*N + j] <= FLOAT;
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
