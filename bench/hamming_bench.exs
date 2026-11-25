test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end
# test_fun = fn m, f, args -> apply(m, f, args) end

tests = %{
    "Hamming.V1" => fn input -> test_fun.(Hamming, :hamming_distance, input) end,
}

inputs = %{
  "case1" => [~c"GGACGGATTCTG", ~c"AGGACGGATTCT"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
