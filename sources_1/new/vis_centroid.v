`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2025 12:03:54 PM
// Design Name: 
// Module Name: vis_centroid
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

module vis_centroid #(
//    parameter IMG_W = 1920,
//    parameter IMG_H = 1080
    parameter IMG_W = 64,
    parameter IMG_H = 64
)(
    input wire clk,
    input wire [10:0] x_centroid,
    input wire [10:0] y_centroid,

    input wire de_in,
    input wire hsync_in,
    input wire vsync_in,
    input wire [23:0] pixel_in,

    output wire de_out,
    output wire hsync_out,
    output wire vsync_out,
    output wire [23:0] pixel_out
);

wire [7:0]redwin;
wire [7:0]greenwin;
wire [7:0]bluewin;

wire [7:0]redwout;
wire [7:0]greenwout;
wire [7:0]bluewout;

reg [7:0] red_reg;
reg [7:0] green_reg;
reg [7:0] blue_reg;

assign redwin = pixel_in[23:16];
assign greenwin = pixel_in[15:8];
assign bluewin = pixel_in[7:0];

reg [10:0] x_pos = 0;
reg [10:0] y_pos = 0;
reg prev_vsync;

always @(posedge clk) begin
   red_reg <= redwin;
   green_reg <= greenwin;
   blue_reg <= bluewin;
   prev_vsync <= vsync_in; //wykrycie koñca ramki
       
    if (vsync_in) begin
        x_pos <= 0;
        y_pos <= 0;
    end else if (de_in) begin
        if (x_pos == IMG_W - 1) begin
            x_pos <= 0;
            y_pos <= y_pos + 1;
        end else begin
            x_pos <= x_pos + 1;
        end
    end
end

assign de_out = de_in;
assign hsync_out = hsync_in;
assign vsync_out = vsync_in;

assign pixel_out[23:16] = ((x_pos == x_centroid || y_pos == y_centroid) ?  (255) : (redwin));
assign pixel_out[15:8] = ((x_pos == x_centroid || y_pos == y_centroid) ?  (0): (greenwin));
assign pixel_out[7:0] = ((x_pos == x_centroid || y_pos == y_centroid) ?  (0): (bluewin)); 

endmodule

