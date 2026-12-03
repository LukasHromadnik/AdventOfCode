# Advent of Code 2026 (Python)

## Day layout

```
2026/NN/
├── main.py        # implementation only: parsing + solve functions, __main__ prints answers for input.txt
├── test_main.py   # pytest tests, import solve functions from main
├── input.txt      # puzzle input
└── test/
    ├── part1/input_N.txt, output_N.txt
    └── part2/input_N.txt, output_N.txt
```

- Test cases are files: `input_N.txt` holds the grid/input, `output_N.txt` the expected number.
- `test_main.py` discovers them by glob in `test/part1/` and `test/part2/`, so adding a test means adding files, not editing code.
- Keep test helpers out of `main.py`.

## pytest

pytest lives in a virtualenv at the repo root (`.venv/`, git-ignored).

Setup (once, from repo root):

```sh
python3 -m venv .venv && .venv/bin/pip install pytest
```

Run from the day folder (e.g. `2026/03`):

```sh
../../.venv/bin/pytest -v            # all tests
../../.venv/bin/pytest -k part2      # only part 2
../../.venv/bin/pytest -k input_18   # single case (ids are file stems)
```

Or `source ../../.venv/bin/activate` once, then plain `pytest`.

Run the solution itself with `python3 main.py`.
