from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from check import compare, lock, read_kit


class SuiteTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.feature = self.root / 'demo.feature'
        self.feature.write_text('Feature: Demo\n@case.a\nScenario: A\n@case.b\nScenario: B\n')
        (self.root / 'required.txt').write_text('@case.a\n@case.b\n')
        self.kit = read_kit(self.root)
        self.pin = lock(self.kit, 'a' * 40)

    def test_misplaced_ids(self):
        self.feature.write_text('Feature: Demo\n@case.a @case.b\nScenario: A\nScenario: B\n')
        with self.assertRaisesRegex(ValueError, 'one case ID'):
            read_kit(self.root)

    def test_unsupported_scenarios(self):
        text = self.feature.read_text()
        for extra in ['Example:', 'Scenario Outline:', 'Scenario Template:', 'Scenario:']:
            with self.subTest(extra=extra), self.assertRaises(ValueError):
                self.feature.write_text(text + extra + ' Extra\n')
                read_kit(self.root)
        self.feature.write_text('@case.a\nFeature: Demo\nScenario: A\n@case.b\nScenario: B\n')
        with self.assertRaises(ValueError):
            read_kit(self.root)

    def test_inventory(self):
        (self.root / 'required.txt').write_text('@case.a\n@case.a\n')
        with self.assertRaisesRegex(ValueError, 'distinct'):
            read_kit(self.root)

    def test_snapshot(self):
        pin = self.root / 'suite.lock'
        pin.write_bytes(lock(self.kit, 'b' * 40))
        with self.assertRaisesRegex(ValueError, 'revision'):
            compare(self.kit, self.pin, self.root, pin)
        pin.write_bytes(self.pin)
        compare(self.kit, self.pin, self.root, pin)
        self.feature.write_bytes(self.feature.read_bytes() + b'\n')
        with self.assertRaisesRegex(ValueError, 'Fixture'):
            compare(self.kit, self.pin, self.root, pin)
