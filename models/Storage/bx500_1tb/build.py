"""
Crucial BX500 1TB SATA SSD — sto_sata_1tb / 2.5" SATA หนา 7 มม.
ความหนา 7 มม.: https://www.pbtech.co.nz/product/HDDCRU21000/Crucial-BX500-1TB-25-inch-SSD-SATA-60GBs--up-to-54
กว้าง x ยาว ใช้ขนาดมาตรฐาน 2.5" (SFF-8201) 69.85 x 100 มม. (ยังไม่เจอหน้าผู้ผลิตที่ระบุเป็นมม.)
ดีไซน์ของเราเอง ไม่มีโลโก้: กล่องพลาสติกดำด้าน ป้ายน้ำเงินเข้ม แถบฟ้า
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from storage_common import *

sata_ssd(69.85, 7.0, 100.0, (30, 31, 35), (24, 25, 29), (38, 52, 84), (92, 170, 230), (238, 240, 244), [
    ("1TB", 16, 3, 6),
    ("SATA SSD", 6.5, 3, -9),
    ("2.5\"  6Gb/s", 4.2, 3, -17),
])
finish("BX500_1TB", "bx500_1tb", os.path.dirname(os.path.abspath(__file__)), VIEWS_DRIVE)
