`default_nettype none
module bitmap_rom (input wire [5:0] x, input wire [6:0] y, output wire pixel);
  reg [31:0] row;
  always @* begin
    case (y[6:1])
      6'd0: row = 32'h780007fe;
      6'd1: row = 32'he00007f0;
      6'd2: row = 32'ha0000ff0;
      6'd3: row = 32'h00001ff8;
      6'd4: row = 32'h00003ffc;
      6'd5: row = 32'h00003fff;
      6'd6: row = 32'h00007fff;
      6'd7: row = 32'h0000fc1f;
      6'd8: row = 32'h0020780f;
      6'd9: row = 32'h0060200f;
      6'd10: row = 32'h00f8000f;
      6'd11: row = 32'h00f0180d;
      6'd12: row = 32'h0100180f;
      6'd13: row = 32'h2000388e;
      6'd14: row = 32'h0000c0bc;
      6'd15: row = 32'h0000111c;
      6'd16: row = 32'h00003008;
      6'd17: row = 32'h00001400;
      6'd18: row = 32'h00001800;
      6'd19: row = 32'h00000000;
      6'd20: row = 32'h00000000;
      6'd21: row = 32'h00000000;
      6'd22: row = 32'h00000000;
      6'd23: row = 32'h00000000;
      6'd24: row = 32'h0000001c;
      6'd25: row = 32'h0000001e;
      6'd26: row = 32'h0000001f;
      6'd27: row = 32'h0000063f;
      6'd28: row = 32'h00003e7f;
      6'd29: row = 32'h00001e3f;
      6'd30: row = 32'h0002ee1f;
      6'd31: row = 32'h8023fe8f;
      6'd32: row = 32'h00a1f6cf;
      6'd33: row = 32'h10a0f6e7;
      6'd34: row = 32'h04b17ef2;
      6'd35: row = 32'h84f8f9f2;
      6'd36: row = 32'h04df7bf8;
      6'd37: row = 32'h36fff57b;
      6'd38: row = 32'h2affe57b;
      6'd39: row = 32'h2bff8efa;
      6'd40: row = 32'h05fc1ffe;
      6'd41: row = 32'h00007e1f;
      6'd42: row = 32'h0000ffbf;
      6'd43: row = 32'h00007fbf;
      6'd44: row = 32'h00001f97;
      default: row = 32'd0;
    endcase
  end
  assign pixel = row[x[5:1]];
endmodule
