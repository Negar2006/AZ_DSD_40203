library verilog;
use verilog.vl_types.all;
entity Final_vlg_check_tst is
    port(
        Close           : in     vl_logic;
        \Open\          : in     vl_logic;
        Q               : in     vl_logic_vector(3 downto 0);
        sampler_rx      : in     vl_logic
    );
end Final_vlg_check_tst;
