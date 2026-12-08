`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.03.2025 12:37:08
// Design Name: 
// Module Name: tl_controller_with_vga
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Integrated Traffic Light Controller with VGA Display
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module tl_controller_with_vga(
    input wire clk,              
    input wire reset,
    input wire start, 
    output reg hsync,           
    output reg vsync,           
    output reg [3:0] vga_r,      
    output reg [3:0] vga_g,      
    output reg [3:0] vga_b       
);

    // Clock division for 25MHz display
    reg counter; 
    reg clk_25MHz;
    always @ (posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 0;
            clk_25MHz <= 0;
        end else begin
            if (counter == 1) begin
                counter <= 0;
                clk_25MHz <= ~clk_25MHz;
            end else begin
                counter <= counter + 1;
            end
        end
    end
    
    // FSM State Declaration
    localparam S0  = 4'b0000, S1  = 4'b0001, S2  = 4'b0010, S3  = 4'b0011, 
               S4  = 4'b0100, S5  = 4'b0101, S6  = 4'b0110, S7  = 4'b0111, 
               S8  = 4'b1000, S9  = 4'b1001, S10 = 4'b1010, S11 = 4'b1011;

    reg [3:0] current_state, next_state;
    
    // Traffic light signals
    reg [2:0] TL_N; // 3-bit output for North traffic light (RGB)
    reg [2:0] TL_E; // 3-bit output for East traffic light
    reg [2:0] TL_S; // 3-bit output for South traffic light
    reg [2:0] TL_W; // 3-bit output for West traffic light

    // Clock division for 1Hz clock (for state transitions)
    reg [25:0] div_counter;
    reg clk_1Hz;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            div_counter <= 0;
            clk_1Hz <= 0;
        end else if (div_counter == 49999999) begin
            div_counter <= 0;
            clk_1Hz <= ~clk_1Hz;
        end else begin
            div_counter <= div_counter + 1;
        end
    end

    // Timer signals
    reg [31:0] timer_counter;
    reg timer_done;
    reg [31:0] timer_limit;

    // Constants for timer lengths
    localparam LONG_TIME = 15;  // 15 seconds
    localparam SHORT_TIME = 5;  // 5 seconds

    // Timer logic
    always @(posedge clk_1Hz or posedge reset) begin
        if (reset) begin
            timer_counter <= 0;
            timer_done <= 0;
        end else begin
            if (timer_counter < timer_limit) begin
                timer_counter <= timer_counter + 1;
                timer_done <= 0;
            end else begin
                timer_counter <= 0;
                timer_done <= 1;
            end
        end
    end

    // FSM State Transition Logic
    always @(posedge clk_1Hz or posedge reset) begin
        if (reset) begin
            current_state <= S0;
            timer_limit <= LONG_TIME;
        end 
        else if (start) begin
            if (timer_done) begin
                current_state <= next_state;
                
                // Set appropriate timer limit for next state
                case (next_state)
                    S0, S3, S6, S9: timer_limit <= LONG_TIME;  // Green states - 15 seconds
                    S1, S4, S7, S10: timer_limit <= SHORT_TIME; // Yellow states - 5 seconds
                    S2, S5, S8, S11: timer_limit <= SHORT_TIME; // All red states - 5 seconds
                    default: timer_limit <= LONG_TIME;
                endcase
            end
        end
    end

    // State Transition Logic
    always @(*) begin
        case (current_state)
            S0:  next_state = S1;  // N Green -> N Yellow
            S1:  next_state = S2;  // N Yellow -> All Red
            S2:  next_state = S3;  // All Red -> E Green
            S3:  next_state = S4;  // E Green -> E Yellow
            S4:  next_state = S5;  // E Yellow -> All Red
            S5:  next_state = S6;  // All Red -> S Green
            S6:  next_state = S7;  // S Green -> S Yellow
            S7:  next_state = S8;  // S Yellow -> All Red
            S8:  next_state = S9;  // All Red -> W Green
            S9:  next_state = S10; // W Green -> W Yellow
            S10: next_state = S11; // W Yellow -> All Red
            S11: next_state = S0;  // All Red -> N Green
            default: next_state = S0;
        endcase
    end
    
    // Traffic light output logic
    always @(posedge clk_1Hz or posedge reset) begin
        if (reset || !start) begin
            TL_N <= 3'b001; // Default Red
            TL_E <= 3'b001;
            TL_S <= 3'b001;
            TL_W <= 3'b001;
        end else begin
            case (current_state)
                S0:  begin // N Green (15s)
                       TL_N <= 3'b100; // Green
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S1:  begin // N Yellow (5s)
                       TL_N <= 3'b010; // Yellow
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S2:  begin // All Red (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S3:  begin // E Green (15s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b100; // Green
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S4:  begin // E Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b010; // Yellow
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S5:  begin // All Red (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S6:  begin // S Green (15s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b100; // Green
                       TL_W <= 3'b001; // Red
                     end
                S7:  begin // S Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b010; // Yellow
                       TL_W <= 3'b001; // Red
                     end
                S8:  begin // All Red (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S9:  begin // W Green (15s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b100; // Green
                     end
                S10: begin // W Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b010; // Yellow
                     end
                S11: begin // All Red (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
            endcase
        end
    end

    // VGA DISPLAY LOGIC
    
    // VGA Parameters
    parameter h_visible_area = 640;
    parameter v_visible_area = 480;
    
    // Circle radius
    parameter radius = 12;       

    // Circle centers (original yellow circles)
    parameter circle1_x = 320; // circle top yellow
    parameter circle1_y = 145;  // circle top yellow
    parameter circle2_x = 415;  // circle right yellow
    parameter circle2_y = 240;  // circle right yellow
    parameter circle3_x = 320;  // circle bottom yellow
    parameter circle3_y = 335;  // circle bottom yellow
    parameter circle4_x = 225;  // circle left yellow
    parameter circle4_y = 240;  // circle left yellow

    // Circle centers (additional red and green)
    parameter circle1a_x = 280; // Circle top red center X
    parameter circle1a_y = 145; // Circle top red center X
    parameter circle1b_x = 360; // Circle top green center X
    parameter circle1b_y = 145; // Circle top green center X
    parameter circle2a_x = 415; // Circle right red center X
    parameter circle2a_y = 200; //  Circle right red center X
    parameter circle2b_x = 415; //  Circle right green center X
    parameter circle2b_y = 280; // Circle right green center X
    parameter circle3a_x = 280; // Circle bottom red center X
    parameter circle3a_y = 335; // Circle bottom red center X
    parameter circle3b_x = 360; // Circle bottom green center X
    parameter circle3b_y = 335; // Circle bottom green center X
    parameter circle4a_x = 225; // Circle left red center X
    parameter circle4a_y = 200; // Circle left red center Y
    parameter circle4b_x = 225; // Circle left green center X
    parameter circle4b_y = 280; // Circle left green center Y

    // VGA Counters
    reg [9:0] h_count = 0;
    reg [9:0] v_count = 0;
   
    reg signed [10:0] dx;
    reg signed [10:0] dy;
    reg [20:0] dist_squared;
    
    // Variables for light status - indicates which lights are active
    reg top_red, top_yellow, top_green;
    reg right_red, right_yellow, right_green;
    reg bottom_red, bottom_yellow, bottom_green;
    reg left_red, left_yellow, left_green;
    
    // Update light status based on FSM state
    always @* begin
        // Initialize all lights to off
        top_red = 0; top_yellow = 0; top_green = 0;
        right_red = 0; right_yellow = 0; right_green = 0;
        bottom_red = 0; bottom_yellow = 0; bottom_green = 0;
        left_red = 0; left_yellow = 0; left_green = 0;
        
        // Set light status based on TL_N, TL_E, TL_S, TL_W
        // North traffic light (top)
        if (TL_N[2]) top_green = 1;       // Green
        else if (TL_N[1]) top_yellow = 1; // Yellow
        else if (TL_N[0]) top_red = 1;    // Red
        
        // East traffic light (right)
        if (TL_E[2]) right_green = 1;       // Green
        else if (TL_E[1]) right_yellow = 1; // Yellow
        else if (TL_E[0]) right_red = 1;    // Red
        
        // South traffic light (bottom)
        if (TL_S[2]) bottom_green = 1;       // Green
        else if (TL_S[1]) bottom_yellow = 1; // Yellow
        else if (TL_S[0]) bottom_red = 1;    // Red
        
        // West traffic light (left)
        if (TL_W[2]) left_green = 1;       // Green
        else if (TL_W[1]) left_yellow = 1; // Yellow
        else if (TL_W[0]) left_red = 1;    // Red
    end

    // VGA display logic
    always @(posedge clk_25MHz or posedge reset) begin
        if (reset) begin
            h_count <= 0;
            v_count <= 0;
            hsync <= 1;
            vsync <= 1;
            vga_r <= 0;
            vga_g <= 0;
            vga_b <= 0;
        end else begin
            // VGA timing logic
            if (h_count == 799) begin
                h_count <= 0;
                if (v_count == 520)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end else begin
                h_count <= h_count + 1;
            end
       
            // Generate sync pulses
            hsync <= (h_count >= 656 && h_count < 752) ? 0 : 1;
            vsync <= (v_count > 489 && v_count <= 491) ? 0 : 1;
            
            // Default background
            if (((h_count >= 250) && (h_count <= 390) && (v_count > 0) && (v_count <= 479)) || 
                ((v_count >= 170) && (v_count <= 310) && (h_count > 0) && (h_count <= 639))) begin
                // Road area - black
                vga_r <= 0;
                vga_g <= 0;
                vga_b <= 0;
            end else begin
                // Background - white
                vga_r <= 4'b1111;
                vga_g <= 4'b1111;
                vga_b <= 4'b1111;
            end
            
            // Draw traffic light circles in the road area
            if (((h_count >= 250) && (h_count <= 390) && (v_count > 0) && (v_count <= 479)) || 
                ((v_count >= 170) && (v_count <= 310) && (h_count > 0) && (h_count <= 639))) begin
                
                // TOP TRAFFIC LIGHT (NORTH)
                
                // Top yellow circle
                dx = h_count - circle1_x;
                dy = v_count - circle1_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && top_yellow) begin
                    vga_r <= 4'b1111;  // Yellow color
                    vga_g <= 4'b1110;
                    vga_b <= 4'b0000;
                end
                
                // Top red circle
                dx = h_count - circle1a_x;
                dy = v_count - circle1a_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && top_red) begin
                    vga_r <= 4'b1111;  // Red color
                    vga_g <= 4'b0000;
                    vga_b <= 4'b0000;
                end
                
                // Top green circle
                dx = h_count - circle1b_x;
                dy = v_count - circle1b_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && top_green) begin
                    vga_r <= 4'b0000;  // Green color
                    vga_g <= 4'b1111;
                    vga_b <= 4'b0000;
                end
                
                // RIGHT TRAFFIC LIGHT (EAST)
                
                // Right yellow circle
                dx = h_count - circle2_x;
                dy = v_count - circle2_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && right_yellow) begin
                    vga_r <= 4'b1111;  // Yellow color
                    vga_g <= 4'b1110;
                    vga_b <= 4'b0000;
                end
                
                // Right red circle
                dx = h_count - circle2a_x;
                dy = v_count - circle2a_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && right_red) begin
                    vga_r <= 4'b1111;  // Red color
                    vga_g <= 4'b0000;
                    vga_b <= 4'b0000;
                end
                
                // Right green circle
                dx = h_count - circle2b_x;
                dy = v_count - circle2b_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && right_green) begin
                    vga_r <= 4'b0000;  // Green color
                    vga_g <= 4'b1111;
                    vga_b <= 4'b0000;
                end
                
                // BOTTOM TRAFFIC LIGHT (SOUTH)
                
                // Bottom yellow circle
                dx = h_count - circle3_x;
                dy = v_count - circle3_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && bottom_yellow) begin
                    vga_r <= 4'b1111;  // Yellow color
                    vga_g <= 4'b1110;
                    vga_b <= 4'b0000;
                end
                
                // Bottom red circle
                dx = h_count - circle3a_x;
                dy = v_count - circle3a_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && bottom_red) begin
                    vga_r <= 4'b1111;  // Red color
                    vga_g <= 4'b0000;
                    vga_b <= 4'b0000;
                end
                
                // Bottom green circle
                dx = h_count - circle3b_x;
                dy = v_count - circle3b_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && bottom_green) begin
                    vga_r <= 4'b0000;  // Green color
                    vga_g <= 4'b1111;
                    vga_b <= 4'b0000;
                end
                
                // LEFT TRAFFIC LIGHT (WEST)
                
                // Left yellow circle
                dx = h_count - circle4_x;
                dy = v_count - circle4_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && left_yellow) begin
                    vga_r <= 4'b1111;  // Yellow color
                    vga_g <= 4'b1110;
                    vga_b <= 4'b0000;
                end
                
                // Left red circle
                dx = h_count - circle4a_x;
                dy = v_count - circle4a_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && left_red) begin
                    vga_r <= 4'b1111;  // Red color
                    vga_g <= 4'b0000;
                    vga_b <= 4'b0000;
                end
                
                // Left green circle
                dx = h_count - circle4b_x;
                dy = v_count - circle4b_y;
                dist_squared = dx * dx + dy * dy;
                if (dist_squared <= radius * radius && left_green) begin
                    vga_r <= 4'b0000;  // Green color
                    vga_g <= 4'b1111;
                    vga_b <= 4'b0000;
                end
                
                // Draw circle outlines even when not active (dim gray color)
                // Top circles
                if (!top_red && !top_yellow && !top_green) begin
                    // Check all top positions
                    dx = h_count - circle1_x;
                    dy = v_count - circle1_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle1a_x;
                    dy = v_count - circle1a_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle1b_x;
                    dy = v_count - circle1b_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                end
                // Right circles (when not active)
                if (!right_red && !right_yellow && !right_green) begin
                    // Check all right positions
                    dx = h_count - circle2_x;
                    dy = v_count - circle2_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle2a_x;
                    dy = v_count - circle2a_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle2b_x;
                    dy = v_count - circle2b_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                end
                
                // Bottom circles (when not active)
                if (!bottom_red && !bottom_yellow && !bottom_green) begin
                    // Check all bottom positions
                    dx = h_count - circle3_x;
                    dy = v_count - circle3_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle3a_x;
                    dy = v_count - circle3a_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle3b_x;
                    dy = v_count - circle3b_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                end
                
                // Left circles (when not active)
                if (!left_red && !left_yellow && !left_green) begin
                    // Check all left positions
                    dx = h_count - circle4_x;
                    dy = v_count - circle4_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle4a_x;
                    dy = v_count - circle4a_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                    
                    dx = h_count - circle4b_x;
                    dy = v_count - circle4b_y;
                    dist_squared = dx * dx + dy * dy;
                    if (dist_squared <= radius * radius) begin
                        vga_r <= 4'b0100;  // Dark gray
                        vga_g <= 4'b0100;
                        vga_b <= 4'b0100;
                    end
                end
            end
        end
    end
    
endmodule