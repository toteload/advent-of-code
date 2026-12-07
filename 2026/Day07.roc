Day07 :: [].{
  Location : [
    Absolute(I64,I64),
    Relative({from: Str, offset: (I64,I64)}),
    Between(Str,Str),
    Extrapolate(Str,Str),
    Identical(Str),
  ]

  parse_line : Str -> (Str, Location)
  parse_line = |line| {
    num = |x| I64.from_str(x) ?? crash "bad number"

    match line {
      "${id} is between ${a} and ${b}" => (id, Between(a,b))
      "${id} is at ${x},${y}" => (id, Absolute(num(x),num(y)))
      "${id} is ${dx},${dy} from ${from}" => (id, Relative({from, offset: (num(dx),num(dy))}))
      _ => crash "bad line"
    }
  }

  expect parse_line("X is at 123,456") == ("X", Absolute(123,456))
  expect parse_line("Y is -2,+8 from X") == ("Y", Relative({from: "X", offset: (-2,8)}))
  expect parse_line("Z is between X and Y") == ("Z", Between("X", "Y"))

  Rules : Dict(Str, List(Location))

  parse : Str -> Rules
  parse = |input| input
    |> Str.split_on("\n")
    |> List.fold(Dict.empty(), |acc, line| {
      (id, rule) = parse_line(line)
      acc.update(id, |slot| Ok((slot ?? []).append(rule)))
    })

  relative = |(x,y),(dx,dy)| (x+dx,y+dy)
  between = |(xa,ya),(xb,yb)| ((xa+xb) / 2, (ya+yb) / 2)
  extrapolate = |(xa,ya),(xb,yb)| {
    dx = xb - xa
    dy = yb - ya
    (xb+dx, yb+dy)
  }

  find_aux : Rules, Str, Set(Str) -> Try((I64,I64),_)
  find_aux = |rules, id, seen| {
    if seen.contains(id) {
      return Err(Cycle)
    }

    locs = rules.get(id)?

    find_recur = |id_next| find_aux(rules, id_next, seen.insert(id))

    ps = locs.keep_oks(|rule| {
      dbg "${" ".repeat(seen.len())}${id} -> ${Str.inspect(rule)}"
      match rule {
        Absolute(x,y) => Ok((x,y))
        Identical(a) => find_recur(a)
        Relative({from, offset}) => relative(find_recur(from)?, offset) |> Ok
        Between(a,b) => between(find_recur(a)?, find_recur(b)?) |> Ok
        Extrapolate(a,b) => extrapolate(find_recur(a)?, find_recur(b)?) |> Ok
      }
    })

    ps.first()
  }

  find : Rules, Str -> Try((I64,I64),_)
  find = |rules, id| find_aux(rules, id, Set.empty())

  explore : Rules -> Dict(Str, (I64,I64))
  # An idea for exploration is to build the graph from the knowns.
  # So, start with the points with an absolute position, then see what rules
  # match that are dependent on those points, etc.
  # Then see which points are not reached.
  explore = |rules| {
    var $frontier = rules
      .to_list()
      .keep_oks(|(id, locs)| {
        locs
          .find_first(|rule| match rule { Absolute(_,_) => True _ => False })
          .map_ok(|rule| match rule { Absolute(x,y) => (id,(x,y)) _ => crash ""})
      })
      |> Dict.from_list

    var $known = $frontier

    while !$frontier.is_empty() {
      found : Dict(Str, (I64,I64))
      found = rules
        .to_list()
        .join_map(|(id, locs)| {
          locs.keep_oks(|loc| {
            q : (I64,I64)
            q = match loc {
              Relative({from, offset}) => $frontier.get(from)? |> relative(offset)
              Identical(a) => $frontier.get(a)?
              Between(a,b) => between($known.get(a)?, $known.get(b)?)
              Extrapolate(a,b) => extrapolate($known.get(a)?, $known.get(b)?)
              Absolute(_,_) => return Err(NoAbsolute)
            }

            Ok((id, q))
          })
        })
        |> Dict.from_list

      new = found.remove_all($known)

      $known = $known.insert_all(new)
      $frontier = new
    }

    $known
  }

  expect {
    input =
      \\A is at 10606,13707
      \\B is +17,-161 from A
      \\C is -91,+60 from D
      \\E is at 10379,13888
      \\G is +0,-0 from H
      \\SHOVEL is between F and C
      \\F is at 9960,13817
      \\D is between E and B

    input |> parse |> (|locs| find(locs, "SHOVEL") ?? crash "SHOVEL must be present") == (10185,13797)
  }

  expand : Rules -> Rules
  expand = |rules| {
    extra = rules.to_list().join_map(|(id,locs)| {
      locs.join_map(|rule| {
        match rule {
          Relative({from, offset: (dx,dy)}) => [(from, Relative({from: id, offset: (-dx,-dy)}))]
          Between(a,b) => [(a, Extrapolate(b,id)), (b, Extrapolate(a,id))]
          Absolute(_,_) => []
          _ => crash "wtf"
        }
      })
    })

    identicals = rules
      .fold(
        Dict.empty(),
        |acc, id, locs| {
          locs.fold(
            acc,
            |acc2, loc| acc2.update(loc, |slot| Ok((slot ?? []).append(id))))
        }
      )
      .drop_if(|(_,ids)| ids.len() == 1)
      .values()
      .join_map(|ids| match ids {
        [a,b] => [(a, Identical(b)), (b, Identical(a))]
        _ => crash "wtf"
      })

    extra
      .concat(identicals)
      .fold(rules, |acc, (id, loc)| acc.update(id, |slot| Ok((slot ?? []).append(loc))))
  }

  part_one = |rules| rules           |> find("SHOVEL")? |> (|(x,y)| "${x.to_str()},${y.to_str()}") |> Ok
  part_two = |rules| rules |> expand |> find("X")?      |> (|(x,y)| "${x.to_str()},${y.to_str()}") |> Ok

  solve! = |input| {
    rules = parse(input)
    Ok((
      Err(Dummy),
      #part_one(rules),
      part_two(rules),
    ))
  }
}
