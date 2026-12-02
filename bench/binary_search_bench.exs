defmodule BinarySearch.V2 do

  def search(numbers, target) when is_tuple(numbers), do: search(numbers, target, 0, tuple_size(numbers) - 1)

  defp search(_numbers, _target, lo, hi) when lo > hi, do: :not_found
  defp search(numbers, target, lo, hi), do: check_mid(numbers, target, lo, hi, div(lo + hi, 2))

  defp check_mid(numbers, target, lo, hi, mid), do: narrow(compare(target, elem(numbers, mid)), numbers, target, lo, hi, mid)

  defp narrow(:eq, _numbers, _target, _lo, _hi, mid), do: {:ok, mid}
  defp narrow(:gt, numbers, target, _lo, hi, mid), do: search(numbers, target, mid + 1, hi)
  defp narrow(:lt, numbers, target, lo, _hi, mid), do: search(numbers, target, lo, mid - 1)

  defp compare(a, b) when a == b, do: :eq
  defp compare(a, b) when a > b, do: :gt
  defp compare(_a, _b), do: :lt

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

  @spec search(tuple, integer) :: {:ok, integer} | :not_found
  def search(numbers, key),
    do:
      with(
        first_index = 0,
        last_index = tuple_size(numbers) - 1,
        do: do_search(numbers, key, first_index, last_index)
      )

  defp do_search(_numbers, _key, low, high) when low > high, do: :not_found
  defp do_search(numbers, key, low, high),
    do:
      with(
        mid = low + div(high - low, 2),
        middle_value = elem(numbers, mid),
        do: probe(numbers, key, low, high, mid, middle_value)
      )

  defp probe(_numbers, key, _low, _high, mid, key), do: {:ok, mid}
  defp probe(numbers, key, low, _high, mid, middle_value) when middle_value > key,
    do: do_search(numbers, key, low, mid - 1)
  defp probe(numbers, key, _low, high, mid, middle_value) when middle_value < key,
    do: do_search(numbers, key, mid + 1, high)
end

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "BinarySearch with case" => fn input -> test_fun.(BinarySearch, :search, input) end,
    "TechKneeCal" => fn input -> test_fun.(BinarySearch.V2, :search, input) end,
    "V3" => fn input -> test_fun.(BinarySearch.V3, :search, input) end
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
