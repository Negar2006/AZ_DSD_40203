`timescale 1ns / 1ps

module tb_SignedMultiplier;

    parameter WIDTH = 8;

    reg signed [WIDTH-1:0] a;
    reg signed [WIDTH-1:0] b;

    wire signed [(2*WIDTH)-1:0] product;
    wire overflow;

    SignedMultiplier #(
        .WIDTH(WIDTH)
    ) dut (
        .a(a), 
        .b(b), 
        .product(product), 
        .overflow(overflow)
    );

    initial begin
        $display("Time\t a\t b\t product\t overflow");
        $monitor("%0t\t %d\t %d\t %d\t\t %b", $time, a, b, product, overflow);

        a = 0; b = 0;
        #10;
        
        // 1. Positive * Positive (No Overflow)
        a = 8'sd5; b = 8'sd10; 
        #10;
        
        // 2. Negative * Positive (No Overflow)
        a = -8'sd5; b = 8'sd10; 
        #10;
        
        // 3. Negative * Negative (No Overflow)
        a = -8'sd5; b = -8'sd10; 
        #10;
        
        // 4. Multiply by Zero
        a = 8'sd0; b = 8'sd127; 
        #10;
        
        // 5. Positive Overflow (64 * 3 = 192, which is > 127)
        a = 8'sd64; b = 8'sd3; 
        #10;
        
        // 6. Negative Overflow (-64 * 3 = -192, which is < -128)
        a = -8'sd64; b = 8'sd3; 
        #10;
        
        // 7. Special Case: Most Negative Number * -1 (128 > 127 -> Overflow)
        a = -8'sd128; b = -8'sd1; 
        #10;
        
        // 8. Max Positive * Max Positive (Overflow)
        a = 8'sd127; b = 8'sd127; 
        #10;

        // End simulation
        $finish;
    end
    
endmodule