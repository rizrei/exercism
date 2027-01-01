defmodule HighSchoolSweetheart do
  @spec first_letter(String.t()) :: nil | String.t()
  def first_letter(name), do: name |> String.trim_leading() |> String.first()

  @spec initial(String.t()) :: String.t()
  def initial(name), do: name |> first_letter() |> String.upcase() |> Kernel.<>(".")

  @spec initials(String.t()) :: String.t()
  def initials(full_name), do: full_name |> String.split() |> Enum.map_join(" ", &initial/1)

  @spec pair(String.t(), String.t()) :: String.t()
  def pair(full_name1, full_name2) do
    """
    ❤-------------------❤
    |  #{initials(full_name1)}  +  #{initials(full_name2)}  |
    ❤-------------------❤
    """
  end
end
