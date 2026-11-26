test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "PigLatin.V1" => fn input -> test_fun.(PigLatin, :translate, input) end,
}

inputs = %{
  "case1" => ["apple ear igloo object under equal pig koala xenon qat pleasure stringify zkrrkrkrkrzzzkewk chair queen square therapy thrush school yttria yddria xray xbot yellow rhythm my quick fast run"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
