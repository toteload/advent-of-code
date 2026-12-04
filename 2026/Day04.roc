Day04 :: [].{
  shortest_sequence : List(U8) -> U64
  shortest_sequence = |barcode| {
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
      .map(|line| shortest_sequence(line.to_utf8()))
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
    input.to_utf8().drop_if(|c| c == '\n') |> shortest_sequence
  }

  expect {
    input =
      \\rro??
      \\?g
      \\?g???
      \\??r?????
      \\??g?
      \\??
      \\yy?v?o
      \\???v
      \\b?g??
      \\?y??v?or
      \\????r?o
      \\??
      \\?????
      \\?r??v?r

    part_two(input) == 16
  }

  solve! = |input| {
    Ok((
      Ok(part_one(input)),
      Ok(part_two(input)),
    ))
  }
}
