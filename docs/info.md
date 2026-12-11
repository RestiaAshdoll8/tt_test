## How it works

A 90 by 64 pixel monochrome photo bounces around a 640 by 480 VGA display.
The image is stored in a fixed one-bit ROM. The foreground can be white or
use a palette that changes colour when the image reaches an edge.

The circuit generates 800 pixel clocks per line and 525 lines per frame.
At a 25.175 MHz input clock, the video refresh rate is approximately 59.94 Hz.
Pause and speed affect only movement; video timing continues normally.

## How to test

Connect a Tiny VGA Pmod to the dedicated output connector and a VGA monitor
to the Pmod. Select this project, supply a 25.175 MHz clock, and reset it.
With all inputs low, the white photo moves one pixel in each axis per frame.

The dedicated input bits control these features:

- Bit 0: repeat the image across the display instead of showing one copy.
- Bit 1: enable the changing foreground colour palette instead of white.
- Bit 2: pause movement. The image and video sync remain visible.
- Bits 4:3: movement interval. Binary 00 steps every frame, 01 every two
  frames, 10 every three frames, and 11 every four frames.
- Bit 5: flip the photo horizontally.
- Bit 6: flip the photo vertically.
- Bit 7: swap the photo's lit and dark pixels. The area outside the photo
  stays black. In colour mode this swaps black and the selected foreground.

At the nominal clock, the four movement rates are approximately 59.94,
29.97, 19.98 and 14.99 pixels per second in each axis. Pause preserves the
movement divider state. After changing speed, the next movement step occurs
within the newly selected interval. Flips and inversion can be changed
while paused. Reset restores the position, direction, colour and divider;
it does not change the external input settings.

The repeated pattern has a 128 by 64 pixel period, with the unused 38 columns
black. This display tiling option is unrelated to the chip's 1x1 tile size.

The eight bidirectional pins are unused and their output drivers are disabled.

## External hardware

- Tiny VGA Pmod using the standard Tiny Tapeout output pinout.
- VGA cable and a monitor supporting 640 by 480 at approximately 60 Hz.
- Tiny Tapeout demo board for project selection, clock, reset and inputs.
