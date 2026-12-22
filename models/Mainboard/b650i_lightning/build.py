"""
ASRock B650I Lightning WiFi (AM5, DDR5 2 สล็อต, Mini-ITX 17.0 x 17.0 ซม.)
สเปก: https://pg.asrock.com/mb/AMD/B650I%20Lightning%20WiFi/index.us.asp
ผัง: https://www.club386.com/asrock-b650i-pg-lightning-wifi-review-dont-let-the-size-fool-you
  PCIe x16 ช่องเดียว / M.2 2 ช่อง (ช่องที่สองอยู่ด้านหลังบอร์ด) / SATA 2 / พอร์ตหลัง HDMI, USB 2.0 x4, USB 3.2 x3 + Type-C, LAN, Wi-Fi, เสียง
ตำแหน่งซ็อกเก็ต สล็อตแรม และแถวริมขวา วัดจากภาพมุมบนของ LDLC (https://media.ldlc.com/ld/products/00/06/08/35/LD0006083510.jpg)
  เทียบกับรูยึด ITX 4 รู: กลางซ็อกเก็ต (86.4, 69.6) มม. / สล็อตแรม 142.4 และ 151.7 มม. (ห่างกลางซ็อกเก็ต 56 มม.) ค่าคลาดราว ±1 มม.
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: บอร์ดเล็กดำด้าน ขีดม่วง
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H = D = 170.18
material("PCB", (24, 24, 28), 0.0, 0.55)
material("Line", (112, 116, 126), 0.0, 0.5)
material("Heatsink", (54, 55, 62), 0.6, 0.4)
material("Accent", (164, 108, 240), 0.1, 0.4)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "CFHJ")
am5(86.5, 69.5)
ram([142.4, 151.7], 76, "DDR5")
pcie(1, steel=True, snap=True)
m2(126, 140, snap=True)
# M.2 ช่องที่สองอยู่ใต้บอร์ด (เห็นเฉพาะตอนหมุนดูรูป)
box("Plastic", 118, 126, 108, 130, -1.2, 0)
io(6, ["button", "hdmi", "usb2", "usb2", "usb32", "typec", "lan3", "wifi", "audio"][:8], 1.2)
box("Plastic", -1.0, 12, 138, 151, T, T + 33)
for z, name in zip((5.5, 16.5, 27.5), ("JackPink", "JackGreen", "PortBlue")):
    g.cyl(name, 0, 0, 4.2, -2.4, -0.8, 16, matrix=Matrix.Translation((0, -144.5, T + z)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
armor("Heatsink", [(0.5, 3), (26, 3), (36, 12), (36, 120), (28, 130), (0.5, 130)], T + 36, T + 0.5, 2)
fins("Heatsink", 37, 53, 14, 118, T + 24, 4)
for k in range(2):
    line([(4, 66 + k * 8), (32, 42 + k * 8)], 2.6, "Accent" if k == 0 else "Line", T + 36, 0.4)
for k in range(5):
    line([(6 + k * 5.5, 100), (6 + k * 5.5, 122)], 1.6, "Line", T + 36, 0.3)
vrm(66, 14, 5, "out", 10, caps=False)
eps8(48.5, 6.5)
atx24(163.4, 37)
sata_up(162, 66, 2, "down")
header(160.5, 106, 2, 8, True)
header(157.3, 130, 5)
header(157.3, 140, 5)
header(134, 150, 6, 1)
header(134, 155, 5, 1)
chip(20, 144, 9)
label("B650I", 7, 148, 163, T)
label("DDR5", 4, 126, 75, T, 90)
line([(122, 100), (129, 112)], 1.4, "Accent")
line([(118, 104), (125, 116)], 1.4)
smd(67, 220, D, H)
finish("B650I_LIGHTNING", "b650i_lightning", __file__)
