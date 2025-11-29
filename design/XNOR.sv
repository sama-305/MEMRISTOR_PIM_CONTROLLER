module XNOR  (// XNOR(A,B) =  (A NOR (A NOR B)) NOR (B NOR (A NOR B)) 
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
            $display("Error: N is too large. 6*N = %0d exceeds 26.", 6*N);
            $finish;
        end
    end

    typedef enum logic [2:0] {
        S0      = 3'd0,
        NOR1_S  = 3'd1,
        NOR2_S  = 3'd2,
        NOR3_S  = 3'd3,
        NOR4_S  = 3'd4,
        DONE_S  = 3'd5
    } state_t;

    state_t state;
    integer i, j;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 512; i++) col[i] <= FLOAT;
            j      <= 0;
            finish <= 1'b0;
            state  <= S0;
        end else begin
            case (state)
                S0: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    j     <= 0;
                    state <= NOR1_S;
                end

                // T1 = A NOR B -> [3N:4N)
                NOR1_S: begin : NOR1_GATE
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;

                    col[j]       <= VG;      // A
                    col[j + N]   <= VG;      // B
                    col[j + 3*N] <= GND;     // T1

                    if (j == N-1) begin j <= 0; state <= NOR2_S; end
                    else j <= j + 1;
                end

                // T2 = A NOR T1 -> [4N:5N)
                NOR2_S: begin : NOR2_GATE
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;

                    col[j]       <= VG;      // A
                    col[j + 3*N] <= VG;      // T1
                    col[j + 4*N] <= GND;     // T2

                    if (j == N-1) begin j <= 0; state <= NOR3_S; end
                    else j <= j + 1;
                end

                // T3 = B NOR T1 -> [5N:6N)
                NOR3_S: begin : NOR3_GATE
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;

                    col[j + N]   <= VG;      // B
                    col[j + 3*N] <= VG;      // T1
                    col[j + 5*N] <= GND;     // T3

                    if (j == N-1) begin j <= 0; state <= NOR4_S; end
                    else j <= j + 1;
                end

                // XNOR = T2 NOR T3 -> [2N:3N)
                NOR4_S: begin : NOR4_GATE
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;

                    col[j + 4*N] <= VG;      // T2
                    col[j + 5*N] <= VG;      // T3
                    col[j + 6*N] <= GND;     // XNOR (final)

                    if (j == N-1) begin
                        finish <= 1'b1;
                        state  <= DONE_S;
                    end else j <= j + 1;
                end

                DONE_S: begin
                    col[j + 4*N] <= FLOAT;      
                    col[j + 5*N] <= FLOAT;      
                    col[j + 6*N] <= FLOAT;
                    finish <= 1'b0; 
                    state  <= S0;
                end
            endcase
        end
    end
endmodule

