defmodule Strain do
  @moduledoc """
  Strain
  """

  @doc """
  Given a `list` of items and a function `fun`, return the list of items where
  `fun` returns true.

  Do not use `Enum.filter`.
  """

  @spec keep([any()], (any() -> boolean())) :: [any()]
  def keep(list, fun), do: filter(list, fun)

  @doc """
  Given a `list` of items and a function `fun`, return the list of items where
  `fun` returns false.

  Do not use `Enum.reject`.
  """
  @spec discard([any()], (any() -> boolean())) :: list(any)
  def discard(list, fun), do: filter(list, &(not fun.(&1)))

  defp filter(_lisr, _fun, acc \\ [])
  defp filter([], _, acc), do: Enum.reverse(acc)

  defp filter([h | t], fun, acc) do
    acc = if fun.(h), do: [h | acc], else: acc
    filter(t, fun, acc)
  end
end
