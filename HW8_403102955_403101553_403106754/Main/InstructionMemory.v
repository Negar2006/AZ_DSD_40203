`timescale 1ns / 1ps

module InstructionMemory(
    input  wire [4:0]  address,
    output wire [31:0] instruction
);

    localparam OP_CADD = 3'b000;
    localparam OP_CSUB = 3'b001;
    localparam OP_CMUL = 3'b010;
    localparam OP_CONJ = 3'b011;
    localparam OP_MAG2 = 3'b100;
    localparam OP_NOP  = 3'b101;
    localparam OP_HALT = 3'b111; 

    reg [31:0] memory [0:31];
    integer i;

    initial begin
        // Initialize memory with NOPs
        for (i = 0; i < 32; i = i + 1) begin
            memory[i] = {OP_NOP, 29'd0}; 
        end

        // Instruction format: {opcode[2:0], dest[4:0], src1[4:0], src2[4:0], 14'b0}
        
        // R3 = R1 - R2 -> Expected: 0 + 0i (Triggers ZERO flag)
        memory[0] = {OP_CSUB, 5'd3, 5'd1, 5'd2, 14'd0}; 
        
        // R4 = R1 + R6 -> Expected: -138 - 123i (Triggers NEG_REAL and NEG_IMAG flags)
        memory[1] = {OP_CADD, 5'd4, 5'd1, 5'd6, 14'd0}; 
        
        // R5 = |R1|^2 -> Expected: 32768 (Triggers OVERFLOW flag in 16-bit signed)
        memory[2] = {OP_MAG2, 5'd5, 5'd1, 5'd0, 14'd0}; 
        
        // R8 = CONJ(R6) -> Expected: -10 - 5i
        memory[3] = {OP_CONJ, 5'd8, 5'd6, 5'd0, 14'd0};
        
        // R9 = R6 * R7 -> (-10 + 5i) * (2 + 1i) -> Expected: -25 + 0i
        memory[4] = {OP_CMUL, 5'd9, 5'd6, 5'd7, 14'd0};

        memory[5] = {OP_HALT, 29'd0};
    end

    assign instruction = memory[address];

endmodule
