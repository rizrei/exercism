defmodule PigLatin do
  @doc """
  Given a `phrase`, translate it a word at a time to Pig Latin.
  """

  @vowels ~c"aeiou"

  @spec translate(phrase :: String.t()) :: String.t()
  def translate(phrase), do: phrase |> String.split() |> Enum.map_join(" ", &pigify/1)

  defp pigify(<<c, _::binary>> = word) when c in @vowels, do: word <> "ay"
  defp pigify(<<?x, c, _::binary>> = word) when c not in @vowels, do: word <> "ay"
  defp pigify(<<?y, c, _::binary>> = word) when c not in @vowels, do: word <> "ay"
  defp pigify(<<?q, ?u, t::binary>>), do: pigify(t <> "qu")
  defp pigify(<<h, t::binary>>), do: pigify(t <> <<h>>)
end
