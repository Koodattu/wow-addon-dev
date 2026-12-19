import re
import unittest
from pathlib import Path


ADDON = Path(__file__).resolve().parents[1] / "vaarattu-unit-frames"


class MediaTests(unittest.TestCase):
    def test_registered_media_is_shipped(self):
        source = (ADDON / "Core/Globals.lua").read_text(encoding="utf-8")
        files = re.findall(r'LSM:Register\([^\n]*?"Interface\\\\AddOns\\\\VaarattuUnitFrames\\\\([^"]+)"', source)
        self.assertIn(r"Media\\Textures\\Dragonflight.tga", files)
        for name in files:
            with self.subTest(name=name):
                self.assertTrue((ADDON / name.replace("\\\\", "/")).is_file())
