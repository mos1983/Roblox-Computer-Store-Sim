"""
Seagate BarraCuda 2TB 7200RPM (ST2000DM006) — sto_hdd_2tb / HDD 3.5"
ขนาด: สูง 26.11 กว้าง 101.85 ลึก 146.99 มม. (datasheet DS1900.12 หน้า 3)
  https://www.seagate.com/www-content/datasheets/pdfs/3-5-barracudaDS1900-12-1908US-en_CA.pdf
รูน็อตข้างและก้นตามมาตรฐาน 3.5" (SFF-8301) / ป้าย ชิปใต้ก้น และน็อตฝา เป็นค่าประมาณจากภาพ
ดีไซน์ของเราเอง ไม่มีโลโก้: ตัวถังอะลูมิเนียม ฝาเงิน ป้ายดำแถบเขียวอมฟ้า
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from storage_common import *

H, W, L = 26.11, 101.85, 146.99
hdd(W, H, L, (22, 24, 28), (40, 176, 150), [
    ("2TB", 22, 6, 8),
    ("HARD DRIVE  7200 RPM", 6.2, 6, -12),
    ("3.5\"  SATA 6Gb/s", 4.6, 6, -22),
])
finish("BarraCuda_2TB", "barracuda_2tb", os.path.dirname(os.path.abspath(__file__)), VIEWS_DRIVE)
