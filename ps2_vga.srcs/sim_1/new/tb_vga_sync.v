`timescale 1ns/1ps
module tb_vga_sync;
    reg clk = 0, rst = 1;
    wire hsync, vsync, video_on;
    wire [9:0] x, y;

    vga_sync dut (.clk(clk), .rst(rst),
                  .hsync(hsync), .vsync(vsync),
                  .video_on(video_on), .x(x), .y(y));

    always #5 clk = ~clk;              // 100 MHz

    initial begin
        #100 rst = 0;
        #40_000_000 $finish;           // ch?y 40 ms (kho?ng 2 khung hình)
    end

    time t_h = 0, t_v = 0;
    always @(negedge hsync) begin
        if (t_h != 0)
            $display("hsync period = %0d ns (ky vong 32000)", $time - t_h);
        t_h = $time;
    end
    always @(negedge vsync) begin
        if (t_v != 0)
            $display("vsync period = %0d ns (ky vong 16800000)", $time - t_v);
        t_v = $time;
    end
endmodule