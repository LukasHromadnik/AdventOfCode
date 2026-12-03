from pathlib import Path

def read_file(file: str) -> str:
	file_path = Path(__file__).parent / file
	return file_path.read_text()

def solve_forest(forest: list[str], axis_aligned: bool) -> int:
	trees = {(r, c) for r, row in enumerate(forest) for c, ch in enumerate(row) if ch == "#"}

	count = 0
	for (r1, c1) in trees:
		for (r2, c2) in trees:
			if (r1, c1) == (r2, c2):
				continue

			# part 1 counts only squares whose edges follow the grid
			if axis_aligned and r1 != r2 and c1 != c2:
				continue

			# rotate edge vector by 90 degrees to get the other two corners
			dr, dc = r2 - r1, c2 - c1
			if (r1 - dc, c1 + dr) in trees and (r2 - dc, c2 + dr) in trees:
				count += 1

	# each square is found once from each of its 4 directed edges
	return count // 4

if __name__ == "__main__":
	forest = read_file("input.txt").split()
	print(f"Part 1: {solve_forest(forest, axis_aligned=True)}")
	print(f"Part 2: {solve_forest(forest, axis_aligned=False)}")
