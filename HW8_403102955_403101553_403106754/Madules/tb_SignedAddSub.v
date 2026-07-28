`timescale 1ns / 1ps

module tb_SignedAddSub;

    parameter WIDTH = 8;

    reg  signed [WIDTH-1:0] a, b;
    reg  op;   // 0:add, 1:sub

    wire signed [WIDTH-1:0] result;
    wire overflow;

    // UUT
    SignedAddSub #(WIDTH) uut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .overflow(overflow)
    );

    initial begin
        $monitor("t=%0t | op=%b | a=%d b=%d | res=%d | ovf=%b",
                 $time, op, a, b, result, overflow);

        // init
        a = 0; 
        b = 0; 
        op = 0;

        // add positive
        #10; a = 10; b = 15; op = 0;

        // subtract positive
        #10; a = 20; b = 5; op = 1;

        // add negative
        #10; a = 10; b = -15; op = 0;

        // negative result
        #10; a = 5; b = 20; op = 1;

        // positive overflow
        #10; a = 100; b = 50; op = 0;

        // negative overflow
        #10; a = -100; b = 50; op = 1;

        #10;
        $finish;
    end

endmodule