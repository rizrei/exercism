defmodule Isogram do
  @moduledoc """
  Isogram detection for ASCII letters.
  """

  import Bitwise

  defguardp is_latin(char) when char in ?a..?z or char in ?A..?Z

  @shift ?a - ?A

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
    bit = 1 <<< ((char ||| @shift) - ?a)

    clear_bit?(mask, bit) and do_isogram?(rest, mask ||| bit)
  end

  defp do_isogram?(<<_, rest::binary>>, mask), do: do_isogram?(rest, mask)

  @compile {:inline, clear_bit?: 2}
  defp clear_bit?(mask, bit), do: (mask &&& bit) == 0
end
