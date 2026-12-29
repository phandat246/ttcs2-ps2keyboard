
module ps2_rx (
    input  wire       clk,         // 100 MHz
    input  wire       rst,
    input  wire       ps2_clk,
    input  wire       ps2_data,
    output reg  [7:0] data,        
    output reg        rx_done,     
    output reg        parity_err   
);
    // 1. Dong bo ps2_clk, ps2_data vao clock he thong (chong metastability)
    reg [2:0] clk_q  = 3'b111;
    reg [1:0] dat_q  = 2'b11;
    always @(posedge clk) begin
        clk_q <= {clk_q[1:0], ps2_clk};
        dat_q <= {dat_q[0], ps2_data};
    end
    wire fall = clk_q[2] & ~clk_q[1];   // canh xuong cua ps2_clk
    wire d    = dat_q[1];

    // 2. Dich bit tai moi canh xuong
    reg [3:0]  cnt   = 0;               
    reg [7:0]  shreg = 0;
    reg        par   = 0;
    reg [15:0] idle  = 0;               

    always @(posedge clk) begin
        rx_done    <= 1'b0;
        parity_err <= 1'b0;

        if (rst) begin
            cnt  <= 0;
            idle <= 0;
        end else begin
            if (fall)            idle <= 0;
            else if (idle != 16'hFFFF) idle <= idle + 1;
            if (cnt != 0 && idle >= 16'd20000) cnt <= 0;

            if (fall) begin
                if (cnt == 0) begin
                    if (d == 1'b0) cnt <= 1;            
                end else if (cnt <= 8) begin
                    shreg[cnt-1] <= d;                  
                    cnt <= cnt + 1;
                end else if (cnt == 9) begin
                    par <= d;                           
                    cnt <= 10;
                end else begin                          
                    cnt <= 0;
                    if (d == 1'b1 && ((^shreg) ^ par) == 1'b1) begin
                        data    <= shreg;               
                        rx_done <= 1'b1;
                    end else
                        parity_err <= 1'b1;
                end
            end
        end
    end
endmodule
