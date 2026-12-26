defmodule ArmstrongNumber do
  @moduledoc """
  Provides a way to validate whether or not a number is an Armstrong number
  """

  @spec valid?(integer()) :: boolean()
  def valid?(number) do
    {digits, digits_count} = digits(number, {[], 0})
    Enum.sum_by(digits, &Integer.pow(&1, digits_count)) == number
  end

  defp digits(0, acc), do: acc
  defp digits(int, {list, count}), do: digits(div(int, 10), {[rem(int, 10) | list], count + 1})
end
