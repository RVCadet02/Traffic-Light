
`timescale 1ns / 1ps

module tl_controller_with_vga(
    input wire clk,              
    input wire reset,
    input wire start,

    output reg hsync,           
    output reg vsync,           
    output reg [3:0] vga_r,      
    output reg [3:0] vga_g,      
    output reg [3:0] vga_b,
    output wire [9:0] h_count,   // Keep this output declaration
    output wire [9:0] v_count,   // Keep this output declaration
    output wire [6:0] north_timer,
    output wire [6:0] east_timer,
    output wire [6:0] south_timer,
    output wire [6:0] west_timer,
    output wire display_enable      
);
    
    // VGA Counters - Use internal counters
    reg [9:0] h_counter = 0;
    reg [9:0] v_counter = 0;
    
    // Connect internal counters to output wires
    assign h_count = h_counter;
    assign v_count = v_counter;
   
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
    localparam S0  = 4'b0000,  // North Green 
               S1  = 4'b0001,  // North Yellow
               S2  = 4'b0011,  // East Green
               S3  = 4'b0100,  // East Yellow
               S4  = 4'b0101,  // South Green
               S5  = 4'b0110,  // South Yellow
               S6  = 4'b0111,  // West Green
               S7  = 4'b1000;  // West Yellow

    reg [3:0] current_state, next_state;
    
    // Timer module instantiation
    reg [0:7] ascii_code;
    reg [3:0] char_row, char_col;
    wire [0:7] font_data;
    
    // Timer values for directions
    reg [6:0] north_timer_reg = 0;
    reg [6:0] east_timer_reg = 0;
    reg [6:0] south_timer_reg = 0;
    reg [6:0] west_timer_reg = 0;
        
    // Connect internal timer registers to outputs
    assign north_timer = north_timer_reg;
    assign east_timer = east_timer_reg;
    assign south_timer = south_timer_reg;
    assign west_timer = west_timer_reg;
    
        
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

    // Constants for timer lengths (modified based on PPT)
    localparam GREEN_TIME = 30;  // 30 seconds for green lights
    localparam YELLOW_TIME = 5;  // 5 seconds for yellow lights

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
    
    
    // Display the timers based on PPT
    always @(*) begin
        case(current_state)
            S0: begin  // North Green
                north_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                east_timer_reg = 30;   // Next in sequence
                south_timer_reg = 60;  // After east
                west_timer_reg = 90;   // Last in sequence
            end
            S1: begin  // North Yellow
                north_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                east_timer_reg = 30;
                south_timer_reg = 60;
                west_timer_reg = 90;
            end
            S2: begin  // East Green
                north_timer_reg = 65;  // After west, from second PPT
                east_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                south_timer_reg = 30;
                west_timer_reg = 60;
            end
            S3: begin  // East Yellow
                north_timer_reg = 65;
                east_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                south_timer_reg = 5;   // From second PPT shows a 5 second timer
                west_timer_reg = 35;   // From second PPT
            end
            S4: begin  // South Green
                north_timer_reg = 35;
                east_timer_reg = 65;
                south_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                west_timer_reg = 30;
            end
            S5: begin  // South Yellow
                north_timer_reg = 35;
                east_timer_reg = 65;
                south_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
                west_timer_reg = 5;
            end
            S6: begin  // West Green
                north_timer_reg = 5;
                east_timer_reg = 35;
                south_timer_reg = 65;
                west_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
            end
            S7: begin  // West Yellow
                north_timer_reg = 5;
                east_timer_reg = 35;
                south_timer_reg = 65;
                west_timer_reg = timer_counter < timer_limit ? timer_limit - timer_counter : 0;
            end
            default: begin
                north_timer_reg = 0;
                east_timer_reg = 0;
                south_timer_reg = 0;
                west_timer_reg = 0;
            end
        endcase
    end
    

    // FSM State Transition Logic
    always @(posedge clk_1Hz or posedge reset) begin
        if (reset) begin
            current_state <= S0;
            timer_limit <= GREEN_TIME;
        end 
        else if (start) begin
            if (timer_done) begin
                current_state <= next_state;
                
                // Set appropriate timer limit for next state
                case (next_state)
                    S0, S2, S4, S6: timer_limit <= GREEN_TIME;  // Green states - 30 seconds
                    S1, S3, S5, S7: timer_limit <= YELLOW_TIME; // Yellow states - 5 seconds
                    default: timer_limit <= GREEN_TIME;
                endcase
            end
        end
    end

    // State Transition Logic - modified based on PPT
    always @(*) begin
        case (current_state)
            S0:  next_state = S1;  // N Green -> N Yellow
            S1:  next_state = S2;  // N Yellow -> E Green
            S2:  next_state = S3;  // E Green -> E Yellow
            S3:  next_state = S4;  // E Yellow -> S Green
            S4:  next_state = S5;  // S Green -> S Yellow
            S5:  next_state = S6;  // S Yellow -> W Green
            S6:  next_state = S7;  // W Green -> W Yellow
            S7:  next_state = S0;  // W Yellow -> N Green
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
                S0:  begin // N Green (30s)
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
                S2:  begin // E Green (30s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b100; // Green
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S3:  begin // E Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b010; // Yellow
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b001; // Red
                     end
                S4:  begin // S Green (30s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b100; // Green
                       TL_W <= 3'b001; // Red
                     end
                S5:  begin // S Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b010; // Yellow
                       TL_W <= 3'b001; // Red
                     end
                S6:  begin // W Green (30s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b100; // Green
                     end
                S7:  begin // W Yellow (5s)
                       TL_N <= 3'b001; // Red
                       TL_E <= 3'b001; // Red
                       TL_S <= 3'b001; // Red
                       TL_W <= 3'b010; // Yellow
                     end
            endcase
        end
    end

    // ASCII conversion for timer display
    function [7:0] ascii_no(input [6:0]digit);
    begin
        case(digit)
            7'd0 : ascii_no = 8'd48;
            7'd1 : ascii_no = 8'd49;
            7'd2 : ascii_no = 8'd50;
            7'd3 : ascii_no = 8'd51;
            7'd4 : ascii_no = 8'd52;
            7'd5 : ascii_no = 8'd53;
            7'd6 : ascii_no = 8'd54;
            7'd7 : ascii_no = 8'd55;
            7'd8 : ascii_no = 8'd56;
            7'd9 : ascii_no = 8'd57;
            default: ascii_no = 8'd48;
        endcase
    end
    endfunction 
    
    reg [7:0] text[7:0];
    always @(*) begin
        text[0] = ascii_no(north_timer/10);
        text[1] = ascii_no(north_timer%10);

        text[2] = ascii_no(east_timer/10);
        text[3] = ascii_no(east_timer%10);
      
        text[4] = ascii_no(south_timer/10);
        text[5] = ascii_no(south_timer%10);
        
        text[6] = ascii_no(west_timer/10);
        text[7] = ascii_no(west_timer%10);
    end

    // VGA DISPLAY LOGIC
    
    // VGA Parameters
    parameter h_visible_area = 640;
    parameter v_visible_area = 480;
    
    // Circle radius
    parameter radius = 12;       

    // Yellow Circle Centers
    parameter circle1_x = 320, circle1_y = 145;  // Top Yellow
    parameter circle2_x = 415, circle2_y = 240;  // Right Yellow
    parameter circle3_x = 320, circle3_y = 335;  // Bottom Yellow
    parameter circle4_x = 225, circle4_y = 240;  // Left Yellow

    // Red Circle Centers
    parameter circle1a_x = 280, circle1a_y = 145; // Top Red
    parameter circle2a_x = 415, circle2a_y = 200; // Right Red
    parameter circle3a_x = 360, circle3a_y = 335; // Bottom Red
    parameter circle4a_x = 225, circle4a_y = 280; // Left Red

    // Green Circle Centers
    parameter circle1b_x = 360, circle1b_y = 145; // Top Green
    parameter circle2b_x = 415, circle2b_y = 280; // Right Green
    parameter circle3b_x = 280, circle3b_y = 335; // Bottom Green
    parameter circle4b_x = 225, circle4b_y = 200; // Left Green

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
    
    // Add this new wire declaration
    assign display_enable = (h_counter < h_visible_area && v_counter < v_visible_area);

    // VGA display logic
    always @(posedge clk_25MHz or posedge reset) begin
        if (reset) begin
            h_counter <= 0;
            v_counter <= 0;
            hsync <= 1;
            vsync <= 1;
            vga_r <= 0;
            vga_g <= 0;
            vga_b <= 0;
        end else begin
            // VGA timing logic
            if (h_counter == 799) begin
                h_counter <= 0;
                if (v_counter == 520)
                    v_counter <= 0;
                else
                    v_counter <= v_counter + 1;
            end else begin
                h_counter <= h_counter + 1;
            end
       
            // Generate sync pulses
            hsync <= (h_counter >= 656 && h_counter < 752) ? 0 : 1;
            vsync <= (v_counter > 489 && v_counter <= 491) ? 0 : 1;
            
            // Default background
            if (((h_counter >= 250) && (h_counter <= 390) && (v_counter > 0) && (v_counter <= 479)) || 
                ((v_counter >= 170) && (v_counter <= 310) && (h_counter > 0) && (h_counter <= 639))) begin
                // Road area - white
                vga_r <= 4'b1111;
                vga_g <= 4'b1111;
                vga_b <= 4'b1111;
            end else begin
                // Background - black
                vga_r <= 0;
                vga_g <= 0;
                vga_b <= 0;
            end
            
            // North timer display at (320, 100)
            if ((h_counter >= 320 - (2 * 8) / 2) && (h_counter < 320 + (2 * 8) / 2) && 
                (v_counter >= 100 - 16 / 2) && (v_counter < 100 + 16 / 2)) begin
                // Calculate which character we're drawing (0 or 1)
                if ((h_counter - (320 - (2 * 8) / 2)) / 8 == 0)
                    ascii_code <= text[0]; // First digit (tens)
                else
                    ascii_code <= text[1]; // Second digit (ones)
                    
                char_row <= (v_counter - (100 - 16 / 2)) % 16;
                char_col <= (h_counter - (320 - (2 * 8) / 2)) % 8;
                
                if (font_data[char_col]) begin
                    vga_r <= 0; // Black text
                    vga_g <= 0;
                    vga_b <= 0;
                end
            end
              
            // East timer display at (455,240)
            if ((h_counter >= 455 - (2 * 8) / 2) && (h_counter < 455 + (2 * 8) / 2) && 
                (v_counter >= 240 - 16 / 2) && (v_counter < 240 + 16 / 2)) begin
                // Calculate which character we're drawing (0 or 1)
                if ((h_counter - (455 - (2 * 8) / 2)) / 8 == 0)
                    ascii_code <= text[2]; // First digit (tens)
                else
                    ascii_code <= text[3]; // Second digit (ones)
                    
                char_row <= (v_counter - (240 - 16 / 2)) % 16;
                char_col <= (h_counter - (455 - (2 * 8) / 2)) % 8;
                
                if (font_data[char_col]) begin
                    vga_r <= 0; // Black text
                    vga_g <= 0;
                    vga_b <= 0;
                end
            end
            
            // South timer display at (320,375)
            if ((h_counter >= 320 - (2 * 8) / 2) && (h_counter < 320 + (2 * 8) / 2) && 
                (v_counter >= 375 - 16 / 2) && (v_counter < 375 + 16 / 2)) begin
                // Calculate which character we're drawing (0 or 1)
                if ((h_counter - (320 - (2 * 8) / 2)) / 8 == 0)
                    ascii_code <= text[4]; // First digit (tens)
                else
                    ascii_code <= text[5]; // Second digit (ones)
                    
                char_row <= (v_counter - (375 - 16 / 2)) % 16;
                char_col <= (h_counter - (320 - (2 * 8) / 2)) % 8;
                
                if (font_data[char_col]) begin
                    vga_r <= 0; // Black text
                    vga_g <= 0;
                    vga_b <= 0;
                end
            end  
            
            // West timer display at (190,240)
            if ((h_counter >= 190 - (2 * 8) / 2) && (h_counter < 190 + (2 * 8) / 2) && 
                (v_counter >= 240 - 16 / 2) && (v_counter < 240 + 16 / 2)) begin
                // Calculate which character we're drawing (0 or 1)
                if ((h_counter - (190 - (2 * 8) / 2)) / 8 == 0)
                    ascii_code <= text[6]; // First digit (tens)
                else
                    ascii_code <= text[7]; // Second digit (ones)
                    
                char_row <= (v_counter - (240 - 16 / 2)) % 16;
                char_col <= (h_counter - (190 - (2 * 8) / 2)) % 8;
                
                if (font_data[char_col]) begin
                    vga_r <= 0; // Black text
                    vga_g <= 0;
                    vga_b <= 0;
                end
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