test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "Acronym.V1" => fn input -> test_fun.(Acronym, :abbreviate, input) end,
    "Acronym.V2" => fn input -> test_fun.(Acronym.V2, :abbreviate, input) end
}

inputs = %{
  "case1" => ["Rolling On The Floor Laughing So Hard That My Dogs Came Over And Licked Me"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
