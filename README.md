# Giao tiếp bàn phím PS/2 nhập liệu và hiển thị màn hình VGA trên Digilent Arty A7-35T

**FPGA PS/2 Keyboard Input and VGA Text Display on Digilent Arty A7-35T (Verilog HDL, Vivado 2022.2)**

- **Học phần:** Thực tập cơ sở 2
- **Sinh viên thực hiện:** Phan Tiến Đạt, lớp L02, Khoa Điện tử Vi mạch, Học viện Kỹ thuật Mật mã
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Video demo:** _(dán link YouTube khi có)_

## 1. Tổng quan thiết kế

Hệ thống nhận ký tự từ bàn phím PS/2 và hiển thị lên màn hình VGA ở chế độ văn bản (80 cột × 30 hàng, ô ký tự 8×16, chữ trắng nền đen). Toàn bộ thiết kế chạy trên một xung nhịp 100 MHz; xung điểm ảnh 25 MHz được tạo bằng xung cho phép (clock enable) nên không có miền xung nhịp thứ hai.

| Khối | File | Chức năng |
|---|---|---|
| `top_ps2_vga` | `rtl/top_ps2_vga.v` | Khối cao nhất, ghép các khối |
| `ps2_rx` | `rtl/ps2_rx.v` | Nhận khung PS/2 11 bit, kiểm tra parity/stop, tự đồng bộ lại sau 200 µs |
| `ps2_decoder` | `rtl/ps2_decoder.v` | Đổi scancode set 2 sang ASCII; xử lý `F0`, `E0`, Shift |
| `text_buf` | `rtl/text_buf.v` | Bộ nhớ ký tự 80×30, con trỏ, Enter, Backspace |
| `vga_sync` | `rtl/vga_sync.v` | Tạo hsync/vsync và toạ độ điểm ảnh, VGA 640×480 @ 60 Hz |
| `vga_text` | `rtl/vga_text.v` | Đường ống 3 tầng tạo điểm ảnh, con trỏ nhấp nháy |
| `font_rom` | `rtl/font_rom.v` | ROM phông chữ 8×16, 128 ký tự (sinh bằng `tools/gen_font.py`) |

Phím được hỗ trợ: `a`-`z` (giữ Shift ra chữ hoa), `0`-`9`, Space, Enter, Backspace.

## 2. Phần cứng và đấu nối

Kit Arty A7-35T không có sẵn cổng PS/2 và VGA nên dùng: mô-đun **Pmod VGA** (cắm JB và JC), **ổ cắm PS/2** và **mạch chuyển mức 5 V sang 3,3 V dùng BSS138** (4 kênh).

| Tín hiệu | Ổ PS/2 | Mạch chuyển mức | Kit Arty A7 |
|---|---|---|---|
| DATA | Chân 1 | HV1 → LV1 | JA1 (G13) |
| CLK | Chân 5 | HV2 → LV2 | JA2 (B11) |
| +5 V | Chân 4 | 5V (cột HV) | 5V0 |
| 3,3 V | — | 3V3 (cột LV) | JA6 (3V3) |
| GND | Chân 3 | GND (cả hai cột) | GND |

Gán chân VGA và điều khiển (xem `constraints/arty_a7_35t.xdc`):

| Cổng | Vị trí | Chân FPGA |
|---|---|---|
| `CLK100MHZ` | Thạch anh 100 MHz | E3 |
| `btn_rst` | Nút `btn[0]` | D9 |
| `vga_r[0..3]` | JB, chân 1-4 | E15, E16, D15, C15 |
| `vga_b[0..3]` | JB, chân 7-10 | J17, J18, K15, J15 |
| `vga_g[0..3]` | JC, chân 1-4 | U12, V12, V10, V11 |
| `vga_hs`, `vga_vs` | JC, chân 7, 8 | U14, V14 |

Điều khiển: nút `btn[0]` là reset.

## 3. Kết quả

### 3.1 Mô phỏng (Vivado XSim / Icarus Verilog)

| Testbench | Kết quả (tự kiểm tra, in PASS) |
|---|---|
| `sim/tb_ps2_rx.v` | Nhận đúng `1C`, `F0`, `1C`, `5A`; khung sai parity bị loại và báo `parity_err` |
| `sim/tb_ps2_decoder.v` | ASCII lần lượt `61`, `41`, `0D`, `30`, `08`, `42`, `61`, `65`, `20`; phím mở rộng và phím không hỗ trợ bị bỏ qua |
| `sim/tb_text_buf.v` | Ghi ký tự, Backspace, Enter, tự xuống dòng ở cột 79, quay về hàng đầu sau hàng 29 |
| `sim/tb_font_rom.v` | Dấu cách trống; mọi ký tự `21` đến `7E` đều có điểm sáng |
| `sim/tb_vga_sync.v` | hsync 32 µs (rộng 3,84 µs), vsync 16,8 ms (rộng 64 µs), vị trí xung đúng |
| `sim/tb_vga_text.v` | 2 000 000 điểm ảnh khớp với phông chữ, hsync/vsync khớp đường ống |
| `sim/tb_top_ps2_vga.v` | Gõ "Hello VGA", Enter, "ps2 123": bộ nhớ ký tự và con trỏ đúng |

Hướng dẫn chạy và danh sách tín hiệu cho cửa sổ sóng: `sim/HUONG_DAN_TESTBENCH.md`.

![ps2_decoder](images/simulation/sim_decoder_vivado.png)
![vga_sync](images/simulation/sim_vga_sync_vivado.png)
![top](images/simulation/sim_top_vivado.png)

### 3.2 Tổng hợp và thời gian (Vivado 2022.2, xc7a35ticsg324-1L)

| Chỉ tiêu | Sau tổng hợp | Sau thực thi |
|---|---|---|
| WNS | 1,227 ns | 0,160 ns |
| WHS | 0,131 ns | 0,122 ns |
| WPWS | 3,750 ns | 3,750 ns |

Mọi ràng buộc thời gian đều đạt ở 100 MHz.

| Tài nguyên (sau thực thi) | Đã dùng | Sẵn có |
|---|---|---|
| Slice LUT | 1354 | 20 800 |
| Slice Register | 158 | 41 600 |
| F7 Mux / F8 Mux | 305 / 19 | 16 300 / 8 150 |
| Block RAM | 0,5 | 50 |
| IO | 18 | 210 |
| BUFGCTRL | 1 | 32 |

### 3.3 Kiểm tra trên kit
<img width="960" height="1280" alt="image" src="https://github.com/user-attachments/assets/bf660012-2821-421b-ab9a-bc194238146d" />

Gõ từ bàn phím PS/2 thật, màn hình VGA hiển thị đúng chuỗi ký tự (ví dụ `dt070207`) kèm con trỏ nhấp nháy. 
<img width="864" height="1152" alt="image" src="https://github.com/user-attachments/assets/b0b99d06-7c8f-4b76-9e61-f03d6eac9107" />


## 4. Cách chạy lại

1. Tạo project Vivado 2022.2, chọn chip `xc7a35ticsg324-1L`.
2. Thêm các file trong `rtl/` (Design Sources), `sim/` (Simulation Sources) và `constraints/arty_a7_35t.xdc` (Constraints).
3. Chạy mô phỏng với `tb_top_ps2_vga` (`run all`), sau đó Generate Bitstream và nạp lên kit, hoặc nạp thẳng file trong `bitstream/`.

## 5. Hạn chế

- Chưa cuộn màn hình: hết hàng cuối thì con trỏ quay về hàng đầu và không xóa nội dung cũ.
- Chưa hỗ trợ dấu câu, phím mũi tên và các phím mở rộng.
