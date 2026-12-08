Day08 :: [].{
  parse = |input| match input {
    "Seed: ${seed}\nPassword start: ${start}\nPassword length: ${len}" => {
      seed,
      start: U64.from_str(start) ?? crash "bad input",
      len: U64.from_str(len) ?? crash "bad input",
    }
    _ => crash "bad input"
  }

  part_one : _ -> Str
  part_one = |{seed, start, len}| {
    var $acc = seed.to_utf8()
    var $i = 0.U64

    while $acc.len() < start + len {
      $acc = $acc.concat($acc.sublist({start: $i, len: $i+1}).rev())
      $i = $i + 1
    }

    ($acc.sublist({start: start-1, len}) |> Str.from_utf8) ?? crash "unreachable"
  }

  expect {
    input =
      \\Seed: abcde
      \\Password start: 60
      \\Password length: 8

    input |> parse |> part_one == "dceacbed"
  }

  solve! = |input| {
    init = parse(input)
    Ok((
      Ok(part_one(init)),
      Err(NotImplemented),
    ))
  }
}
