library verilog;
use verilog.vl_types.all;
entity Final_vlg_sample_tst is
    port(
        Clear           : in     vl_logic;
        Clock           : in     vl_logic;
        Ent             : in     vl_logic;
        \IN\            : in     vl_logic;
        \OUT\           : in     vl_logic;
        T               : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end Final_vlg_sample_tst;
