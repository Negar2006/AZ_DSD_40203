library verilog;
use verilog.vl_types.all;
entity tb_Conjugate_Complex is
    generic(
        DATA_WIDTH      : integer := 8
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of DATA_WIDTH : constant is 1;
end tb_Conjugate_Complex;
