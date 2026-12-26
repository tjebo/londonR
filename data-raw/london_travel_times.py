"""Writes the London rows of the 2019 sheet of a journey time table as csv.

Used by london_travel_times.R: python3 london_travel_times.py table.ods out.csv
"""
import csv
import sys
import xml.etree.ElementTree as ET
import zipfile

NS = "{urn:oasis:names:tc:opendocument:xmlns:table:1.0}"


def rows(path, wanted):
    sheet = None
    with zipfile.ZipFile(path).open("content.xml") as f:
        for event, e in ET.iterparse(f, events=("start", "end")):
            if event == "start" and e.tag == NS + "table":
                sheet = e.get(NS + "name")
            elif event == "end" and e.tag == NS + "table" and sheet == wanted:
                return
            elif event == "end" and e.tag == NS + "table-row":
                if sheet == wanted:
                    row = []
                    for cell in e:
                        repeat = int(cell.get(NS + "number-columns-repeated", "1"))
                        if repeat < 50:
                            row += ["".join(cell.itertext()).strip()] * repeat
                    yield row
                e.clear()


with open(sys.argv[2], "w", newline="") as f:
    out = csv.writer(f)
    for row in rows(sys.argv[1], "2019"):
        if row and row[0] == "LSOA_code" or len(row) > 2 and row[2].startswith("E09"):
            out.writerow(row)
