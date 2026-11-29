defmodule Knapsack do
  @moduledoc """
  Return the maximum value that a knapsack can carry.
  """
  @opaque item :: %{value: integer(), weight: integer()}

  @spec maximum_value(items :: [item()], max_weight :: integer()) :: integer()
  def maximum_value([], _), do: 0
  def maximum_value(_, 0), do: 0

  def maximum_value([item | items], max_weight) when item.weight > max_weight do
    maximum_value(items, max_weight)
  end

  def maximum_value([item | items], max_weight) do
    items
    |> maximum_value(max_weight)
    |> max(item.value + maximum_value(items, max_weight - item.weight))
  end
end
