defmodule Spiral do
  @moduledoc """
  Given the dimension, return a square matrix of numbers in clockwise spiral order.
  """
  @spec matrix(dimension :: non_neg_integer) :: list(list(pos_integer))
  def matrix(0), do: []

  def matrix(n) when n > 0 do
    for i <- 0..(n - 1), do: for(j <- 0..(n - 1), do: cell(i, j, n))
  end

  defp cell(i, j, n) do
    k = min(min(i, j), min(n - 1 - i, n - 1 - j))
    s = n - 2 * k
    base = 4 * k * (n - k)
    i = i - k
    j = j - k

    cond do
      i == 0 -> base + j + 1
      j == s - 1 -> base + s + i
      i == s - 1 -> base + 3 * (s - 1) + 1 - j
      true -> base + 4 * (s - 1) + 1 - i
    end
  end
end
