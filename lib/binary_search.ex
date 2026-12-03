defmodule BinarySearch do
  @moduledoc """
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

  @spec search(tuple(), non_neg_integer()) :: {:ok, non_neg_integer()} | :not_found
  def search(numbers, key), do: do_search(numbers, key, 0, tuple_size(numbers) - 1)

  defp do_search(_numbers, _key, low, high) when low > high, do: :not_found

  defp do_search(numbers, key, low, high) do
    mid = div(low + high, 2)

    case elem(numbers, mid) do
      value when value < key -> do_search(numbers, key, mid + 1, high)
      value when value > key -> do_search(numbers, key, low, mid - 1)
      _equal -> {:ok, mid}
    end
  end
end
