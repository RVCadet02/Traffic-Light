`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.04.2025 11:22:58
// Design Name: 
// Module Name: font_style
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module font_style(
    input [0:7]ascii,
    input [3:0]row,
    output reg [0:7] data
    );
    
    always @(ascii or row) begin
        case(ascii)
            8'd48: // 0
                case(row)
                    4'd0: data = 8'b00111100;
                    4'd1: data = 8'b01000010;
                    4'd2: data = 8'b01000010;
                    4'd3: data = 8'b01000010;
                    4'd4: data = 8'b01000010;
                    4'd5: data = 8'b01000010;
                    4'd6: data = 8'b01000010;
                    4'd7: data = 8'b00111100;
                    default : data = 8'b00000000;
                  endcase
              8'd49: //1
                  case(row)
                    4'd0: data = 8'b00011000;
                    4'd1: data = 8'b00111000;
                    4'd2: data = 8'b01011000;
                    4'd3: data = 8'b00011000;
                    4'd4: data = 8'b00011000;
                    4'd5: data = 8'b00011000;
                    4'd6: data = 8'b00011000;
                    4'd7: data = 8'b00011000;
                    default : data = 8'b00000000;
                  endcase
              8'd50: //2
                    case(row)
                        4'd0: data = 8'b00111100;
                        4'd1: data = 8'b01100110;
                        4'd2: data = 8'b01100110;
                        4'd3: data = 8'b00001100;
                        4'd4: data = 8'b00110000;
                        4'd5: data = 8'b01100000;
                        4'd6: data = 8'b01100000;
                        4'd7: data = 8'b01111110;
                        default : data = 8'b00000000;
                    endcase
                    
              8'd51: //3
                     case(row)
                        4'd0: data = 8'b01111000;
                        4'd1: data = 8'b01000110;
                        4'd2: data = 8'b00000110;
                        4'd3: data = 8'b01111110;
                        4'd4: data = 8'b00000110;
                        4'd5: data = 8'b00000110;
                        4'd6: data = 8'b01000110;
                        4'd7: data = 8'b01111100;
                        default : data = 8'b00000000;
                     endcase
               8'd52:     //4
                     case(row)
                        4'd0: data = 8'b00000000;
                        4'd1: data = 8'b00000110;
                        4'd2: data = 8'b00011110;
                        4'd3: data = 8'b00110110;
                        4'd4: data = 8'b01111110;
                        4'd5: data = 8'b00000110;
                        4'd6: data = 8'b00000110;
                        4'd7: data = 8'b00000000;
                        default : data = 8'b00000000;
                     endcase
               8'd53:  //5
                        case(row)
                            4'd0: data = 8'b01111110;
                            4'd1: data = 8'b01000000;
                            4'd2: data = 8'b01000000;
                            4'd3: data = 8'b01000000;
                            4'd4: data = 8'b01111100;
                            4'd5: data = 8'b00000010;
                            4'd6: data = 8'b00000010;
                            4'd7: data = 8'b01111100;
                            default : data = 8'b00000000;
                        endcase
                 8'd54:    //6
                        case(row)
                            4'd0: data = 8'b00000000;
                            4'd1: data = 8'b00111100;
                            4'd2: data = 8'b01000010;
                            4'd3: data = 8'b01000000;
                            4'd4: data = 8'b01111100;
                            4'd5: data = 8'b01000010;
                            4'd6: data = 8'b01000010;
                            4'd7: data = 8'b00111100;
                            default : data = 8'b00000000;
                        endcase
                  8'd55:    //7
                        case(row)
                            4'd0: data = 8'b00000000;
                            4'd1: data = 8'b01111110;
                            4'd2: data = 8'b00000110;
                            4'd3: data = 8'b00001100;
                            4'd4: data = 8'b00011000;
                            4'd5: data = 8'b00110000;
                            4'd6: data = 8'b00110000;
                            4'd7: data = 8'b00110000;
                            default : data = 8'b00000000;
                        endcase
                  8'd56:    //8
                        case(row)
                        4'd0: data = 8'b00000000;
                        4'd1: data = 8'b00111100;
                        4'd2: data = 8'b01100110;
                        4'd3: data = 8'b01100110;
                        4'd4: data = 8'b00011000;
                        4'd5: data = 8'b01100110;
                        4'd6: data = 8'b01100110;
                        4'd7: data = 8'b00011110;
                        default : data = 8'b00000000;
                    endcase
                    
                8'd57:      //9
                    case(row)
                        4'd0: data = 8'b00000000;
                        4'd1: data = 8'b00111100;
                        4'd2: data = 8'b01100110;
                        4'd3: data = 8'b01100110;
                        4'd4: data = 8'b00011110;
                        4'd5: data = 8'b00000110;
                        4'd6: data = 8'b00000110;
                        4'd7: data = 8'b00000110;
                        default : data = 8'b00000000;
                    endcase
                8'd58:      //:
                    case(row)
                        4'd0: data = 8'b00000000;
                        4'd1: data = 8'b00000000;
                        4'd2: data = 8'b00011000;
                        4'd3: data = 8'b00011000;
                        4'd4: data = 8'b00000000;
                        4'd5: data = 8'b00011000;
                        4'd6: data = 8'b00011000;
                        4'd7: data = 8'b00000000;
                    endcase
                default: data = 8'b00000000;
         endcase
    end
endmodule
