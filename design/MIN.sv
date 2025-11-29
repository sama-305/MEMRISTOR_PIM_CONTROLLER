module MIN (
    input  logic         clk,
    input  logic         reset,
    input  int unsigned N,  
    output logic [511:0] col,      
    output logic         finish
);
	//Internal modules
    logic [511:0] col_fs;
	logic [511:0] col_mux;
    logic         fs_finish;
    logic         fs_reset;
    logic         mux_finish;
    logic         mux_reset;
    logic         sel_bit;

    FULLSUBTRACTOR u_fs (
        .clk   (clk),
        .reset (fs_reset),
        .N    (N),
        .col   (col_fs),      
        .finish(fs_finish)
    );

    MUX u_mux (
        .clk    (clk),
        .reset  (mux_reset),
        .N    (N),
        .sel_bit(sel_bit),   
        .col    (col_mux),        
        .finish (mux_finish)
    );

    typedef enum logic [3:0] {
        S0,
        FS_RST1,
        FS_RUN,
        FS_WAIT,
        CAP_SEL,
        MUX_RST1,
        MUX_RUN,
        MUX_WAIT,
        DONE
    } state_t;
    state_t state;
  assign col = (state==MUX_RST1 || state==MUX_WAIT || state==DONE) ? col_mux : col_fs;  
    integer i;
   localparam logic VG    = 1'b1;
    localparam logic GND   = 1'b0;
    localparam logic FLOAT = 1'bz;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            fs_reset <= 1'b1;    //Works at reset=0
            mux_reset<= 1'b1;
            sel_bit  <= 1'b0;// initialization 
            finish   <= 1'b0;
            state    <= S0;
        end else begin
            case (state)

                S0: begin
                    fs_reset  <= 1'b1;
                    mux_reset <= 1'b1;
                    finish    <= 1'b0;
                    state     <= FS_RST1;
                end

                FS_RST1: begin
                    fs_reset <= 1'b0;         //Implement the SUB process
                    state    <= FS_WAIT;
                end

                FS_WAIT: begin 
		//waits for the Finish flag , that means the SUB process is done.
                    if (fs_finish == 1'b1) begin
                        state <= CAP_SEL;
                    end
                end

                //to pick the SMALLEST num according to the borrow,which is col_fs[3*N + (N-1)];  
                CAP_SEL: begin
                    sel_bit  <= ~col_fs[3*N + (N-1)]; 
			 
                    mux_reset<= 1'b1;
                    state    <= MUX_RST1;
                end

                MUX_RST1: begin
                    mux_reset <= 1'b0;       
                    state     <= MUX_WAIT;
                end

                MUX_WAIT: begin
                    if (mux_finish == 1'b1) begin
                        finish <= 1'b1;
                        state  <= DONE;
                    end
                end

                DONE: begin
                    finish <= 1'b0;
                    state  <= DONE;
                end

                default: state <= S0;

            endcase
        end
    end
endmodule

