"""Helpers for london_crime.R, which calls them.

python3 london_crime.py crime 2026-10 out.csv
    Street-level crimes by LSOA and category for the 12 months up to this one.
    The national archive is very large, so this reads only the Metropolitan and
    City of London files from it, with HTTP range requests.

python3 london_crime.py city-homicides out.csv table1.ods table2.ods ...
    Homicides of the City of London Police by calendar year, from the Home Office
    tables by police force.
"""
import collections
import csv
import io
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET
import zipfile


class RemoteFile(io.RawIOBase):
    def __init__(self, url):
        with urllib.request.urlopen(urllib.request.Request(url, method="HEAD")) as r:
            self.size = int(r.headers["Content-Length"])
        self.url, self.pos = url, 0

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        self.pos = offset + (0, self.pos, self.size)[whence]
        return self.pos

    def readinto(self, buffer):
        if self.pos >= self.size:
            return 0
        end = min(self.pos + len(buffer), self.size) - 1
        request = urllib.request.Request(
            self.url, headers={"Range": f"bytes={self.pos}-{end}"}
        )
        with urllib.request.urlopen(request, timeout=120) as r:
            data = r.read()
        buffer[: len(data)] = data
        self.pos += len(data)
        return len(data)


def crime(month, output):
    url = f"https://policeuk-data.s3.amazonaws.com/archive/{month}.zip"
    archive = zipfile.ZipFile(io.BufferedReader(RemoteFile(url), 4 * 1024 * 1024))
    files = sorted(
        n for n in archive.namelist()
        if re.search(r"(metropolitan|city-of-london)-street\.csv$", n)
    )
    months = sorted({n.split("/")[0] for n in files})[-12:]
    files = [n for n in files if n.split("/")[0] in months]
    if len(files) != 24:
        sys.exit(f"Expected 24 files, found {len(files)}: {files}")
    counts, seen = collections.Counter(), set()
    for name in files:
        force = "city" if "city-of-london" in name else "met"
        rows = csv.DictReader(io.TextIOWrapper(archive.open(name), encoding="utf-8"))
        total = 0
        for row in rows:
            total += 1
            if row["Crime ID"]:
                if row["Crime ID"] in seen:
                    continue
                seen.add(row["Crime ID"])
            counts[row["LSOA code"], row["Crime type"], row["Month"], force] += 1
        print(name, total, file=sys.stderr)
    with open(output, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["lsoa", "category", "month", "force", "n"])
        w.writerows([*k, n] for k, n in sorted(counts.items()))


def ods_rows(path):
    ns = "{urn:oasis:names:tc:opendocument:xmlns:table:1.0}"
    with zipfile.ZipFile(path).open("content.xml") as f:
        for _, e in ET.iterparse(f):
            if e.tag == ns + "table-row":
                row = []
                for cell in e:
                    repeat = int(cell.get(ns + "number-columns-repeated", "1"))
                    if repeat < 50:
                        row += ["".join(cell.itertext())] * repeat
                yield row
                e.clear()


def city_homicides(output, paths):
    counts = collections.Counter()
    for path in paths:
        for row in ods_rows(path):
            if len(row) > 7 and row[2] == "London, City of" and row[5] == "Homicide":
                # The fourth quarter of 2024/25 is January to March 2025.
                year = int(row[0][:4]) + (row[1] == "4")
                counts[year] += int(row[7].replace(",", ""))
    with open(output, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["year", "n"])
        w.writerows(sorted(counts.items()))


if __name__ == "__main__":
    if sys.argv[1] == "crime":
        crime(sys.argv[2], sys.argv[3])
    else:
        city_homicides(sys.argv[2], sys.argv[3:])
