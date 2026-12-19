"""
MSI B550M PRO-VDH WIFI (AM4, DDR4 4 สล็อต, mATX 24.4 x 24.4 ซม.)
สเปก: https://www.msi.com/Motherboard/B550M-PRO-VDH-WIFI/Specification และ https://www.jbhifi.com.au/products/msi-b550m-pro-vdh-wifi-am4-matx-motherboard-b550m-pro-vdh-wifi
  PCIe x16 ช่อง 1, x1 ช่อง 3-4 / M.2 2 ช่อง / SATA 4 / รูยึด 8 (จำนวน USB หลังเครื่องแต่ละแหล่งไม่ตรงกัน ใช้ชุดที่ใกล้ภาพที่สุด)
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: ฮีตซิงก์ครีบดำ ขีดส้ม
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H = D = 243.84
material("PCB", (25, 25, 28), 0.0, 0.55)
material("Line", (108, 112, 120), 0.0, 0.5)
material("Heatsink", (36, 38, 43), 0.5, 0.45)
material("Chipset", (36, 38, 43), 0.5, 0.45)
material("Accent", (236, 120, 40), 0.1, 0.4)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "BCFHJLMS")
am4(121, 78)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR4")
pcie(1, steel=True, snap=True)
pcie(3, "x1")
pcie(4, "x1")
m2(134, 144, snap=True)
m2(152, row(3))
io(4, ["ps2", "usb2", "video", "usb3", "typec", "lan", "wifi", "audio"])
vrm(80, 40, 7, caps=False)
fins("Heatsink", 34, 70, 26, 116, T + 22, 8)
box("Accent", 33.5, 70.5, 108, 111, T + 5.4, T + 22.4)
vrm(98, 16, 5, "out", caps=False)
for k in range(5):
    cap(88, 46 + k * 11)
eps8(52, 11)
atx24(236, 80)
fins("Chipset", 168, 216, 174, 218, T + 9.5, 9, "out", z0=T, base=3.5)
box("Accent", 167.5, 216.5, 211, 213.5, T, T + 9.9)
battery(52, 184)
chip(124, 222, 12)
chip(90, 218, 9)
sata_edge(D, 176, 1)
sata_up(196, 234, 2)
audio(18, 204, 4)
header(30, 236, 9)
header(62, 236, 5)
header(86, 236, 9)
header(230, 120, 2, 8, True)
label("B550M", 9, 104, 190, T)
label("DDR4", 4, 172, 81, T, 90)
for k in range(4):
    line([(150 + k * 4, 224), (138 + k * 4, 238)], 1.4)
smd(63, 300, D, H)
finish("B550M_PRO_VDH", "b550m_pro_vdh", __file__)
