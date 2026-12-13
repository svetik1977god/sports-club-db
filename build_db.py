"""Сборка sports.db из schema.sql + seed.sql и прогон проверочных запросов."""
import re
import sqlite3
from pathlib import Path

BASE = Path(__file__).resolve().parent
DB = BASE / "sports.db"

if DB.exists():
    DB.unlink()

con = sqlite3.connect(DB)
con.execute("PRAGMA foreign_keys = ON")
for name in ("schema.sql", "seed.sql"):
    print(f"--- running {name} ---")
    con.executescript((BASE / name).read_text(encoding="utf-8"))
con.commit()

# разделяем checks.sql на отдельные запросы по маркерам "-- 1.", "-- 2." ...
queries, current = [], []
for line in (BASE / "checks.sql").read_text(encoding="utf-8").splitlines():
    if re.match(r"^-- \d+\.", line) and any(l.strip() and not l.strip().startswith("--")
                                            for l in current):
        queries.append(current)
        current = []
    current.append(line)
queries.append(current)

total = 0
for i, block in enumerate(queries, 1):
    body = "\n".join(l for l in block if not l.strip().startswith("--")).strip().rstrip(";")
    if not body:
        continue
    try:
        rows = con.execute(body).fetchall()
    except Exception as e:
        print(f"\n### Query {i}: ERROR {e}")
        continue
    total += 1
    print(f"\n### Query {i} -> {len(rows)} rows")
    for r in rows[:15]:
        print("   ", r)

print(f"\nqueries executed: {total}")
con.close()
print("sports.db created:", DB)
