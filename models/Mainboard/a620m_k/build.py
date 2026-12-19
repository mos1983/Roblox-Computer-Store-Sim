"""
ASUS PRIME A620M-K (AM5, DDR5 2 สล็อต, mATX 22.6 x 22.1 ซม.)
สเปก: https://www.asus.com/motherboards-components/motherboards/prime/prime-a620m-k/techspec
  PCIe x16 ช่อง 2, x1 ช่อง 1 / M.2 1 ช่อง / SATA 4 / พอร์ตหลัง PS/2, USB 2.0 x2, USB 3.2 x4, VGA, HDMI, LAN, เสียง 3
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: บอร์ดประหยัด เส้นโค้งสีฟ้าอ่อน ชิปเซ็ตสีเงิน
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H, D = 226, 221
material("PCB", (22, 27, 36), 0.0, 0.55)
material("Line", (128, 178, 214), 0.0, 0.45)
material("Chipset", (196, 200, 206), 0.9, 0.35)
material("Text", (236, 238, 242), 0.0, 0.45)


def arc(co, cd, r, a0, a1, n=12):
    line([(co + r * math.cos(math.radians(a0 + (a1 - a0) * k / n)), cd + r * math.sin(math.radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)], 0.9)


board(H, D, "BCFHJS")
am5(122, 84)
ram([184, 193.4], 81, "DDR5")
pcie(1, "x1")
pcie(2, snap=True)
m2(154, 160, snap=True)
io(4, ["ps2", "usb2", "vga", "hdmi", "usb3", "lan", "audio"])
for k in range(5):
    arc(230, 240, 96 + k * 5, 197, 228)
    arc(30, 240, 58 + k * 5, 296, 340)
    arc(20, -10, 46 + k * 5, 22, 60)
vrm(66, 40, 6, pitch=13)
vrm(94, 18, 4, "out", caps=False)
eps8(56, 9)
atx24(213, 81)
fins("Chipset", 170, 200, 176, 206, T + 9, 7, z0=T, base=4)
battery(74, 204)
chip(122, 200, 12)
chip(36, 190, 8)
sata_up(112, 214, 4)
audio(16, 198, 4)
header(30, 216, 9)
header(86, 217, 4)
header(206, 180, 4)
header(208, 124, 2, 5)
label("A620M", 8, 38, 122, T)
label("DDR5", 4, 173, 81, T, 90)
smd(62, 260, D, H)
finish("A620M_K", "a620m_k", __file__)
