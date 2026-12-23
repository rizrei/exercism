# credo:disable-for-this-file

defmodule BasketballWebsite do
  @spec extract_from_path(map(), String.t()) :: any()
  def extract_from_path(data, path) do
    path |> String.split(".", trim: true) |> do_extract_from_path(data)
  end

  defp do_extract_from_path([], data), do: data
  defp do_extract_from_path([h | t], data), do: do_extract_from_path(t, data[h])

  @spec get_in_path(any, binary) :: any
  def get_in_path(data, path), do: get_in(data, String.split(path, "."))
end
