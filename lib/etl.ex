defmodule ETL do
  @moduledoc """
  Transforms an old Scrabble score system to a new one.

  ## Examples
      iex> ETL.transform(%{1 => ["A", "E"], 2 => ["D", "G"]})
      %{"a" => 1, "d" => 2, "e" => 1, "g" => 2}
  """

  import Bitwise, only: [|||: 2]

  defguardp is_latin(char) when char in ?a..?z or char in ?A..?Z

  @type old_score() :: %{non_neg_integer() => list(String.t())}
  @type new_score() :: %{String.t() => non_neg_integer()}

  @shift ?a - ?A

  @spec transform(old_score()) :: new_score()
  def transform(input) do
    for {value, letters} <- input,
        <<char>> when is_latin(char) <- letters,
        key = <<char ||| @shift>>,
        into: %{} do
      {key, value}
    end
  end
end
