module incubator (
    input clk,
    input rst_n,
    input signed [7:0] temp,
    
    output reg heater_en,
    output reg cooler_en,
    output reg [3:0] fan_rps,
    output wire Sensor_Error
);

    localparam IDLE   = 2'd0;
    localparam HEATER = 2'd1;
    localparam COOLER = 2'd2;

    localparam FAN_LOW  = 2'd0;
    localparam FAN_MED  = 2'd1;
    localparam FAN_HIGH = 2'd2;

    reg [1:0] main_state;
    reg [1:0] fan_state;

    assign Sensor_Error = (temp < -8'sd10) || (temp > 8'sd60);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            main_state <= IDLE;
            fan_state  <= FAN_LOW;
            heater_en  <= 0;
            cooler_en  <= 0;
            fan_rps    <= 4'd0;
        end 
        else if (Sensor_Error) begin
            main_state <= IDLE;
            fan_state  <= FAN_LOW;
            heater_en  <= 0;
            cooler_en  <= 0;
            fan_rps    <= 4'd0;
        end 
        else begin
            case (main_state)
                IDLE: begin
                    heater_en <= 0; 
                    cooler_en <= 0; 
                    fan_rps   <= 4'd0;
                    if (temp < 8'sd15)       
                        main_state <= HEATER;
                    else if (temp > 8'sd35)  
                        main_state <= COOLER;
                end
                
                HEATER: begin
                    heater_en <= 1; 
                    cooler_en <= 0; 
                    fan_rps   <= 4'd0;
                    if (temp >= 8'sd30)      
                        main_state <= IDLE;
                end
                
                COOLER: begin
                    heater_en <= 0; 
                    cooler_en <= 1;
                    
                    case (fan_state)
                        FAN_LOW: begin
                            fan_rps <= 4'd4;
                            if (temp > 8'sd40) fan_state <= FAN_MED;
                        end
                        FAN_MED: begin
                            fan_rps <= 4'd6;
                            if (temp > 8'sd45) fan_state <= FAN_HIGH;
                            else if (temp <= 8'sd35) fan_state <= FAN_LOW;
                        end
                        FAN_HIGH: begin
                            fan_rps <= 4'd8;
                            if (temp <= 8'sd40) fan_state <= FAN_MED;
                        end
                    endcase
                    
                    if (temp <= 8'sd25) begin
                        main_state <= IDLE;
                        fan_state  <= FAN_LOW;
                    end
                end
            endcase
        end
    end
endmodule
