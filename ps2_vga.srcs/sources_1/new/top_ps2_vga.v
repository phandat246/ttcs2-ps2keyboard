// top_ps2_vga.v - Ban phim PS/2 -> VGA van ban (Arty A7-35, Pmod PS2 + Pmod VGA)
module top_ps2_vga (
    input  wire       CLK100MHZ,
    input  wire       btn_rst,
    input  wire       ps2_clk,
    input  wire       ps2_data,
    output wire [3:0] vga_r, vga_g, vga_b,
    output wire       vga_hs, vga_vs
);
    wire [7:0] code, ascii;
    wire       rx_done, perr, key_valid;

    ps2_rx      u_rx  (.clk(CLK100MHZ), .rst(btn_rst), .ps2_clk(ps2_clk), .ps2_data(ps2_data),
                       .data(code), .rx_done(rx_done), .parity_err(perr));
    ps2_decoder u_dec (.clk(CLK100MHZ), .rst(btn_rst), .rx_done(rx_done), .rx_data(code),
                       .ascii(ascii), .key_valid(key_valid));

    wire [11:0] rd_addr;
    wire [6:0]  ch, cur_x;
    wire [4:0]  cur_y;
    text_buf u_buf (.clk(CLK100MHZ), .rst(btn_rst), .key_valid(key_valid), .ascii(ascii),
                    .rd_addr(rd_addr), .rd_data(ch), .cur_x(cur_x), .cur_y(cur_y));

    wire hs, vs, on; wire [9:0] x, y;
    vga_sync u_sync (.clk(CLK100MHZ), .rst(btn_rst), .hsync(hs), .vsync(vs),
                     .video_on(on), .x(x), .y(y));

    vga_text u_text (.clk(CLK100MHZ), .x(x), .y(y), .video_on(on), .hsync_in(hs), .vsync_in(vs),
                     .cur_x(cur_x), .cur_y(cur_y), .ch(ch), .rd_addr(rd_addr),
                     .vga_r(vga_r), .vga_g(vga_g), .vga_b(vga_b), .vga_hs(vga_hs), .vga_vs(vga_vs));
endmodule
