defmodule WineCellar do
  @moduledoc """
  WineCellar
  """
  def explain_colors do
    [
      white: "Fermented without skin contact.",
      red: "Fermented with skin contact using dark-colored grapes.",
      rose: "Fermented with some skin contact, but not enough to qualify as a red wine."
    ]
  end

  def filter(cellar, color, opts \\ []) do
    cellar
    |> Keyword.get_values(color)
    |> filter_by_year(Keyword.get(opts, :year))
    |> filter_by_country(Keyword.get(opts, :country))
  end

  defp filter_by_year(wines, year)
  defp filter_by_year(wines, nil), do: wines
  defp filter_by_year([], _year), do: []
  defp filter_by_year([{_, year, _} = wine | t], year), do: [wine | filter_by_year(t, year)]
  defp filter_by_year([{_, _, _} | t], year), do: filter_by_year(t, year)

  defp filter_by_country(wines, country)
  defp filter_by_country(wines, nil), do: wines
  defp filter_by_country([], _country), do: []

  defp filter_by_country([{_, _, country} = wine | t], country),
    do: [wine | filter_by_country(t, country)]

  defp filter_by_country([{_, _, _} | t], country), do: filter_by_country(t, country)
end
