defmodule Anagram do
  @moduledoc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """

  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates) do
    base_charlist = to_lower_charlist(base)

    Enum.filter(candidates, &anagrams?(base_charlist, to_lower_charlist(&1)))
  end

  defp to_lower_charlist(word), do: word |> String.downcase() |> String.to_charlist()

  defp anagrams?(base, candidate) do
    candidate != base and length(candidate) == length(base) and candidate -- base == []
  end
end
