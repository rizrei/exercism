defmodule AllYourBase do
  @moduledoc """
  Given a number in input base, represented as a sequence of digits, converts it to output base,
  or returns an error tuple if either of the bases are less than 2
  """

  defguard is_digit(digit, base) when digit in 0..(base - 1)//1

  @errors %{
    invalid_digits: "all digits must be >= 0 and < input base",
    invalid_input_base: "input base must be >= 2",
    invalid_output_base: "output base must be >= 2"
  }

  @min_base 2

  @spec convert([integer()], integer(), integer()) :: {:ok, [integer()]} | {:error, String.t()}
  def convert(digits, input_base, output_base) do
    with :ok <- validate_input_base(input_base),
         :ok <- validate_output_base(output_base),
         {:ok, decimal} <- to_decimal(digits, input_base) do
      {:ok, from_decimal(decimal, output_base)}
    end
  end

  defp validate_input_base(base) when base >= @min_base, do: :ok
  defp validate_input_base(_), do: {:error, @errors.invalid_input_base}

  defp validate_output_base(base) when base >= @min_base, do: :ok
  defp validate_output_base(_), do: {:error, @errors.invalid_output_base}

  defp to_decimal(_digits, _base, _acc \\ 0)
  defp to_decimal([], _, acc), do: {:ok, acc}
  defp to_decimal([h | t], b, acc) when is_digit(h, b), do: to_decimal(t, b, acc * b + h)
  defp to_decimal(_, _, _), do: {:error, @errors.invalid_digits}

  defp from_decimal(_number, _base, _acc \\ [])
  defp from_decimal(0, _base, []), do: [0]
  defp from_decimal(0, _base, digits), do: digits
  defp from_decimal(n, b, result), do: from_decimal(div(n, b), b, [rem(n, b) | result])
end
