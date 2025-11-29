module FULLADDER (
    input  logic         clk,
    input  logic         reset,
    input  int unsigned N,  
    output logic [511:0] col,
    output logic         finish
);
    localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;

    
    initial begin
        if (12*N > 512) begin
            $display("Error: N too large. Need 12*N <= 512, got %0d.", 12*N);
            $finish;
        end
    end

    
    // 0N:A, 1N:B, 2N:CIN, 3N:COUT(out), 4N:S(out)
    // 5N:X   = NOR(A,B)
    // 6N:Ya  = NOR(A,X)
    // 7N:Yb  = NOR(B,X)
    // 8N:Y   = NOR(Ya,Yb)   // A XOR B
    // 9N:Z   = NOR(CIN,Y)
    // 10N:T1 = NOR(Y,Z)
    // 11N:T2 = NOR(Z,CIN)

    typedef enum logic [3:0] {
        S0      = 4'd0,
        NOR1_S  = 4'd1,   // X   = NOR(A,B)       -> 5N
        NOR2_S  = 4'd2,   // Ya  = NOR(A,X)       -> 6N
        NOR3_S  = 4'd3,   // Yb  = NOR(B,X)       -> 7N
        NOR4_S  = 4'd4,   // Y   = NOR(Ya,Yb)     -> 8N
        NOR5_S  = 4'd5,   // Z   = NOR(CIN,Y)     -> 9N
        NOR6_S  = 4'd6,   // COUT= NOR(X,Z)       -> 3N (פלט)
        NOR7_S  = 4'd7,   // T1  = NOR(Y,Z)       -> 10N
        NOR8_S  = 4'd8,   // T2  = NOR(Z,CIN)     -> 11N
        NOR9_S  = 4'd9,   // S   = NOR(T1,T2)     -> 4N (פלט)
        DONE    = 4'd10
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
                    j      <= 0;
                    finish <= 1'b0;
                    state  <= NOR1_S;
                end

                // X = NOR(A,B) -> 5N
                NOR1_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 5*N] <= GND;
                    col[j + 0*N] <= VG;
                    col[j + 1*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR2_S; end else j <= j + 1;
                end

                // Ya = NOR(A,X) -> 6N
                NOR2_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 6*N] <= GND;
                    col[j + 0*N] <= VG;
                    col[j + 5*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR3_S; end else j <= j + 1;
                end

                // Yb = NOR(B,X) -> 7N
                NOR3_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 7*N] <= GND;
                    col[j + 1*N] <= VG;
                    col[j + 5*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR4_S; end else j <= j + 1;
                end

                // Y = NOR(Ya,Yb) -> 8N
                NOR4_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 8*N] <= GND;
                    col[j + 6*N] <= VG;
                    col[j + 7*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR5_S; end else j <= j + 1;
                end

                // Z = NOR(CIN,Y) -> 9N
                NOR5_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 9*N] <= GND;
                    col[j + 2*N] <= VG;
                    col[j + 8*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR6_S; end else j <= j + 1;
                end

                // COUT = NOR(X,Z) -> 3N (פלט)
                NOR6_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 3*N] <= GND;
                    col[j + 5*N] <= VG;
                    col[j + 9*N] <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR7_S; end else j <= j + 1;
                end

                // T1 = NOR(Y,Z) -> 10N
                NOR7_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 10*N] <= GND;
                    col[j + 8*N]  <= VG;
                    col[j + 9*N]  <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR8_S; end else j <= j + 1;
                end

                // T2 = NOR(Z,CIN) -> 11N
                NOR8_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 11*N] <= GND;
                    col[j + 9*N]  <= VG;
                    col[j + 2*N]  <= VG;
                    if (j == N-1) begin j <= 0; state <= NOR9_S; end else j <= j + 1;
                end

                // S = NOR(T1,T2) -> 4N (פלט)
                NOR9_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 4*N]  <= GND;
                    col[j + 10*N] <= VG;
                    col[j + 11*N] <= VG;
                    if (j == N-1) begin
                        //j      <= 0;
                        finish <= 1'b1;
                        state  <= DONE;
                    end else j <= j + 1;
                end

                DONE: begin
		    col[j + 4*N]  <= FLOAT;
                    col[j + 10*N] <= FLOAT;
                    col[j + 11*N] <= FLOAT;
                    j      <= 0;
                    finish <= 1'b0;
                    state  <= DONE;
                end

                default: state <= S0;
            endcase
        end
    end
endmodule
