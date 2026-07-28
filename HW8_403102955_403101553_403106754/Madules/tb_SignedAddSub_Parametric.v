`timescale 1ns / 1ps

module tb_SignedAddSub_Parametric();

    // Test for a 4-bit System (Range: -8 to +7)
    reg signed [3:0] a_4bit, b_4bit;
    reg op_4bit;
    wire signed [3:0] result_4bit;
    wire overflow_4bit;

    // Test for a 16-bit System (Range: -32768 to +32767)
    reg signed [15:0] a_16bit, b_16bit;
    reg op_16bit;
    wire signed [15:0] result_16bit;
    wire overflow_16bit;

    SignedAddSub #(4) uut_4bit (
        .a(a_4bit),
        .b(b_4bit),
        .op(op_4bit),
        .result(result_4bit),
        .overflow(overflow_4bit)
    );

    SignedAddSub #(16) uut_16bit (
        .a(a_16bit),
        .b(b_16bit),
        .op(op_16bit),
        .result(result_16bit),
        .overflow(overflow_16bit)
    );

    initial begin
        $monitor("Time=%0t | 4-BIT: a=%d b=%d op=%b res=%d ovf=%b | 16-BIT: a=%d b=%d op=%b res=%d ovf=%b",
                 $time,
                 a_4bit, b_4bit, op_4bit, result_4bit, overflow_4bit,
                 a_16bit, b_16bit, op_16bit, result_16bit, overflow_16bit);

        a_4bit = 0;
        b_4bit = 0;
        op_4bit = 0;
        a_16bit = 0;
        b_16bit = 0;
        op_16bit = 0;

        // Test Case 1: Add two positive numbers (no overflow)
        #10;
        a_4bit = 3;
        b_4bit = 4;
        op_4bit = 0;  // add
        a_16bit = 3;
        b_16bit = 4;
        op_16bit = 0;
        // Expected: result=7, overflow=0

        // Test Case 2: Add two positive numbers (no overflow)
        #10;
        a_4bit = 5;
        b_4bit = 2;
        op_4bit = 0;  // add
        a_16bit = 5;
        b_16bit = 2;
        op_16bit = 0;
        // Expected: result=7, overflow=0

        // Test Case 3: Positive overflow in 4-bit (7+1=8 should overflow)
        #10;
        a_4bit = 7;
        b_4bit = 1;
        op_4bit = 0;  // add
        a_16bit = 15000;
        b_16bit = 10000;
        op_16bit = 0;  // add
        // Expected 4-bit: overflow=1 (8 > 7)
        // Expected 16-bit: overflow=0 (25000 within range)

        // Test Case 4: Negative overflow in 4-bit (-8 + (-1) = -9 should overflow)
        #10;
        a_4bit = -8;
        b_4bit = -1;
        op_4bit = 0;  // add
        a_16bit = -30000;
        b_16bit = -5000;
        op_16bit = 0;  // add
        // Expected 4-bit: overflow=1 (-9 < -8)
        // Expected 16-bit: overflow=0 (-35000 within range)

        // Test Case 5: Subtraction resulting in negative (no overflow)
        #10;
        a_4bit = 3;
        b_4bit = 7;
        op_4bit = 1;  // subtract
        a_16bit = 3;
        b_16bit = 7;
        op_16bit = 1;  // subtract
        // Expected: result=-4, overflow=0

        // Test Case 6: Positive overflow in subtraction (4 - (-5) = 9 should overflow in 4-bit)
        #10;
        a_4bit = 4;
        b_4bit = -5;
        op_4bit = 1;  // subtract (4 - (-5) = 9)
        a_16bit = 20000;
        b_16bit = -15000;
        op_16bit = 1;  // subtract (20000 - (-15000) = 35000)
        // Expected 4-bit: overflow=1 (9 > 7)
        // Expected 16-bit: overflow=0 (35000 within range)

        // Test Case 7: Negative overflow in subtraction (-4 - 5 = -9 should overflow in 4-bit)
        #10;
        a_4bit = -4;
        b_4bit = 5;
        op_4bit = 1;  // subtract (-4 - 5 = -9)
        a_16bit = -20000;
        b_16bit = 15000;
        op_16bit = 1;  // subtract (-20000 - 15000 = -35000)
        // Expected 4-bit: overflow=1 (-9 < -8)
        // Expected 16-bit: overflow=0 (-35000 within range)

        #10;
        $finish;
    end

endmodule