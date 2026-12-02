defmodule Diamond do
  @doc """
  Given a letter, it prints a diamond starting with 'A',
  with the supplied letter at the widest point.
  """

  @spec build_shape(char()) :: String.t()
  def build_shape(letter) do
    max_row_index = letter - ?A
    row_indexes = Range.new(max_row_index - 1, 0, -1)

    for i <- row_indexes, reduce: row(max_row_index, max_row_index) do
      acc ->
        row = row(i, max_row_index)
        row <> acc <> row
    end
  end

  defp row(0, last) do
    outer = String.duplicate(" ", last)
    outer <> <<?A>> <> outer <> "\n"
  end

  defp row(i, last) do
    letter = <<?A + i>>
    outer = String.duplicate(" ", last - i)
    inner = String.duplicate(" ", i * 2 - 1)
    outer <> letter <> inner <> letter <> outer <> "\n"
  end
end
