import "input.txt" as input : Str

map = input
	.split_on("\n")
	.map(
		|line| line.to_utf8()
			.map(|cell| cell == 35),
	)

tree = |x, y| {
	row = map.get(y)?
	row.get(x)
}

dist = |x, y| {
	sx = x.to_i32_try()?
	sy = y.to_i32_try()?
	res = I32.abs(sx - sy).to_u64_try()?
	Ok(res)
}

is_square = |x1, y1, x2, y2| {
	dx = dist(x2, x1)?
	lower_left = tree(x1, y1 + dx)?
	lower_right = tree(x2, y2 + dx)?
	Ok(lower_left and lower_right)
}

is_rotated_square = |x1, y1, x2, y2| {
	dx = dist(x2, x1)?
	dy = dist(y2, y1)?
	if dx == 0 or dy == 0 {
		return Ok(False)
	}
	lower_left = tree(U64.minus_try(x1, dy)?, y1 + dx)?
	lower_right = tree(U64.minus_try(x2, dy)?, y2 + dx)?
	Ok(lower_left and lower_right)
}

squares = |x, y| {
	row = map.get(y) ?? return []
	pos = row.get(x) ?? return []
	if !pos {
		return []
	}
	res = row
		.drop_first(x + 1)
		.map_with_index(
			|cell, idx| {
				candx = idx + x + 1
				candy = y
				if cell and is_square(x, y, candx, candy).ok_or(False) {
					Ok({ x: candx, y: candy })
				} else
					Err(NoTree)
			},
		)
		.keep_oks(|cand| cand)
	res
}

rotated_squares = |x, y| {
	pos = tree(x, y) ?? return []
	if !pos {
		return []
	}
	res = map
		.drop_first(y + 1)
		.map_with_index(
			|row, iy| {
				candy = iy + y + 1
				row
					.drop_first(x + 1)
					.map_with_index(
						|cell, ix| {
							candx = ix + x + 1
							after_x = candx > x
							after_y = candy > y
							if cell and (after_x and after_y)
								and is_rotated_square(x, y, candx, candy).ok_or(False) {
								Ok({ x: candx, y: candy })
							} else
								Err(NoTree)
						},
					).keep_oks(|cand| cand)
			},
		).join()
	res
}

cand_to_str = |cand| {
	"(${cand.x.to_str()}, ${cand.y.to_str()})"
}

solve = |solver| {
	map.fold_with_index(
		0,
		|sum, row, iy|
			sum + row.fold_with_index(
				0,
				|rowsum, _, ix| {
					rowsum + solver(ix, iy).len()
				},
			),
	)
}

main! = |_args| {
	part1 = solve(squares)
	part2 = solve(rotated_squares)
	echo!("Part 1: ${part1.to_str()}\n")
	echo!("Part 2: ${(part1 + part2).to_str()}\n")
	Ok({})
}
