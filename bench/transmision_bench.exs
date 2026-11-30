test_fun = fn m, f, args -> Enum.each(1..10_000_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "Transmission.V1" => fn input -> test_fun.(Transmission, :decode_message, input) end,
    "Transmission.V2" => fn input -> test_fun.(Transmission.V2, :decode_message, input) end
}

inputs = %{
  "case1" => [<<0x45, 0x78, 0x65, 0x72, 0x63, 0x69, 0x73, 0x6D, 0x20, 0x69, 0x73, 0x20, 0x61,
                 0x77, 0x65, 0x73, 0x6F, 0x6D, 0x65, 0x21>>]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
