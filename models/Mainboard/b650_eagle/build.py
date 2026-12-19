"""
GIGABYTE B650 EAGLE AX (AM5, DDR5 4 สล็อต, ATX 30.5 x 24.4 ซม.)
สเปก: https://www.gigabyte.com/Motherboard/B650-EAGLE-AX-rev-10-11/sp
  PCIe x16 ช่อง 2 และ 5-7 (ช่อง 5-7 วิ่ง x1) / M.2 3 ช่อง / SATA 4 / พอร์ตหลัง DP, HDMI, USB 2.0 x6, USB 3.2 x2, Type-C, LAN, Wi-Fi, เสียง 3
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะเทาอมเขียวเหลี่ยมคม แผ่นเกราะ M.2 สีเทาอ่อน ขีดเขียวมิ้นต์
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H, D = 304.8, 243.84
material("PCB", (27, 28, 33), 0.0, 0.55)
material("Line", (134, 140, 152), 0.0, 0.5)
material("Heatsink", (82, 94, 92), 0.5, 0.42)
material("Chipset", (104, 110, 124), 0.5, 0.42)
material("Accent", (96, 224, 186), 0.1, 0.4)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "ACFGHJKLM")
am5(125, 86)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR5")
pcie(2, steel=True, snap=True)
for slot in (5, 6, 7):
    pcie(slot)
m2(148, row(1), snap=True)
io(6, ["video", "ps2usb", "usb2", "wifi", "usb32", "typec", "lan2", "audio"])
vrm(88, 40, 8, caps=False)
armor("Heatsink", [(0.5, 3), (36, 3), (54, 26), (54, 118), (34, 150), (0.5, 150)], T + 35, T + 0.5, 2)
fins("Plastic", 56, 79, 28, 124, T + 24, 6)
line([(5, 30), (30, 30), (48, 56), (48, 92)], 2.2, "Line", T + 35, 0.4)
line([(5, 40), (26, 40), (40, 60), (40, 100), (14, 140)], 2.2, "Accent", T + 35, 0.4)
armor("Heatsink", [(80, 4), (158, 4), (162, 10), (154, 24), (86, 24)], T + 24)
for k in range(4):
    line([(98 + k * 7, 21), (104 + k * 7, 7)], 2.0, "Accent" if k == 0 else "Line", T + 24, 0.4)
eps8(58, 10)
atx24(236, 80)
armor("Chipset", [(16, 192), (140, 192), (150, 202), (150, 230), (138, 236.5), (16, 236.5)], T + 8, T + 1, 1.2)  # เกราะ M.2 ช่อง 2-3
for pts_, name in (([(20, 198), (70, 198), (84, 212), (136, 212)], "Line"), ([(20, 206), (64, 206), (78, 220), (130, 220)], "Accent"), ([(20, 230), (56, 230), (66, 222)], "Line")):
    line(pts_, 1.8, name, T + 8, 0.35)
armor("Heatsink", [(158, 190), (214, 190), (222, 200), (222, 256), (178, 256), (158, 232)], T + 9.5, T + 0.5, 1.5)
line([(164, 230), (184, 252)], 2.4, "Accent", T + 9.5, 0.4)
label("B650", 14, 190, 216, T + 9.5)
battery(224, 274)
chip(140, 262, 12)
chip(172, 276, 9)
sata_edge(D, 206, 2)
audio(118, 250, 4)
header(26, 297, 9)
header(58, 297, 5)
header(80, 297, 9)
header(112, 297, 9)
header(146, 297, 9)
header(186, 296, 9)
header(230, 120, 2, 8, True)
label("DDR5", 4, 172, 81, T, 90)
smd(66, 340, D, H)
finish("B650_EAGLE_AX", "b650_eagle_ax", __file__)
