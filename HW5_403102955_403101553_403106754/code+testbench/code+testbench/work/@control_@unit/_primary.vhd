library verilog;
use verilog.vl_types.all;
entity Control_Unit is
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        done            : out    vl_logic;
        op              : out    vl_logic;
        shift_a         : out    vl_logic_vector(2 downto 0);
        shift_b         : out    vl_logic_vector(2 downto 0);
        B_current       : in     vl_logic_vector(3 downto 0)
    );
end Control_Unit;
