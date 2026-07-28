library verilog;
use verilog.vl_types.all;
entity Final is
    port(
        Close           : out    vl_logic;
        Q               : out    vl_logic_vector(3 downto 0);
        \IN\            : in     vl_logic;
        Clock           : in     vl_logic;
        Clear           : in     vl_logic;
        \OUT\           : in     vl_logic;
        \Open\          : out    vl_logic;
        T               : in     vl_logic;
        Ent             : in     vl_logic
    );
end Final;
