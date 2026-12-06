Day06 :: [].{
  parse_line : Str -> (U64, Set(U64))
  parse_line = |line| {
    match line {
      "${x}-${xs}" => {
        id = U64.from_str(x) ?? crash "id must be number"
        conns = xs.split_on(",").map_try(U64.from_str) ?? crash "connection must be number"
        (id, Set.from_list(conns))
      }
      _ => crash "bad line"
    }
  }

  get_single : List(a) -> a
  get_single = |xs| {
    match xs {
      [x] => x
      _ => crash "List is not single"
    }
  }

  parse : Str -> Dict(U64, Set(U64))
  parse = |input| {
    lights = input.split_on("\n").map(parse_line)

    var $res = Dict.from_list(lights)

    for (id, conns) in lights.iter() {
      for x in conns.iter() {
        $res = $res.update(x, |slot| Ok((slot ?? Set.empty()).insert(id)))
      }
    }

    $res
  }

  find_center_id : Dict(U64, Set(U64)) -> U64
  find_center_id = |lights| {
    var $rest = lights

    while $rest.len() > 1 {
      edges = Set.from_list($rest.keep_if(|(_, conns)| conns.len() < 4).keys())
      $rest = $rest
        .drop_if(|(id,_)| edges.contains(id))
        .map(|_,conns| conns.difference(edges))
    }

    get_single($rest.to_list()).0
  }

  expect {
    input =
      \\7-8
      \\6-9,8
      \\1-4,6
      \\5-7,6,2
      \\9-2,4
      \\3-1
      \\8-3

    input |> parse |> find_center_id == 6
  }

  find_distance_between : Dict(U64, Set(U64)),U64,U64 -> I64
  find_distance_between = |m,a,b| {
    var $seen = Set.single(a)
    var $frontier = Set.single(a)
    var $d = 0.I64

    while !$frontier.is_empty() {
      if $seen.contains(b) {
        return $d
      }

      xs = $frontier.fold(Set.empty(), |acc, x| {
        acc.union(m.get(x) ?? crash "neighbor id must be in map")
      })

      new = xs.difference($seen)
      $frontier = new
      $seen = $seen.union(new)
      $d = $d + 1
    }

    crash "destination should always be found"
  }

  distance = |(xa,ya),(xb,yb)| {
    (xa-xb).abs() + (ya-yb).abs()
  }

  diamond : (I64,I64), I64 -> Set((I64,I64))
  diamond = |(x,y),r| {
    var $res = Set.empty()

    for s in 0..=r {
      t = r - s
      $res = $res.union(Set.from_list([(x+s,y+t),(x+t,y-s),(x-s,y-t),(x-t,y+s)]))
    }

    $res
  }

  # triangulate can return a single point or a list of points that all lie on one line
  triangulate : Dict(U64,Set(U64)), List((U64,(I64,I64))), U64 -> List((I64,I64))
  triangulate = |m,pts,target| {
    cs = pts.map(|(id,p)| diamond(p, find_distance_between(m,id,target)))

    match cs {
      [x, .. as rest] => rest.fold(x, |acc, a| acc.intersection(a)).to_list()
      _ => crash "unreachable"
    }
  }

  find_corners : Dict(U64,Set(U64)) -> List(U64)
  find_corners = |m| m.keep_if(|(_,v)| v.len() == 2).keys()

  isqrt : I64 -> Try(I64,_)
  isqrt = |x| {
    var $y = x.to_f64().sqrt().to_i64_try()?
    if $y > 0 and $y > x / $y {
      $y = $y - 1
    } else if $y + 1 <= x / ($y + 1) {
      $y = $y + 1
    }

    Ok($y)
  }

  position_target : Dict(U64,Set(U64)), List((U64,(I64,I64))), U64 -> (I64,I64)
  position_target = |m,pts,target| {
    size = (isqrt(m.keys().len().to_i64_try() ?? crash "") ?? crash "").to_i64_try() ?? crash "whatever"

    corners_position_candidates = find_corners(m).map(|id| (id, triangulate(m, pts, id)))
    center_position_candidates = triangulate(m, pts, find_center_id(m))

    center = center_position_candidates
      .keep_if(|p| {
        corners_position_candidates.all(|(_,cs)| cs.any(|c| distance(c,p) == size-1))
      })
      |> get_single

    # For each corner we have a single candidate (job done) or a line of points
    # of which one is the actual corner. The line can either be oriented such that
    # - it would cut through the center of the grid if extrapolated.
    #   In this case we find the correct point by distance.
    # - all but one point is inside the bounds of the grid.
    corners = corners_position_candidates.map(|(id,cs)| {
      out_of_bounds = |(x,y)| {
        (cx,cy) = center
        d = size / 2
        x < cx - d or x > cx + d or y < cy - d or y > cy + d
      }

      c = cs
        .drop_if(|p| out_of_bounds(p) or distance(p,center) != size-1)
        |> get_single

      (id, c)
    })

    triangulate(m,corners,target) |> get_single
  }

  expect {
    input =
      \\7-8
      \\6-9,8
      \\1-4,6
      \\5-7,6,2
      \\9-2,4
      \\3-1
      \\8-3

    m = parse(input)

    position_target(m, [(1,(11,20)),(2,(10,22)),(3,(12,20))], 7) == (12,22)
  }

  solve! = |input| {
    Ok((
      Ok(input |> parse |> find_center_id),
      Ok(input
        |> parse
        |> (|m| position_target(m, [(1,(47,30)),(2,(29,59)),(3,(56,35))], 2026))
        |> (|(x,y)| "${x.to_str()},${y.to_str()}")),
    ))
  }
}
