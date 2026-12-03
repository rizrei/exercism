defmodule BinarySearch.V2 do
  @doc """
    Searches for a key in the tuple using the binary search algorithm.
    It returns :not_found if the key is not in the tuple.
    Otherwise returns {:ok, index}.

    ## Examples

      iex> BinarySearch.search({}, 2)
      :not_found

      iex> BinarySearch.search({1, 3, 5}, 2)
      :not_found

      iex> BinarySearch.search({1, 3, 5}, 5)
      {:ok, 2}

  """

  @spec search(tuple, integer) :: {:ok, integer} | :not_found
  def search(numbers, key),
    do: do_search(numbers, key, 0, tuple_size(numbers) - 1)

  defp do_search(_numbers, _key, low, high) when low > high, do: :not_found
  defp do_search(numbers, key, low, high)  do
            mid = low + div(high - low, 2)
        middle_value = elem(numbers, mid)
        probe(numbers, key, low, high, mid, middle_value)
  end

  defp probe(_numbers, key, _low, _high, mid, key), do: {:ok, mid}
  defp probe(numbers, key, low, _high, mid, middle_value) when middle_value > key,
    do: do_search(numbers, key, low, mid - 1)
  defp probe(numbers, key, _low, high, mid, middle_value) when middle_value < key,
    do: do_search(numbers, key, mid + 1, high)
end

defmodule BinarySearch.V3 do
  @doc """
  Searches for a key in the tuple using the binary search algorithm.
  It returns :not_found if the key is not in the tuple.
  Otherwise returns {:ok, index}.

  ## Examples

      iex> BinarySearch.search({}, 2)
      :not_found

      iex> BinarySearch.search({1, 3, 5}, 2)
      :not_found

      iex> BinarySearch.search({1, 3, 5}, 5)
      {:ok, 2}

  """

  @spec search(tuple, integer) :: {:ok, non_neg_integer} | :not_found
  def search(numbers, key), do: do_search(numbers, key, 0, tuple_size(numbers) - 1)

  defp do_search(_numbers, _key, low, high) when low > high, do: :not_found
  defp do_search(numbers, key, low, high), do: match_or_halve(numbers, key, low, high, div(low + high, 2))

  defp match_or_halve(numbers, key, _low, _high, mid) when elem(numbers, mid) == key, do: {:ok, mid}
  defp match_or_halve(numbers, key, low, _high, mid) when elem(numbers, mid) > key, do: do_search(numbers, key, low, mid - 1)
  defp match_or_halve(numbers, key, _low, high, mid), do: do_search(numbers, key, mid + 1, high)
end


test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "BinarySearch with case" => fn input -> test_fun.(BinarySearch, :search, input) end,
    "iter 1" => fn input -> test_fun.(BinarySearch.V2, :search, input) end,
    "iter 2" => fn input -> test_fun.(BinarySearch.V3, :search, input) end,
}

numbers = List.to_tuple(Enum.map(0..999_999, &(&1 * 2)))

inputs = %{
  "first"    => [numbers, 0],
  "middle"   => [numbers, 1_000_000],
  "last"     => [numbers, 1_999_998],
  "miss gap" => [numbers, 1_000_001],
  "miss low" => [numbers, -1]
}

Benchee.run(
  tests,
  warmup: 2,
  time: 2,
  memory_time: 2,
  inputs: inputs
)
