defmodule EliudsEggs do
  @moduledoc """
  Given the number, count the number of eggs.
  """
  @spec egg_count(integer()) :: non_neg_integer()
  def egg_count(number), do: do_egg_count(number, 0)

  defp do_egg_count(0, acc), do: acc
  defp do_egg_count(number, acc), do: do_egg_count(div(number, 2), acc + rem(number, 2))
end
