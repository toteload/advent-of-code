Day05 :: [].{
  Button : [
    Digit(I64),
    Mul(I64),
    Div(I64),
    Replace(I64,I64),
    Oct,
    Backspace
  ]

  digit : Str -> I64
  digit = |s| {
    d = s.to_utf8().first() ?? crash "digit must exist"
    expect d >= '0' and d <= '9'
    (d - '0').to_i64()
  }

  parse_button : Str -> Button
  parse_button = |s| {
    match s {
      "[*${a}]"      => Mul(digit(a))
      "[/${a}]"      => Div(digit(a))
      "[${a}->${b}]" => Replace(digit(a),digit(b))
      "[oct]"        => Oct
      "[bksp]"       => Backspace
      "[${a}]"       => Digit(digit(a))
      _              => crash "illegal button"
    }
  }

  oct : I64 -> I64
  oct = |n| {
    var $digits = []
    var $acc = n
    while $acc != 0 {
      $digits = $digits.prepend($acc % 8)
      $acc = $acc / 8
    }

    $digits.fold(0, |acc, x| acc * 10 + x)
  }

  expect oct(123) == 173
  expect oct(173) == 255

  replace : I64,I64,I64 -> I64
  replace = |n,a,b| {
    var $digits = []
    var $acc = n

    while $acc != 0 {
      $digits = $digits.prepend($acc % 10)
      $acc = $acc / 10 
    }

    if $digits.is_empty() {
      $digits = [0]
    }

    $digits
      .map(|x| if (x == a) b else x)
      .fold(0.I64, |acc, x| acc * 10 + x)
  }

  expect replace(0,0,9) == 9
  expect replace(101,1,8) == 808

  eval : I64, Button -> I64
  eval = |n, button| {
    res = match button {
      Digit(x)     => n * 10 + x
      Mul(x)       => n * x
      Div(x)       => n / x
      Replace(a,b) => replace(n,a,b)
      Oct          => oct(n)
      Backspace    => n / 10
    }

    if res > 9999 {
      return n
    }

    res
  }

  expect eval(0, Digit(9)) == 9
  expect eval(26, Backspace) == 2
  expect eval(2, Backspace) == 0

  sum_of_reachable_within : List(Button), I64 -> I64
  sum_of_reachable_within = |buttons, n| {
    var $acc = Set.single(0)
    var $prev = Set.single(0)

    for _ in 0..<n {
      curr = buttons.fold(Set.empty(), |acc, button| {
        acc.union(Set.from_iter($prev.iter().map(|x| eval(x, button))))
      })

      $acc = $acc.union(curr)
      $prev = curr
    }

    $acc.iter().fold(0.I64, |a,b| a + b)
  }

  sum_of_all_reachable : List(Button) -> I64
  sum_of_all_reachable = |buttons| {
    var $acc = Set.single(0)
    var $frontier = Set.single(0)

    while !$frontier.is_empty() {
      xs = buttons.fold(Set.empty(), |acc, button| {
        acc.union(Set.from_iter($frontier.iter().map(|x| eval(x, button))))
      })

      new = xs.difference($acc)

      $acc = $acc.union(new)
      $frontier = new
    }

    $acc.iter().fold(0.I64, |a,b| a + b)
  }

  parse = |input| {
    input.split_on(" ").map(parse_button)
  }

  expect {
    input = "[9] [*9] [/2] [1->9] [oct] [bksp]"
    sum_of_reachable_within(parse(input), 3) == 4268
  }

  expect {
    input = "[9] [*9] [/2] [1->9] [oct] [bksp]"
    sum_of_all_reachable(parse(input)) == 35332647
  }

  solve! = |input| {
    buttons = parse(input)
    Ok((
      Ok(sum_of_reachable_within(buttons, 3)),
      Ok(sum_of_all_reachable(buttons)),
    ))
  }
}
