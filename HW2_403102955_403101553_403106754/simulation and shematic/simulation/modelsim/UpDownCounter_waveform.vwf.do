vlog -work work C:/altera/13.0sp1/simulation/modelsim/UpDownCounter_waveform.vwf.vt
vsim -novopt -c -t 1ps -L cycloneiv_ver -L altera_ver -L altera_mf_ver -L 220model_ver -L sgate work.Final_vlg_vec_tst
onerror {resume}
add wave {Final_vlg_vec_tst/i1/Clk}
add wave {Final_vlg_vec_tst/i1/Clr}
add wave {Final_vlg_vec_tst/i1/Enable}
add wave {Final_vlg_vec_tst/i1/Q}
add wave {Final_vlg_vec_tst/i1/Q[3]}
add wave {Final_vlg_vec_tst/i1/Q[2]}
add wave {Final_vlg_vec_tst/i1/Q[1]}
add wave {Final_vlg_vec_tst/i1/Q[0]}
add wave {Final_vlg_vec_tst/i1/U}
run -all
