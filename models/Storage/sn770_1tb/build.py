"""
WD Black SN770 1TB NVMe Gen4 — sto_nvme_1tb_gen4 / M.2 2280 ด้านเดียว
ขนาด 80 x 22 x 2.38 มม. (datasheet WD https://www.farnell.com/datasheets/4500897.pdf)
ไม่มี DRAM: ชิปควบคุม 1 + NAND 1 / ตำแหน่งชิปและป้ายเป็นค่าประมาณจากภาพ
ดีไซน์ของเราเอง ไม่มีโลโก้: แผ่นวงจรดำ ป้ายดำ แถบเทาเงิน
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from storage_common import *

m2((22, 23, 27), (26, 27, 31), (170, 174, 182), [
    ("1TB", 7.5, -2, 2.6),
    ("NVMe  Gen4", 2.9, -2, -4.2),
], chips=[("Chip", 0, 16, 11, 11, 1.0), ("Chip", 0, 42, 14, 18, 1.2), ("Chip", 0, 63, 5, 5, 0.8)])
finish("SN770_1TB", "sn770_1tb", os.path.dirname(os.path.abspath(__file__)), VIEWS_M2)
