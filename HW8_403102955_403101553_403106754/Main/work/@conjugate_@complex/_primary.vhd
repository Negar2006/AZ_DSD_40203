library verilog;
use verilog.vl_types.all;
entity Conjugate_Complex is
    generic(
        DATA_WIDTH      : integer := 16
    );
    port(
        A_real          : in     vl_logic_vector;
        A_imag          : in     vl_logic_vector;
        result_real     : out    vl_logic_vector;
        result_imag     : out    vl_logic_vector;
        overflow_imag   : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of DATA_WIDTH : constant is 1;
end Conjugate_Complex;
