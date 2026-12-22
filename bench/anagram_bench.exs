test_fun = fn m, f, args -> Enum.each(1..100, fn _ -> apply(m, f, args) end) end

defmodule Anagram do
  @moduledoc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """

  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates) do
    base_charlist = to_lower_charlist(base)

    Enum.filter(candidates, &anagram?(base_charlist, to_lower_charlist(&1)))
  end

  defp to_lower_charlist(word), do: word |> String.downcase() |> String.to_charlist()

  defp anagram?(base, candidate) do
    candidate != base and length(candidate) == length(base) and candidate -- base == []
  end
end

defmodule Anagram.V2 do
  @doc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """
  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates) do
    b = prepare(base)
    Enum.filter(candidates, &anagrams?(prepare(&1), b))
  end
  defp prepare(word), do: String.to_charlist(String.downcase(word))
  defp anagrams?(a, b), do: a != b and a -- b == [] and b -- a == []
end

tests = %{
    "charlist conditions check" => fn input -> test_fun.(Anagram, :match, input) end,
    "sort" => fn input -> test_fun.(Anagram.V2, :match, input) end,
}

:rand.seed(:exsss, {1, 2, 3})

shuffle = fn w -> w |> String.to_charlist() |> Enum.shuffle() |> to_string() end
random_word = fn len -> for(_ <- 1..len, into: "", do: <<Enum.random(?a..?z)>>) end

# Same length, first letter replaced: not an anagram, but passes the length check
corrupt = fn w ->
  first = String.first(w)
  String.replace_prefix(w, first, if(first == "z", do: "a", else: "z"))
end

short = "listen"
medium = random_word.(12)
long = random_word.(200)

inputs = %{
  "short, mixed lengths (3)" => ["orchestra", ~w(cashregister Carthorse radishes)],
  "short, same length (6)" => ["listen", ~w(enlists google inlets banana silent tinsel)],
  "short, 1000 candidates, ~1% anagrams" =>
    [short, for(_ <- 1..1000, do: if(:rand.uniform(100) == 1, do: shuffle.(short), else: random_word.(6)))],
  "medium, 200 candidates, 50% anagrams" =>
    [medium, for(i <- 1..200, do: if(rem(i, 2) == 0, do: shuffle.(medium), else: corrupt.(shuffle.(medium))))],
  "long, 50 anagrams" => [long, for(_ <- 1..50, do: shuffle.(long))],
  "long, 50 near-anagrams" => [long, for(_ <- 1..50, do: corrupt.(shuffle.(long)))],
  "long, 50 different lengths" => [long, for(n <- 100..149, do: random_word.(n))]
}

Benchee.run(
  tests,
  warmup: 2,
  time: 5,
  memory_time: 2,
  inputs: inputs
)
