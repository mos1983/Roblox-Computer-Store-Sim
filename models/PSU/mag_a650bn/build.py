"""
MSI MAG A650BN 80+ Bronze — psu_650w_bronze (แบบร่วมอยู่ใน ../mag_bn_common.py)
"""
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from mag_bn_common import build

build("650W", "MAG_A650BN", "mag_a650bn", os.path.dirname(os.path.abspath(__file__)))
