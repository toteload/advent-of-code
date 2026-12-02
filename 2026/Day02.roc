Day02 :: [].{
  waypoints = "roygbv".to_utf8()

  step_dist = |curr, next| {
    a = waypoints.find_first_index(|x| x == curr)?
    b = waypoints.find_first_index(|x| x == next)?

    Ok((b + 5 - a) % 6 + 1)
  }

  dist : Str -> Try(U64, _)
  dist = |prog| {
    prog.to_utf8().fold_try((0.U64, 'r'), |(acc, curr), x| {
      Ok((acc + step_dist(curr, x)?, x))
    }).map_ok(|x| x.0)
  }

  expect dist("roygbv")? == 11
  expect dist("vbgyor")? == 30
  expect dist("vvvvvv")? == 35

  furthest = |input| {
    prog = input.to_utf8()

    var $sum = 0
    var $curr = 'r'

    for x in "rvbgyo".iter_utf8() {
      c = prog.count_if(|y| y == x)

      if c != 0 {
        $sum = $sum + step_dist($curr, x)? + (c - 1) * 6
        $curr = x
      }
    }

    Ok($sum)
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

