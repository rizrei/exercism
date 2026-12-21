defmodule ResistorColorTrio do
  @moduledoc """
  Calculate the resistance value in ohms from resistor colors
  """

  @type ohms :: :ohms | :kiloohms | :megaohms | :gigaohms
  @type color ::
          :black | :brown | :red | :orange | :yellow | :green | :blue | :violet | :grey | :white

  @resistors ~w(black brown red orange yellow green blue violet grey white)a
             |> Enum.with_index()
             |> Map.new()
  @units [gigaohms: 1_000_000_000, megaohms: 1_000_000, kiloohms: 1_000]

  @spec label([color()]) :: {non_neg_integer(), ohms()}
  def label([first, second, third | _]) do
    ohms = (value(first) * 10 + value(second)) * 10 ** value(third)
    {unit, size} = Enum.find(@units, {:ohms, 1}, fn {_, size} -> ohms >= size end)
    {scale(ohms, size), unit}
  end

  defp value(color), do: Map.fetch!(@resistors, color)

  defp scale(ohms, size) when rem(ohms, size) == 0, do: div(ohms, size)
  defp scale(ohms, size), do: ohms / size
end
