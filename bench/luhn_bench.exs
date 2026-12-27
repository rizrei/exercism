test_fun = fn module, function_name, input ->
  Enum.each(1..10_000, fn _ -> apply(module, function_name, input) end)
end

Benchee.run(
  %{
    "Luhn" => fn input -> test_fun.(Luhn, :valid?, input) end,
    "Luhn2" => fn input -> test_fun.(Luhn.V2, :valid?, input) end,
  },
  memory_time: 2,
  inputs: %{
    "Small" => ["055 444 285"],
    "Medium" => ["1 2345 6789 1234 5678 9013"],
    "Bigger" =>
      ["1346187461658613540570167406016456104600460914096904760416061405610465016460146004601460943760910469610961430564"]
  }
)
