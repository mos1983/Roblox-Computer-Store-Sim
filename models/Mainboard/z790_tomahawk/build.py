"""
MSI MAG Z790 TOMAHAWK WIFI (LGA1700, DDR5 4 สล็อต, ATX 304.8 x 243.84 มม.)
สเปก: https://www.msi.com/Motherboard/MAG-Z790-TOMAHAWK-WIFI/Specification
  PCIe x16 ช่อง 2 และ 7, x1 ช่อง 5 / M.2 4 ช่อง / SATA 7 / พอร์ตหลัง DP, HDMI, USB, Type-C, LAN 2.5G, Wi-Fi, เสียง + S/PDIF
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: รุ่นเรือธง เกราะไทเทเนียมเข้มเต็มบอร์ด เส้นทอง
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H, D = 304.8, 243.84
material("PCB", (20, 20, 23), 0.0, 0.55)
material("Line", (98, 101, 110), 0.2, 0.45)
material("Heatsink", (60, 62, 70), 0.75, 0.34)
material("Chipset", (46, 48, 55), 0.75, 0.34)
material("Accent", (230, 178, 74), 0.7, 0.32)
material("Text", (240, 226, 196), 0.0, 0.45)

board(H, D, "ACFGHJKLM")
lga1700(130, 86)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR5")
pcie(2, steel=True, snap=True)
pcie(5, "x1")
pcie(7)
m2(150, row(1), snap=True)
io(6, ["usb2", "usb2", "video", "usb3", "typec", "lan3", "wifi", "audio6"])
vrm(89, 58, 6)
armor("Heatsink", [(0.5, 3), (34, 3), (70, 30), (70, 122), (44, 150), (0.5, 150)], T + 36, T + 0.5, 2.4)
box("Heatsink", 70, 82, 38, 116, T + 6, T + 24)
for k in range(10):
    box("Hole", 69, 82.2, 41 + k * 7.6, 43 + k * 7.6, T + 12, T + 24.2)
line([(6, 70), (34, 42), (62, 42)], 2.4, "Accent", T + 36, 0.4)
line([(6, 82), (38, 50), (62, 50)], 1.4, "Line", T + 36, 0.4)
line([(6, 140), (40, 140), (64, 116), (64, 84)], 1.4, "Accent", T + 36, 0.4)
for k in range(5):
    line([(10, 96 + k * 7), (30, 96 + k * 7)], 2.2, "Line", T + 36, 0.4)
armor("Heatsink", [(72, 3), (162, 3), (162, 18), (154, 27), (84, 27), (72, 18)], T + 26, chamfer=1.8)
line([(90, 22), (128, 22), (142, 8), (156, 8)], 1.8, "Accent", T + 26, 0.4)
for k in range(6):
    cap(96 + k * 11, 33)
eps8(58, 10)
atx24(236, 80)
armor("Chipset", [(34, 193.5), (134, 193.5), (152, 211.5), (152, 234), (46, 234), (34, 222)], T + 9, T + 1, 1.4)  # เกราะ M.2 ช่อง 2
line([(42, 200), (122, 200), (142, 220)], 1.4, "Accent", T + 9, 0.35)
for k in range(5):
    line([(52 + k * 9, 226), (64 + k * 9, 208)], 2.2, "Line", T + 9, 0.35)
armor("Heatsink", [(140, 190), (228, 190), (228, 250), (214, 250), (160, 250), (160, 208)], T + 10, T + 0.5, 1.6)
label("Z790", 15, 195, 216, T + 10)
line([(168, 234), (190, 234), (200, 244), (222, 244)], 1.8, "Accent", T + 10, 0.4)
armor("Chipset", [(34, 254), (222, 254), (230, 262), (230, 274), (42, 274), (34, 266)], T + 9, T + 1, 1.4)  # เกราะ M.2 ช่อง 3-4
line([(42, 262), (112, 262), (118, 268), (222, 268)], 1.4, "Accent", T + 9, 0.35)
battery(86, 244.5)
chip(124, 243, 10)
chip(146, 286, 9)
sata_edge(D, 196, 2)
sata_up(186, 280, 2)
audio(14, 256, 5)
header(30, 297, 9)
header(62, 297, 5)
header(84, 297, 9)
header(116, 297, 9)
header(148, 297, 9)
header(230, 120, 2, 8, True)
label("DDR5", 4, 172, 81, T, 90)
smd(68, 340, D, H)
finish("Z790_TOMAHAWK", "z790_tomahawk", __file__)
