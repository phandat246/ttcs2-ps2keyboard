// ps2_decoder.v - Doi scancode set 2 (tu ps2_rx) thanh ma ASCII
// - Bo qua ma nha phim (F0 + ma phim) va phim mo rong (E0 + ma phim)
// - Shift trai (12) / phai (59): chu hoa
// - Ho tro: a-z, 0-9, Space, Enter (0D), Backspace (08)
module ps2_decoder (
    input  wire       clk,
    input  wire       rst,
    input  wire       rx_done,       // tu ps2_rx
    input  wire [7:0] rx_data,
    output reg  [7:0] ascii,
    output reg        key_valid      // xung 1 chu ky khi co ky tu moi
);
    reg brk   = 0;                   // vua nhan F0: ma tiep theo la nha phim
    reg ext   = 0;                   // vua nhan E0: phim mo rong
    reg shift = 0;

    // Bang tra: scancode -> ASCII (chu thuong); 0 = khong ho tro
    function [7:0] lookup(input [7:0] sc);
        case (sc)
            8'h1C: lookup = "a"; 8'h32: lookup = "b"; 8'h21: lookup = "c";
            8'h23: lookup = "d"; 8'h24: lookup = "e"; 8'h2B: lookup = "f";
            8'h34: lookup = "g"; 8'h33: lookup = "h"; 8'h43: lookup = "i";
            8'h3B: lookup = "j"; 8'h42: lookup = "k"; 8'h4B: lookup = "l";
            8'h3A: lookup = "m"; 8'h31: lookup = "n"; 8'h44: lookup = "o";
            8'h4D: lookup = "p"; 8'h15: lookup = "q"; 8'h2D: lookup = "r";
            8'h1B: lookup = "s"; 8'h2C: lookup = "t"; 8'h3C: lookup = "u";
            8'h2A: lookup = "v"; 8'h1D: lookup = "w"; 8'h22: lookup = "x";
            8'h35: lookup = "y"; 8'h1A: lookup = "z";
            8'h45: lookup = "0"; 8'h16: lookup = "1"; 8'h1E: lookup = "2";
            8'h26: lookup = "3"; 8'h25: lookup = "4"; 8'h2E: lookup = "5";
            8'h36: lookup = "6"; 8'h3D: lookup = "7"; 8'h3E: lookup = "8";
            8'h46: lookup = "9";
            8'h29: lookup = " ";           // Space
            8'h5A: lookup = 8'h0D;         // Enter
            8'h66: lookup = 8'h08;         // Backspace
            default: lookup = 8'h00;
        endcase
    endfunction

    wire [7:0] base = lookup(rx_data);
    wire is_letter  = (base >= "a") && (base <= "z");

    always @(posedge clk) begin
        key_valid <= 1'b0;
        if (rst) begin
            brk <= 0; ext <= 0; shift <= 0;
        end else if (rx_done) begin
            if (rx_data == 8'hF0) begin
                brk <= 1;
            end else if (rx_data == 8'hE0) begin
                ext <= 1;
            end else begin
                if (rx_data == 8'h12 || rx_data == 8'h59) begin
                    shift <= ~brk;                     // nhan: 1, nha: 0
                end else if (!brk && !ext && base != 8'h00) begin
                    ascii     <= (shift && is_letter) ? (base - 8'd32) : base;
                    key_valid <= 1'b1;
                end
                brk <= 0;
                ext <= 0;
            end
        end
    end
endmodule
