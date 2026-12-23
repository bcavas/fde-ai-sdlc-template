#!/usr/bin/env bash
# A small module with two bugs and one passing test.
mkdir -p scratch/tests
cat > scratch/shipping.py <<'PY'
def shipping_cost(weight_kg, order_total):
    """Orders of 100 or more ship free. Otherwise 5, plus 2 for each full kilogram over 10."""
    if order_total > 100:
        return 0
    return 5 + 2 * max(0, int(weight_kg) - 10)


def parse_weight(text):
    """'2.5 kg' -> 2.5, '750 g' -> 0.75. Units are not case-sensitive."""
    value, unit = text.split()
    return float(value) / 1000 if unit == "g" else float(value)
PY
cat > scratch/tests/test_shipping.py <<'PY'
import os, sys, unittest
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from shipping import parse_weight, shipping_cost


class ShippingTest(unittest.TestCase):
    def test_small_order_pays_base_rate(self):
        self.assertEqual(shipping_cost(3, 20), 5)

    def test_parses_kilograms(self):
        self.assertEqual(parse_weight("2.5 kg"), 2.5)


if __name__ == "__main__":
    unittest.main()
PY
