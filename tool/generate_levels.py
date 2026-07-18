#!/usr/bin/env python3
"""200 levels: level N has exactly N colors. Unique, solvable, tough.

(Restored pre-polyomino generator — single-hole wells, full color ramp.)
"""
from __future__ import annotations

import json
import random
from collections import Counter
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets" / "levels"
TOTAL = 200


def sync_caps(level: dict) -> None:
    fl = Counter(f["color"] for f in level["fluffies"])
    by: dict[str, list] = {}
    for w in level["wells"]:
        by.setdefault(w["color"], []).append(w)
    for color, wells in by.items():
        need = fl[color]
        n = len(wells)
        base, rem = divmod(need, n)
        for i, w in enumerate(wells):
            w["capacity"] = max(1, base + (1 if i < rem else 0))


def fingerprint(level: dict) -> str:
    wells = sorted(
        (w["color"], tuple(w["origin"]), tuple(map(tuple, w["shape"])), w["capacity"])
        for w in level["wells"]
    )
    fl = sorted(
        (f["color"], tuple(f.get("cell") or (-1, -1))) for f in level["fluffies"]
    )
    rocks = tuple(sorted(map(tuple, level.get("blocked", []))))
    bombs = tuple(sorted(map(tuple, level.get("bombs", []))))
    return repr((level["rows"], level["cols"], wells, fl, rocks, bombs))


def difficulty_name(n: int) -> str:
    if n <= 2:
        return "tutorial"
    if n <= 20:
        return "easy"
    if n <= 60:
        return "normal"
    if n <= 120:
        return "hard"
    if n <= 160:
        return "veryHard"
    return "expert"


def board_size(n: int) -> tuple[int, int]:
    """Phone-friendly boards — tall enough, not absurdly huge early on."""
    if n <= 3:
        return 8, 6
    if n <= 10:
        return 9, 7
    if n <= 20:
        return 10, 7
    if n <= 40:
        return 11, 8
    if n <= 80:
        return 14, 9
    if n <= 120:
        return 18, 11
    if n <= 160:
        return 28, 16
    return 40, 22


