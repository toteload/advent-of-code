app [main!] {
  cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdin
import cli.Stdout
import cli.Path

read_file! = |filename| {
  Path.from_os_str(filename).read_utf8!()
}

main! = |args| {
  filename = args.first()?
  input = read_file!(filename)?
  Stdout.line!(input)?
  Ok({})
}
