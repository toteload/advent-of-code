Day03 :: [].{
  Grid := { tiles : List(List(U8)), width: U64, height: U64 }.{
    from_str : Str -> Try(Grid, _)
    from_str = |s| {
      tiles = s.split_on("\n").map(Str.to_utf8)

      height = tiles.len()
      if height <= 0 {
        return Err(GridMustHaveAtLeastOneRow)
      }

      width = (tiles.get(0) ?? crash "unreachable").len()

      for row in tiles {
        if row.len() != width {
          return Err(RowsMustBeEqualLength)
        }
      }

      Ok({ tiles, width, height })
    }

    at : Grid, U64, U64 -> Try(U8, _)
    at = |{tiles, ..}, x, y| {
      tiles.get(y)?.get(x)
    }
  }

  scan : Grid -> Try(U64, _)
  scan = |grid| {
    size = grid.width

    var $sum = 0

    for n in 1..<size {
      for y in 0..<(size - n) {
        for x in 0..<(size - n) {
          if grid.at(x,y)? == '#' and grid.at(x+n,y)? == '#' and grid.at(x,y+n)? == '#' and grid.at(x+n,y+n)? == '#' {
            $sum = $sum + 1
          }
        }
      }
    }

    Ok($sum)
  }

  expect {
    grid = Grid.from_str(
      \\#####
      \\#####
      \\#####
      \\#####
      \\#####
    )?

    scan(grid)? == 30
  }

  expect {
    grid = Grid.from_str(
      \\#.#.#
      \\.....
      \\#.#.#
      \\.....
      \\#.#.#
    )?

    scan(grid)? == 5
  }

  scan_rotated = |grid| {
    size = grid.width

    var $sum = 0

    for n in 1..<size {
      for s in 0..<n {
        t = n - s
        for y in 0..<(size - n) {
          for x in t..<(size - s) {
            if grid.at(x,y)? == '#' and grid.at(x+s,y+t)? == '#' and grid.at(x-t,y+s)? == '#' and grid.at(x+s-t,y+s+t)? == '#' {
              $sum = $sum + 1
            }
          }
        }
      }
    }

    Ok($sum)
  }

  expect {
    grid = Grid.from_str(
      \\#.###
      \\.##.#
      \\##.##
      \\.#.#.
      \\.##.#
    )?

    scan_rotated(grid)? == 5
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

    scan_rotated(grid)? == 196
  }

  solve! = |input| {
    forest = Grid.from_str(input)?

    expect forest.width == forest.height

    Ok((
      scan(forest),
      scan_rotated(forest),
    ))
  }
}
