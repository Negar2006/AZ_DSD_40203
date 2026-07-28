`timescale 1ns / 1ps

module ComplexRegisterFile #(
    parameter WIDTH = 16
)(
    input  wire clk,
    input  wire rstN,
    
    input  wire [4:0] read_addr1,
    output wire signed [WIDTH-1:0] read_real1,
    output wire signed [WIDTH-1:0] read_imag1,
    
    input  wire [4:0] read_addr2,
    output wire signed [WIDTH-1:0] read_real2,
    output wire signed [WIDTH-1:0] read_imag2,
    
    input  wire write_enable,
    input  wire [4:0] write_addr,
    input  wire signed [WIDTH-1:0] write_real,
    input  wire signed [WIDTH-1:0] write_imag,
    
    output wire signed [WIDTH-1:0] r1_real, output wire signed [WIDTH-1:0] r1_imag,
    output wire signed [WIDTH-1:0] r2_real, output wire signed [WIDTH-1:0] r2_imag,
    output wire signed [WIDTH-1:0] r3_real, output wire signed [WIDTH-1:0] r3_imag,
    output wire signed [WIDTH-1:0] r4_real, output wire signed [WIDTH-1:0] r4_imag,
    output wire signed [WIDTH-1:0] r5_real, output wire signed [WIDTH-1:0] r5_imag,
    output wire signed [WIDTH-1:0] r6_real, output wire signed [WIDTH-1:0] r6_imag,
    output wire signed [WIDTH-1:0] r7_real, output wire signed [WIDTH-1:0] r7_imag,
    output wire signed [WIDTH-1:0] r8_real, output wire signed [WIDTH-1:0] r8_imag,
    output wire signed [WIDTH-1:0] r9_real, output wire signed [WIDTH-1:0] r9_imag
);

    reg signed [WIDTH-1:0] real_regs [0:31];
    reg signed [WIDTH-1:0] imag_regs [0:31];

    integer i;

    assign read_real1 = real_regs[read_addr1];
    assign read_imag1 = imag_regs[read_addr1];
    assign read_real2 = real_regs[read_addr2];
    assign read_imag2 = imag_regs[read_addr2];

    assign r1_real = real_regs[1]; assign r1_imag = imag_regs[1];
    assign r2_real = real_regs[2]; assign r2_imag = imag_regs[2];
    assign r3_real = real_regs[3]; assign r3_imag = imag_regs[3];
    assign r4_real = real_regs[4]; assign r4_imag = imag_regs[4];
    assign r5_real = real_regs[5]; assign r5_imag = imag_regs[5];
    assign r6_real = real_regs[6]; assign r6_imag = imag_regs[6];
    assign r7_real = real_regs[7]; assign r7_imag = imag_regs[7];
    assign r8_real = real_regs[8]; assign r8_imag = imag_regs[8];
    assign r9_real = real_regs[9]; assign r9_imag = imag_regs[9];

    always @(posedge clk or negedge rstN) begin
        if (~rstN) begin
            for (i = 0; i < 32; i = i + 1) begin
                real_regs[i] <= {WIDTH{1'b0}};
                imag_regs[i] <= {WIDTH{1'b0}};
            end
            
            // Initializations
            real_regs[1] <= -128; imag_regs[1] <= -128;
            real_regs[2] <= -128; imag_regs[2] <= -128;
            real_regs[6] <= -10;  imag_regs[6] <= 5;
            real_regs[7] <= 2;    imag_regs[7] <= 1;
            
        end else begin
            if (write_enable) begin
                real_regs[write_addr] <= write_real;
                imag_regs[write_addr] <= write_imag;
            end
        end
    end

endmodule
