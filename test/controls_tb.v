`timescale 1ns/1ps
module controls_tb;
  reg clk=0, rst_n=0;
  reg [7:0] ui=0;
  wire [7:0] uo, bidir_out, bidir_oe;
  always #5 clk=~clk;
  tt_um_RestiaAshdoll8_VGA dut(
    .clk(clk), .rst_n(rst_n), .ena(1'b1), .ui_in(ui), .uo_out(uo),
    .uio_in(8'h00), .uio_out(bidir_out), .uio_oe(bidir_oe));

  task tick;
    begin @(posedge clk); #1; end
  endtask
  task reset_project;
    begin
      @(negedge clk); rst_n=0;
      repeat(3) tick;
      @(negedge clk); rst_n=1;
    end
  endtask
  // Accelerate only the frame-boundary stimulus for motion tests.
  // The final timing test below uses the real, unmodified sync generator.
  task frame;
    begin
      @(negedge clk); force dut.pix_y=10'd1; tick;
      @(negedge clk); force dut.pix_y=10'd0; tick;
    end
  endtask

  integer speed, n, steps, saved_phase;
  integer flip, invert, colour, tiled, sx, sy, rx, ry, samples=0;
  reg expected_pixel;
  reg [5:0] expected_colour;
  reg [7:0] expected_output;
  reg [9:0] sample_x, sample_y;
  integer cycles=0, last_h=-1, last_v=-1, h_count=0, v_count=0;
  reg monitor_sync=0;
  always @(posedge clk) cycles=cycles+1;
  always @(negedge uo[7]) if(monitor_sync) begin
    if(last_h>=0 && cycles-last_h!=800) $fatal(1,"Horizontal period changed");
    last_h=cycles; h_count=h_count+1;
  end
  always @(negedge uo[3]) if(monitor_sync) begin
    if(last_v>=0 && cycles-last_v!=420000) $fatal(1,"Frame period changed");
    last_v=cycles; v_count=v_count+1;
  end

  initial begin
    for(speed=0;speed<4;speed=speed+1) begin
      ui=speed<<3; reset_project;
      for(n=1;n<=12;n=n+1) begin
        frame; steps=n/(speed+1);
        if(dut.logo_left!=200+steps || dut.logo_top!=200-steps)
          $fatal(1,"Movement rate %0d failed after frame %0d",speed,n);
      end
    end
    ui=8'h18; reset_project; // one movement step every four frames
    repeat(2) frame;
    saved_phase=dut.move_divider;
    ui[2]=1;
    repeat(20) frame;
    if(dut.logo_left!=200 || dut.logo_top!=200 || dut.move_divider!=saved_phase)
      $fatal(1,"Pause changed motion or divider phase");
    ui[2]=0; repeat(2) frame;
    if(dut.logo_left!=201 || dut.logo_top!=199) $fatal(1,"Resume failed");
    ui[4:3]=0; frame;
    if(dut.logo_left!=202) $fatal(1,"Changing speed failed");

    // Corner hits and the following step must remain within the display.
    ui=0; reset_project;
    @(negedge clk);
    dut.logo_left=549; dut.logo_top=1; dut.dir_x=1; dut.dir_y=0;
    frame;
    if(dut.logo_left!=550 || dut.logo_top!=0 || dut.dir_x!=0 || dut.dir_y!=1)
      $fatal(1,"Right/top corner failed");
    frame;
    if(dut.logo_left!=549 || dut.logo_top!=1) $fatal(1,"Corner rebound failed");
    @(negedge clk);
    dut.logo_left=1; dut.logo_top=415; dut.dir_x=0; dut.dir_y=1;
    frame;
    if(dut.logo_left!=0 || dut.logo_top!=416 || dut.dir_x!=1 || dut.dir_y!=0)
      $fatal(1,"Left/bottom corner failed");
    release dut.pix_y;

    ui=4; reset_project;
    force dut.pix_x=sample_x;
    force dut.pix_y=sample_y;
    force dut.video_active=1'b1;
    for(tiled=0;tiled<2;tiled=tiled+1)
    for(colour=0;colour<2;colour=colour+1)
    for(flip=0;flip<4;flip=flip+1)
    for(invert=0;invert<2;invert=invert+1) begin
      ui=4 | tiled | (colour<<1) | (flip<<5) | (invert<<7);
      expected_colour=colour ? 6'b001011 : 6'b111111;
      for(sy=0;sy<64;sy=sy+1)
      for(sx=0;sx<128;sx=sx+1) begin
        @(negedge clk);
        sample_x=200+sx+(tiled?128:0); sample_y=200+sy;
        rx=(flip&1)?89-sx:sx; ry=(flip&2)?63-sy:sy;
        expected_pixel=0;
        if(sx<90) expected_pixel=dut.rom1.mem[ry][rx] ^ invert[0];
        expected_output=expected_pixel ?
          {1'b0,expected_colour[0],expected_colour[2],expected_colour[4],
           1'b0,expected_colour[1],expected_colour[3],expected_colour[5]} : 0;
        tick;
        if((uo & 8'h77)!==expected_output)
          $fatal(1,"Pixel mismatch tile=%0d colour=%0d flip=%0d invert=%0d x=%0d y=%0d",
                    tiled,colour,flip,invert,sx,sy);
        samples=samples+1;
      end
    end
    force dut.video_active=1'b0; tick;
    if((uo & 8'h77)!==0) $fatal(1,"Blanking must stay black when inverted");
    if(bidir_oe!==0 || bidir_out!==0) $fatal(1,"Unused bidirectional pins changed");
    release dut.pix_x; release dut.pix_y; release dut.video_active;

    // Full real frames with pause and all effects enabled: sync must not stop.
    ui=8'hfc; reset_project;
    monitor_sync=1;
    repeat(840800) tick;
    monitor_sync=0;
    if(h_count<1000 || v_count<2) $fatal(1,"Missing sync while paused");
    if(dut.logo_left!=200 || dut.logo_top!=200) $fatal(1,"Paused position drifted");
    $display("PASS: all movement rates, pause/resume, corners, %0d pixel samples, and real VGA periods",samples);
    $finish;
  end
endmodule
