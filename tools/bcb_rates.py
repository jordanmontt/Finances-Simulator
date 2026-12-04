"""Add the Banco Central de Bolivia's daily rates of the dollar and the euro to a CSV file.

The BCB publishes a table of rates every working day, as an HTML page per date. Asked for a
day without a table (a weekend), it answers the table of the next working day, with that
day's date in its title; some days it answers a page without a table. The dollar's rate is
the official one (TCO); the euro's is indicative.

Usage: python3 bcb_rates.py RATES.csv
Run once a day by .github/workflows/bcb-rates.yml, which keeps the file on the `rates` branch.
Standard library only.
"""

import csv
import datetime
import re
import sys
import time
import urllib.request
from dataclasses import dataclass
from decimal import Decimal

URL = "https://www.bcb.gob.bo/librerias/indicadores/otras/otras_imprimir.php?qdd={day:02d}&qmm={month:02d}&qaa={year}"
CURRENCIES = ("USD", "EUR")
FIRST_DAY = datetime.date(2026, 1, 1)
BOLIVIA = datetime.timezone(datetime.timedelta(hours=-4))
HEADER = ["date", "currency", "bob_per_unit"]
MONTHS = {
    name: number
    for number, name in enumerate(
        ["ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO", "JULIO", "AGOSTO", "SEPTIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"],
        start=1,
    )
}


class UnexpectedPage(Exception):
    """The page has a table, but not as this script knows it: better to stop than to save a wrong rate."""


@dataclass(frozen=True)
class Table:
    date: datetime.date
    rates: dict


def parse_table(html):
    """The table of a page, or None when the page has none."""
    title = re.search(r"TABLA DE COTIZACIONES DEL\s+(\d{1,2})\s+DE\s+([A-Z]+)\s+DE\s+(\d{4})", html)
    if title is None:
        return None
    day, month_name, year = title.groups()
    if month_name not in MONTHS:
        raise UnexpectedPage(f"Unknown month in the title: {month_name}")
    rates = {}
    for code in CURRENCIES:
        cell = re.search(r">\s*" + code + r'\s*</td>\s*<td class="numero">\s*([0-9.,]+)\s*<', html)
        if cell is None:
            raise UnexpectedPage(f"No rate of {code} in the table of {day} {month_name} {year}")
        rates[code] = Decimal(cell.group(1).replace(",", ""))
    return Table(datetime.date(int(year), MONTHS[month_name], int(day)), rates)


def read_rows(stream):
    return [row for row in csv.DictReader(stream)]


def write_rows(rows, stream):
    writer = csv.DictWriter(stream, fieldnames=HEADER, lineterminator="\n")
    writer.writeheader()
    writer.writerows(sorted(rows, key=lambda row: (row["date"], row["currency"])))


def add_table(rows, table):
    known = {(row["date"], row["currency"]) for row in rows}
    added = [
        {"date": table.date.isoformat(), "currency": code, "bob_per_unit": str(value)}
        for code, value in table.rates.items()
        if (table.date.isoformat(), code) not in known
    ]
    return rows + added


def days_to_ask(rows, today):
    start = FIRST_DAY
    if rows:
        start = max(datetime.date.fromisoformat(row["date"]) for row in rows) + datetime.timedelta(days=1)
    return [start + datetime.timedelta(days=n) for n in range((today - start).days + 1)]


def fetch(day):
    request = urllib.request.Request(URL.format(day=day.day, month=day.month, year=day.year), headers={"User-Agent": "bcb-rates"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read().decode("latin-1")


def main(path):
    try:
        with open(path, encoding="utf-8", newline="") as stream:
            rows = read_rows(stream)
    except FileNotFoundError:
        rows = []
    today = datetime.datetime.now(BOLIVIA).date()
    for day in days_to_ask(rows, today):
        table = parse_table(fetch(day))
        if table is not None and table.date <= today:
            rows = add_table(rows, table)
        time.sleep(0.5)
    with open(path, "w", encoding="utf-8", newline="") as stream:
        write_rows(rows, stream)


if __name__ == "__main__":
    main(sys.argv[1])
