module FULLSUBTRACTOR  (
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

    // 0N:A, 1N:B, 2N:BIN
    // 3N:BOUT, 4N:D 
    // 5N:X  = NOR(A,B)
    // 6N:Y1 = NOR(A,X)
    // 7N:Y2 = NOR(B,X)
    // 8N:Z  = NOR(Y1,Y2)
    // 9N:W  = NOR(Z,BIN)
    // 10N:V = NOR(W,BIN)
    // 11N:T = NOR(W,Z)    
    // BOUT = NOR(V, Y2)            -> 3N
    // D    = NOR( T , V )          -> 4N

    typedef enum logic [3:0] {
        S0      = 4'd0,
        NOR1_S  = 4'd1,  // X  = NOR(A,B)     -> 5N
        NOR2_S  = 4'd2,  // Y1 = NOR(A,X)     -> 6N
        NOR3_S  = 4'd3,  // Y2 = NOR(B,X)     -> 7N
        NOR4_S  = 4'd4,  // Z  = NOR(Y1,Y2)   -> 8N
        NOR5_S  = 4'd5,  // W  = NOR(Z,BIN)   -> 9N
        NOR6_S  = 4'd6,  // V  = NOR(W,BIN)   -> 10N
        NOR7_S  = 4'd7,  // BOUT = NOR(V,Y2)  -> 3N 
        NOR8_S  = 4'd8,  // T  = NOR(W,Z)     -> 11N
        NOR9_S  = 4'd9,  // D  = NOR(T,V)     -> 4N 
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
                    col[j] <= VG;
                    col[j + 1*N] <= VG;
                    if (j == N-1) begin
			 j <= 0; 
			state <= NOR2_S; 
			end 
		    else j <= j + 1;
                end

                // Y1 = NOR(A,X) -> 6N
                NOR2_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 6*N] <= GND;
                    col[j] <= VG;
                    col[j + 5*N] <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR3_S; 
			end 
		else j <= j + 1;
                end

                // Y2 = NOR(B,X) -> 7N
                NOR3_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 7*N] <= GND;
                    col[j + 1*N] <= VG;
                    col[j + 5*N] <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR4_S; 
			end 
		  else j <= j + 1;
                end

                // Z = NOR(Y1,Y2) -> 8N
                NOR4_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 8*N] <= GND;
                    col[j + 6*N] <= VG;
                    col[j + 7*N] <= VG;
                    if (j == N-1) begin
			 j <= 0; 
			state <= NOR5_S; 
			end 
		else j <= j + 1;
                end

                // W = NOR(Z,BIN) -> 9N
                NOR5_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 9*N] <= GND;
                    col[j + 8*N] <= VG;
                    col[j + 2*N] <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR6_S; 
			end 
		else j <= j + 1;
                end

                // V = NOR(W,BIN) -> 10N
                NOR6_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 10*N] <= GND;
                    col[j + 9*N]  <= VG;
                    col[j + 2*N]  <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR7_S; 
			end 
			else j <= j + 1;
                end

                // BOUT = NOR(V,Y2) -> 3N
                NOR7_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 3*N]  <= GND;
                    col[j + 10*N] <= VG;
                    col[j + 7*N]  <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR8_S; 
			end 
		else j <= j + 1;
                end

                // T = NOR(W,Z) -> 11N
                NOR8_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 11*N] <= GND;
                    col[j + 9*N]  <= VG;
                    col[j + 8*N]  <= VG;
                    if (j == N-1) begin 
			j <= 0; 
			state <= NOR9_S; 
			end 
		else j <= j + 1;
                end

                // D = NOR(T,V) -> 4N
                NOR9_S: begin
                    for (i = 0; i < 512; i++) col[i] <= FLOAT;
                    col[j + 4*N]  <= GND;
                    col[j + 11*N] <= VG;
                    col[j + 10*N] <= VG;
                    if (j == N-1) begin
                        finish <= 1'b1;
                        state  <= DONE;
                    end else j <= j + 1;
                end

                DONE: begin
		    col[j + 4*N]  <= FLOAT;
                    col[j + 11*N] <= FLOAT;
                    col[j + 10*N] <= FLOAT;
                    finish <= 1'b0;
                        j      <= 0;
                    state  <= DONE;
                end
                default: state <= S0;
            endcase
        end
    end
endmodule

