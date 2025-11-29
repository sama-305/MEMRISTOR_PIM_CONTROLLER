module MUX (
    input  logic         clk,
    input  logic         reset,
    input  int unsigned N,  
    input  logic         sel_bit,        
    output logic [511:0] col,          
    output logic         finish
);
    
    // 0N:A, 1N:B, 2N:SEL, 3N:OUT, 4N:NOTS, 5N:L, 6N:R

    localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;

    initial begin
        if (7*N > 512) begin
            $display("Error: 7*N exceeds 512 (N=%0d).", N);
            $finish;
        end
    end

    typedef enum logic [2:0] {
        S0,
        BCAST,   
        NOR1,    // NOTS = NOR(SEL,SEL) -> 4N
        NOR2,    // L    = NOR(NOTS,A)  -> 5N
        NOR3,    // R    = NOR(SEL,B)   -> 6N
        NOR4,    // OUT  = NOR(L,R)     -> 3N
        DONE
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
                    state <= BCAST;
                end

               
                BCAST: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    if (sel_bit == 1'b1) begin
                        col[2*N + j] <= VG;
                    end else begin
                        col[2*N + j] <= GND;
                    end
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR1;
                    end else begin
                        j <= j + 1;
                    end
                end

                // NOTS = NOR(SEL, SEL) -> 4N
                NOR1: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    col[4*N + j] <= GND;
                    col[2*N + j] <= VG;
                    col[2*N + j] <= VG;
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR2;
                    end else begin
                        j <= j + 1;
                    end
                end

                // L = NOR(NOTS, A) -> 5N
                NOR2: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    col[5*N + j] <= GND;
                    col[4*N + j] <= VG;
                    col[0*N + j] <= VG;
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR3;
                    end else begin
                        j <= j + 1;
                    end
                end

                // R = NOR(SEL, B) -> 6N
                NOR3: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    col[6*N + j] <= GND;
                    col[2*N + j] <= VG;
                    col[1*N + j] <= VG;
                    if (j == N-1) begin
                        j     <= 0;
                        state <= NOR4;
                    end else begin
                        j <= j + 1;
                    end
                end

                // OUT = NOR(L, R) -> 3N
                NOR4: begin
                    for (i = 0; i < 512; i++) begin
                        col[i] <= FLOAT;
                    end
                    col[3*N + j] <= GND;
                    col[5*N + j] <= VG;
                    col[6*N + j] <= VG;
                    if (j == N-1) begin
                        finish <= 1'b1;
                        state  <= DONE;
                    end else begin
                        j <= j + 1;
                    end
                end

                DONE: begin
                    finish <= 1'b0;
		   col[3*N + j] <= FLOAT;
                    col[5*N + j] <=FLOAT;
                    col[6*N + j] <= FLOAT;
		     j      <= 0;
                    state  <= DONE;
                end

                default: state <= S0;

            endcase
        end
    end
endmodule

