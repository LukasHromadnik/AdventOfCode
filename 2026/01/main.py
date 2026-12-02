from functools import reduce
from collections import Counter
from pathlib import Path
from math import prod

def solve(numbers: list[int], use_most_common: bool, k: int = 3) -> int:
	counts = Counter(numbers)
	elements = sorted(counts.items(), key=lambda kv: kv[1], reverse=use_most_common)[:k]
	return prod(value for value, _ in elements)

if __name__ == "__main__":
	numbers = [int(x) for x in Path("input.txt").read_text().split()]

	assert solve(numbers, use_most_common=True) == 206750750
	print("Part 1 solved")
	
	assert solve(numbers, use_most_common=False) == 25145320
	print("Part 2 solved")
