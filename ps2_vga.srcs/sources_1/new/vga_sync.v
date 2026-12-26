module vga_sync (
    input  wire       clk,        // 100 MHz
    input  wire       rst,
    output reg        hsync,
    output reg        vsync,
    output wire       video_on,
    output wire [9:0] x,
    output wire [9:0] y
);
    // Xung enable 25 MHz (chia 4)
    reg [1:0] div = 0;
    always @(posedge clk) div <= div + 1;
    wire tick = (div == 2'd3);

    reg [9:0] h = 0, v = 0;
    always @(posedge clk) begin
        if (rst) begin
            h <= 0; v <= 0;
        end else if (tick) begin
            if (h == 799) begin
                h <= 0;
                v <= (v == 524) ? 0 : v + 1;
            end else
                h <= h + 1;
        end
    end

    // Sync tích c?c th?p
    always @(posedge clk) begin
        hsync <= ~(h >= 656 && h < 752);   // 640+16 .. 640+16+96
        vsync <= ~(v >= 490 && v < 492);   // 480+10 .. 480+10+2
    end

    assign video_on = (h < 640) && (v < 480);
    assign x = h;
    assign y = v;
endmodule