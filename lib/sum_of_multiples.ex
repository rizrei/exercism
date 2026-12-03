defmodule SumOfMultiples do
  @moduledoc """
  Adds up all numbers from 1 to a given end number that are multiples of the factors provided.
  """

  @spec to(non_neg_integer(), [non_neg_integer()]) :: non_neg_integer()
  def to(limit, factors) when limit > 1 do
    factors
    |> normalize()
    |> inclusion_exclusion(1, 1, limit - 1)
  end

  def to(_limit, _factors), do: 0

  defp normalize(factors), do: for(f <- factors, f > 0, uniq: true, do: f)

  defp inclusion_exclusion([], _lcm, _sign, _max), do: 0

  defp inclusion_exclusion([f | rest], lcm, sign, max) do
    new_lcm = lcm(lcm, f)

    with_f =
      if new_lcm <= max do
        sign * series(new_lcm, max) + inclusion_exclusion(rest, new_lcm, -sign, max)
      else
        0
      end

    with_f + inclusion_exclusion(rest, lcm, sign, max)
  end

  defp series(d, max) do
    m = div(max, d)
    div(d * m * (m + 1), 2)
  end

  defp lcm(a, b), do: div(a * b, Integer.gcd(a, b))
end
