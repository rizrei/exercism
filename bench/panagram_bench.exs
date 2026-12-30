defmodule Pangram.V2 do
  @alphabet MapSet.new(?a..?z)

  @spec pangram?(String.t()) :: boolean
  def pangram?(sentence), do: check(@alphabet, String.downcase(sentence), 26)

  defp check(_alphabet, _sentence, 0), do: true
  defp check(_alphabet, <<>>, _countdown), do: false
  defp check(alphabet, <<char, rem_chars::binary>>, countdown) do
    if MapSet.member?(alphabet, char) do
      check(MapSet.delete(alphabet, char), rem_chars, countdown - 1)
    else
      check(alphabet, rem_chars, countdown)
    end
  end
end

defmodule Pangram.V2.V1 do
  @alphabet MapSet.new(?a..?z)

  @spec pangram?(String.t()) :: boolean
  def pangram?(sentence), do: check(@alphabet, String.downcase(sentence))

  defp check(alphabet, ""), do: MapSet.size(alphabet) == 0

  defp check(alphabet, <<char, rem_chars::binary>>) do
    MapSet.size(alphabet) == 0 or
      check(MapSet.delete(alphabet, char), rem_chars)
  end
end

defmodule Pangram.V3 do
  @alphabet Map.new(?a..?z, &{&1, true})

  @spec pangram?(String.t()) :: boolean
  def pangram?(sentence), do: check(@alphabet, String.downcase(sentence))

  defp check(map, _sentence) when map_size(map) == 0, do: true
  defp check(_alphabet, <<>>), do: false

  defp check(alphabet, <<char, rem_chars::binary>>) do
    check(Map.delete(alphabet, char), rem_chars)
  end
end

defmodule Pangram.V4 do
  @alphabet Map.new(?a..?z, &{&1, true})

  @spec pangram?(String.t()) :: boolean
  def pangram?(sentence), do: check(sentence, @alphabet)

  defp check(_sentence, map) when map_size(map) == 0, do: true
  defp check(<<>>, _map), do: false

  defp check(<<char, rem_chars::binary>>, map) when char in ?a..?z do
    check(rem_chars, Map.delete(map, char))
  end

  defp check(<<char, rem_chars::binary>>, map) when char in ?A..?Z do
    check(rem_chars, Map.delete(map, char + 32))
  end

  defp check(<<_char, rem_chars::binary>>, map) do
    check(rem_chars, map)
  end
end

defmodule Pangram.V5 do
  @alphabet_length 26

  @spec pangram?(String.t()) :: boolean
  def pangram?(sentence), do: check(sentence, MapSet.new())

  defp check(<<>>, mapset), do: MapSet.size(mapset) == @alphabet_length

  defp check(<<char, rest::binary>>, mapset) do
    MapSet.size(mapset) == @alphabet_length or
      check(rest, put(mapset, char))
  end

  @compile {:inline, put: 2}
  defp put(mapset, char) when char in ?A..?Z, do: MapSet.put(mapset, char + 32)
  defp put(mapset, char) when char in ?a..?z, do: MapSet.put(mapset, char)
  defp put(mapset, _char), do: mapset
end

runner = Runner.new(10000)

inputs = %{
  "the quick brown fox jumps over the lazy DOG" => ["the quick brown fox jumps over the lazy DOG"],
}

Benchee.run(
%{
  "bitstring" => fn input -> Runner.run(runner, Pangram, :pangram?, input) end,
  "String.downcase + MapSet.delete" => fn input -> Runner.run(runner, Pangram.V2, :pangram?, input) end,
  "MapSet.delete" => fn input -> Runner.run(runner, Pangram.V2.V1, :pangram?, input) end,
  "String.downcase + Map.delete" => fn input -> Runner.run(runner, Pangram.V3, :pangram?, input) end,
  "Map.delete" => fn input -> Runner.run(runner, Pangram.V4, :pangram?, input) end,
  "MapSet.put" => fn input -> Runner.run(runner, Pangram.V5, :pangram?, input) end,
  },
  inputs: inputs,
  time: 3,
  memory_time: 2
  )
