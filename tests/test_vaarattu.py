import sys
import tempfile
import unittest
from pathlib import Path


sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from check_vaarattu import load_files
from diagnostics import records
from simulate_vaarattu import check_geometry


class DevelopmentTests(unittest.TestCase):
    def test_nested_load_references(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "Core").mkdir()
            (root / "VaarattuUnitFrames.toc").write_text("# Test\nCore\\Init.xml\n")
            (root / "Core/Init.xml").write_text('<Ui><Script file="Missing.lua"/></Ui>')
            with self.assertRaisesRegex(ValueError, "Missing.lua"):
                list(load_files(root))
            script = root / "Core/Missing.lua"
            script.touch()
            self.assertEqual(list(load_files(root)), [script])

    def test_only_addon_errors_without_locals(self):
        lines = [
            "BugGrabberDB = {", '["errors"] = {', "{", '["message"] = "other",',
            '["locals"] = "VaarattuUnitFrames",', "},", "{",
            '["message"] = "bad argument",', '["locals"] = "private",',
            '["stack"] = "[VaarattuUnitFrames/Elements/Auras.lua]:80 Other/AddOn.lua:4",',
            '["counter"] = 2,', "},", "{", '["message"] = "VaarattuUnitFrames incomplete",',
        ]
        self.assertEqual(list(records(lines)), [("?", "?", "2", "bad argument", ["Elements/Auras.lua:80"])])

    def test_simulator_rejects_missing_or_offscreen_frames(self):
        player = "UUF_Player [Button] (145x22) visible @VaarattuUnitFrames x=805, y=528\n"
        target = "UUF_Target [Button] (145x22) hidden @VaarattuUnitFrames x=970, y=528\n"
        check_geometry(player + target)
        for log in ("", player, player.replace("805", "-155") + target, player + target.replace("970", "1930")):
            with self.assertRaises(SystemExit):
                check_geometry(log)
