defmodule SumOfMultiples.V3 do
  @moduledoc """
  Adds up all numbers from 1 to a given end number that are multiples of the factors provided.
  """

  @spec to(non_neg_integer(), [non_neg_integer()]) :: non_neg_integer()
  def to(limit, factors) do
    for f <- factors, f > 0, v <- f..(limit - 1)//f, reduce: {0, MapSet.new()} do
      {acc, set} ->
        if MapSet.member?(set, v) do
          {acc, set}
        else
          {acc + v, MapSet.put(set, v)}
        end
    end
    |> then(&elem(&1, 0))
  end
end

defmodule SumOfMultiples.V2 do
  @moduledoc """
  Adds up all numbers from 1 to a given end number that are multiples of the factors provided.
  """

  @spec to(non_neg_integer(), [non_neg_integer()]) :: non_neg_integer()
  def to(limit, factors) when limit > 1 do
    Enum.sum(for f <- factors, f > 0, v <- f..(limit - 1)//f, uniq: true, do: v)
  end
end

defmodule SumOfMultiples.V0 do
  @moduledoc """
  Adds up all numbers from 1 to a given end number that are multiples of the factors provided.
  """
  @spec to(non_neg_integer(), [non_neg_integer()]) :: non_neg_integer()
  def to(limit, factors) do
    factors = Enum.filter(factors, &(&1 != 0))
    for x <- Range.new(1, limit - 1),
        Enum.any?(factors, &(rem(x, &1) == 0)),
        reduce: 0 do
      acc -> x + acc
    end
  end
end


# test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end
test_fun = fn m, f, args -> apply(m, f, args) end

Benchee.run(
  %{
    "SumOfMultiples " => fn input -> test_fun.(SumOfMultiples, :to, input) end,
    "range by limit" => fn input -> test_fun.(SumOfMultiples.V0, :to, input) end,
    "for + Enum.sum" => fn input -> test_fun.(SumOfMultiples.V2, :to, input) end,
    "for with MapSet" => fn input -> test_fun.(SumOfMultiples.V3, :to, input) end,
  },
  time: 2,
  memory_time: 2,
  inputs: %{
    "case 1" => [1_000_000, [2, 3, 5, 7, 11]],
    # "case 2" => [1_000_000_000_000, [2, 3, 5, 7, 11]],
    # "case 3" => [1_000_000_000_000_000_000, [2, 3, 5, 7, 11]],
    # "case 4" => [1_000_000_000_000_000_000, [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]],
  }
)
