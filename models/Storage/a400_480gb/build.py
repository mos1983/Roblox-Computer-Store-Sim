"""
Kingston A400 480GB SATA SSD — sto_sata_480gb / 2.5" SATA
ขนาด 100.0 x 69.9 x 7.0 มม. (datasheet https://www.kingston.com/datasheets/SA400S37_us.pdf)
รูน็อตตามมาตรฐาน 2.5" (SFF-8201) / ตำแหน่งหัวเสียบ ร่องต่อฝา และป้าย เป็นค่าประมาณจากภาพ
ดีไซน์ของเราเอง ไม่มีโลโก้: กล่องโลหะเทาเข้ม ป้ายขาว แถบแดง
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from storage_common import *

sata_ssd(69.9, 7.0, 100.0, (70, 73, 80), (58, 61, 68), (232, 234, 238), (196, 44, 48), (30, 32, 36), [
    ("480GB", 15, 3, 6),
    ("SATA SSD", 6.5, 3, -9),
    ("2.5\"  6Gb/s", 4.2, 3, -17),
], metal=True)
finish("A400_480GB", "a400_480gb", os.path.dirname(os.path.abspath(__file__)), VIEWS_DRIVE)
