`timescale 1ns/1ps

module incubator_tb;
    reg clk;
    reg rst_n;
    reg signed [7:0] temp;
    
    wire heater_en;
    wire cooler_en;
    wire [3:0] fan_rps;
    wire Sensor_Error;

    incubator uut (
        .clk(clk), .rst_n(rst_n), .temp(temp),
        .heater_en(heater_en), .cooler_en(cooler_en),
        .fan_rps(fan_rps), .Sensor_Error(Sensor_Error)
    );

    always #5 clk = ~clk;

    always begin
        #50;
        if (!Sensor_Error) begin
            if (heater_en) begin
                temp = temp + 8'sd1;
            end else if (cooler_en) begin
                if (fan_rps == 4'd4)      temp = temp - 8'sd2;
                else if (fan_rps == 4'd6) temp = temp - 8'sd3;
                else if (fan_rps == 4'd8) temp = temp - 8'sd4;
            end
        end
    end

    initial begin
        $monitor("Time = %0t | Temp = %0d | Heater = %b | Cooler = %b | Fan RPS = %0d | Error = %b", 
                 $time, temp, heater_en, cooler_en, fan_rps, Sensor_Error);

        clk = 0;
        rst_n = 0;
        temp = 8'sd10; 
        
        #15 rst_n = 1;
        
        wait(temp == 8'sd30);
        #50;
        
        temp = 8'sd55;
        wait(temp == 8'sd25);
        #50;

        temp = 8'sd70; 
        #50;
        
        $display("Simulation Finished!");
        $stop;
    end
endmodule
