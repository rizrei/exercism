defmodule Solution do
  @spec two_sum(numbers :: [integer], target :: integer) :: [integer]
  def two_sum(numbers, target) do
    numbers_tuple = List.to_tuple(numbers)
    search(numbers_tuple, target, 0, tuple_size(numbers_tuple) - 1)
  end

  defp search(numbers, target, left, right) do
    case elem(numbers, left) + elem(numbers, right) do
      sum when sum < target -> search(numbers, target, left + 1, right)
      sum when sum > target -> search(numbers, target, left, right - 1)
      _ -> [left + 1, right + 1]
    end
  end
end
