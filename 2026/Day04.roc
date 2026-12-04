Day04 :: [].{
  shortest_sequence : Str -> U64
  shortest_sequence = |line| {
    to_key : U8 -> U8
    to_key = |c| {
      match c {
        'r' => 0b0000_0001
        'o' => 0b0000_0010
        'y' => 0b0000_0100
        'g' => 0b0000_1000
        'b' => 0b0001_0000
        'v' => 0b0010_0000
        '?' => 0b0011_1111
        _ => crash "unreachable"
      }
    }

    barcode = line.to_utf8()

    for n in 1..<barcode.len() {
      xs = barcode
        .chunks_of(n)
        .fold(
          List.repeat(to_key('?'), n),
          |pattern, chunk| {
            pattern.map_with_index(|x,i| {
              c = chunk.get(i) ?? '?'
              x.bitwise_and(to_key(c))
            })
          })

      if !xs.any(|x| x == 0) {
        return n
      }
    }

    barcode.len()
  }

  part_one : Str -> U64
  part_one = |input| {
    input
      .split_on("\n")
      .map(shortest_sequence)
      .sum()
  }

  expect {
    input =
      \\rgbrgbrgbr
      \\?rv
      \\o??v???y
      \\??bg?v??
      \\??b?????
      \\???

    part_one(input) == 16
  }

  part_two = |input| {
    input.split_on("\n").fold("", Str.concat) |> shortest_sequence
  }

  solve! = |input| {
    Ok((
      Ok(part_one(input)),
      Ok(part_two(input)),
    ))
  }
}
