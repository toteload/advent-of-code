app [main!] { cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import cli.Path
import cli.Stdout
import cli.OsStr

import Infi
import Day01
import Day02
import Day03
import Day04
import Day05
import Day06
import Day07
import Day08
import Day09
import Day10
import Day11
import Day12

## Usage: roc App.roc day01 (input_filename)
main! = |args| {
  name = args.first().map_ok(OsStr.display) ? |_| MissingDayName
  input_filename = match args.get(1) {
    Ok(s) => s.to_str_try()?
    Err(_) => "input/${name}.txt"
  }

  input = Path.from_raw(Utf8(input_filename)).read_utf8!()?.trim()

  match name {
    "infi" => run!(input, Infi.solve!)
    "day01" => run!(input, Day01.solve!)
    "day02" => run!(input, Day02.solve!)
    "day03" => run!(input, Day03.solve!)
    "day04" => run!(input, Day04.solve!)
    "day05" => run!(input, Day05.solve!)
    "day06" => run!(input, Day06.solve!)
    "day07" => run!(input, Day07.solve!)
    "day08" => run!(input, Day08.solve!)
    "day09" => run!(input, Day09.solve!)
    "day10" => run!(input, Day10.solve!)
    "day11" => run!(input, Day11.solve!)
    "day12" => run!(input, Day12.solve!)
    _ => Err(UnknownDay(name))
  }
}

answer_to_str = |ans| match ans {
  Ok(y)  => y.to_str()
  Err(e) => "Err(${Str.inspect(e)})"
}

run! : Str, (Str => Try((Try(a, _), Try(b, _)), _)) => Try({}, _) where [a.to_str : a -> Str, b.to_str : b -> Str]
run! = |input, solve!| {
  answers = solve!(input) ? SolveErr
  Stdout.line!("Part one: ${answer_to_str(answers.0)}")?
  Stdout.line!("Part two: ${answer_to_str(answers.1)}")?
  Ok({})
}
