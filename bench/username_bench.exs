test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end
# test_fun = fn m, f, args -> apply(m, f, args) end

tests = %{
    "Username.V1" => fn input -> test_fun.(Username, :sanitize, input) end,
}

inputs = %{
  "case1" => [~c"köhler_jäger42"],
  "case2" => [~c"köhler_jägenqjrkgkrgwbnvkänvbhowbärvbwpbrpvähwbvлоиаäципцмцложиr42"]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
