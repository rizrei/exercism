defmodule FlowerField do
  @spec annotate([String.t()]) :: [String.t()]
  def annotate([]), do: []

  def annotate([first | _] = board) do
    blank = :binary.copy(" ", byte_size(first))
    rows(blank, board, blank)
  end

  defp rows(_up, [], _blank), do: []

  defp rows(up, [row | rest], blank) do
    down =
      case rest do
        [next | _] -> next
        [] -> blank
      end

    [line(up, row, down) | rows(row, rest, blank)]
  end

  defp line("", "", ""), do: ""

  defp line(<<u, up::binary>>, <<cell, row::binary>>, <<d, down::binary>>),
    do: scan(up, row, down, 0, flower(u) + flower(cell) + flower(d), cell, <<>>)

  # left и mid: число цветов в столбце слева и в текущем (по трём строкам)
  defp scan(<<u, up::binary>>, <<next, row::binary>>, <<d, down::binary>>, left, mid, cell, acc) do
    right = flower(u) + flower(next) + flower(d)
    scan(up, row, down, mid, right, next, put(acc, cell, left + mid + right))
  end

  defp scan("", "", "", left, mid, cell, acc), do: put(acc, cell, left + mid)

  defp flower(?*), do: 1
  defp flower(_), do: 0

  defp put(acc, ?*, _), do: <<acc::binary, ?*>>
  defp put(acc, ?\s, 0), do: <<acc::binary, ?\s>>
  defp put(acc, ?\s, n), do: <<acc::binary, ?0 + n>>
end
