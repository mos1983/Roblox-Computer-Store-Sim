"""
MSI PRO B760M-A WIFI (LGA1700, DDR5 4 สล็อต, mATX 243.84 x 243.84 มม.)
สเปก: https://www.msi.com/Motherboard/PRO-B760M-A-WIFI/Specification
  PCIe x16 ช่อง 1 และ 4, x1 ช่อง 3 / M.2 2 ช่อง / SATA 4 / พอร์ตหลัง PS/2, USB 2.0, DP, HDMI, USB 3.2, LAN 2.5G, Wi-Fi, เสียง
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะเทาเหล็กลายเส้นเฉียง ขีดน้ำเงิน
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H = D = 243.84
material("PCB", (24, 25, 29), 0.0, 0.55)
material("Line", (128, 133, 142), 0.0, 0.5)
material("Heatsink", (78, 82, 91), 0.6, 0.38)
material("Chipset", (52, 55, 62), 0.6, 0.4)
material("Accent", (62, 134, 232), 0.1, 0.4)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "BCFHJLMS")
lga1700(126, 86)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR5")
pcie(1, steel=True, snap=True)
pcie(3, "x1")
pcie(4)
m2(126, 144, snap=True)
m2(152, row(3))
io(4, ["ps2", "usb2", "dp", "hdmi", "usb3", "lan3", "wifi", "audio"])
vrm(84, 57, 6)
vrm(100, 33, 6, "out")
armor("Heatsink", [(20, 34), (68, 34), (78, 44), (78, 106), (62, 130), (20, 130)], T + 26)
box("Heatsink", 78, 81, 46, 104, T + 6, T + 18)
for k in range(8):  # ลายเส้นเฉียงบนเกราะ
    line([(24, 54 + k * 8), (42, 36 + k * 8)] if k < 2 else [(24, 54 + k * 8), (74, 4 + k * 8)] if k > 5 else [(24, 54 + k * 8), (24 + (k - 1) * 9, 54 + k * 8 - (k - 1) * 9)], 0.9, "Line", T + 26)
line([(26, 126), (61, 126), (75, 105)], 2.2, "Accent", T + 26)
armor("Heatsink", [(72, 2), (160, 2), (160, 24), (154, 29), (72, 29)], T + 24)
for k in range(4):
    line([(128 + k * 6, 25), (142 + k * 6, 5)], 1.6, "Accent" if k == 3 else "Line", T + 24)
eps8(50, 11)
atx24(236, 80)
chip_pts = rect(170, 216, 178, 222, 9)
armor("Chipset", chip_pts, T + 6, T)
for k in range(8):
    line([(177 + k * 4.6, 182), (177 + k * 4.6, 218)], 2.4, "Chipset", T + 6, 3.2)
battery(52, 182)
chip(98, 187, 13)
chip(140, 226, 9)
sata_edge(D, 178, 2)
audio(46, 199, 3)
header(30, 236, 9)
header(62, 236, 5)
header(86, 236, 9)
header(116, 236, 4)
header(228, 122, 2, 8, True)
label("B760M", 9, 116, 178, T)
label("DDR5", 4, 172, 81, T, 90)
smd(64, 300, D, H)
finish("PRO_B760M_A", "b760m_a", __file__)
