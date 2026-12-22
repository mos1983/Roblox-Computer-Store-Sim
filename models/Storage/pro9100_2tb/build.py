"""
Samsung 9100 PRO 2TB NVMe Gen5 — sto_nvme_2tb_gen5 / M.2 2280 (รุ่นไม่มีฮีตซิงก์)
ขนาดตามมาตรฐาน M.2 2280 = 80 x 22 มม. (memoryexpress ระบุ 2280 สำหรับรุ่น 1TB https://www.memoryexpress.com/Products/MX00133405)
ความหนาใช้ 2.38 มม. เท่า SN770 (ยังไม่ได้ยืนยันจากหน้าผู้ผลิต) / ชิปควบคุม DRAM NAND 2 ตัว เป็นค่าประมาณจากภาพ
ดีไซน์ของเราเอง ไม่มีโลโก้: ป้ายเทาแกรไฟต์ แผ่นกระจายความร้อนสีทองแดงครึ่งป้าย (ให้ต่างจาก SN770)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from storage_common import *

m2((22, 23, 27), (48, 50, 56), (186, 116, 58), [
    ("2TB", 7.5, 12, 2.6),
    ("NVMe  Gen5", 2.9, 12, -4.2),
], chips=[("Chip", 0, 15, 12, 12, 1.1), ("Chip", 0, 29, 8, 10, 0.9), ("Chip", 0, 46, 14, 16, 1.2), ("Chip", 0, 64, 14, 16, 1.2)],
   accent="spreader")
finish("PRO_9100_2TB", "pro9100_2tb", os.path.dirname(os.path.abspath(__file__)), VIEWS_M2)
