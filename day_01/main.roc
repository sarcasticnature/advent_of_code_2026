import "./input.txt" as raw_input : Str
# import "./test.txt" as raw_input : Str

main! = |_| {
	input = raw_input.split_on("\n").drop_last(1)
	ans1 = input.fold(Dict.empty(), run).to_list().sort_by_reversed(|kv| kv.1).take_first(3).map(|kv| kv.0).fold(1, |acc, n| n * acc)
	ans2 = input.fold(Dict.empty(), run).to_list().sort_by(|kv| kv.1).take_first(3).map(|kv| kv.0).fold(1, |acc, n| n * acc)
	# ans1 = input.fold(Dict.empty(), run).values().sort_reversed().take_first(3).fold(1, |acc, n| acc * n)
	echo!("Part 1: ${Str.inspect(ans1)}\n")
	# echo!("Part 1: ${ans1.to_str()}\n")
	echo!("Part 2: ${Str.inspect(ans2)}\n")
	Ok({})
}

inc : Try(U64, [Missing]) -> Try(U64, [Missing])
inc = |v| match v {
	Ok(val) => Ok(val + 1)
	Err(Missing) => Ok(1)
}

run : Dict(U64, U64), Str -> Dict(U64, U64)
run = |acc, s| {
	n = U64.from_str(s) ?? crash "Bad parse"
	dbg n
	acc.update(n, inc)
}
