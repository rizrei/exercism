defmodule Anagram do
  @moduledoc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """

  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates) do
    base = String.downcase(base)
    base_charlist = String.to_charlist(base)

    Enum.filter(candidates, fn candidate ->
      candidate = String.downcase(candidate)
      candidate_charlist = String.to_charlist(candidate)
      candidate != base and anagram?(candidate_charlist, base_charlist)
    end)
  end

  defp anagram?(chars1, chars2), do: length(chars1) == length(chars2) and chars1 -- chars2 == []
end
