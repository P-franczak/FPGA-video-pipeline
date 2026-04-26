`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2025 10:52:52 AM
// Design Name: 
// Module Name: centroid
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

module centroid #(
//    parameter IMG_W = 1920,
//    parameter IMG_H = 1080
    parameter IMG_W = 64,
    parameter IMG_H = 64
)(
    input wire clk,
    input wire ce,
    input wire de,
    input wire hsync,
    input wire vsync,
    input wire mask,
    
    output reg [10:0] x,  // log2(1920) ? 11
    output reg [10:0] y
);

// Pozycje pikseli
reg [10:0] x_pos = 0;
reg [10:0] y_pos = 0;

// Liczniki momentów
reg [31:0] m00 = 0;
reg [47:0] m10 = 0;
reg [47:0] m01 = 0;

// EOF - wykrywanie narastaj?cego zbocza vsync
reg prev_vsync = 0;
wire eof;
assign eof = (prev_vsync == 0 && vsync == 1) ? 1'b1 : 1'b0;

always @(posedge clk) begin
    if (ce) begin
        prev_vsync <= vsync;

        // Liczniki pozycji
        if (vsync) begin
            x_pos <= 0;
            y_pos <= 0;
        end else if (de) begin
            if (x_pos == IMG_W - 1) begin
                x_pos <= 0;
                if (y_pos == IMG_H - 1)
                    y_pos <= 0;
                else
                    y_pos <= y_pos + 1;
            end else begin
                x_pos <= x_pos + 1;
            end
        end

        // Akumulacja momentów
        if (eof) begin
            m00 <= 0;
            m10 <= 0;
            m01 <= 0;
        end else if (de && mask) begin
            m00 <= m00 + 1;
            m10 <= m10 + x_pos;
            m01 <= m01 + y_pos;
        end
    end
end

// Divider - instancja IP divider_32_21 (x = m10/m00, y = m01/m00)
wire [31:0] div_x_out, div_y_out;
wire qv_x, qv_y;

divider_32_21_0 div_x (
    .clk(clk),
    .start(eof),
    .dividend(m10[31:0]),
    .divisor(m00[20:0]),
    .quotient(div_x_out),
    .qv(qv_x)
);

divider_32_21_0 div_y (
    .clk(clk),
    .start(eof),
    .dividend(m01[31:0]),
    .divisor(m00[20:0]),
    .quotient(div_y_out),
    .qv(qv_y)
);

always @(posedge clk) begin
    if (qv_x)
        x <= div_x_out[10:0];
    if (qv_y)
        y <= div_y_out[10:0];
end

endmodule
