defmodule Luhn do
  @moduledoc """
  Validates numbers using the Luhn formula.
  """

  @doc """
  Returns `true` if `number` passes the Luhn check. Spaces are ignored.

  ## Examples

      iex> Luhn.valid?("4539 3195 0343 6467")
      true

      iex> Luhn.valid?("055-444-285")
      false

  """
  @spec valid?(String.t()) :: boolean()
  def valid?(number), do: do_valid?(number, 0, 0, 0)

  defp do_valid?(<<>>, count, sum, _prev_sum), do: count > 1 and rem(sum, 10) == 0

  defp do_valid?(<<?\s, rest::binary>>, count, sum, prev_sum),
    do: do_valid?(rest, count, sum, prev_sum)

  defp do_valid?(<<c, rest::binary>>, count, sum, prev_sum) when c in ?0..?4,
    do: do_valid?(rest, count + 1, prev_sum + c - ?0, sum + (c - ?0) * 2)

  defp do_valid?(<<c, rest::binary>>, count, sum, prev_sum) when c in ?5..?9,
    do: do_valid?(rest, count + 1, prev_sum + c - ?0, sum + (c - ?0) * 2 - 9)

  defp do_valid?(_invalid, _sum, _prev_sum, _count), do: false
end

# defmodule Luhn.V2 do
#   @moduledoc """
#   Validates numbers using the Luhn formula.
#   """

#   @doc """
#   Returns `true` if `number` passes the Luhn check. Spaces are ignored.

#   ## Examples

#       iex> Luhn.valid?("4539 3195 0343 6467")
#       true

#       iex> Luhn.valid?("055-444-285")
#       false

#   """
#   @spec valid?(String.t()) :: boolean()
#   def valid?(number), do: do_valid?(number, [])

#   defp do_valid?("", [_d1, _d2 | _] = digits), do: luhn?(digits)
#   defp do_valid?(<<c, r::binary>>, acc) when c in ?0..?9, do: do_valid?(r, [c - ?0 | acc])
#   defp do_valid?(<<?\s, rest::binary>>, acc), do: do_valid?(rest, acc)
#   defp do_valid?(_, _), do: false

#   defp luhn?(list, double? \\ false, sum \\ 0)
#   defp luhn?([], _, sum), do: rem(sum, 10) == 0
#   defp luhn?([h | t], true, sum) when h > 4, do: luhn?(t, false, sum + h * 2 - 9)
#   defp luhn?([h | t], true, sum), do: luhn?(t, false, sum + h * 2)
#   defp luhn?([h | t], false, sum), do: luhn?(t, true, sum + h)
# end
