from pathlib import Path

def read_file(file: str) -> str:
	file_path = Path(__file__).parent / file
	return file_path.read_text()

def solve_forest_part1(forest: list[str]) -> int:
	number_of_squares = 0
	for i in range(len(forest)):
		for j in range(len(forest[0])):
			if forest[i][j] == "#":
				remaining_x_axis = len(forest[0]) - j
				remaining_y_axis = len(forest) - i
				remaining = min(remaining_x_axis, remaining_y_axis)
				for shift in range(1, remaining):
					if forest[i + shift][j] == "#" and forest[i][j + shift] == "#" and forest[i + shift][j + shift] == "#":
						number_of_squares += 1

	return number_of_squares

def solve_forest_part2(forest: list[str]) -> int:
	if not forest:
		return 0

	count = 0
	trees = {(r, c) for r, row in enumerate(forest) for c, ch in enumerate(row) if ch == "#"}

	for (r1, c1) in trees:
		for (r2, c2) in trees:
			if (r1, c1) == (r2, c2):
				continue

			# rotate edge vector by 90 degrees to get the other two corners
			dr, dc = r2 - r1, c2 - c1
			if (r1 - dc, c1 + dr) in trees and (r2 - dc, c2 + dr) in trees:
				count += 1

	# each square is found once from each of its 4 directed edges
	return count // 4

if __name__ == "__main__":
	forest = read_file("input.txt").split()
	print(f"Part 1: {solve_forest_part1(forest)}")
	print(f"Part 2: {solve_forest_part2(forest)}")
