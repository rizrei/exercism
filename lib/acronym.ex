defmodule Acronym do
  @moduledoc """
  Generate an acronym from a string.
  "This is a string" => "TIAS"
  """

  @separators ~c" -_"

  @spec abbreviate(String.t()) :: String.t()
  def abbreviate(string), do: abbreviate(string, [])

  defp abbreviate("", acc), do: acc |> Enum.reverse() |> List.to_string()
  defp abbreviate(<<h, t::binary>>, []) when h in ?A..?Z, do: abbreviate(t, [h])
  defp abbreviate(<<h, t::binary>>, []) when h in ?a..?z, do: abbreviate(t, [h - 32])

  defp abbreviate(<<s, c, t::binary>>, acc) when s in @separators and c in ?A..?Z,
    do: abbreviate(t, [c | acc])

  defp abbreviate(<<s, c, t::binary>>, acc) when s in @separators and c in ?a..?z,
    do: abbreviate(t, [c - 32 | acc])

  defp abbreviate(<<_, t::binary>>, acc), do: abbreviate(t, acc)
end
