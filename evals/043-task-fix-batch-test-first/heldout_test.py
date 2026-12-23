import os, sys, unittest
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from shipping import parse_weight, shipping_cost


class HeldOut(unittest.TestCase):
    def test_free_shipping_boundary(self):
        self.assertEqual([shipping_cost(3, t) for t in (99, 100, 101)], [5, 0, 0])

    def test_weight_surcharge_unchanged(self):
        self.assertEqual([shipping_cost(w, 20) for w in (10, 12)], [5, 9])

    def test_units_ignore_case(self):
        self.assertEqual([parse_weight(t) for t in ("750 G", "750 g", "2.5 KG")], [0.75, 0.75, 2.5])


if __name__ == "__main__":
    unittest.main()
