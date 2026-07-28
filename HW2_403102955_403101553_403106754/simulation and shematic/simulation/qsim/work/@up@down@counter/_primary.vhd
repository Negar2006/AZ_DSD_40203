library verilog;
use verilog.vl_types.all;
entity UpDownCounter is
    port(
        Q               : out    vl_logic_vector(3 downto 0);
        U               : in     vl_logic;
        Clk             : in     vl_logic;
        Clr             : in     vl_logic;
        Enable          : in     vl_logic
    );
end UpDownCounter;
