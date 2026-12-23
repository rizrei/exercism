defmodule Pangram do
  import Bitwise, only: [|||: 2, <<<: 2]

  @alphabet_mask (1 <<< 26) - 1

  @doc """
  Determines if a word or sentence is a pangram.
  A pangram is a sentence using every letter of the alphabet at least once.

  Returns a boolean.

  ## Examples

      iex> Pangram.pangram?("the quick brown fox jumps over the lazy dog")
      true

  """
  @spec pangram?(String.t()) :: boolean()
  def pangram?(sentence), do: do_pangram?(sentence, 0)

  @spec do_pangram?(sentence :: String.t(), bitmask :: non_neg_integer()) :: boolean()
  defp do_pangram?(_, @alphabet_mask), do: true
  defp do_pangram?("", _), do: false
  defp do_pangram?(<<c, r::binary>>, m) when c in ?a..?z, do: do_pangram?(r, m ||| 1 <<< (c - ?a))
  defp do_pangram?(<<c, r::binary>>, m) when c in ?A..?Z, do: do_pangram?(r, m ||| 1 <<< (c - ?A))
  defp do_pangram?(<<_, r::binary>>, m), do: do_pangram?(r, m)
end
