`timescale 1ns / 1ps

module tb_Conjugate_Complex();
    parameter DATA_WIDTH = 8;

    reg signed [DATA_WIDTH-1:0] A_real, A_imag;
    wire signed [DATA_WIDTH-1:0] result_real, result_imag;
    wire overflow_imag;

    Conjugate_Complex #(DATA_WIDTH) uut (
        .A_real(A_real),
        .A_imag(A_imag),
        .result_real(result_real),
        .result_imag(result_imag),
        .overflow_imag(overflow_imag)
    );

    initial begin
        $monitor("Time=%0t | A=(%d + %di) | Res=(%d + %di) | OVF_I=%b", 
                 $time, A_real, A_imag, result_real, result_imag, overflow_imag);

        A_real = 0; A_imag = 0;

        // Case 1: Imaginary part is positive
        #10; A_real = 15; A_imag = 20;

        // Case 2: Imaginary part is negative
        #10; A_real = 10; A_imag = -25;

        // Case 3: Imaginary part is zero
        #10; A_real = -5; A_imag = 0;

        // Case 4: The most negative value (overflow test for 8-bit)
        // The lowest 8-bit signed value is -128
        #10; A_real = 50; A_imag = -128;

        #10;
        $finish;
    end
endmodule