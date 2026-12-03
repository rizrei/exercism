defmodule Scrabble do
  @moduledoc """
  Calculate the scrabble score for the word.
  """

  @score %{
    ~c(AEIOULNRST) => 1,
    ~c(DG) => 2,
    ~c(BCMP) => 3,
    ~c(FHVWY) => 4,
    ~c(K) => 5,
    ~c(JX) => 8,
    ~c(QZ) => 10
  }

  @spec score(String.t()) :: non_neg_integer()
  def score(word), do: do_score(word, 0)

  defp do_score(<<>>, acc), do: acc
  defp do_score(<<c, rest::binary>>, acc), do: do_score(rest, acc + letter_score(c))

  for {letters, value} <- @score, letter <- letters do
    defp letter_score(unquote(letter)), do: unquote(value)
    defp letter_score(unquote(letter + 32)), do: unquote(value)
  end

  defp letter_score(_), do: 0
end
