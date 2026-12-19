"""
ASUS PRIME H610M-K D4 (LGA1700, DDR4 2 สล็อต, mATX 23.4 x 20.3 ซม.)
สเปก: https://www.asus.com/motherboards-components/motherboards/prime/prime-h610m-k-d4/techspec/
  PCIe x16 ช่อง 1, x1 ช่อง 3 / M.2 1 ช่อง / SATA 4 / พอร์ตหลัง PS/2, USB 2.0 x4, USB 3.2 x2, VGA, HDMI, LAN, เสียง 3
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: บอร์ดประหยัด เส้นเฉียงสีเงิน ไม่มีฮีตซิงก์ภาคจ่ายไฟ
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H, D = 234, 203
material("PCB", (24, 26, 30), 0.0, 0.55)
material("Line", (176, 181, 190), 0.0, 0.45)
material("Chipset", (196, 200, 206), 0.9, 0.35)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "BCFHJS")
lga1700(109, 88)
ram([160.5, 169.9], 81, "DDR4")
pcie(1, snap=True)
pcie(3, "x1")
m2(126, 144, snap=True)
io(4, ["ps2", "usb2", "vga", "hdmi", "lan", "usb2", "audio"])
for k in range(6):  # เส้นเฉียงลายประจำบอร์ด
    line([(22 + k * 6, 30), (44 + k * 6, 52)], 1.1)
    line([(116 + k * 9, 170), (154 + k * 9, 208)], 1.1)
for k in range(5):
    line([(30 + k * 5, 196), (58 + k * 5, 224)], 1.1)
    line([(178 + k * 3.4, 112), (186 + k * 3.4, 120)], 1.1)
vrm(63, 60, 5)
vrm(82, 22, 4, "out", flip=1)
eps8(52, 9)
atx24(194, 81)
fins("Chipset", 120, 148, 180, 208, T + 9, 7, z0=T, base=4)
battery(28, 182)
chip(82, 184, 13)
chip(60, 214, 8)
sata_up(108, 222, 3)
sata_up(191, 138, 1, "down")
audio(14, 212, 4)
header(40, 224, 9)
header(72, 224, 5)
header(186, 212, 5)
header(188, 188, 4, 2)
label("H610M", 8, 88, 172, T)
label("DDR4", 4, 150, 81, T, 90)
smd(61, 260, D, H)
finish("H610M_K_D4", "h610m_k_d4", __file__)
