module video_top #(
    parameter int SCREEN_WIDTH  = 640,
    parameter int SCREEN_HEIGHT = 480
) (
    input logic clk,
    input logic pix_clk,

    input logic pixel_in,
    input logic valid_in,

    input logic rst,
    input logic pix_rst,

    output logic       vga_hsync,
    output logic       vga_vsync,
    output logic [3:0] vga_r,
    output logic [3:0] vga_g,
    output logic [3:0] vga_b
);

  localparam int DEPTH = SCREEN_WIDTH * SCREEN_HEIGHT;

  logic sobel_valid_out;
  logic pixel_out;

  logic [$clog2(DEPTH)-1:0] wr_addr;
  logic [$clog2(DEPTH)-1:0] rd_addr;

  sobel_top sobel_math_block (
      .clk(clk),
      .rst(rst),
      .valid_in(valid_in),
      .pixel_in(pixel_in),
      .valid_out(sobel_valid_out),
      .pixel_out(pixel_out)
  );

  mem_write #(
      .SCREEN_WIDTH (SCREEN_WIDTH),
      .SCREEN_HEIGHT(SCREEN_HEIGHT)
  ) inst_mem_write (
      .clk(clk),
      .rst(rst),
      .valid_in(valid_in),
      .wr_addr(wr_addr)
  );

  frame_buffer #(
      .DEPTH(DEPTH)
  ) inst_frame_buffer (
      .wr_clk (clk),
      .wr_en  (valid_in),
      .wr_addr(wr_addr),
      .wr_data(pixel_out),
      .rd_clk (pix_clk),
      .rd_addr(rd_addr),
      .rd_data(rd_data)
  );

  vga_controller inst_vga_controller (
      .pix_clk(pix_clk),
      .pix_rst(pix_rst),
      .rd_data(rd_data),
      .h_sync (vga_hsync),
      .v_sync (vga_vsync),
      .vga_r  (vga_r),
      .vga_g  (vga_g),
      .vga_b  (vga_b),
  );


endmodule
