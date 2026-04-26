`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/04/2025 05:56:48 PM
// Design Name: 
// Module Name: thresholding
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


module thresholding(    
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

wire [23:0] pixel ;
wire [7:0] Y;
wire [7:0] Cb;
wire [7:0] Cr;

assign pixel = pixel_in;
assign Cb = pixel [15:8];
assign Cr = pixel [7:0];

localparam Ta = 70;
localparam Tb = 120;
localparam Tc = 140;
localparam Td = 190;

wire [7:0] bin;
assign bin = (Cb > Ta && Cb < Tb && Cr > Tc && Cr < Td ) ? 8'd255 : 0;

assign de_out = de_in;
assign hsync_out = hsync_in;
assign vsync_out = vsync_in;

assign pixel_out = ({bin,bin,bin});

endmodule