library verilog;
use verilog.vl_types.all;
entity UpDownCounter_vlg_sample_tst is
    port(
        Clk             : in     vl_logic;
        Clr             : in     vl_logic;
        Enable          : in     vl_logic;
        U               : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end UpDownCounter_vlg_sample_tst;
