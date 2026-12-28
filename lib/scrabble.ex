defmodule Scrabble do
  @moduledoc """
  Calculate the scrabble score for the word.
  """

  @score [
    {~c(AEIOULNRST), 1},
    {~c(DG), 2},
    {~c(BCMP), 3},
    {~c(FHVWY), 4},
    {~c(K), 5},
    {~c(JX), 8},
    {~c(QZ), 10}
  ]

  @spec score(String.t()) :: non_neg_integer()
  def score(word), do: do_score(word, 0)

  defp do_score("", acc), do: acc

  for {letters, value} <- @score, up <- letters, low = up + 32 do
    defp do_score(<<unquote(up), rest::binary>>, acc), do: do_score(rest, acc + unquote(value))
    defp do_score(<<unquote(low), rest::binary>>, acc), do: do_score(rest, acc + unquote(value))
  end

  defp do_score(<<_, rest::binary>>, acc), do: do_score(rest, acc)
end
