Day02 :: [].{
  waypoints = "roygbv".to_utf8()

  step_dist = |curr, next| {
    a = waypoints.find_first_index(|x| x == curr) ?? crash "unreachable"
    b = waypoints.find_first_index(|x| x == next) ?? crash "unreachable"

    (b + 5 - a) % 6 + 1
  }

  dist : Str -> U64
  dist = |prog| {
    prog.to_utf8().fold(
      (0.U64, 'r'),
      |(acc, curr), x| (acc + step_dist(curr, x), x)
    ).0
  }

  expect dist("roygbv") == 11
  expect dist("vbgyor") == 30
  expect dist("vvvvvv") == 35

  furthest = |input| {
    prog = input.to_utf8()

    var $sum = 0
    var $curr = 'r'

    # Greedy order of the waypoints
    counts = "rvbgyo"
      .to_utf8()
      .map(|x| (x, prog.count_if(|y| y == x)))
      .drop_if(|(_,c)| c == 0)

    for (x, c) in counts {
      $sum = $sum + step_dist($curr, x) + (c - 1) * 6
      $curr = x
    }

    $sum
  }
  
  expect furthest("vrvbvg") == 33
  expect furthest("groovyyoyo") == 55
  expect furthest("roygbvroygbvroygbv") == 103

  solve! = |input| {
    Ok((
      Ok(dist(input)),
      Ok(furthest(input)),
    ))
  }
}

