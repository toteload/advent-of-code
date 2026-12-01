app [main!] {
  cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdin
import cli.Stdout
import cli.Path

read_file! = |filename| {
  Path.from_os_str(filename).read_utf8!()
}

product_for_matching_counts = |freqs, counts| {
  freqs.keep_if(|(_, y)| counts.contains(y)).keys().fold(1, U64.times)
}

main! = |args| {
  filename = args.first() ? |_| MissingInputFilename

  freqs = read_file!(filename)?
    .trim()
    .split_on("\n")
    .map_try(U64.from_str)?
    .fold(Dict.empty(), |dict, x| {
      dict.update(x, |y| match y {
        Err(Missing) => Ok(1.U64)
        Ok(count) => Ok(count + 1)
      })
    })

  counts = freqs.values().sort()

  Stdout.line!(product_for_matching_counts(freqs, counts.take_last(3)).to_str())?
  Stdout.line!(product_for_matching_counts(freqs, counts.take_first(3)).to_str())?

  Ok({})
}
