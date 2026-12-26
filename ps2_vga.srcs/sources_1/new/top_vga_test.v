module top_vga_test (
    input  wire       CLK100MHZ,
    input  wire       btn_rst,
    output wire [3:0] vga_r, vga_g, vga_b,
    output wire       vga_hs, vga_vs
);
    wire on; wire [9:0] x, y;
    vga_sync u_sync (.clk(CLK100MHZ), .rst(btn_rst),
                     .hsync(vga_hs), .vsync(vga_vs),
                     .video_on(on), .x(x), .y(y));

    assign vga_r = on ? {4{x[7]}} : 4'b0;
    assign vga_g = on ? {4{x[8]}} : 4'b0;
    assign vga_b = on ? {4{y[6]}} : 4'b0;
endmodule