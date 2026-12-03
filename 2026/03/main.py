from pathlib import Path
from typing import Callable

def read_file(file: str) -> str:
	file_path = Path(__file__).parent / file
	return file_path.read_text()

def solve_forest_part1(forest: list[str]) -> int:
	number_of_squares = 0
	for j in range(len(forest)):
		for i in range(len(forest[0])):
			if forest[i][j] == "#":
				remaining_x_axis = len(forest[0]) - j
				remaining_y_axis = len(forest) - i
				remaining = min(remaining_x_axis, remaining_y_axis)
				for shift in range(1, remaining):
					if forest[i + shift][j] == "#" and forest[i][j + shift] == "#" and forest[i + shift][j + shift] == "#":
						number_of_squares += 1

	return number_of_squares

def test_cases(part: str) -> list[tuple[Path, Path]]:
	directory = Path(__file__).parent / "test" / part
	inputs = sorted(directory.glob("input_*.txt"), key=lambda path: int(path.stem.removeprefix("input_")))
	return [(path, path.with_name(path.name.replace("input_", "output_"))) for path in inputs]

def check_solve_forest(solver: Callable[[list[str]], int], input_path: Path, output_path: Path):
	forest = input_path.read_text().split()
	number_of_squares = int(output_path.read_text())
	solution = solver(forest)

	if solution != number_of_squares:
		print(f"Incorrect solution ({solution} != {number_of_squares}) in {solver.__name__} for input {input_path.parent.name}/{input_path.name} {forest}")
		exit(1)

def do_checking():
	check_part(solve_forest_part1, "part1")
	check_part(solve_forest_part2, "part2")

def check_part(solver: Callable[[list[str]], int], part: str):
	for input_path, output_path in test_cases(part):
		check_solve_forest(solver, input_path, output_path)

def solve_forest_part2(forest: list[str]) -> int:
	def index_to_point(index: int) -> (int, int):
		x = index % len(forest[0])
		y = index // len(forest)
		return (x, y)
	
	def check_tree_on_index(index: int) -> bool:
		p = index_to_point(index)
		return forest[p[0]][p[1]] == "#"

	def dist_sq_index(i1, i2):
		p1 = index_to_point(i1)
		p2 = index_to_point(i2)
		return (p1[0] - p2[0]) ** 2 + (p1[1] - p2[1]) ** 2
	
	number_of_squares = 0
	total_number_of_indexes = len(forest) * len(forest[0])
	for i in range(total_number_of_indexes):
		if check_tree_on_index(i):
			
			for j in range(i + 1, total_number_of_indexes):
				if check_tree_on_index(j):
					ij = dist_sq_index(i, j)
					
					for m in range(j + 1, total_number_of_indexes):
						if check_tree_on_index(m):
							im = dist_sq_index(i, m)
							jm = dist_sq_index(j, m)

							distances = sorted([ij, im, jm])
							
							if distances[0] != distances[1] or distances[2] != 2 * distances[0]:
								continue
					
							for n in range(m + 1, total_number_of_indexes):
								if check_tree_on_index(n):
									_in = dist_sq_index(i, n)
									jn = dist_sq_index(j, n)
									mn = dist_sq_index(m, n)
									distances = sorted([ij, im, jm, _in, jn, mn])
									
									if len({*distances[:4]}) == 1 and len({*distances[4:6]}) == 1:
										number_of_squares += 1


	return number_of_squares

if __name__ == "__main__":
	do_checking()

	# forest_input_path = Path(__file__).parent / "input.txt"
	# forest = forest_input_path.read_text().split()
	# number_of_squares = solve_forest_part2(forest)
	# print(number_of_squares)
