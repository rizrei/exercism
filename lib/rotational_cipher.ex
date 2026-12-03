defmodule RotationalCipher do
  @moduledoc """
  Given a plaintext and amount to shift by, return a rotated string.

  ## Example:
      iex> RotationalCipher.rotate("Attack at dawn", 13)
      "Nggnpx ng qnja"
  """
  @alphabet_size 26

  @spec rotate(text :: String.t(), shift :: integer()) :: String.t()
  def rotate(text, shift), do: for(<<char <- text>>, into: "", do: <<encode(char, shift)>>)

  defp encode(c, shift) when c in ?A..?Z, do: rem(c - ?A + shift, @alphabet_size) + ?A
  defp encode(c, shift) when c in ?a..?z, do: rem(c - ?a + shift, @alphabet_size) + ?a
  defp encode(c, _), do: c
end
