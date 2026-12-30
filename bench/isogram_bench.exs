defmodule Isogram.V2 do
  @regex ~r/([a-z]).*\1/i

  @moduledoc """
  Determines if a word or sentence is an isogram
  """
  @spec isogram?(String.t()) :: boolean()
  def isogram?(sentence), do: not String.match?(sentence, @regex)
end

defmodule Isogram.V3 do
  @doc """
  Returns `true` if no letter occurs more than once (case-insensitive).
  Non-letter characters are ignored.

      iex> Isogram.isogram?("six-year-old")
      true
  """
  @spec isogram?(String.t()) :: boolean()
  def isogram?(sentence), do: do_isogram?(sentence, MapSet.new())

  defp do_isogram?("", _seen), do: true

  defp do_isogram?(<<char, rest::binary>>, seen) when char in ?a..?z do
    not MapSet.member?(seen, char) and do_isogram?(rest, MapSet.put(seen, char))
  end

  defp do_isogram?(<<char, rest::binary>>, seen) when char in ?A..?Z do
    char = char + 32
    not MapSet.member?(seen, char) and do_isogram?(rest, MapSet.put(seen, char))
  end

  defp do_isogram?(<<_, rest::binary>>, seen), do: do_isogram?(rest, seen)
end

defmodule Isogram.V4 do
  @doc """
  Determines if a word or sentence is an isogram
  """
  @spec isogram?(String.t()) :: boolean
  def isogram?(sentence) when is_binary(sentence), do: not has_repeated_letters(sentence)

  defp has_repeated_letters(sentence, seen_letters \\ [])
  defp has_repeated_letters(<<l, sentence::binary>>, seen_letters) when l in ?a..?z,
    do: l in seen_letters || has_repeated_letters(sentence, [l | seen_letters])
  defp has_repeated_letters(<<u, sentence::binary>>, seen_letters) when u in ?A..?Z,
    do: ?a + u - ?A in seen_letters || has_repeated_letters(sentence, [?a + u - ?A | seen_letters])
  defp has_repeated_letters(<<_nonletter, sentence::binary>>, seen_letters), do: has_repeated_letters(sentence, seen_letters)
  defp has_repeated_letters(<<>>, _seen_letters), do: false

end

defmodule Isogram.V5 do
  import Bitwise, only: [<<<: 2, &&&: 2, |||: 2]
  @doc """
  Determines if a word or sentence is an isogram
  """
  @spec isogram?(String.t()) :: boolean
  def isogram?(sentence) when is_binary(sentence), do: not has_repeated_letters(sentence)

  defp has_repeated_letters(sentence, seen_letters \\ 0b0)
  for l <- ?a..?z, u = ?A + l - ?a, flag = 0b1 <<< (l - ?a) do
    defp has_repeated_letters(<<unquote(l), sentence::binary>>, seen_letters),
      do: (seen_letters &&& unquote(flag)) > 0 or has_repeated_letters(sentence, seen_letters ||| unquote(flag))
    defp has_repeated_letters(<<unquote(u), sentence::binary>>, seen_letters),
      do: (seen_letters &&& unquote(flag)) > 0 or has_repeated_letters(sentence, seen_letters ||| unquote(flag))
  end
  defp has_repeated_letters(<<_nonletter, sentence::binary>>, seen_letters), do: has_repeated_letters(sentence, seen_letters)
  defp has_repeated_letters(<<>>, _seen_letters), do: false
end

defmodule Isogram.V6 do
  @doc """
  Determines if a word or sentence is an isogram
  """
  @spec isogram?(String.t()) :: boolean
  def isogram?(sentence) when is_binary(sentence), do: not has_repeated_letters(sentence)

  defp has_repeated_letters(sentence, seen \\ %{})
  defp has_repeated_letters(<<l, sentence::binary>>, seen) when l in ?a..?z do
    case seen do
      %{^l => true} -> true
      _ -> has_repeated_letters(sentence, Map.put(seen, l, true))
    end
  end
  defp has_repeated_letters(<<u, sentence::binary>>, seen) when u in ?A..?Z do
    l = u + 32
    case seen do
      %{^l => true} -> true
      _ -> has_repeated_letters(sentence, Map.put(seen, l, true))
    end
  end

  defp has_repeated_letters(<<_, sentence::binary>>, seen), do: has_repeated_letters(sentence, seen)
  defp has_repeated_letters(<<>>, _seen), do: false
end

defmodule Isogram.V7 do
  @spec isogram?(String.t()) :: boolean
  def isogram?(sentence),
    do:
      for(
        <<char <- String.downcase(sentence)>>,
        char in ?a..?z,
        do: char
      )
      |> then(&(&1 == Enum.uniq(&1)))
end

defmodule Isogram.V8 do
  @spec isogram?(String.t()) :: boolean()
  def isogram?(sentence) do
    {_, isogram?} =
      sentence
      |> Stream.unfold(&next_char/1)
      |> Enum.reduce_while({[], true}, &isogram/2)

    isogram?
  end

  @compile {:inline, next_char: 1}
  defp next_char(<<char, rest::binary>>) when char in ?a..?z, do: {char, rest}
  defp next_char(<<char, rest::binary>>) when char in ?A..?Z, do: {char + 32, rest}
  defp next_char(<<_, rest::binary>>), do: next_char(rest)
  defp next_char(<<>>), do: nil

  @compile {:inline, isogram: 2}
  defp isogram(char, {list, isogram?}) do
    if char in list, do: {:halt, {list, false}}, else: {:cont, {[char | list], isogram?}}
  end
end

defmodule Isogram.V9 do
  @spec isogram?(String.t()) :: boolean()
  def isogram?(sentence) do
    {_, isogram?} =
      sentence
      |> String.downcase()
      |> String.to_charlist()
      |> Enum.reduce_while({[], true}, &isogram/2)

    isogram?
  end

  @compile {:inline, isogram: 2}
  defp isogram(char, {list, isogram?}) when char in ?a..?z do
    if char in list, do: {:halt, {list, false}}, else: {:cont, {[char | list], isogram?}}
  end

  defp isogram(_char, acc), do: {:cont, acc}
end



test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end
# test_fun = fn m, f, args -> apply(m, f, args) end

tests = %{
  "Isogram bit mask" => fn input -> test_fun.(Isogram, :isogram?, input) end,
  # "Isogram regex" => fn input -> test_fun.(Isogram.V2, :isogram?, input) end,
    # "Isogram mapset" => fn input -> test_fun.(Isogram.V3, :isogram?, input) end,
    "Isogram map" => fn input -> test_fun.(Isogram.V6, :isogram?, input) end,
    "Isogram list" => fn input -> test_fun.(Isogram.V4, :isogram?, input) end,
    # "Isogram meta" => fn input -> test_fun.(Isogram.V5, :isogram?, input) end,
    "Isogram String.downcase + for + Enum.uniq" => fn input -> test_fun.(Isogram.V7, :isogram?, input) end,
    "Isogram Stream pipeline" => fn input -> test_fun.(Isogram.V8, :isogram?, input) end,
    "Isogram Enum pipeline" => fn input -> test_fun.(Isogram.V9, :isogram?, input) end,
}


inputs = %{
  # "subdermatoglyphic" => ["subdermatoglyphic"],
  "thumbscrew-japingly" => ["thumbscrew-japingly"],
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
