`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////


module traffic_light_system(
    input wire clk,              
    input wire reset,
    input wire start,

    output wire hsync,           
    output wire vsync,           
    output wire [3:0] vga_r,      
    output wire [3:0] vga_g,      
    output wire [3:0] vga_b  


    );
    
    // Internal VGA signals
    wire [9:0] h_count;
    wire [9:0] v_count;
    wire display_enable;
    
    // Timer values
    wire [6:0] north_timer;
    wire [6:0] east_timer;
    wire [6:0] south_timer;
    wire [6:0] west_timer;
    
    // Font module interface
    wire [0:7] ascii_code;
    wire [3:0] char_row;
    wire [3:0] char_col;
    wire [0:7] font_data;
    
    // Text display signals
    wire [3:0] text_r;
    wire [3:0] text_g;
    wire [3:0] text_b;
    wire text_active;
    
    // Base colors from traffic light controller
    wire [3:0] base_r;
    wire [3:0] base_g;
    wire [3:0] base_b;
    
    // Instantiate the font_style module
    font_style font_module(
        .ascii(ascii_code),
        .row(char_row),
        .data(font_data)
    );
    
    // Instantiate the traffic light controller with VGA output
    // (Modified to output timer values and VGA counters)
    tl_controller_with_vga tl_controller(
        .clk(clk),
        .reset(reset),
        .start(start),
        .hsync(hsync),
        .vsync(vsync),
        .vga_r(base_r),
        .vga_g(base_g),
        .vga_b(base_b),
        .h_count(h_count),
        .v_count(v_count),
        .north_timer(north_timer),
        .east_timer(east_timer),
        .south_timer(south_timer),
        .west_timer(west_timer),
        .display_enable(display_enable)
    );
    
    
    // Combine base colors with text overlay
    assign vga_r = text_active ? text_r : base_r;
    assign vga_g = text_active ? text_g : base_g;
    assign vga_b = text_active ? text_b : base_b;

endmodule
