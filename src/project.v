/*
 * Copyright (c) 2024 Tiny Tapeout LTD
 * SPDX-License-Identifier: Apache-2.0
 * Author: Uri Shaked
 */

`default_nettype none

parameter LOGO_WIDTH = 90;
parameter LOGO_HEIGHT = 64;
parameter DISPLAY_WIDTH = 640;  // VGA display width
parameter DISPLAY_HEIGHT = 480;  // VGA display height

`define COLOR_WHITE 3'd7

module tt_um_RestiaAshdoll8_VGA (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // VGA signals
  wire hsync;
  wire vsync;
  reg [1:0] R;
  reg [1:0] G;
  reg [1:0] B;
  wire video_active;
  wire [9:0] pix_x;
  wire [9:0] pix_y;

  // Configuration
  wire cfg_tile = ui_in[0];
  wire cfg_color = ui_in[1];
  wire cfg_pause = ui_in[2];
  wire [1:0] cfg_speed = ui_in[4:3];
  wire cfg_flip_h = ui_in[5];
  wire cfg_flip_v = ui_in[6];
  wire cfg_invert = ui_in[7];

  // TinyVGA PMOD
  assign uo_out  = {hsync, B[0], G[0], R[0], vsync, B[1], G[1], R[1]};

  // Unused outputs assigned to 0.
  assign uio_out = 0;
  assign uio_oe  = 0;

  // Suppress unused signals warning
  wire _unused_ok = &{ena, uio_in};

  reg prev_y_zero;
  reg [1:0] move_divider;

  hvsync_generator vga_sync_gen (
      .clk(clk),
      .reset(~rst_n),
      .hsync(hsync),
      .vsync(vsync),
      .display_on(video_active),
      .hpos(pix_x),
      .vpos(pix_y)
  );

  reg [9:0] logo_left;
  reg [9:0] logo_top;
  reg dir_x;
  reg dir_y;

  wire pixel_value;
  reg [2:0] color_index;
  wire [5:0] color;

  wire [9:0] x = pix_x - logo_left;
  wire [9:0] y = pix_y - logo_top;
  // Keep unused columns in the 128-pixel tile period black, even when inverted.
  wire logo_pixels = cfg_tile ? (x[6:0] < 7'd90)
                              : ((x < LOGO_WIDTH) && (y < LOGO_HEIGHT));
  wire [6:0] rom_x = cfg_flip_h ? 7'd89 - x[6:0] : x[6:0];
  wire [5:0] rom_y = y[5:0] ^ {6{cfg_flip_v}};
  wire lit_pixel = pixel_value ^ cfg_invert;

  bitmap_rom rom1 (
      .x(rom_x),
      .y(rom_y),
      .pixel(pixel_value)
  );

  palette palette_inst (
      .color_index(cfg_color ? color_index : `COLOR_WHITE),
      .rrggbb(color)
  );

  // RGB output logic
  always @(posedge clk) begin
    if (~rst_n) begin
      R <= 0;
      G <= 0;
      B <= 0;
    end else begin
      R <= 0;
      G <= 0;
      B <= 0;
      if (video_active && logo_pixels) begin
        R <= lit_pixel ? color[5:4] : 0;
        G <= lit_pixel ? color[3:2] : 0;
        B <= lit_pixel ? color[1:0] : 0;
      end
    end
  end

  // Bouncing logic
  always @(posedge clk) begin
    if (~rst_n) begin
      prev_y_zero <= 1'b1;
      move_divider <= 0;
      logo_left <= 200;
      logo_top <= 200;
      dir_y <= 0;
      dir_x <= 1;
      color_index <= 0;
    end else begin
      prev_y_zero <= (pix_y == 10'd0);
      // cfg_speed 0/1/2/3 selects movement every 1/2/3/4 video frames.
      // VGA sync and pixels continue running at the full clock rate.
      if (pix_y == 10'd0 && !prev_y_zero && !cfg_pause) begin
        if (move_divider >= cfg_speed) begin
          move_divider <= 0;
          logo_left <= logo_left + (dir_x ? 10'd1 : 10'h3ff);
          logo_top  <= logo_top + (dir_y ? 10'd1 : 10'h3ff);
          if (logo_left == 10'd1 && !dir_x) begin
            dir_x <= 1;
            color_index <= color_index + 1;
          end
          if (logo_left == DISPLAY_WIDTH - LOGO_WIDTH - 1 && dir_x) begin
            dir_x <= 0;
            color_index <= color_index + 1;
          end
          if (logo_top == 10'd1 && !dir_y) begin
            dir_y <= 1;
            color_index <= color_index + 1;
          end
          if (logo_top == DISPLAY_HEIGHT - LOGO_HEIGHT - 1 && dir_y) begin
            dir_y <= 0;
            color_index <= color_index + 1;
          end
        end else begin
          move_divider <= move_divider + 1'b1;
        end
      end
    end
  end

endmodule
