defmodule LineUp do
  @doc """
  Formats a full ticket sentence for the given name and number, including
  the person's name, the ordinal form of the number, and fixed descriptive text.
  """

  @spec format(String.t(), pos_integer()) :: String.t()
  def format(name, number) do
    "#{name}, you are the #{number}#{suffix(number)} customer we serve today. Thank you!"
  end

  defp suffix(number), do: do_suffix(rem(number, 10), rem(number, 100))
  defp do_suffix(1, rem) when rem != 11, do: "st"
  defp do_suffix(2, rem) when rem != 12, do: "nd"
  defp do_suffix(3, rem) when rem != 13, do: "rd"
  defp do_suffix(_, _), do: "th"
end
