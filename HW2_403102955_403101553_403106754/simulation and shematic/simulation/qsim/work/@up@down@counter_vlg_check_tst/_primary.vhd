library verilog;
use verilog.vl_types.all;
entity UpDownCounter_vlg_check_tst is
    port(
        Q               : in     vl_logic_vector(3 downto 0);
        sampler_rx      : in     vl_logic
    );
end UpDownCounter_vlg_check_tst;
