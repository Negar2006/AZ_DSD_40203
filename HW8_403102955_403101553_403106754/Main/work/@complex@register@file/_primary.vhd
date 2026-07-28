library verilog;
use verilog.vl_types.all;
entity ComplexRegisterFile is
    generic(
        WIDTH           : integer := 16
    );
    port(
        clk             : in     vl_logic;
        rstN            : in     vl_logic;
        read_addr1      : in     vl_logic_vector(4 downto 0);
        read_real1      : out    vl_logic_vector;
        read_imag1      : out    vl_logic_vector;
        read_addr2      : in     vl_logic_vector(4 downto 0);
        read_real2      : out    vl_logic_vector;
        read_imag2      : out    vl_logic_vector;
        write_enable    : in     vl_logic;
        write_addr      : in     vl_logic_vector(4 downto 0);
        write_real      : in     vl_logic_vector;
        write_imag      : in     vl_logic_vector;
        r1_real         : out    vl_logic_vector;
        r1_imag         : out    vl_logic_vector;
        r2_real         : out    vl_logic_vector;
        r2_imag         : out    vl_logic_vector;
        r3_real         : out    vl_logic_vector;
        r3_imag         : out    vl_logic_vector;
        r4_real         : out    vl_logic_vector;
        r4_imag         : out    vl_logic_vector;
        r5_real         : out    vl_logic_vector;
        r5_imag         : out    vl_logic_vector;
        r6_real         : out    vl_logic_vector;
        r6_imag         : out    vl_logic_vector;
        r7_real         : out    vl_logic_vector;
        r7_imag         : out    vl_logic_vector;
        r8_real         : out    vl_logic_vector;
        r8_imag         : out    vl_logic_vector;
        r9_real         : out    vl_logic_vector;
        r9_imag         : out    vl_logic_vector
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of WIDTH : constant is 1;
end ComplexRegisterFile;
