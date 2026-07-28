`timescale 1ns / 1ps

module ComplexComputer (
    input  wire clk,
    input  wire rstN,
    
    output wire [4:0]  pc_out,
    output wire [31:0] instruction_out,
    output wire [2:0]  opcode_out,
    
    output wire signed [15:0] r1_real, output wire signed [15:0] r1_imag,
    output wire signed [15:0] r2_real, output wire signed [15:0] r2_imag,
    output wire signed [15:0] r3_real, output wire signed [15:0] r3_imag,
    output wire signed [15:0] r4_real, output wire signed [15:0] r4_imag,
    output wire signed [15:0] r5_real, output wire signed [15:0] r5_imag,
    output wire signed [15:0] r6_real, output wire signed [15:0] r6_imag,
    output wire signed [15:0] r7_real, output wire signed [15:0] r7_imag,
    output wire signed [15:0] r8_real, output wire signed [15:0] r8_imag,
    output wire signed [15:0] r9_real, output wire signed [15:0] r9_imag,
    
    output wire halted,
    output wire [2:0]  state_out,
    output wire alu_valid_out,
    output wire alu_overflow_out,
    output wire alu_zero_out,
    output wire alu_neg_real_out,
    output wire alu_neg_imag_out,
    output wire write_enable_out,
    output wire [4:0]  write_addr_out,
    output wire signed [15:0] write_real_out,
    output wire signed [15:0] write_imag_out
);

    localparam OP_NOP  = 3'b101;
    localparam OP_HALT = 3'b111;

    localparam S_FETCH = 3'd0;
    localparam S_DECODE = 3'd1;
    localparam S_EXEC_START = 3'd2;
    localparam S_EXEC_WAIT = 3'd3;
    localparam S_WRITEBACK = 3'd4;
    localparam S_HALT = 3'd5;

    reg [2:0]  state;
    reg [4:0]  pc;
    reg [31:0] current_instruction;

    wire [31:0] fetched_instruction;

    reg [2:0] opcode;
    reg [4:0] dest;
    reg [4:0] src1;
    reg [4:0] src2;

    wire signed [15:0] read_real1, read_imag1;
    wire signed [15:0] read_real2, read_imag2;

    reg signed [7:0] operand_real1, operand_imag1;
    reg signed [7:0] operand_real2, operand_imag2;

    reg write_enable;
    reg [4:0] write_addr;
    reg signed [15:0] write_real, write_imag;

    reg  alu_start;
    wire alu_valid, alu_overflow, alu_zero, alu_neg_real, alu_neg_imag;
    wire signed [15:0] alu_real_result, alu_imag_result;

    assign pc_out = pc;
    assign instruction_out = current_instruction;
    assign opcode_out = opcode;
    assign halted = (state == S_HALT);
    assign state_out = state;
    assign alu_valid_out = alu_valid;
    assign alu_overflow_out = alu_overflow;
    assign alu_zero_out = alu_zero;
    assign alu_neg_real_out = alu_neg_real;
    assign alu_neg_imag_out = alu_neg_imag;
    assign write_enable_out = write_enable;
    assign write_addr_out = write_addr;
    assign write_real_out = write_real;
    assign write_imag_out = write_imag;

    InstructionMemory instruction_memory (
        .address(pc),
        .instruction(fetched_instruction)
    );

    ComplexRegisterFile #(.WIDTH(16)) register_file (
        .clk(clk),
        .rstN(rstN),
        .read_addr1(src1), .read_real1(read_real1), .read_imag1(read_imag1),
        .read_addr2(src2), .read_real2(read_real2), .read_imag2(read_imag2),
        .write_enable(write_enable), .write_addr(write_addr),
        .write_real(write_real), .write_imag(write_imag),
        
        .r1_real(r1_real), .r1_imag(r1_imag),
        .r2_real(r2_real), .r2_imag(r2_imag),
        .r3_real(r3_real), .r3_imag(r3_imag),
        .r4_real(r4_real), .r4_imag(r4_imag),
        .r5_real(r5_real), .r5_imag(r5_imag),
        .r6_real(r6_real), .r6_imag(r6_imag),
        .r7_real(r7_real), .r7_imag(r7_imag),
        .r8_real(r8_real), .r8_imag(r8_imag),
        .r9_real(r9_real), .r9_imag(r9_imag)
    );

    ComplexALU #(.IN_WIDTH(8), .OUT_WIDTH(16)) alu (
        .clk(clk), .rstN(rstN), .start(alu_start), .opcode(opcode),
        .real_a(operand_real1), .imag_a(operand_imag1),
        .real_b(operand_real2), .imag_b(operand_imag2),
        .real_result(alu_real_result), .imag_result(alu_imag_result),
        .valid(alu_valid), .overflow(alu_overflow), .zero(alu_zero),
        .negative_real(alu_neg_real), .negative_imag(alu_neg_imag)
    );

    always @(posedge clk or negedge rstN) begin
        if (~rstN) begin
            state <= S_FETCH;
            pc <= 5'd0;
            current_instruction <= 32'd0;
            
            opcode <= OP_NOP; dest <= 5'd0; src1 <= 5'd0; src2 <= 5'd0;
            
            operand_real1 <= 8'sd0; operand_imag1 <= 8'sd0;
            operand_real2 <= 8'sd0; operand_imag2 <= 8'sd0;
            
            write_enable <= 1'b0; write_addr <= 5'd0;
            write_real <= 16'sd0; write_imag <= 16'sd0;
            alu_start <= 1'b0;
        end
        else begin
            write_enable <= 1'b0;
            alu_start <= 1'b0;

            case (state)
                S_FETCH: begin
                    current_instruction <= fetched_instruction;
                    state <= S_DECODE;
                end

                S_DECODE: begin
                    opcode <= current_instruction[31:29];
                    dest <= current_instruction[28:24];
                    src1 <= current_instruction[23:19];
                    src2 <= current_instruction[18:14];

                    if (current_instruction[31:29] == OP_HALT) begin
                        state <= S_HALT;
                    end
                    else if (current_instruction[31:29] == OP_NOP) begin
                        pc <= pc + 5'd1;
                        state <= S_FETCH;
                    end
                    else begin
                        state <= S_EXEC_START;
                    end
                end

                S_EXEC_START: begin
                    operand_real1 <= read_real1[7:0]; operand_imag1 <= read_imag1[7:0];
                    operand_real2 <= read_real2[7:0]; operand_imag2 <= read_imag2[7:0];

                    alu_start <= 1'b1;
                    state <= S_EXEC_WAIT;
                end

                S_EXEC_WAIT: begin
                    if (alu_valid) state <= S_WRITEBACK;
                end

                S_WRITEBACK: begin
                    write_enable <= 1'b1;
                    write_addr   <= dest;
                    write_real   <= alu_real_result;
                    write_imag   <= alu_imag_result;

                    pc <= pc + 5'd1;
                    state <= S_FETCH;
                end

                S_HALT: state <= S_HALT;
                default: state <= S_FETCH;
            endcase
        end
    end

endmodule
