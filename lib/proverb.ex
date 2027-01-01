defmodule Proverb do
  @moduledoc """
  Generate a proverb from a list of strings.
  """
  @spec recite(strings :: [String.t()]) :: String.t()
  def recite([]), do: ""
  def recite([first | _] = strings), do: do_recite(strings, first, "")

  defp do_recite([_], first, acc), do: acc <> "And all for the want of a #{first}.\n"

  defp do_recite([s1 | [s2 | _] = strings], first, acc) do
    do_recite(strings, first, acc <> "For want of a #{s1} the #{s2} was lost.\n")
  end
end
