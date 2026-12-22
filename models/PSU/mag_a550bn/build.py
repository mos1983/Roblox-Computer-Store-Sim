"""
MSI MAG A550BN 80+ Bronze — psu_550w_bronze (แบบร่วมอยู่ใน ../mag_bn_common.py)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mag_bn_common import build

build("550W", "MAG_A550BN", "mag_a550bn", os.path.dirname(os.path.abspath(__file__)))
