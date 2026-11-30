defmodule GameOfLife do
  @moduledoc """
  Conway's Game of Life on a finite grid. Cells outside the grid are dead.
  Input is a rectangular matrix of 0 (dead) and 1 (alive).
  """

  @type matrix :: [[0 | 1]]

  @spec tick(matrix()) :: matrix()
  def tick([]), do: []

  def tick([first_row | _] = matrix) do
    dead_row = List.duplicate(0, length(first_row))

    [dead_row | matrix]
    |> Enum.concat([dead_row])
    |> Enum.chunk_every(3, 1, :discard)
    |> Enum.map(&next_3row/1)
  end

  defp next_3row([[a | above], [r | row], [b | below]]) do
    next_3row([above, row, below], 0, a + r + b, r)
  end

  defp next_3row([[], [], []], left_sum, own_sum, cell) do
    [next_state(cell, left_sum + own_sum - cell)]
  end

  defp next_3row([[a | above], [r | row], [b | below]], left_sum, own_sum, cell) do
    right_sum = a + r + b
    alive_neighbors_count = left_sum + own_sum - cell + right_sum

    [
      next_state(cell, alive_neighbors_count)
      | next_3row([above, row, below], own_sum, right_sum, r)
    ]
  end

  defp next_state(_cell, 3), do: 1
  defp next_state(1, 2), do: 1
  defp next_state(_cell, _alive_neighbors_count), do: 0
end
