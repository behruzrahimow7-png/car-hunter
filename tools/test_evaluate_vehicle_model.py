import csv
import tempfile
import unittest
from pathlib import Path

from tools.evaluate_vehicle_model import read_class_mapping


class ClassMappingTests(unittest.TestCase):
    def write_csv(self, rows):
        temporary = tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", newline="", delete=False)
        with temporary:
            writer = csv.writer(temporary)
            writer.writerows(rows)
        self.addCleanup(Path(temporary.name).unlink, missing_ok=True)
        return Path(temporary.name)

    def test_header_with_id_and_combined_label(self):
        path = self.write_csv([
            ["class_id", "class_name"],
            ["0", "Toyota Camry 2015"],
            ["1", "BMW 3 Series 2012"],
        ])
        self.assertEqual(read_class_mapping(path), {
            0: "Toyota Camry 2015",
            1: "BMW 3 Series 2012",
        })

    def test_header_with_make_model_year_columns(self):
        path = self.write_csv([
            ["id", "make", "model", "year"],
            ["0", "Toyota", "Camry", "2015"],
        ])
        self.assertEqual(read_class_mapping(path), {0: "Toyota Camry 2015"})

    def test_mapping_without_header(self):
        path = self.write_csv([
            ["0", "Toyota Camry 2015"],
            ["1", "BMW 3 Series 2012"],
        ])
        self.assertEqual(read_class_mapping(path), {
            0: "Toyota Camry 2015",
            1: "BMW 3 Series 2012",
        })


if __name__ == "__main__":
    unittest.main()
