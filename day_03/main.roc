import "./input.txt" as raw_input : List(U8)
# import "./test.txt" as raw_input : List(U8)

main! = |_| {
	size = raw_input.count_if(|c| c == '\n')
	input_list = raw_input.drop_if(|c| c == '\n')
	valid = |s| is_square(input_list, s)
	square_list = squares(size)
	ans1 : U64
	ans1 = square_list.map(valid).map(|b| if (b) 1 else 0).sum()
	ans2 = (0..<size * size).iter().fold(0, |acc, idx| find_squares(size, input_list, idx) + acc)
	echo!("Part 1: ${Str.inspect(ans1)}\n")
	echo!("Part 2: ${Str.inspect(ans2)}\n")
	Ok({})
}

Position : (U64, U64)

Idx : U64

Square : (Idx, Idx, Idx, Idx)

squares : U64 -> List(Square)
squares = |max| {
	to_pos = |idx| (idx.mod_by(max), idx.div_by(max))
	ws : List(U64)
	ws = (1..<max).iter().collect()
	ws.join_map(
		|w| {
			(0..<max * max)
				.iter()
				.fold([], |acc, idx| acc.append_if_ok(to_square(max, w, to_pos(idx))))
		},
	)
}

to_square : U64, U64, (U64, U64) -> Try(Square, [OutOfBounds])
to_square = |max, w, pos| {
	oob = |dx, dy| {
		if pos.0 + dx >= max or pos.1 + dy >= max {
			Err(OutOfBounds)
		} else {
			Ok(pos.0 + dx + (pos.1 + dy) * max)
		}
	}

	a = pos.0 + pos.1 * max
	b = oob(w, 0)?
	c = oob(0, w)?
	d = oob(w, w)?
	Ok((a, b, c, d))
}

is_square : List(U8), Square -> Bool
is_square = |cs, sqr| {
	ts = [cs.get(sqr.0), cs.get(sqr.1), cs.get(sqr.2), cs.get(sqr.3)]
	ts.all(
		|t| match t {
			Ok(c) => c == '#'
			Err(_) => False
		},
	)
}

pretty : a, List(U8) -> Str where [a.to_u64 : a -> U64]
pretty = |n, cs| {
	s = cs.fold_with_index(
		[],
		|css, c, i| {
			if (i.mod_by(n.to_u64()) == 0 and i != 0) css.concat(['\n', c]) else css.append(c)
		},
	)
	Str.from_utf8_lossy(['\n'].concat(s.append('\n')))
}

find_squares : U64, List(U8), U64 -> U64
find_squares = |max, cs, idx| {
	if (cs.get(idx) ?? '.' != '#') return 0

	range = (max - 1).to_i64_try() ?? 0
	# (-range..<range)
	(1..=range)
		.iter()
		.fold(
			0,
			|acc, w| {
				(0..<w).iter().fold(
					0,
					|acc_, rise| {
						run = w - rise.abs()
						if (valid_square(cs, max, idx, rise, run)) acc_ + 1 else acc_
					},
				) + acc
			},
		)
}

valid_square : List(U8), U64, U64, I64, I64 -> Bool
valid_square = |cs, max, idx, rise, run| {
	max_i = max.to_i64_wrap()
	x = idx.mod_by(max).to_i64_wrap()
	y = idx.div_by(max).to_i64_wrap()

	valid = |x_, y_| {
		inbounds = x_ >= 0 and x_ < max_i and y_ >= 0 and y_ < max_i
		inbounds and cs.get((x_ + y_ * max_i).to_u64_wrap()) ?? '.' == '#'
	}

	valid(x, y)
		and valid(x + run, y + rise)
		and valid(x - rise, y + run)
		and valid(x - rise + run, y + rise + run)
}
