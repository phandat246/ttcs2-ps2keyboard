// Testbench he thong: gia lap ban phim go "Hello VGA" <Enter> "ps2 123", roi luu 1 khung hinh ra frame.hex
module tb_top_ps2_vga;
    reg clk = 0, rst = 1, ps2_clk = 1, ps2_data = 1;
    wire [3:0] r, g, b; wire hs, vs;

    top_ps2_vga dut (.CLK100MHZ(clk), .btn_rst(rst), .ps2_clk(ps2_clk), .ps2_data(ps2_data),
                     .vga_r(r), .vga_g(g), .vga_b(b), .vga_hs(hs), .vga_vs(vs));
    always #5 clk = ~clk;

    task send_bit(input bt);
        begin ps2_data = bt; #5_000; ps2_clk = 0; #10_000; ps2_clk = 1; #5_000; end
    endtask
    task send_byte(input [7:0] v);
        integer i; reg p;
        begin
            p = ~(^v);
            send_bit(0);
            for (i = 0; i < 8; i = i + 1) send_bit(v[i]);
            send_bit(p); send_bit(1);
            #100_000;
        end
    endtask
    task key(input [7:0] sc);        begin send_byte(sc); send_byte(8'hF0); send_byte(sc); end endtask
    task skey(input [7:0] sc);       // co giu Shift
        begin send_byte(8'h12); send_byte(sc); send_byte(8'hF0); send_byte(sc); send_byte(8'hF0); send_byte(8'h12); end
    endtask

    initial begin
        #200 rst = 0;
        #100_000;
        skey(8'h33); key(8'h24); key(8'h4B); key(8'h4B); key(8'h44);   // H e l l o
        key(8'h29);                                                    // space
        skey(8'h2A); skey(8'h34); skey(8'h1C);                         // V G A
        key(8'h5A);                                                    // Enter
        key(8'h4D); key(8'h1B); key(8'h1E); key(8'h29);                // p s 2 space
        key(8'h16); key(8'h1E); key(8'h26);                            // 1 2 3
    end

    // Luu khung hinh: tre toa do 3 clock cho khop pipeline vga_text
    reg [9:0] x1, x2, x3, y1, y2, y3; reg v1, v2, v3;
    reg [11:0] img [0:307199];
    integer n, fd;
    initial for (n = 0; n < 307200; n = n + 1) img[n] = 0;
    always @(posedge clk) begin
        x1 <= dut.x; x2 <= x1; x3 <= x2;
        y1 <= dut.y; y2 <= y1; y3 <= y2;
        v1 <= dut.on; v2 <= v1; v3 <= v2;
        if ($time > 25_000_000 && v3) img[y3*640 + x3] <= {r, g, b};
    end
    initial begin
        #42_500_000;
        fd = $fopen("frame.hex", "w");
        for (n = 0; n < 307200; n = n + 1) $fwrite(fd, "%03x\n", img[n]);
        $fclose(fd);
        $finish;
    end
endmodule
