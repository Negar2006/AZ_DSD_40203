`timescale 1ns/1ps

module Tester();
    reg clk;
    reg rstN;
    
    wire [4:0] pc;
    wire [31:0] instruction;
    wire [2:0] opcode;
    
    wire signed [15:0] r1_real, r1_imag;
    wire signed [15:0] r2_real, r2_imag;
    wire signed [15:0] r3_real, r3_imag;
    wire signed [15:0] r4_real, r4_imag;
    wire signed [15:0] r5_real, r5_imag;
    wire signed [15:0] r6_real, r6_imag;
    wire signed [15:0] r7_real, r7_imag;
    wire signed [15:0] r8_real, r8_imag;
    wire signed [15:0] r9_real, r9_imag;
    
    wire halted;
    wire [2:0] state;
    
    wire alu_valid, alu_overflow, alu_zero, alu_neg_real, alu_neg_imag;
    wire write_enable;
    wire [4:0] write_addr;
    wire signed [15:0] write_real, write_imag;

    ComplexComputer uut (
        .clk(clk), .rstN(rstN), .pc_out(pc), .instruction_out(instruction), .opcode_out(opcode),
        .r1_real(r1_real), .r1_imag(r1_imag), .r2_real(r2_real), .r2_imag(r2_imag),
        .r3_real(r3_real), .r3_imag(r3_imag), .r4_real(r4_real), .r4_imag(r4_imag),
        .r5_real(r5_real), .r5_imag(r5_imag), .r6_real(r6_real), .r6_imag(r6_imag),
        .r7_real(r7_real), .r7_imag(r7_imag), .r8_real(r8_real), .r8_imag(r8_imag),
        .r9_real(r9_real), .r9_imag(r9_imag),
        .halted(halted), .state_out(state),
        .alu_valid_out(alu_valid), .alu_overflow_out(alu_overflow), .alu_zero_out(alu_zero),
        .alu_neg_real_out(alu_neg_real), .alu_neg_imag_out(alu_neg_imag),
        .write_enable_out(write_enable), .write_addr_out(write_addr),
        .write_real_out(write_real), .write_imag_out(write_imag)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rstN = 1'b0;
        #20;
        rstN = 1'b1;
        
        #1500;
        
        $display("\n--- Final Register Values ---");
        $display("R3 (SUB)  = %0d + (%0d)i", r3_real, r3_imag);
        $display("R4 (ADD)  = %0d + (%0d)i", r4_real, r4_imag);
        $display("R5 (MAG2) = %0d + (%0d)i", r5_real, r5_imag);
        $display("R8 (CONJ) = %0d + (%0d)i", r8_real, r8_imag);
        $display("R9 (MUL)  = %0d + (%0d)i", r9_real, r9_imag);
        $stop;
    end

    initial begin
        $monitor(
            "t=%0t | st=%0d | pc=%0d | op=%0d | vld=%b | ovf=%b z=%b nr=%b ni=%b | wr=%b addr=%0d data=(%0d,%0d) |R1=(%0d,%0d) R2=(%0d,%0d) R3=(%0d,%0d) R4=(%0d,%0d) R5=(%0d,%0d) R6=(%0d,%0d) R7=(%0d,%0d) R8=(%0d,%0d) R9=(%0d,%0d) | halted=%b",
            $time, state, pc, opcode,
            alu_valid, alu_overflow, alu_zero, alu_neg_real, alu_neg_imag,
            write_enable, write_addr, write_real, write_imag,
				r1_real, r1_imag, r2_real, r2_imag,
				r3_real, r3_imag, r4_real, r4_imag,
				r5_real, r5_imag, r6_real, r6_imag,
				r7_real, r7_imag, r8_real, r8_imag,
            r9_real, r9_imag, halted
        );
    end
endmodule
