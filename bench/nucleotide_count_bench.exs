test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "NucleotideCount.V1" => fn input -> test_fun.(NucleotideCount, :histogram, input) end,
    "NucleotideCount.V2" => fn input -> test_fun.(NucleotideCount.V2, :histogram, input) end,
}

inputs = %{
  "case1" => [~c"AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
