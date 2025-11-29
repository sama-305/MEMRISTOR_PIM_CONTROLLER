
module MUX12 (
    input  logic [511:0] in_or,         // 0000
    input  logic [511:0] in_and,        // 0001
    input  logic [511:0] in_xor,        // 0010
    input  logic [511:0] in_not,        // 0011
    input  logic [511:0] in_nor,        // 0100
    input  logic [511:0] in_nand,       // 0101
    input  logic [511:0] in_xnor,       // 0110
    input  logic [511:0] in_max,        // 0111
    input  logic [511:0] in_min,        // 1000
    input  logic [511:0] in_fullsub,    // 1001
    input  logic [511:0] in_fulladd,    // 1010
    input  logic [511:0] in_mux,        // 1011
    input  logic [3:0]   SELECT,
    output logic [511:0] y
);

always_comb begin
    case (SELECT)
        4'b0000: y = in_or;
        4'b0001: y = in_and;
        4'b0010: y = in_xor;
        4'b0011: y = in_not;
        4'b0100: y = in_nor;
        4'b0101: y = in_nand;
        4'b0110: y = in_xnor;
        4'b0111: y = in_max;
        4'b1000: y = in_min;
        4'b1001: y = in_fullsub;
        4'b1010: y = in_fulladd;
        4'b1011: y = in_mux;
        default: begin
            y = 512'bX;                    
            $error("MUX SELECT %b invalid", SELECT);
        end
    endcase
end

endmodule
