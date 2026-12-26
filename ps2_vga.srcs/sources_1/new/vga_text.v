// vga_text.v - Tao pixel van ban: o ky tu 8x16, 80x30 o tren man 640x480.
// Pipeline 3 clock (text_buf -> font_rom -> pixel); hsync/vsync tre cung 3 clock cho khop.
module vga_text (
    input  wire        clk,
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire        video_on,
    input  wire        hsync_in,
    input  wire        vsync_in,
    input  wire [6:0]  cur_x,
    input  wire [4:0]  cur_y,
    input  wire [6:0]  ch,           // tu text_buf.rd_data
    output wire [11:0] rd_addr,      // den text_buf
    output reg  [3:0]  vga_r, vga_g, vga_b,
    output reg         vga_hs, vga_vs
);
    wire [6:0] cx = x[9:3];
    wire [4:0] cy = y[8:4];
    assign rd_addr = cy * 12'd80 + cx;

    // blink con tro
    reg [25:0] blink_cnt = 0;
    always @(posedge clk) blink_cnt <= blink_cnt + 1;
    wire blink = blink_cnt[25];

    // Stage 1
    reg [2:0] xb1; reg [3:0] row1; reg vo1, hs1, vs1, cur1;
    always @(posedge clk) begin
        xb1  <= x[2:0];
        row1 <= y[3:0];
        vo1  <= video_on;
        hs1  <= hsync_in;
        vs1  <= vsync_in;
        cur1 <= (cx == cur_x) && (cy == cur_y);
    end

    // Stage 2: font ROM (doc 1 clock)
    wire [7:0] fdata;
    font_rom u_font (.clk(clk), .addr({ch, row1}), .data(fdata));
    reg [2:0] xb2; reg [3:0] row2; reg vo2, hs2, vs2, cur2;
    always @(posedge clk) begin
        xb2 <= xb1; row2 <= row1; vo2 <= vo1; hs2 <= hs1; vs2 <= vs1; cur2 <= cur1;
    end

    // Stage 3: chon bit pixel
    wire on = fdata[3'd7 - xb2] | (cur2 & blink & (row2 >= 4'd14));
    always @(posedge clk) begin
        vga_r  <= (vo2 && on) ? 4'hF : 4'h0;
        vga_g  <= (vo2 && on) ? 4'hF : 4'h0;
        vga_b  <= (vo2 && on) ? 4'hF : 4'h0;
        vga_hs <= hs2;
        vga_vs <= vs2;
    end
endmodule
