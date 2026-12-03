defmodule Acronym do
  @separators ~c" -_"

  @doc """
  Generate an acronym from a string.

  ## Examples
      iex> Acronym.abbreviate("This is a string")
      iex> "TIAS"
  """

  @spec abbreviate(String.t()) :: String.t()
  def abbreviate(string), do: abbreviate(string, true, "")

  defp abbreviate("", _, acc), do: acc

  defp abbreviate(<<char, rest::binary>>, _, acc) when char in @separators,
    do: abbreviate(rest, true, acc)

  defp abbreviate(<<char, rest::binary>>, true, acc) when char in ?A..?Z,
    do: abbreviate(rest, false, <<acc::binary, char>>)

  defp abbreviate(<<char, rest::binary>>, true, acc) when char in ?a..?z,
    do: abbreviate(rest, false, <<acc::binary, char - 32>>)

  defp abbreviate(<<_, rest::binary>>, collect?, acc), do: abbreviate(rest, collect?, acc)
end
