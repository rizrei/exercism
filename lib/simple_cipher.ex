defmodule SimpleCipher do
  @moduledoc """
  A simple substitution cipher that uses a key to encode and decode text.
  """

  @spec encode(String.t(), String.t()) :: String.t()
  def encode(text, key), do: cipher(text, key, +1)

  @spec decode(String.t(), String.t()) :: String.t()
  def decode(text, key), do: cipher(text, key, -1)

  defp cipher(text, key, dir), do: cipher(text, key, key, dir, "")
  defp cipher("", _, _, _, acc), do: acc
  defp cipher(text, "", key, dir, acc), do: cipher(text, key, key, dir, acc)

  defp cipher(<<c, t_text::binary>>, <<k, t_key::binary>>, key, dir, acc) do
    cipher(t_text, t_key, key, dir, <<acc::binary, shift(c, k, dir)>>)
  end

  defp shift(c, k, dir), do: rem(c - ?a + dir * (k - ?a) + 26, 26) + ?a

  @spec generate_key(non_neg_integer()) :: String.t()
  def generate_key(length) do
    for _ <- 1..length//1, into: "", do: <<Enum.random(?a..?z)>>
  end
end
