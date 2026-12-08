Day08 :: [].{
  parse = |input| match input {
    "Seed: ${seed}\nPassword start: ${start}\nPassword length: ${len}" => {
      seed,
      start: U64.from_str(start) ?? crash "bad input",
      len: U64.from_str(len) ?? crash "bad input",
    }
    _ => crash "bad input"
  }

  solve_quadratic : F64,F64,F64 -> [NoSolution, Solutions(F64,F64)]
  solve_quadratic = |a,b,c| {
    d = b*b - 4*a*c
    if d < 0.0 {
      return NoSolution
    }

    Solutions((-b+d.sqrt())/2*a, (-b-d.sqrt())/2*a)
  }

  trace : U64, U64 -> U64
  trace = |n,m| {
    if n < m {
      return n
    }

    p = match solve_quadratic(1,1,-2*(n-m).to_f64()) {
      NoSolution     => crash "unreachable"
      Solutions(x,y) => x.max(y)
    }

    q = {
      x = p.floor_to_u64_try() ?? crash "wut"
      x + (((x+1)*(x+2))/2) - (n-m) - 1
    }

    trace(q,m)
  }

  find_password = |{seed, start, len}| {
    s = seed.to_utf8()

    (0..<len)
      .iter()
      .map(|i| {
        j = trace(start+i-1, s.len())
        s.get(j) ?? crash "unreachable"
      })
      |> List.from_iter
      |> Str.from_utf8 ?? crash "unreachable"
  }

  start_later = |{seed, start, len}| {seed, start: start + 100000000000000, len}

  example_input =
    \\Seed: abcde
    \\Password start: 60
    \\Password length: 8

  expect example_input |> parse                |> find_password == "dceacbed"
  expect example_input |> parse |> start_later |> find_password == "edebcaac"

  solve! = |input| {
    init = parse(input)
    Ok((
      Ok(init                |> find_password),
      Ok(init |> start_later |> find_password),
    ))
  }
}
