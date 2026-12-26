## arty_full.xdc - he thong day du: PS/2 (Pmod PS2 tren JA) + VGA (Pmod VGA tren JB, JC)
## Dung THAY cho arty_vga.xdc / arty_ps2.xdc (chi bat 1 file .xdc)
## Clock 100 MHz
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { CLK100MHZ }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { CLK100MHZ }];

## Reset = nut btn[0]
set_property -dict { PACKAGE_PIN D9 IOSTANDARD LVCMOS33 } [get_ports { btn_rst }];

## Pmod VGA - cong J1 cam vao JB: R0..R3 (chan 1-4), B0..B3 (chan 7-10)
set_property -dict { PACKAGE_PIN E15 IOSTANDARD LVCMOS33 } [get_ports { vga_r[0] }]; # jb[0]
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports { vga_r[1] }]; # jb[1]
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 } [get_ports { vga_r[2] }]; # jb[2]
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 } [get_ports { vga_r[3] }]; # jb[3]
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports { vga_b[0] }]; # jb[4]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports { vga_b[1] }]; # jb[5]
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports { vga_b[2] }]; # jb[6]
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports { vga_b[3] }]; # jb[7]

## Pmod VGA - cong J2 cam vao JC: G0..G3 (chan 1-4), HS (chan 7), VS (chan 8)
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { vga_g[0] }]; # jc[0]
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { vga_g[1] }]; # jc[1]
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports { vga_g[2] }]; # jc[2]
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports { vga_g[3] }]; # jc[3]
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports { vga_hs }];   # jc[4]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports { vga_vs }];   # jc[5]

## Pmod PS2 tren JA: KIEM TRA bang chan Pmod PS2 cua Digilent; neu CLK/DATA nguoc thi hoan doi 2 ten cong
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { ps2_data }]; # ja[0] (chan 1)
set_property -dict { PACKAGE_PIN B11 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { ps2_clk }];  # ja[1] (chan 2)