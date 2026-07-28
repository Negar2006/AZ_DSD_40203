module Control_Unit (
    input clk,
    input rst,
    output done,          
    output op,            
    output [2:0] shift_a, 
    output [2:0] shift_b, 
    input [3:0] B_current
);
    reg [2:0] shifted;
    reg start;

    wire [1:0] first_one;
    wire [1:0] first_zero;

    assign first_one = {~(B_current[1] | B_current[0]), ~B_current[0] & (B_current[1] | ~B_current[2])};
    assign first_zero = {B_current[1] & B_current[0] & (~(B_current[3] & B_current[2])), B_current[0] & (~B_current[1] | B_current[2])};
    
    assign op = start ? 0 : B_current[0];
    assign shift_b = op ? {1'b0, first_zero} : {1'b0, first_one};
    assign shift_a = shifted + shift_b;
    assign done = (shifted + shift_b >= 4);

    always @(posedge clk, negedge rst) begin
        if (~rst) begin 
            shifted <= 0;
            start <= 1;
        end
        else begin
            shifted <= shifted + shift_b;
            start <= 0;
        end
    end

endmodule
