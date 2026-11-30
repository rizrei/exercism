defmodule GameOfLife.V2 do
  @spec tick(matrix :: list(list(0 | 1))) :: list(list(0 | 1))
  def tick([]), do: []

  def tick([first | _] = matrix),
    do:
      matrix
      |> pad(length(first))
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.map(&next_row/1)

  defp pad(matrix, width),
    do:
      matrix
      |> Enum.map(&frame(&1, 0))
      |> frame(List.duplicate(0, width + 2))

  defp frame(list, edge), do: [edge | list] ++ [edge]

  defp next_row(three_rows),
    do:
      three_rows
      |> Enum.zip()
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.map(&next_cell/1)

  defp next_cell([{a1, r1, b1}, {a2, cell, b2}, {a3, r3, b3}]),
    do: next(cell, a1 + a2 + a3 + r1 + r3 + b1 + b2 + b3)

  defp next(1, 2), do: 1
  defp next(_cell, 3), do: 1
  defp next(_cell, _alive_neighbors_count), do: 0
end

defmodule GameOfLife.V3 do
  @spec tick(matrix :: list(list(0 | 1))) :: list(list(0 | 1))
  def tick([]), do: []

  def tick([first | _] = matrix) do
    dead_row = List.duplicate(0, length(first))

    [dead_row | matrix]
    |> Enum.concat([dead_row])
    |> Enum.map(&([0 | &1] ++ [0]))
    |> Enum.chunk_every(3, 1, :discard)
    |> Enum.map(&next_3row/1)
  end

  defp next_3row([[a1, a2, a3], [r1, cell, r3], [b1, b2, b3]]) do
    [next(cell, a1 + a2 + a3 + r1 + r3 + b1 + b2 + b3)]
  end

  defp next_3row([
         [a1 | [a2, a3 | _] = above],
         [r1 | [cell, r3 | _] = row],
         [b1 | [b2, b3 | _] = below]
       ]) do
    [next(cell, a1 + a2 + a3 + r1 + r3 + b1 + b2 + b3) | next_3row([above, row, below])]
  end

  defp next(1, 2), do: 1
  defp next(_cell, 3), do: 1
  defp next(_cell, _alive_neighbors_count), do: 0
end

defmodule GameOfLife.V4 do
  @doc """
  Apply the rules of Conway's Game of Life to a grid of cells
  """

  @type matrix() :: [[0 | 1]]
  @type cell() :: {non_neg_integer(), non_neg_integer()}

  @offsets for dr <- -1..1, dc <- -1..1, {dr, dc} != {0, 0}, do: {dr, dc}

  @spec tick(matrix()) :: matrix()
  def tick(matrix) do
    alive_cells = alive_cells(matrix)

    for {row, x} <- Enum.with_index(matrix) do
      for {value, y} <- Enum.with_index(row) do
        case {value, alive_neighbours_count({x, y}, alive_cells)} do
          {1, 3} -> 1
          {_, 3} -> 1
          _ -> 0
        end
      end
    end
  end

  defp alive_cells(matrix) do
    for {row, r} <- Enum.with_index(matrix),
        {1, c} <- Enum.with_index(row),
        into: MapSet.new() do
      {r, c}
    end
  end

  defp alive_neighbours_count({r, c}, alive_cells) do
    Enum.count(@offsets, fn {dr, dc} -> MapSet.member?(alive_cells, {r + dr, c + dc}) end)
  end
end

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "GameOfLife" => fn input -> test_fun.(GameOfLife, :tick, input) end,
    "TechKneeCal origin" => fn input -> test_fun.(GameOfLife.V2, :tick, input) end,
    "next_3row" => fn input -> test_fun.(GameOfLife.V3, :tick, input) end,
    "mapset" => fn input -> test_fun.(GameOfLife.V4, :tick, input) end,
}

inputs = %{
  "case1" => [[
      [1, 1, 0, 1, 1, 0, 0, 0],
      [1, 0, 1, 1, 0, 0, 0, 0],
      [1, 1, 1, 0, 0, 1, 1, 1],
      [0, 0, 0, 0, 0, 1, 1, 0],
      [1, 0, 0, 0, 1, 1, 0, 0],
      [1, 1, 0, 0, 0, 1, 1, 1],
      [0, 0, 1, 0, 1, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 1, 1]
    ]]
}

Benchee.run(tests,
  inputs: inputs,
  warmup: 2,
  time: 5,
  memory_time: 1,
  formatters: [Benchee.Formatters.Console]
)
