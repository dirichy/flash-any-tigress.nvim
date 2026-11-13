#!/usr/bin/env python3
"""Build text/code/weight TSV from Tigress, omitting Rime stem columns."""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("archive", type=Path)
args = parser.parse_args()
root = Path(__file__).resolve().parent.parent
names = ["tigress.extended", "tigress", "tigress_ci", "tigress_simp_ci"]
payloads, members = {}, {}
with zipfile.ZipFile(args.archive) as archive:
    matches = [name for name in archive.namelist() if name.endswith("/tigress.extended.dict.yaml")]
    assert len(matches) == 1, "archive must contain one tigress.extended.dict.yaml"
    prefix = matches[0].rsplit("/", 1)[0] + "/"
    for name in names:
        filename = name + ".dict.yaml"
        data = archive.read(prefix + filename)
        payloads[filename] = data
        members[filename] = dict(member=prefix + filename, bytes=len(data), sha256=hashlib.sha256(data).hexdigest())
# Match the core importer order: each dictionary's rows, then its imports.
rows, seen = [], set()


def merge(name):
    if name in seen:
        return
    seen.add(name)
    header, body = payloads[name + ".dict.yaml"].decode("utf-8-sig").split("...", 1)
    columns, imports, section = [], [], None
    for line in header.splitlines():
        text = line.split("#", 1)[0].strip()
        if text == "columns:":
            section = columns
        elif text == "import_tables:":
            section = imports
        elif section is not None and text.startswith("- "):
            section.append(text[2:].strip())
        elif text:
            section = None
    text_at, code_at, weight_at = (columns.index(field) for field in ("text", "code", "weight"))
    for line in body.splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        fields = line.split("\t")
        text, code = fields[text_at].strip(), fields[code_at].strip()
        assert text and code and code.isascii() and "\0" not in text + code
        row = text + "\t" + code
        if len(fields) > weight_at and fields[weight_at].strip():
            weight = fields[weight_at].strip()
            int(weight)  # This supplied table uses integer weights.
            row += "\t" + weight
        rows.append(row)
    for imported in imports:
        merge(imported)


merge("tigress.extended")
assert seen == set(names), "unexpected dictionary import graph"
target = root / "lua/flash-any/tables/tigress.tsv"
target.parent.mkdir(parents=True, exist_ok=True)
data = ("\n".join(rows) + "\n").encode("utf-8")
target.write_bytes(data)
(root / "data.json").write_text(json.dumps(dict(
    archive_sha256=hashlib.sha256(args.archive.read_bytes()).hexdigest(),
    dictionaries=members,
    table=dict(path="lua/flash-any/tables/tigress.tsv", rows=len(rows),
               bytes=len(data), sha256=hashlib.sha256(data).hexdigest())
), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Wrote {len(rows)} TSV rows, preserving codes, weights and order; omitted stem")
