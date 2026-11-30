# credo:disable-for-this-file

defmodule NameBadge do
  @type id() :: pos_integer() | nil
  @type name() :: String.t()
  @type department() :: String.t() | nil

  @spec print(id(), name(), department()) :: String.t()
  def print(id, name, nil), do: print(id, name, "OWNER")
  def print(nil, name, department), do: "#{name} - #{department}"
  def print(id, name, department), do: "[#{id}] - #{name} - #{department}"
end
