test_fun = fn m, f, a -> Enum.each(1..10_000, fn _ -> apply(m, f, a) end) end

tests = %{
    "AllYourBase.V1" => fn input -> test_fun.(AllYourBase, :convert, input) end
}

inputs = %{
  "case1" => [[1, 1, 0, -1, 1, 0, 1, 0, 1, 0, 1, 1, 1, 1], 2, 10]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
