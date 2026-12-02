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

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "BinarySearch with case" => fn input -> test_fun.(BinarySearch, :search, input) end,
    "TechKneeCal" => fn input -> test_fun.(BinarySearch.V2, :search, input) end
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
