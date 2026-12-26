`timescale 1ns/1ps
// Testbench cho ps2_decoder: cap truc tiep byte nhu ps2_rx se cap (khong can mo phong timing PS/2)
module tb_ps2_decoder;
    reg clk = 0, rst = 1;
    reg rx_done = 0;
    reg [7:0] rx_data = 0;
    wire [7:0] ascii;
    wire key_valid;
 
    ps2_decoder dut (.clk(clk), .rst(rst), .rx_done(rx_done), .rx_data(rx_data),
                     .ascii(ascii), .key_valid(key_valid));
 
    always #5 clk = ~clk;
 
    task feed(input [7:0] code);
        begin
            @(posedge clk); rx_data <= code; rx_done <= 1;
            @(posedge clk); rx_done <= 0;
            repeat (5) @(posedge clk);
        end
    endtask
 
    always @(posedge clk)
        if (key_valid) $display("%0t ns: ascii = %h (%s)", $time, ascii,
                                (ascii >= 8'h20) ? {ascii} : "ctl");
 
    initial begin
        repeat (5) @(posedge clk);
        rst = 0;
        // Nhan va nha 'a': ky vong 61 (chi 1 ky tu, khong lap khi nha phim)
        feed(8'h1C); feed(8'hF0); feed(8'h1C);
        // Giu Shift, nhan 'a' -> 'A' (41), nha 'a', nha Shift
        feed(8'h12); feed(8'h1C); feed(8'hF0); feed(8'h1C); feed(8'hF0); feed(8'h12);
        // Enter: 0d
        feed(8'h5A); feed(8'hF0); feed(8'h5A);
        // So 0: 30
        feed(8'h45); feed(8'hF0); feed(8'h45);
        // Backspace: 08
        feed(8'h66); feed(8'hF0); feed(8'h66);
        // Phim mo rong (mui ten phai: E0 74) -> khong in gi
        feed(8'hE0); feed(8'h74); feed(8'hE0); feed(8'hF0); feed(8'h74);
        // Sau Shift da nha, 'a' lai la chu thuong: 61
        feed(8'h1C); feed(8'hF0); feed(8'h1C);
        repeat (10) @(posedge clk);
        $finish;
    end
endmodule
 
