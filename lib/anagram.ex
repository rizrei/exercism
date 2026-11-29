defmodule Anagram do
  @moduledoc """
  Returns all candidates that are anagrams of, but not equal to, 'base'.
  """

  @spec match(String.t(), [String.t()]) :: [String.t()]
  def match(base, candidates) do
    base = String.downcase(base)
    key = sorted(base)

    Enum.filter(candidates, fn candidate ->
      down = String.downcase(candidate)
      down != base and sorted(down) == key
    end)
  end

  defp sorted(string), do: string |> String.to_charlist() |> Enum.sort()
end
