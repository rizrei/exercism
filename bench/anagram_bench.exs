test_fun = fn m, f, args -> Enum.each(1..100, fn _ -> apply(m, f, args) end) end


defmodule Anagram.V2 do
  @doc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """
  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates),
    do: with(
      word = String.downcase(base),
      chars = String.to_charlist(word),
      anagrams = Enum.filter(candidates, fn candidate ->
              candidate_word = String.downcase(candidate)
              candidate_word != word and anagram?(String.to_charlist(candidate_word), chars) end),
      do: anagrams)

  defp anagram?(chars1, chars2) when length(chars1) == length(chars2), do: (chars1 -- chars2) == []
  defp anagram?(_, _), do: false
end

tests = %{
    "Anagram.V1" => fn input -> test_fun.(Anagram, :match, input) end,
    "Anagram.V2" => fn input -> test_fun.(Anagram.V2, :match, input) end,
}

long = for _ <- 1..200, into: "", do: <<Enum.random(?a..?z)>>
shuffle = fn w -> w |> String.to_charlist() |> Enum.shuffle() |> to_string() end

inputs = %{
  "short, mixed lengths" => ["orchestra", ~w(cashregister Carthorse radishes)],
  "short, same length" => ["listen", ~w(enlists google inlets banana silent tinsel)],
  "long, 50 candidates" => [long, Enum.map(1..50, fn _ -> shuffle.(long) end)]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
