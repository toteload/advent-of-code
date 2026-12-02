Day02 :: [].{
  step_dist = |curr, next| {
    lut = Dict.from_list(
      "roygbv"
        .to_utf8()
        .map_with_index(|x, i| (x, i)))

    a = lut.get(curr)?
    b = lut.get(next)?

    if b > a { Ok(b - a) } else { Ok(b + 6 - a) }
  }

  dist : Str -> Try(U64, _)
  dist = |prog| {
    Ok(prog.to_utf8().fold_try((0.U64, 'r'), |(acc, curr), x| {
      Ok((acc + step_dist(curr, x)?, x))
    })?.0)
  }

  expect dist("roygbv")? == 11
  expect dist("vbgyor")? == 30
  expect dist("vvvvvv")? == 35

  furthest = |prog| {
    freqs = prog
      .iter_utf8()
      .fold(Dict.from_iter("roygbv".iter_utf8().map(|x| (x, 0.U64))), |dict, x| {
        dict.update(x, |y| match y {
          Err(Missing) => crash "unreachable"
          Ok(count) => Ok(count + 1)
        })
      })

    var $s = 0
    var $curr = 'r'

    for x in "rvbgyo".iter_utf8() {
      c = freqs.get(x)?

      if c != 0 {
        $s = $s + step_dist($curr, x)? + (c - 1) * 6
        $curr = x
      }
    }

    Ok($s)
  }
  
  expect furthest("vrvbvg")? == 33
  expect furthest("groovyyoyo")? == 55
  expect furthest("roygbvroygbvroygbv")? == 103

  solve! = |input| {
    Ok((
      dist(input),
      furthest(input),
    ))
  }
}

