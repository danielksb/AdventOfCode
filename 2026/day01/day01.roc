import "input.txt" as input : Str

count_occurrences = |map, key| {
	count = map.get(key).ok_or(0)
	map.insert(key, count + 1)
}

counts = input
	.split_on("\n")
	.drop_last(1)
	.fold(Dict.empty(), count_occurrences)
	.to_list()
	.sort_with(|left, right| U32.order_relative_to(left.1, right.1))
	.map(|entry| U32.from_str(entry.0).ok_or(0))

main! = |_| {
	part1 = counts.take_last(3).fold(1, U32.times)
	part2 = counts.take_first(3).fold(1, U32.times)
	echo!("part 01: ".concat(Str.inspect(part1)).concat("\n"))
	echo!("part 02: ".concat(Str.inspect(part2)).concat("\n"))
	Ok(0)
}
