"""
MSI PRO B760M-P (DDR5) — mb_b760m_ddr5 (LGA1700, DDR5 4 สล็อต, mATX 243.84 x 243.84 มม.)
สเปก: https://storage-asset.msi.com/datasheet/mb/tr/PRO-B760M-P.pdf
  PCIe 4.0 x16 1 ช่อง + x1 2 ช่อง / M.2 Gen4 2 ช่อง / SATA 4 / พอร์ตหลัง VGA, DP, HDMI, PS/2, USB 2.0, LAN + USB 3.2, Type-C, เสียง 3 ช่อง
  ขนาด 244 x 244: https://www.bhphotovideo.com/c/product/1901080-REG/msi_pro_b760m_p_ddr5_motherboard.html
  PCI_E1 x16 จาก CPU, PCI_E2-3 x1 จากชิปเซ็ต (คู่มือ) / ตำแหน่งชิ้นดูจากภาพทางการ:
  https://storage-asset.msi.com/global/picture/image/feature/mb/Pro_B760M/PRO_B760M-P/pro_b760m-p-overview.png
  (x16 ช่อง 1 มีเกราะเหล็ก, x1 ช่อง 3 และ 4, M2_2 หัวเสียบข้างชิปเซ็ต SSD ยื่นไปทางขอบหลัง, VRM ไม่มีฮีตซิงก์, ชิปเซ็ตฮีตซิงก์ครีบ, SATA หันออกขอบล่าง)
ต่างจากของจริงโดยตั้งใจ: M2_1 ไม่มีเกราะ (ของจริงมีฮีตซิงก์) ให้ผู้เล่นเห็น SSD เหมือนบอร์ดอื่น
ซ็อกเก็ต สล็อตแรม สล็อตการ์ดจอ และ M2_1 อยู่ตำแหน่งเดียวกับ PRO B760M-A (โมเดลที่ใช้แทนมาก่อน) จุด snap เลยไม่เปลี่ยน
ดีไซน์เป็นของเราเอง ไม่มีโลโก้แบรนด์: บอร์ดดำ เส้นเฉียงเทา ฮีตซิงก์ชิปเซ็ตครีบดำ
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mb_common import *

H = D = 243.84
material("PCB", (24, 25, 29), 0.0, 0.55)
material("Line", (112, 117, 126), 0.0, 0.5)
material("Chipset", (40, 42, 48), 0.5, 0.4)
material("Text", (236, 238, 242), 0.0, 0.45)

board(H, D, "BCFHJLMS")
lga1700(126, 86)
ram([180.5, 189.9, 199.3, 208.7], 81, "DDR5")
pcie(1, steel=True, snap=True)
pcie(3, "x1")
pcie(4, "x1")
m2(126, 144, snap=True)
m2(150, row(2))
io(4, ["vga", "dp", "hdmi", "ps2", "usb2", "lan", "typec", "audio"])
vrm(80, 58, 5)
vrm(96, 24, 3, "out")
eps8(50, 11)
atx24(236, 80)
fins("Chipset", 172, 214, 176, 214, T + 9, 8, z0=T, base=4)
battery(42, 70)
chip(118, 212, 12)
chip(42, 118, 7)
chip(100, 112, 6)
for k in range(2):  # SATA ซ้อน 2 ช่อง หันออกขอบล่าง
    o0 = 186 + k * 20
    box("Plastic", o0, o0 + 17.5, H - 13, H + 0.4, T, T + 10.8)
    for z in (T + 1.4, T + 6.6):
        box("Hole", o0 + 2, o0 + 15.5, H + 0.3, H + 0.6, z, z + 2.8)
audio(18, 199, 3)
header(30, 236, 9)
header(62, 236, 5)
header(92, 236, 9)
header(124, 236, 4)
header(228, 150, 2, 8, True)
header(150, 14, 4, 1)          # CPU_FAN
for k in range(5):              # เส้นเฉียงลายประจำบอร์ด
    line([(24 + k * 6, 132), (54 + k * 6, 102)], 1.1)
    line([(150 + k * 7, 236), (176 + k * 7, 222)], 1.1)
for k in range(4):
    line([(34 + k * 5, 228), (58 + k * 5, 204)], 1.1)
label("PRO B760M-P", 5, 158, 160, T, 90)
label("DDR5", 4, 172, 81, T, 90)
smd(67, 300, D, H)
finish("PRO_B760M_P", "b760m_p", __file__)
