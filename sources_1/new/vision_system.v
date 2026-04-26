`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/01/2025 07:19:12 PM
// Design Name: 
// Module Name: vision_system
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

module vision_system (
    input  wire [2:0]  sw,
    input  wire        clk,
    input  wire        de_in,
    input  wire        hsync_in,
    input  wire        vsync_in,
    input  wire [23:0] pixel_in,
    
    output wire        de_out,
    output wire        hsync_out,
    output wire        vsync_out,
    output wire [23:0] pixel_out
);

wire de_mux[15:0];
wire hsync_mux[15:0];
wire vsync_mux[15:0];
wire [23:0]rgb_mux[15:0];

wire de_out_ycbcr;
wire hsync_out_ycbcr;
wire vsync_out_ycbcr;
wire [23:0] pixel_out_ycbcr;

wire de_out_threshold;
wire hsync_out_threshold;
wire vsync_out_threshold;
wire [23:0] pixel_out_threshold;

wire de_out_median;
wire hsync_out_median;
wire vsync_out_median;
wire [7:0] pixel_out_median;

wire mask = (pixel_out_median != 8'h00); // 1-bitowy wynik binarnego progowania
wire [10:0] x_centroid, y_centroid;

wire de_out_vis;
wire hsync_out_vis;
wire vsync_out_vis;
wire [23:0] pixel_out_vis;

wire ce = 1'b1;

// RGB -> YCbCr
rgb2ycbcr_0 convert(
    .clk(clk),
    .de_in(de_in),
    .hsync_in(hsync_in),
    .vsync_in(vsync_in),
    .pixel_in(pixel_in),
    
    .de_out(de_out_ycbcr),
    .hsync_out(hsync_out_ycbcr),
    .vsync_out(vsync_out_ycbcr),
    .pixel_out(pixel_out_ycbcr)
);

// Binaryzacja
thresholding threshold(
    .clk(clk),
    .de_in(de_out_ycbcr),
    .hsync_in(hsync_out_ycbcr),
    .vsync_in(vsync_out_ycbcr),
    .pixel_in(pixel_out_ycbcr),
    
    .de_out(de_out_threshold),
    .hsync_out(hsync_out_threshold),
    .vsync_out(vsync_out_threshold),
    .pixel_out(pixel_out_threshold)
);

// Binarna filtracja medianowa
median5x5 median(
    .clk(clk),
    .de_in(de_out_threshold),
    .hsync_in(hsync_out_threshold),
    .vsync_in(vsync_out_threshold),
    .mask(pixel_out_threshold[0]),
    
    .de_out(de_out_median),
    .hsync_out(hsync_out_median),
    .vsync_out(vsync_out_median),
    .pixel_out(pixel_out_median)
);

// Wspolrzedne srodka ciezkosci 
centroid center(
    .clk(clk),
    .ce(ce),
    .de(de_out_median),
    .hsync(hsync_out_median),
    .vsync(vsync_out_median),
    .mask(mask),   
    
    .x(x_centroid),
    .y(y_centroid)
);

// Wizualizacja srodka ciezkosci
vis_centroid vis (
    .clk(clk),
    .x_centroid(x_centroid),
    .y_centroid(y_centroid),
    .de_in(de_out_median),
    .hsync_in(hsync_out_median),
    .vsync_in(vsync_out_median),
    .pixel_in({pixel_out_median, pixel_out_median, pixel_out_median}),
    
    .de_out(de_out_vis),
    .hsync_out(hsync_out_vis),
    .vsync_out(vsync_out_vis),
    .pixel_out(pixel_out_vis)
);

// Wejscie 0
assign rgb_mux[0]   = pixel_in;
assign de_mux[0]    = de_in;
assign hsync_mux[0] = hsync_in;
assign vsync_mux[0] = vsync_in;

// YCbCr 1
assign rgb_mux[1]   = pixel_out_ycbcr;
assign de_mux[1]    = de_out_ycbcr;
assign hsync_mux[1] = hsync_out_ycbcr;
assign vsync_mux[1] = vsync_out_ycbcr;

// thershold 2
assign rgb_mux[2]   = pixel_out_threshold;
assign de_mux[2]    = de_out_threshold;
assign hsync_mux[2] = hsync_out_threshold;
assign vsync_mux[2] = vsync_out_threshold;

// median 3
assign rgb_mux[3]   = {pixel_out_median, pixel_out_median, pixel_out_median};
assign de_mux[3]    = de_out_median;
assign hsync_mux[3] = hsync_out_median;
assign vsync_mux[3] = vsync_out_median;

// centroid 4
assign rgb_mux[4]   = pixel_out_vis;
assign de_mux[4]    = de_out_vis;
assign hsync_mux[4] = hsync_out_vis;
assign vsync_mux[4] = vsync_out_vis;

// Wyjscie
assign de_out    = de_mux[sw];
assign hsync_out = hsync_mux[sw];
assign vsync_out = vsync_mux[sw];
assign pixel_out = rgb_mux[sw];
    
endmodule
