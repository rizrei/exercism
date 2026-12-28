defmodule ETL.V2 do
  @moduledoc """
  Transforms an old Scrabble score system to a new one.

  ## Examples
      iex> ETL.transform(%{1 => ["A", "E"], 2 => ["D", "G"]})
      %{"a" => 1, "d" => 2, "e" => 1, "g" => 2}
  """
  @type old_score() :: %{non_neg_integer() => list(String.t())}
  @type new_score() :: %{String.t() => non_neg_integer()}

  @spec transform(old_score()) :: new_score()
  def transform(input) do
    for {score, letters} <- input, letter <- letters, into: %{} do
      {String.downcase(letter), score}
    end
  end
end

    input = %{
      1 => ~W(A E I O U L N R S T),
      2 => ~W(D G),
      3 => ~W(B C M P),
      4 => ~W(F H V W Y),
      5 => ~W(K),
      8 => ~W(J X),
      10 => ~W(Q Z)
    }

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

Benchee.run(
  %{
    "for into: %{} + Bitwise" => fn input -> test_fun.(ETL, :transform, input) end,
    "for into: %{} + String.downcase" => fn input -> test_fun.(ETL.V2, :transform, input) end
  },
  inputs: %{
    "26 letters" => [input]
  },
  warmup: 2,
  time: 5,
  memory_time: 2,
  reduction_time: 2
)
