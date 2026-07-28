library verilog;
use verilog.vl_types.all;
entity SignedAddSub is
    generic(
        WIDTH           : integer := 16
    );
    port(
        a               : in     vl_logic_vector;
        b               : in     vl_logic_vector;
        op              : in     vl_logic;
        result          : out    vl_logic_vector;
        overflow        : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of WIDTH : constant is 1;
end SignedAddSub;
