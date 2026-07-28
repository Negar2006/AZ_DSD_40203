`timescale 1ns / 1ps

module Conjugate_Complex #(parameter DATA_WIDTH = 16)(
    input  signed [DATA_WIDTH-1:0] A_real,
    input  signed [DATA_WIDTH-1:0] A_imag,
    output signed [DATA_WIDTH-1:0] result_real,
    output signed [DATA_WIDTH-1:0] result_imag,
    output overflow_imag
);

    assign result_real = A_real;
    
    assign result_imag = -A_imag;
    
    // Overflow happens iff imag == MOST_NEGATIVE_VALUE.
    // In two's complement: MSB = 1, rest = 0.
    assign overflow_imag = (A_imag[DATA_WIDTH-1] == 1'b1) && (result_imag[DATA_WIDTH-1] == 1'b1) && (A_imag != 0);

endmodule