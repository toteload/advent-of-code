Day03 :: [].{
  Grid := { tiles : List(List(U8)), width: U64, height: U64 }.{
    from_str : Str -> Try(Grid, _)
    from_str = |s| {
      tiles = s.split_on("\n").map(Str.to_utf8)

      height = tiles.len()
      width = (tiles.first() ?? crash "unreachable").len()

      if !tiles.all(|row| row.len() == width) {
        return Err(RowsMustBeEqualLength)
      }

      Ok({ tiles, width, height })
    }

    at : Grid, U64, U64 -> Try(U8, _)
    at = |{tiles, ..}, x, y| {
      tiles.get(y)?.get(x)
    }
  }

  expect {
    grid = Grid.from_str(
      \\#####
      \\#####
      \\#####
      \\#####
      \\#####
    )?

    scan(grid, WithoutRotation) == 30
  }

  expect {
    grid = Grid.from_str(
      \\#.#.#
      \\.....
      \\#.#.#
      \\.....
      \\#.#.#
    )?

    scan(grid, WithoutRotation) == 5
  }

  scan : Grid, [WithoutRotation, WithRotation] -> U64
  scan = |grid, rot| {
    size = grid.width

    is_tree = |x,y| (grid.at(x,y) ?? '.') == '#'

    var $sum = 0

    for n in 1..<size {
      for s in 0..<(if (rot == WithRotation) n else 1) {
        t = n - s
        for y in 0..<(size - n) {
          for x in t..<(size - s) {
            if is_tree(x,y) and is_tree(x+s,y+t) and is_tree(x-t,y+s) and is_tree(x+s-t,y+s+t) {
              $sum = $sum + 1
            }
          }
        }
      }
    }

    $sum
  }

  expect {
    grid = Grid.from_str(
      \\#.###
      \\.##.#
      \\##.##
      \\.#.#.
      \\.##.#
    )?

    scan(grid, WithRotation) == 5
  }

  expect {
    grid = Grid.from_str(
      \\#######
      \\#######
      \\#######
      \\#######
      \\#######
      \\#######
      \\#######
    )?

    scan(grid, WithRotation) == 196
  }

  solve! = |input| {
    forest = Grid.from_str(input)?

    expect forest.width == forest.height

    Ok((
      Ok(scan(forest, WithoutRotation)),
      Ok(scan(forest, WithRotation)),
    ))
  }
}
