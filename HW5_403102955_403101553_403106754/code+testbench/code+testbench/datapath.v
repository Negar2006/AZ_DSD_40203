module Datapath (
    input clk,
    input rst,
    input done,
    input op,
    input [3:0] multiplier,
    input [3:0] multiplicand,
    input [2:0] shift_a,
    input [2:0] shift_b,
    output reg [7:0] result,
    output reg [3:0] B_current
);
    reg [7:0] A_current;
    
    always @(posedge clk, negedge rst) begin
        if (~rst) begin 
            A_current <= {{4{multiplicand[3]}}, multiplicand};
            B_current <= {{4{multiplier[3]}}, multiplier};
            result <= 0;
        end
        else if (~done) begin
            B_current <= B_current >> shift_b;

            result <= result + (op ? (A_current << shift_a) : -1 * (A_current << shift_a));
        end
    end

endmodule