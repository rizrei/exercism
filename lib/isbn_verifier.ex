defmodule IsbnVerifier do
  @moduledoc """
    Checks if a string is a valid ISBN-10 identifier

    ## Examples

      iex> IsbnVerifier.isbn?("3-598-21507-X")
      true

      iex> IsbnVerifier.isbn?("3-598-2K507-0")
      false

  """

  @spec isbn?(String.t()) :: boolean()
  def isbn?(isbn), do: do_isbn?(isbn, 10, 0)

  defp do_isbn?(_, weight, _) when weight < 0, do: false
  defp do_isbn?(<<>>, 0, sum), do: rem(sum, 11) == 0
  defp do_isbn?(<<c, r::binary>>, n, s) when c in ?0..?9, do: do_isbn?(r, n - 1, s + n * (c - ?0))
  defp do_isbn?("X", 1, sum), do: do_isbn?(<<>>, 0, sum + 10)
  defp do_isbn?(<<?-, rest::binary>>, n, sum), do: do_isbn?(rest, n, sum)
  defp do_isbn?(_, _, _), do: false
end
