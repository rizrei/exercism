test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "Atbash.V1" => fn input -> test_fun.(Atbash, :encode, input) end,
    # "Atbash.V2" => fn input -> test_fun.(Atbash.V2, :encode, input) end
}

inputs = %{
  "case1" => ["gsvjf rxpyi ldmul cqfnk hlevi gsvoz abwlt ljghjlflgfkdjfdgjdfgjsjgsdshfshshdsfsfgsarayrsuesirdltfj"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
