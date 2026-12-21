defmodule ResistorColorDuo do
  @moduledoc """
  Calculate a resistance value from two colors
  """

  @type color ::
          :black | :brown | :red | :orange | :yellow | :green | :blue | :violet | :grey | :white

  @resistors ~w(black brown red orange yellow green blue violet grey white)a
             |> Enum.with_index()
             |> Map.new()

  @spec value([color()]) :: non_neg_integer()
  def value([color1, color2 | _]), do: @resistors[color1] * 10 + @resistors[color2]
end
