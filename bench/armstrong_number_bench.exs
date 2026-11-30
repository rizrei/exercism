defmodule ArmstrongNumber.V2 do
  @moduledoc """
  Provides a way to validate whether or not a number is an Armstrong number
  """
  @spec valid?(integer) :: boolean
  def valid?(number) when is_integer(number) and number >= 0,
    do: equal?(number, armstrong_sum(extract_digits(number, []), count_digits(number, 0), 0))
  defp count_digits(remaining, digit_count) when remaining < 10, do: digit_count + 1
  defp count_digits(remaining, digit_count), do: count_digits(div(remaining, 10), digit_count + 1)
  defp extract_digits(remaining, collected_digits) when remaining < 10,
    do: [remaining | collected_digits]
  defp extract_digits(remaining, collected_digits),
    do: extract_digits(div(remaining, 10), [rem(remaining, 10) | collected_digits])
  defp armstrong_sum([], _digit_count, running_sum), do: running_sum
  defp armstrong_sum([digit | other_digits], digit_count, running_sum),
    do: armstrong_sum(other_digits, digit_count, running_sum + digit ** digit_count)
  defp equal?(same_value, same_value), do: true
  defp equal?(_left_value, _right_value), do: false
end


defmodule ArmstrongNumber.V3 do
  @moduledoc """
  Provides a way to validate whether or not a number is an Armstrong number
  """
  @spec valid?(integer) :: boolean
  def valid?(number) do
    number == number |> digits() |> armstrong_sum(digits_count(number))
  end

  defp digits_count(number, _acc \\ 0)
  defp digits_count(number, acc) when number < 10, do: acc + 1
  defp digits_count(number, acc), do: digits_count(div(number, 10), acc + 1)

  defp digits(number, _acc \\ [])
  defp digits(number, acc) when number < 10, do: [number | acc]
  defp digits(number, acc), do: digits(div(number, 10), [rem(number, 10) | acc])

  defp armstrong_sum(_digit, _digit_count, _acc \\ 0)
  defp armstrong_sum([], _, acc), do: acc

  defp armstrong_sum([h | t], digits_count, acc) do
    armstrong_sum(t, digits_count, acc + h ** digits_count)
  end
end

test_fun = fn m, f, args -> Enum.each(1..10_000, fn _ -> apply(m, f, args) end) end

tests = %{
    "enum" => fn input -> test_fun.(ArmstrongNumber, :valid?, input) end,
    "origin" => fn input -> test_fun.(ArmstrongNumber.V2, :valid?, input) end,
    "recursion" => fn input -> test_fun.(ArmstrongNumber.V3, :valid?, input) end
}

inputs = %{
  "case1" => [186_709_961_001_538_790_100_634_132_976_990],
  "case2" => [186_709_961_001],
  "case3" => [9_926_315],
  "case4" => [153]
}

Benchee.run(
  tests,
  warmup: 1,
  time: 2,
  memory_time: 2,
  reduction_time: 2,
  inputs: inputs
)
