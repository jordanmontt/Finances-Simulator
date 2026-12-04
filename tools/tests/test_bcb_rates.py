"""Tests of bcb_rates, on pages the BCB answered (public data, saved on 2026-12-03). No network."""

import datetime
import io
import pathlib
import sys
import unittest
from decimal import Decimal

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

import bcb_rates  # noqa: E402

FIXTURES = pathlib.Path(__file__).parent / "fixtures"


def page(name):
    return (FIXTURES / name).read_text(encoding="latin-1")


class ParseTableTest(unittest.TestCase):
    def test_reads_the_date_and_the_rates_of_the_table(self):
        table = bcb_rates.parse_table(page("bcb-2026-12-03.html"))
        self.assertEqual(table.date, datetime.date(2026, 12, 3))
        self.assertEqual(table.rates, {"USD": Decimal("12.03"), "EUR": Decimal("13.04419")})

    def test_a_day_without_a_table_answers_the_next_one_with_its_own_date(self):
        table = bcb_rates.parse_table(page("bcb-asked-2026-11-15.html"))
        self.assertEqual(table.date, datetime.date(2026, 11, 16))

    def test_an_empty_page_has_no_table(self):
        self.assertIsNone(bcb_rates.parse_table(page("bcb-empty-2026-01-02.html")))

    def test_a_table_without_a_rate_is_an_error(self):
        html = page("bcb-2026-12-03.html").replace(">EUR<", ">XXX<")
        with self.assertRaises(bcb_rates.UnexpectedPage):
            bcb_rates.parse_table(html)


class RatesFileTest(unittest.TestCase):
    def test_adds_a_new_day_in_date_order_and_keeps_the_others(self):
        rows = bcb_rates.read_rows(io.StringIO("date,currency,bob_per_unit\n2026-12-03,EUR,13.04419\n2026-12-03,USD,12.03\n"))
        table = bcb_rates.Table(datetime.date(2026, 12, 2), {"USD": Decimal("11.98"), "EUR": Decimal("13.0")})
        rows = bcb_rates.add_table(rows, table)
        out = io.StringIO()
        bcb_rates.write_rows(rows, out)
        self.assertEqual(
            out.getvalue(),
            "date,currency,bob_per_unit\n"
            "2026-12-02,EUR,13.0\n2026-12-02,USD,11.98\n"
            "2026-12-03,EUR,13.04419\n2026-12-03,USD,12.03\n",
        )

    def test_a_day_already_there_is_not_added_twice(self):
        rows = bcb_rates.read_rows(io.StringIO("date,currency,bob_per_unit\n2026-12-03,EUR,13.04419\n2026-12-03,USD,12.03\n"))
        table = bcb_rates.Table(datetime.date(2026, 12, 3), {"USD": Decimal("12.03"), "EUR": Decimal("13.04419")})
        self.assertEqual(len(bcb_rates.add_table(rows, table)), 2)

    def test_days_to_ask_start_after_the_last_day_known(self):
        rows = bcb_rates.read_rows(io.StringIO("date,currency,bob_per_unit\n2026-12-01,USD,11.9\n"))
        self.assertEqual(
            bcb_rates.days_to_ask(rows, today=datetime.date(2026, 12, 3)),
            [datetime.date(2026, 12, 2), datetime.date(2026, 12, 3)],
        )

    def test_an_empty_file_starts_at_the_first_day_of_2026(self):
        days = bcb_rates.days_to_ask([], today=datetime.date(2026, 1, 3))
        self.assertEqual(days[0], datetime.date(2026, 1, 1))
        self.assertEqual(len(days), 3)


if __name__ == "__main__":
    unittest.main()
