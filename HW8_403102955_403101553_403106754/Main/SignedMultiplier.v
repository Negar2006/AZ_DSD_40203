module SignedMultiplier #(
    parameter WIDTH = 8
)(
    input  signed [WIDTH-1:0] a,
    input  signed [WIDTH-1:0] b,
    output signed [(2*WIDTH)-1:0] product,
    output overflow
);

    assign product = a * b;
    
    // Checks if the product exceeds the representable range with WIDTH bits
    // Note: product is a 2N-bit value, but when storing in N-bit registers
    // truncation may be required
    assign overflow = (product > ((1 << (WIDTH-1)) - 1)) || 
                      (product < -(1 << (WIDTH-1)));

endmodule