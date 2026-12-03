test_fun = fn module, function_name, input ->
  Enum.each(1..10_000, fn _ -> apply(module, function_name, input) end)
end

Benchee.run(
  %{
    "RotationalCipher" => fn input -> test_fun.(RotationalCipher, :rotate, input) end,
  },
  memory_time: 2,
  inputs: %{
    # "Small" => ["055 444 285"],
    # "Medium" => ["1 2345 6789 1234 5678 9013"],
    "Bigger" => ["The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.The quick brown fox jumps over the lazy dog.", 13],
    # "Bigger" => [10_000, [0, 2, 3, 5, 7, 11]],
  }
)
