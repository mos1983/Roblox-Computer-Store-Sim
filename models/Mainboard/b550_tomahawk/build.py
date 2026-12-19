"""
MSI MAG B550 TOMAHAWK (AM4, DDR4 4 สล็อต, ATX)
สเปก: https://storage-asset.msi.com/datasheet/mb/hk/MAG-B550-TOMAHAWK.pdf (ระบุแค่ ATX ใช้ขนาดมาตรฐาน 305 x 244 มม.)
  PCIe x16 ช่อง 2 และ 5, x1 ช่อง 3-4 / M.2 2 ช่อง / SATA 6 / LAN 2.5G + 1G
ผังและฮีตซิงก์: https://www.kitguru.net/components/motherboard/luke-hill/msi-mag-b550-tomahawk-motherboard-review/all/1
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: เกราะเหล็กดำแนวทหาร แถบทราย
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H, D = 304.8, 243.84
material("PCB", (23, 24, 26), 0.0, 0.55)
material("Line", (92, 96, 98), 0.0, 0.5)
material("Heatsink", (66, 69, 70), 0.6, 0.42)
material("Chipset", (48, 50, 52), 0.6, 0.42)
material("Accent", (206, 176, 118), 0.2, 0.45)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "ACFGHJKLM")
am4(125, 84)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR4")
pcie(2, steel=True, snap=True)
pcie(3, "x1")
pcie(4, "x1")
pcie(5)
m2(146, row(1), snap=True, length=80)
io(6, ["button", "ps2", "usb2", "video", "lan", "lan3", "typec", "audio6"])
vrm(88, 44, 8, caps=False)
armor("Heatsink", [(0.5, 3), (30, 3), (64, 34), (64, 128), (46, 150), (0.5, 150)], T + 35, T + 0.5, 2)
fins("Heatsink", 64, 80, 40, 122, T + 22, 8, "out")
for k in range(3):
    line([(6, 60 + k * 9), (58, 34 + k * 9)], 3.4, "Accent" if k == 1 else "Line", T + 35, 0.4)
for k in range(6):
    line([(8 + k * 6, 112), (8 + k * 6, 140)], 2.4, "Line", T + 35, 0.4)
armor("Heatsink", [(78, 3), (164, 3), (158, 24), (84, 24)], T + 25)
for k in range(4):
    line([(128 + k * 6.5, 21), (136 + k * 6.5, 6)], 2.2, "Accent" if k == 3 else "Line", T + 25, 0.4)
for k in range(7):
    cap(92 + k * 9.5, 30)
eps8(54, 10)
atx24(236, 80)
armor("Chipset", [(146, 196), (228, 196), (228, 262), (168, 262), (146, 240)], T + 9.5, T + 0.5, 1.5)
line([(150, 228), (182, 260)], 4, "Accent", T + 9.5, 0.4)
line([(162, 228), (194, 260)], 1.6, "Line", T + 9.5, 0.4)
label("B550", 13, 198, 218, T + 9.5)
armor("Chipset", [(34, 254.6), (136, 254.6), (146, 264), (146, 273), (34, 273)], T + 9, T + 1, 1)  # เกราะ M.2 ช่องล่าง
line([(40, 264), (96, 264)], 1.6, "Accent", T + 9, 0.3)
battery(122, 218)
chip(86, 212, 12)
chip(110, 284, 9)
sata_edge(D, 196, 2)
sata_up(196, 292, 2)
audio(16, 276, 5)
header(40, 297, 9)
header(72, 297, 5)
header(94, 297, 9)
header(126, 297, 9)
header(230, 120, 2, 8, True)
for k in range(5):
    line([(54 + k * 6, 278), (72 + k * 6, 292)], 1.6)
label("DDR4", 4, 172, 81, T, 90)
smd(65, 340, D, H)
finish("B550_TOMAHAWK", "b550_tomahawk", __file__)
