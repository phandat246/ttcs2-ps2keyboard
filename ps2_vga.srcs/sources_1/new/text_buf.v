// text_buf.v - Bo nho van ban 80x30 ky tu + con tro. Nhan ascii/key_valid tu ps2_decoder.
// Enter (0D): xuong dong. Backspace (08): lui 1 o va xoa. Het man hinh thi quay ve dong dau (khong cuon).
module text_buf (
    input  wire        clk,
    input  wire        rst,
    input  wire        key_valid,
    input  wire [7:0]  ascii,
    input  wire [11:0] rd_addr,     // dia chi doc cho VGA: y_cell*80 + x_cell
    output reg  [6:0]  rd_data,     // ky tu doc ra (tre 1 clock)
    output reg  [6:0]  cur_x,       // 0..79
    output reg  [4:0]  cur_y        // 0..29
);
    reg [6:0] mem [0:2399];
    integer i;
    initial for (i = 0; i < 2400; i = i + 1) mem[i] = 7'h20;   // toan khoang trang

    function [11:0] addr(input [4:0] yy, input [6:0] xx);
        addr = yy * 12'd80 + xx;
    endfunction

    wire [4:0] y_next = (cur_y == 5'd29) ? 5'd0 : cur_y + 5'd1;

    initial begin cur_x = 0; cur_y = 0; end

    always @(posedge clk) begin
        if (rst) begin
            cur_x <= 0;
            cur_y <= 0;
        end else if (key_valid) begin
            if (ascii == 8'h0D) begin                         // Enter
                cur_x <= 0;
                cur_y <= y_next;
            end else if (ascii == 8'h08) begin                // Backspace
                if (cur_x != 0) begin
                    cur_x <= cur_x - 1;
                    mem[addr(cur_y, cur_x - 7'd1)] <= 7'h20;
                end else if (cur_y != 0) begin
                    cur_y <= cur_y - 1;
                    cur_x <= 7'd79;
                    mem[addr(cur_y - 5'd1, 7'd79)] <= 7'h20;
                end
            end else begin                                    // ky tu in duoc
                mem[addr(cur_y, cur_x)] <= ascii[6:0];
                if (cur_x == 7'd79) begin
                    cur_x <= 0;
                    cur_y <= y_next;
                end else
                    cur_x <= cur_x + 1;
            end
        end
        rd_data <= (rd_addr < 12'd2400) ? mem[rd_addr] : 7'h20;
    end
endmodule