def build_level(n: int) -> dict:
    """Level n → n colors (c0..c{n-1}), ordered gates, rocks+bombs off-path."""
    rng = random.Random(n * 1_000_003 + 17)
    rows, cols = board_size(n)
    diff = difficulty_name(n)

    usable_rows = list(range(1, max(2, rows - 1)))
    if not usable_rows:
        usable_rows = [0]

    chase = [usable_rows[i % len(usable_rows)] for i in range(n)]

    from_left = n % 2 == 1
    start_c = 0 if from_left else cols - 1
    end_c = cols - 1 if from_left else 0

    reserved: set[tuple[int, int]] = set()
    wells, fluffies = [], []
    occupied: set[tuple[int, int]] = set()

    gate_cols: list[int] = []
    for i in range(1, n):
        if from_left:
            gc = min(cols - 2, 2 + (i - 1) % max(1, cols - 3))
        else:
            gc = max(1, cols - 3 - (i - 1) % max(1, cols - 3))
        tries = 0
        while gc in gate_cols and tries < cols:
            gc = (gc + 1) % max(1, cols - 1)
            if gc == 0:
                gc = 1
            tries += 1
        gate_cols.append(gc)

    for i in range(n):
        color = f"c{i}"
        row = chase[i]
        if i == 0:
            origin = (row, start_c)
        else:
            origin = (chase[i - 1], gate_cols[i - 1])

        share_idx = sum(1 for j in range(i) if chase[j] == row)
        if from_left:
            fc = max(0, end_c - share_idx)
            fc = max(fc, origin[1] + 1) if origin[1] < cols - 1 else fc
        else:
            fc = min(cols - 1, end_c + share_idx)
            fc = min(fc, origin[1] - 1) if origin[1] > 0 else fc

        fr = row
        placed = False
        for r_try in [row] + [r for r in range(rows) if r != row]:
            for offset in range(cols):
                c_try = (fc - offset) if from_left else (fc + offset)
                c_try = max(0, min(cols - 1, c_try))
                if (r_try, c_try) in occupied:
                    continue
                if (r_try, c_try) == origin:
                    continue
                fr, fc = r_try, c_try
                placed = True
                break
            if placed:
                break
        if not placed:
            fr, fc = (origin[0] + 1) % rows, (origin[1] + 1) % cols

        wells.append(
            {
                "id": f"w{i+1}",
                "color": color,
                "origin": [origin[0], origin[1]],
                "shape": [[0, 0]],
                "capacity": 1,
            }
        )
        fluffies.append({"id": f"f{i+1}", "color": color, "cell": [fr, fc]})
        occupied.add(origin)
        occupied.add((fr, fc))

        c0, c1 = sorted((origin[1], fc))
        for c in range(c0, c1 + 1):
            reserved.add((row, c))
        if i > 0:
            prev_row = chase[i - 1]
            gc = gate_cols[i - 1]
            for r in range(min(prev_row, row), max(prev_row, row) + 1):
                reserved.add((r, gc))
        reserved.add(origin)
        reserved.add((fr, fc))

    free = [
        (r, c)
        for r in range(rows)
        for c in range(cols)
        if (r, c) not in reserved and (r, c) not in occupied
    ]
    rng.shuffle(free)

    n_rocks = min(len(free) // 3, 2 + n // 2)
    n_bombs = min(len(free) // 4, 1 + n // 3) if n >= 3 else 0

    adj: list[tuple[int, int]] = []
    for r, c in list(reserved):
        for dr, dc in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            nr, nc = r + dr, c + dc
            if (
                0 <= nr < rows
                and 0 <= nc < cols
                and (nr, nc) not in reserved
                and (nr, nc) not in occupied
            ):
                adj.append((nr, nc))
    rng.shuffle(adj)

    used: set[tuple[int, int]] = set()
    bombs: list[list[int]] = []
    for p in adj + free:
        if len(bombs) >= n_bombs:
            break
        if p in used:
            continue
        bombs.append([p[0], p[1]])
        used.add(p)

    rocks: list[list[int]] = []
    for p in free:
        if len(rocks) >= n_rocks:
            break
        if p in used:
            continue
        rocks.append([p[0], p[1]])
        used.add(p)

    if n <= 2:
        rocks = rocks[: max(0, n - 1)]
        bombs = []

    level = {
        "id": n,
        "difficulty": diff,
        "rows": rows,
        "cols": cols,
        "blocked": rocks,
        "bombs": bombs,
        "wells": wells,
        "fluffies": fluffies,
        "queues": [],
        "specials": [],
    }
    sync_caps(level)
    return level


def main() -> None:
    if OUT.exists():
        for p in OUT.glob("level_*.json"):
            p.unlink()
    else:
        OUT.mkdir(parents=True)

    seen: set[str] = set()
    for n in range(1, TOTAL + 1):
        level = build_level(n)
        fp = fingerprint(level)
        salt = 0
        while fp in seen and salt < 30:
            rr, cc = salt % level["rows"], (n + salt) % level["cols"]
            cell = [rr, cc]
            if cell not in level["blocked"]:
                level["blocked"].append(cell)
            level["blocked"] = [
                list(x) for x in dict.fromkeys(map(tuple, level["blocked"]))
            ]
            sync_caps(level)
            fp = fingerprint(level)
            salt += 1
        seen.add(fp)
        (OUT / f"level_{n:03d}.json").write_text(json.dumps(level, indent=2) + "\n")
        if n <= 5 or n % 50 == 0 or n == TOTAL:
            print(
                f"L{n:03d} colors={n} board={level['rows']}x{level['cols']} "
                f"wells={len(level['wells'])} rocks={len(level['blocked'])} "
                f"bombs={len(level['bombs'])} {level['difficulty']}"
            )
    print(f"Done {TOTAL} unique={len(seen)}")


if __name__ == "__main__":
    main()
