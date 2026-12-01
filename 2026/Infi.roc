Infi :: [].{
  mod_energy = 94905947

  ParticleState : (I64, I64, I64)
  Particle := {
    x : I64,
    y : I64,
    l : I64,
    r : I64,
    dx : I64,
    dy : I64,
  }.{
    at_row : ParticleState -> Particle
    at_row = |(y, l, r)| { x: 0, y, l, r, dx: 1, dy: 0 }

    turn : Particle, [Left, Right] -> Particle
    turn = |p, dir| {
      { l, r, dx, dy, .. } = p
      match dir {
        Left =>  { ..p, l: l % 23 + 1, dx: dy, dy: -dx }
        Right => { ..p, r: r % 23 + 1, dx: -dy, dy: dx }
      }
    }

    test_wall_hit : Particle, I64 -> [Turn([Left, Right]), NoHit]
    test_wall_hit = |{x, y, dx, dy, ..}, n| {
      match (x, y, dx, dy) {
        (_, 0,  _, -1) => Turn(Right)
        (_, _,  _,  1) if y == n-1 => Turn(Left)
        (0, _, -1,  _) => if (y < n / 2) Turn(Right) else Turn(Left)
        _ => NoHit
      }
    }

    step = |p| { ..p, x: p.x + p.dx, y: p.y + p.dy }
  }

  simulate : List(List(U8)), ParticleState -> Try(ParticleState, _)
  simulate = |box, start| {
    var $p = Particle.at_row(start)
    var $seen = Set.empty()

    n = box.len().to_i64_try()?
    while $p.x != n {
      while True {
        { x, y, dx, dy, l, r } = $p

        c = box.get(y.to_u64_try()?)?.get(x.to_u64_try()?)?

        if c != '.' and !$seen.contains((x,y)) {
          $seen = $seen.insert((x,y))
          match c {
            '+' if l != r => { $p = $p.turn(if (l < r) Left else Right) }
            '/' => { $p = $p.turn(if (dy == 0) Left else Right) }
            '\\' => { $p = $p.turn(if (dx == 0) Left else Right) }
            _ => {}
          }
        } else {
          match $p.test_wall_hit(n) {
            Turn(dir) => { $p = $p.turn(dir) }
            NoHit => {
              $p = $p.step()
              break
            }
          }
        }
      }
    }

    Ok(($p.y, $p.l, $p.r))
  }

  simulate_bruteforce = |box, n| {
    var $s = (0, 1, 1)
    var $e = 0.I64
    for _ in 0..<n {
      $s = simulate(box, $s)?
      $e = ($e + $s.1 * $s.2) % mod_energy
    }

    Ok($e)
  }

  simulate_cycle = |box, n| {
    var $states = Dict.empty()
    var $s = (0, 1, 1)
    while !$states.contains($s) {
      t = simulate(box, $s)?
      $states = $states.insert($s, t)
      $s = t
    }

    xs = $states.values().map(|(_,l,r)| l * r)

    # Relies on insertion order
    mu = $states.keys().find_first_index(|x| x == $s)?

    if n <= mu {
      Ok(xs.take_first(n).sum())
    } else {
      cycle = xs.drop_first(mu)

      q = (n - mu) / cycle.len()
      rem = (n - mu) % cycle.len()

      c = xs.take_first(mu).sum()
        + q.to_i64_try()? * cycle.sum()
        + cycle.take_first(rem).sum()

      Ok(c % mod_energy)
    }
  }

  solve! = |input| {
    box = input
      .trim()
      .split_on("\n")
      .map(|s| s.trim().to_utf8())

    Ok((
      simulate_cycle(box, 10),
      simulate_cycle(box, 1_000_000_000_000_000),
    ))
  }
}
