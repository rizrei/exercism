defmodule Isogram do
  @moduledoc """
  Isogram detection for ASCII letters.
  """

  import Bitwise

  defguardp is_latin(char) when char in ?a..?z or char in ?A..?Z

  @doc """
  Returns `true` if no ASCII letter occurs more than once (case-insensitive).
  All other characters are ignored.

      iex> Isogram.isogram?("six-year-old")
      true

      iex> Isogram.isogram?("Alpha")
      false
  """
  @spec isogram?(String.t()) :: boolean()
  def isogram?(sentence), do: do_isogram?(sentence, 0)

  defp do_isogram?(<<>>, _mask), do: true

  defp do_isogram?(<<char, rest::binary>>, mask) when is_latin(char) do
    bit = 1 <<< ((char ||| 32) - ?a)

    (mask &&& bit) == 0 and do_isogram?(rest, mask ||| bit)
  end

  defp do_isogram?(<<_, rest::binary>>, mask), do: do_isogram?(rest, mask)
end
