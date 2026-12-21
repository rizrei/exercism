defmodule WineCellar do
  @moduledoc """
  A wine cellar is a collection of wines, each with a color, year, and country of origin.
  """

  @type color :: :white | :red | :rose
  @type wine :: {name :: String.t(), year :: integer(), country :: String.t()}

  @spec explain_colors() :: keyword(String.t())
  def explain_colors do
    [
      white: "Fermented without skin contact.",
      red: "Fermented with skin contact using dark-colored grapes.",
      rose: "Fermented with some skin contact, but not enough to qualify as a red wine."
    ]
  end

  @doc "Returns wines of the given color, optionally filtered by `:year` and `:country`."
  @spec filter([{color(), wine()}], color(), keyword()) :: [wine()]
  def filter(cellar, color, opts \\ []) do
    filters = Keyword.validate!(opts, [:year, :country])

    cellar
    |> Keyword.get_values(color)
    |> Enum.filter(fn wine -> Enum.all?(filters, &collect?(wine, &1)) end)
  end

  defp collect?({_name, year, _country}, {:year, year}), do: true
  defp collect?({_name, _year, country}, {:country, country}), do: true
  defp collect?(_wine, _filter), do: false
end
