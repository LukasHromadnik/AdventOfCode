from pathlib import Path

import pytest

from main import solve_forest

TEST_DIR = Path(__file__).parent / "test"


def cases(part: str) -> list:
	inputs = sorted((TEST_DIR / part).glob("input_*.txt"), key=lambda p: int(p.stem.removeprefix("input_")))
	return [
		pytest.param(
			path.read_text().split(),
			int(path.with_name(path.name.replace("input_", "output_")).read_text()),
			id=path.stem,
		)
		for path in inputs
	]


@pytest.mark.parametrize(("forest", "expected"), cases("part1"))
def test_part1(forest: list[str], expected: int) -> None:
	assert solve_forest(forest, axis_aligned=True) == expected


@pytest.mark.parametrize(("forest", "expected"), cases("part2"))
def test_part2(forest: list[str], expected: int) -> None:
	assert solve_forest(forest, axis_aligned=False) == expected
