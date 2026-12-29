defmodule Garden do
  @moduledoc """
    Accepts a string representing the arrangement of cups on a windowsill and a
    list with names of students in the class. The student names list does not
    have to be in alphabetical order.

    It decodes that string into the various gardens for each student and returns
    that information in a map.
  """

  @student_names [
    :alice,
    :bob,
    :charlie,
    :david,
    :eve,
    :fred,
    :ginny,
    :harriet,
    :ileana,
    :joseph,
    :kincaid,
    :larry
  ]

  @spec info(String.t()) :: %{atom() => tuple()}
  def info(info_string, student_names \\ @student_names) do
    [top, bottom] = String.split(info_string, "\n")
    do_info(Enum.sort(student_names), top, bottom, %{})
  end

  defp do_info([], _top, _bottom, acc), do: acc

  defp do_info([name | names], <<a, b, top::binary>>, <<c, d, bottom::binary>>, acc) do
    new_acc = Map.put(acc, name, {plant(a), plant(b), plant(c), plant(d)})
    do_info(names, top, bottom, new_acc)
  end

  defp do_info([name | names], top, bottom, acc),
    do: do_info(names, top, bottom, Map.put(acc, name, {}))

  defp plant(?C), do: :clover
  defp plant(?G), do: :grass
  defp plant(?R), do: :radishes
  defp plant(?V), do: :violets
  defp plant(_), do: nil
end
