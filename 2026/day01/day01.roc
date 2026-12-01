import "test_input.txt" as input : Str

count_occurences = |map, key| {
    match map.get(key) {
        Ok(count) => map.insert(key, count + 1)
        Err(KeyNotFound) => map.insert(key, 1)
    }
}

counts = input
  .split_on("\r\n")
  .drop_last(1)
  .fold(Dict.empty(), count_occurences)

highest_keys = counts
    .to_list()
    .sort_with(|left, right| if left.1 < right.1 { After } else { Before })
    .take_first(3)
    .map(|entry| entry.0)

lowest_keys = counts
    .to_list()
    .sort_with(|left, right| if left.1 < right.1 { Before } else { After })
    .take_first(3)
    .map(|entry| entry.0)

result = |values| {
    values.fold(1, |res, key| U32.from_str(key).ok_or(0) * res)
}

main! = |_| {
    part1 = result(highest_keys)
    part2 = result(lowest_keys)
    echo!("part 01: ".concat(Str.inspect(part1)).concat("\n"))
    echo!("part 02: ".concat(Str.inspect(part2)).concat("\n"))
    Ok(0)
}
