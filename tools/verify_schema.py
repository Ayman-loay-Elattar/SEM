"""Check the running MySQL catalog against the final normalization inventory."""

from pathlib import Path
import json, sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from core import transaction, ROOT

reference = json.loads((ROOT / "docs/SHEMS_Mapping.json").read_text(encoding="utf-8"))[
    "normalized_mysql_8_reference"
]["tables"]
with transaction() as db:
    tables = db.q(
        "select table_name t from information_schema.tables where table_schema=database() and table_type='BASE TABLE'"
    )
    assert {x["t"] for x in tables} == set(reference)
    cols = fks = 0
    for table, definition in reference.items():
        fields = db.q(
            "select column_name c from information_schema.columns where table_schema=database() and table_name=%s",
            table,
        )
        keys = db.q(
            "select column_name c,constraint_name k,referenced_table_name t,referenced_column_name r from information_schema.key_column_usage where table_schema=database() and table_name=%s order by ordinal_position",
            table,
        )
        assert {x["c"] for x in fields} == set(definition["columns"]), table
        assert [x["c"] for x in keys if x["k"] == "PRIMARY"] == definition[
            "primary_key"
        ], table
        expected = {
            (f["name"], x, f["target_table"], y)
            for f in definition["foreign_keys"]
            for x, y in zip(f["columns"], f["target_columns"])
        }
        assert {
            (x["k"], x["c"], x["t"], x["r"]) for x in keys if x["t"]
        } == expected, table
        cols += len(fields)
        fks += len(definition["foreign_keys"])
    print(
        f"PASS: {len(tables)} tables, {cols} columns, {len(tables)} ordered primary keys and {fks} foreign keys"
    )
