library verilog;
use verilog.vl_types.all;
entity ComplexALU is
    generic(
        IN_WIDTH        : integer := 8;
        OUT_WIDTH       : integer := 16
    );
    port(
        clk             : in     vl_logic;
        rstN            : in     vl_logic;
        start           : in     vl_logic;
        opcode          : in     vl_logic_vector(2 downto 0);
        real_a          : in     vl_logic_vector;
        imag_a          : in     vl_logic_vector;
        real_b          : in     vl_logic_vector;
        imag_b          : in     vl_logic_vector;
        real_result     : out    vl_logic_vector;
        imag_result     : out    vl_logic_vector;
        valid           : out    vl_logic;
        overflow        : out    vl_logic;
        zero            : out    vl_logic;
        negative_real   : out    vl_logic;
        negative_imag   : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of IN_WIDTH : constant is 1;
    attribute mti_svvh_generic_type of OUT_WIDTH : constant is 1;
end ComplexALU;
