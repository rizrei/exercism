test_fun = fn m, f, args -> Enum.each(1..100, fn _ -> apply(m, f, args) end) end

tests = %{
    "Strain tail call recursion" => fn input -> test_fun.(Strain, :keep, input) end,
    "Strain recursion" => fn input -> test_fun.(Strain.V2, :keep, input) end
}

is_even? = fn x -> rem(x, 2) == 0 end
is_

inputs = %{
  "1..10" => [Enum.to_list(1..10), is_even?],
  "1..100" => [Enum.to_list(1..100), is_even?],
  "1..10_000" => [Enum.to_list(1..10_000), is_even?],
  "1..1_000_000" => [Enum.to_list(1..1_000_000), is_even?]
}


defmodule Strain.V2 do
  @doc """
  Given a `list` of items and a function `fun`, return the list of items where
  `fun` returns true.

  Do not use `Enum.filter`.
  """
  @spec keep(list :: list(any), fun :: (any -> boolean)) :: list(any)
  def keep([], _fun), do: []

  def keep([num | rest], fun) do
    if fun.(num) do
      [num | keep(rest, fun)]
    else
      keep(rest, fun)
    end
  end

  @doc """
  Given a `list` of items and a function `fun`, return the list of items where
  `fun` returns false.

  Do not use `Enum.reject`.
  """
  @spec discard(list :: list(any), fun :: (any -> boolean)) :: list(any)
  def discard(list, fun), do: keep(list, fn item -> not fun.(item) end)
end

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
