`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/13/2025 04:01:56 PM
// Design Name: 
// Module Name: median5x5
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


module median5x5 #(
//    parameter H_SIZE = 2200
    parameter H_SIZE = 83
)(
    input  wire        clk,
    input  wire        de_in,
    input  wire        hsync_in,
    input  wire        vsync_in,
    input  wire        mask,
    
    output wire        de_out,
    output wire        hsync_out,
    output wire        vsync_out,
    output wire [7:0]  pixel_out
);

reg [2:0] sum_1;
reg [2:0] sum_2;
reg [2:0] sum_3;
reg [2:0] sum_4;
reg [2:0] sum_5;
reg [4:0] sum;
reg de_reg1;
reg hsync_reg1;
reg vsync_reg1;

reg [3:0] D11, D12, D13, D14, D15;
reg [3:0] D21, D22, D23, D24, D25;
reg [3:0] D31, D32, D33, D34, D35;
reg [3:0] D41, D42, D43, D44, D45;
reg [3:0] D51, D52, D53, D54, D55;

wire [15:0] in_data = {D15, D25, D35, D45};
wire [15:0] delay_data;

delayLineBRAM_WP long_delay(
    .clk(clk),
    .rst(1'b0),
    .ce(1'b1),
    .h_size(H_SIZE - 5),
    .din(in_data),
    .dout(delay_data)
);

wire [3:0] D1 = delay_data[15:12];
wire [3:0] D2 = delay_data[11:8];
wire [3:0] D3 = delay_data[7:4];
wire [3:0] D4 = delay_data[3:0];

always @(posedge clk) begin
    D11 <= {mask, de_in, hsync_in, vsync_in};
    D12 <= D11;
    D13 <= D12;
    D14 <= D13;
    D15 <= D14;

    D21 <= D1;
    D22 <= D21;
    D23 <= D22;
    D24 <= D23;
    D25 <= D24;

    D31 <= D2;
    D32 <= D31;
    D33 <= D32;
    D34 <= D33;
    D35 <= D34;

    D41 <= D3;
    D42 <= D41;
    D43 <= D42;
    D44 <= D43;
    D45 <= D44;

    D51 <= D4;
    D52 <= D51;
    D53 <= D52;
    D54 <= D53;
    D55 <= D54;

    sum_1 = D11[3] + D12[3] + D13[3] + D14[3] + D15[3];
    sum_2 = D21[3] + D22[3] + D23[3] + D24[3] + D25[3];
    sum_3 = D31[3] + D32[3] + D33[3] + D34[3] + D35[3];
    sum_4 = D41[3] + D42[3] + D43[3] + D44[3] + D45[3];
    sum_5 = D51[3] + D52[3] + D53[3] + D54[3] + D55[3];
    sum = sum_1 + sum_2 + sum_3 + sum_4 + sum_5;

    de_reg1    <= D33[2];
    hsync_reg1 <= D33[1];
    vsync_reg1 <= D33[0];
end

wire context_valid = D11[2] & D12[2] & D13[2] & D14[2] & D15[2] &
                     D21[2] & D22[2] & D23[2] & D24[2] & D25[2] &
                     D31[2] & D32[2] & D33[2] & D34[2] & D35[2] &
                     D41[2] & D42[2] & D34[2] & D44[2] & D45[2] &
                     D51[2] & D52[2] & D35[2] & D54[2] & D55[2];

assign pixel_out = context_valid ? (sum > 5'd12 ? 8'd255 : 8'd0) : 8'd0;

assign de_out = de_reg1;
assign hsync_out = hsync_reg1;
assign vsync_out = vsync_reg1;

endmodule
