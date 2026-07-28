`timescale 1ns / 1ps

module ComplexALU #(
    parameter IN_WIDTH = 8,
    parameter OUT_WIDTH = 16
)(
    input wire clk,
    input wire rstN,
    input wire start,
    input wire [2:0] opcode,

    input wire signed [IN_WIDTH-1:0] real_a,
    input wire signed [IN_WIDTH-1:0] imag_a,
    input wire signed [IN_WIDTH-1:0] real_b,
    input wire signed [IN_WIDTH-1:0] imag_b,

    output reg signed [OUT_WIDTH-1:0] real_result,
    output reg signed [OUT_WIDTH-1:0] imag_result,
    
    output reg valid,
    output reg overflow,
    output reg zero,
    output reg negative_real,
    output reg negative_imag
);

    localparam OP_CADD = 3'b000;
    localparam OP_CSUB = 3'b001;
    localparam OP_CMUL = 3'b010;
    localparam OP_CONJ = 3'b011;
    localparam OP_MAG2 = 3'b100;
    localparam OP_NOP  = 3'b101;

    localparam S_IDLE         = 4'd0;
    localparam S_ADD_REAL     = 4'd1;
    localparam S_ADD_IMAG     = 4'd2;
    localparam S_MUL_AC       = 4'd3;
    localparam S_MUL_BD       = 4'd4;
    localparam S_MUL_AD       = 4'd5;
    localparam S_MUL_BC       = 4'd6;
    localparam S_MUL_REAL     = 4'd7;
    localparam S_MUL_IMAG     = 4'd8;
    localparam S_MAG_A2       = 4'd9;
    localparam S_MAG_B2       = 4'd10;
    localparam S_MAG_SUM      = 4'd11;
    localparam S_CONJ_EXEC    = 4'd12;
    localparam S_DONE         = 4'd13;

    reg [3:0] state;
    reg [2:0] saved_opcode;
    reg overflow_reg;

    reg signed [OUT_WIDTH-1:0] ac, bd, ad, bc;
    reg signed [OUT_WIDTH-1:0] a2, b2;

    reg signed [OUT_WIDTH-1:0] add_a;
    reg signed [OUT_WIDTH-1:0] add_b;
    reg add_op;
    wire signed [OUT_WIDTH-1:0] add_result;
    wire add_overflow;

    reg signed [IN_WIDTH-1:0] mul_a;
    reg signed [IN_WIDTH-1:0] mul_b;
    wire signed [(2*IN_WIDTH)-1:0] mul_result;
    wire mul_overflow;
    
    wire signed [OUT_WIDTH-1:0] conj_real_out;
    wire signed [OUT_WIDTH-1:0] conj_imag_out;
    wire conj_overflow;

    wire signed [OUT_WIDTH-1:0] ext_real_a = {{(OUT_WIDTH-IN_WIDTH){real_a[IN_WIDTH-1]}}, real_a};
    wire signed [OUT_WIDTH-1:0] ext_imag_a = {{(OUT_WIDTH-IN_WIDTH){imag_a[IN_WIDTH-1]}}, imag_a};
    wire signed [OUT_WIDTH-1:0] ext_real_b = {{(OUT_WIDTH-IN_WIDTH){real_b[IN_WIDTH-1]}}, real_b};
    wire signed [OUT_WIDTH-1:0] ext_imag_b = {{(OUT_WIDTH-IN_WIDTH){imag_b[IN_WIDTH-1]}}, imag_b};


    SignedAddSub #(.WIDTH(OUT_WIDTH)) addsub_unit (
        .a(add_a),
        .b(add_b),
        .op(add_op),
        .result(add_result),
        .overflow(add_overflow)
    );

    SignedMultiplier #(.WIDTH(IN_WIDTH)) multiplier_unit (
        .a(mul_a),
        .b(mul_b),
        .product(mul_result),
        .overflow(mul_overflow)
    );

    Conjugate_Complex #(.DATA_WIDTH(OUT_WIDTH)) conj_unit (
        .A_real(ext_real_a),
        .A_imag(ext_imag_a),
        .result_real(conj_real_out),
        .result_imag(conj_imag_out),
        .overflow_imag(conj_overflow)
    );

    always @(*) begin
        add_a = {OUT_WIDTH{1'b0}}; 
        add_b = {OUT_WIDTH{1'b0}}; 
        add_op = 1'b0;
        mul_a = {IN_WIDTH{1'b0}};  
        mul_b = {IN_WIDTH{1'b0}};

        case (state)
            S_ADD_REAL: begin
                add_a = ext_real_a; add_b = ext_real_b; add_op = (saved_opcode == OP_CSUB);
            end
            S_ADD_IMAG: begin
                add_a = ext_imag_a; add_b = ext_imag_b; add_op = (saved_opcode == OP_CSUB);
            end
            S_MUL_AC: begin mul_a = real_a; mul_b = real_b; end
            S_MUL_BD: begin mul_a = imag_a; mul_b = imag_b; end
            S_MUL_AD: begin mul_a = real_a; mul_b = imag_b; end
            S_MUL_BC: begin mul_a = imag_a; mul_b = real_b; end
            S_MUL_REAL: begin add_a = ac; add_b = bd; add_op = 1'b1; end
            S_MUL_IMAG: begin add_a = ad; add_b = bc; add_op = 1'b0; end
            S_MAG_A2: begin mul_a = real_a; mul_b = real_a; end
            S_MAG_B2: begin mul_a = imag_a; mul_b = imag_a; end
            S_MAG_SUM: begin add_a = a2; add_b = b2; add_op = 1'b0; end
            default: ;
        endcase
    end

    always @(posedge clk or negedge rstN) begin
        if (~rstN) begin
            state <= S_IDLE;
            saved_opcode <= 3'd0;
            
            real_result <= {OUT_WIDTH{1'b0}};
            imag_result <= {OUT_WIDTH{1'b0}};
            ac <= {OUT_WIDTH{1'b0}}; bd <= {OUT_WIDTH{1'b0}};
            ad <= {OUT_WIDTH{1'b0}}; bc <= {OUT_WIDTH{1'b0}};
            a2 <= {OUT_WIDTH{1'b0}}; b2 <= {OUT_WIDTH{1'b0}};
            
            valid <= 1'b0;
            overflow <= 1'b0; zero <= 1'b0;
            negative_real <= 1'b0; negative_imag <= 1'b0;
            overflow_reg <= 1'b0;
        end
        else begin
            valid <= 1'b0; 

            case (state)
                S_IDLE: begin
                    overflow_reg <= 1'b0;
                    if (start) begin
                        saved_opcode <= opcode;
                        case (opcode)
                            OP_CADD, OP_CSUB: state <= S_ADD_REAL;
                            OP_CMUL:          state <= S_MUL_AC;
                            OP_CONJ:          state <= S_CONJ_EXEC;
                            OP_MAG2:          state <= S_MAG_A2;
                            OP_NOP:           state <= S_DONE;
                            default:          state <= S_DONE;
                        endcase
                    end
                end

                S_ADD_REAL: begin
                    real_result <= add_result;
                    overflow_reg <= overflow_reg | add_overflow;
                    state <= S_ADD_IMAG;
                end
                S_ADD_IMAG: begin
                    imag_result <= add_result;
                    overflow_reg <= overflow_reg | add_overflow;
                    state <= S_DONE;
                end

                S_MUL_AC: begin
                    // Zero padding / sign extension handling for output of multiplier
                    // Assumes OUT_WIDTH >= 2*IN_WIDTH
                    ac <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MUL_BD;
                end
                S_MUL_BD: begin
                    bd <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MUL_AD;
                end
                S_MUL_AD: begin
                    ad <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MUL_BC;
                end
                S_MUL_BC: begin
                    bc <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MUL_REAL;
                end
                S_MUL_REAL: begin
                    real_result <= add_result;
                    overflow_reg <= overflow_reg | add_overflow;
                    state <= S_MUL_IMAG;
                end
                S_MUL_IMAG: begin
                    imag_result <= add_result;
                    overflow_reg <= overflow_reg | add_overflow;
                    state <= S_DONE;
                end

                S_MAG_A2: begin
                    a2 <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MAG_B2;
                end
                S_MAG_B2: begin
                    b2 <= {{(OUT_WIDTH - 2*IN_WIDTH){mul_result[2*IN_WIDTH-1]}}, mul_result};
                    overflow_reg <= overflow_reg | mul_overflow;
                    state <= S_MAG_SUM;
                end
                S_MAG_SUM: begin
                    real_result <= add_result;
                    imag_result <= {OUT_WIDTH{1'b0}}; 
                    overflow_reg <= overflow_reg | add_overflow;
                    state <= S_DONE;
                end

                S_CONJ_EXEC: begin
                    real_result <= conj_real_out;
                    imag_result <= conj_imag_out;
                    overflow_reg <= conj_overflow;
                    state <= S_DONE;
                end

                S_DONE: begin
                    valid <= 1'b1;
                    if (saved_opcode != OP_NOP) begin
                        overflow <= overflow_reg;
                        zero <= (real_result == {OUT_WIDTH{1'b0}}) && (imag_result == {OUT_WIDTH{1'b0}});
                        
                        // Parametric MSB Check
                        negative_real <= real_result[OUT_WIDTH-1]; 
                        negative_imag <= imag_result[OUT_WIDTH-1];
                    end
                    state <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end
endmodule