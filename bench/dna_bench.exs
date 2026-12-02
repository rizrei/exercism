test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "DNA.V1" => fn input -> test_fun.(DNA, :decode, input) end,
    "DNA.V2" => fn input -> test_fun.(DNA.V2, :decode, input) end
}

inputs = %{
  "case1" => [<<0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4, 0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,0b1000::4, 0b0100::4, 0b0010::4, 0b0001::4, 0b0000::4,>>]
}

# tests = %{
#     "DNA.V1" => fn input -> test_fun.(DNA, :encode, input) end,
#     "DNA.V2" => fn input -> test_fun.(DNA.V2, :encode, input) end
# }

# inputs = %{
#   "case1" => [~c"TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA TGCA "]
# }

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
