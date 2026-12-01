Day01 :: [].{
  product_for_matching_counts = |freqs, counts| {
    freqs.keep_if(|(_, y)| counts.contains(y)).keys().fold(1, U64.times)
  }

  solve! = |input| {
    freqs = input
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

    Ok((
      Ok(product_for_matching_counts(freqs, counts.take_last(3))),
      Ok(product_for_matching_counts(freqs, counts.take_first(3)))
    ))
  }
}
