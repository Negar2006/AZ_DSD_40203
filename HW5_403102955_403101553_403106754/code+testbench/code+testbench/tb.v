module tb;
    reg signed [3:0] a, b;
    reg reset, clk;
    wire signed [7:0] result;
    wire done;

    Booth_MUL booth_multiplier(
        .multiplicand(a),
        .multiplier(b),
        .clk(clk),
        .rst(reset),
        .done(done),
        .result(result)
    );

    initial begin
        clk = 1;
        reset = 1; 
    end

    always begin
        #20 clk = ~clk;
    end

    initial begin
        #40;
        a = -4;
        b = -6;
        
        reset = 0;
        #40 reset = 1; 

        wait(done);        
        #10; 

        $display("a = %d, b = %d, result = %d", a, b, result); 

        #40;
        a = 7;
        b = 5;
        
        reset = 0;
        #40 reset = 1;

        wait(done);
        #10;

        $display("a = %d, b = %d, result = %d", a, b, result); // باید 35 باشد

        $stop; 
    end

endmodule
