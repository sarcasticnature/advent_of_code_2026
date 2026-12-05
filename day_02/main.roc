import "./input.txt" as raw_input : List(U8)
# import "./test.txt" as raw_input : List(U8)

rainbow = ['r', 'o', 'y', 'g', 'b', 'v', 'r', 'o', 'y', 'g', 'b', 'v']

main! = |_| {
	ans1 = raw_input.drop_last(1).fold(0, run)
	# dbg Str.from_utf8_lossy(bowify(raw_input.drop_last(1)))
	ans2 = bowify(raw_input.drop_last(1)).fold(0, run)
	echo!("Part 1: ${Str.inspect(ans1)}\n")
	echo!("Part 2: ${Str.inspect(ans2)}\n")
	Ok({})
}

run : U64, U8 -> U64
run = |i, c| {
	idx = i.mod_by(6)
	forward = rainbow.drop_first(idx + 1).find_first_index(|char| char == c) ?? crash "bad char"
	i + (forward + 1)
	# forward = rainbow.drop_first(idx + 1).find_first_index(|char| char == c)
	# match forward {
	# 	Ok(n) => i + n
	# 	_ => crash "bad char"
	# }
}

bowify : List(U8) -> List(U8)
bowify = |cs| {
	almost = cs.sort_by_reversed(|c| rainbow.find_first_index(|char| char == c) ?? crash "bad char")
	reds = almost.count_if(|char| char == 'r')
	List.repeat('r', reds).concat(almost.drop_last(reds))
}
