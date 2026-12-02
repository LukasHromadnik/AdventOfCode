from pathlib import Path
from collections import Counter

def solve_part1(program: str) -> int:
	pattern = "roygbv"
	current_index = 0
	steps = 0
	
	for c in program:
		next_index = pattern.index(c)
		
		if next_index <= current_index:
			next_index += len(pattern)
		
		steps += next_index - current_index
		
		current_index = next_index % len(pattern)

	return steps

def check_part1(program: str, steps: int) -> None:
	assert solve_part1(program) == steps

def solve_part2(program: str) -> int:
	pattern = "rvbgyo"
	counts = Counter(program)
	new_program = "".join(c * counts[c] for c in pattern)

	return solve_part1(new_program)

def check_part2(program: str, steps: int) -> None:
	assert solve_part2(program) == steps

if __name__ == "__main__":
	check_part1("roygbv", 11)
	check_part1("vbgyor", 30)
	check_part1("vvvvvv", 35)
	
	program_path = Path(__file__).parent / "input.txt"
	program = program_path.read_text().strip()
	steps = solve_part1(program)
	print("Part 1:", steps)

	check_part2("vrvbvg", 33)
	check_part2("groovyyoyo", 55)
	check_part2("roygbvroygbvroygbv", 103)

	steps = solve_part2(program)
	print("Part 2:", steps)
