Day09 :: [].{
  Side : [Top, Right, Bottom, Left]
  SideSet : U8
  Tile : [Obstruction, Damaged, TraceHorizontal, TraceVertical, TraceF, Trace7, TraceL, TraceJ]

  parse_tile = |c| match c {
    '#' => Obstruction
    '.' => Damaged
    '|' => TraceVertical
    '-' => TraceHorizontal
    'F' => TraceF
    '7' => Trace7
    'L' => TraceL
    'J' => TraceJ
    _   => crash "bad tile"
  }

  top    = 0b0000_1000
  bottom = 0b0000_0100
  left   = 0b0000_0010
  right  = 0b0000_0001

  sides : Tile -> SideSet
  sides = |t| {
    match t {
      TraceHorizontal => 0b0000_0011
      TraceVertical   => 0b0000_1100
      TraceF          => 0b0000_0101
      Trace7          => 0b0000_0110
      TraceL          => 0b0000_1001
      TraceJ          => 0b0000_1010
      Obstruction     => 0b0000_0000
      Damaged         => 0b0000_1111
    }
  }

  Grid(a) := { tiles : List(a), width: U64, height: U64 }.{
    create : U64, U64, (U64, U64 -> a) -> Grid(a)
    create = |width, height, f| {
      row = |y| (0..<width).iter().map(|x| f(x, y)) |> List.from_iter
      tiles = (0..<height).iter().map(row) |> List.from_iter |> List.join

      { tiles, width, height }
    }

    from_str : Str, (U8 -> a) -> Try(Grid(a), _)
    from_str = |s, f| {
      tiles = s.split_on("\n").map(|line| line |> Str.to_utf8 |> List.map(f))

      height = tiles.len()
      width = (tiles.first() ?? crash "unreachable").len()

      flat = tiles.join()

      if flat.len() != width * height {
        return Err(RowsMustBeEqualLength)
      }

      Ok({ tiles: flat, width, height })
    }

    at : Grid(a), U64, U64 -> Try(a, _)
    at = |{tiles, width, ..}, x, y| {
      tiles.get(y * width + x)
    }

    update : Grid(a), U64, U64, (a -> a) -> Try(Grid(a), _)
    update = |{tiles, width, ..} as g, x, y, f| {
      Ok({ ..g, tiles: tiles.update(y * width + x, f)? })
    }

    neighbours : Grid(a), U64, U64 -> List((Side,U64,U64))
    neighbours = |{width, height, ..}, x,y| {
      var $ns = []
      if x > 0 { $ns = $ns.append((Right,x-1,y)) }
      if x < width - 1 { $ns = $ns.append((Left,x+1,y)) }
      if y > 0 { $ns = $ns.append((Bottom,x,y-1)) }
      if y < height - 1 { $ns = $ns.append((Top,x,y+1)) }
      $ns
    }

    map : Grid(a), (a -> b) -> Grid(b)
    map = |{tiles, width, height}, f| { width, height, tiles: tiles.map(f) }

    iter : Grid(a) -> Iter((U64,U64,a))
    iter = |{tiles, width, height}| {
      Iter.custom(
        (0.U64),
        Ok(width*height),
        |i| {
          c = tiles.get(i) ? |_| NoMore
          Ok(((i % width, i / width, c), i+1))
        }
      )
    }
  }

  parse : Str -> Grid(Tile)
  parse = |input| Grid.from_str(input, parse_tile) ?? crash "bad input"

  deduce : Grid(Tile) -> Grid(Tile)
  deduce = |{width, height, ..} as g| {
    $d : Grid(SideSet)
    var $d = Grid.create(width, height, |x,y| (g.at(x,y) ?? crash "unreachable") |> sides)

    for x in 0..<width {
      $d = $d.update(x,          0, |z| z.remove(Top)))
      $d = $d.update(x, height - 1, |z| z.remove(Bottom)))
    }

    for y in 0..<height {
      $d = $d.update(        0, y, |z| z.remove(Left)))
      $d = $d.update(width - 1, y, |z| z.remove(Right)))
    }

    var $frontier = Set.from_list((0..<(width*height)).iter().map(|i| (i % width, i / width))to_list())

    while !$frontier.is_empty() {
      var $next = Set.empty()

      for (x,y) in $frontier.iter() {
        for (s,nx,ny) in g.neighbours(x,y).iter() {
          if $d.at(nx,ny).contains(s) {
            $next = $next.insert((nx,ny))
            $d = $d.update(nx, ny, |z| z.remove(s))
          }
        }
      }

      $frontier = $next
    }

    $d.map(|z| {
      if z.len() == 0 { return Obstruction }
      else if 
    })

    crash "todo"
  }

  print_time : Grid(Tile) -> U64
  print_time = |g| {
    g.iter().fold(0.U64, |acc, (x,y,c)| {
      t = match c {
        TraceVertical => 2
        TraceHorizontal => 3
        TraceF => 5
        Trace7 => 7
        TraceL => 11
        TraceJ => 13
        Damaged | Obstruction => return acc
      }
      acc + t * (x*1000 + y + 1)
    })
  }

  tiny_example_input =
    \\F-7
    \\|#|
    \\L-J

  expect tiny_example_input |> parse |> print_time == 50104

  #expect {
  #  input =
  #    \\..........
  #    \\.|.F..|...
  #    \\..|....-..
  #    \\...L.F-..J
  #    \\L...#...-.
  #    \\.....-...|
  #    \\..7#L..|..
  #    \\|.........
  #    \\..||..-.-.
  #    \\..........

  #  input |> parse |> deduce |> print_time == 1853455
  #}

  solve! = |input| {
    g = input |> parse
    Ok((
      Ok(g |> deduce |> print_time),
      Err(NotImplemented),
    ))
  }
}
