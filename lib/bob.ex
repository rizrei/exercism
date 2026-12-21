defmodule Bob do
  @moduledoc """
  Bob is a lackadaisical teenager. In conversation, his responses are very limited.
  """

  @spec hey(String.t()) :: String.t()
  def hey(input), do: input |> String.trim() |> reply()

  defp reply(""), do: "Fine. Be that way!"

  defp reply(msg) do
    case {shouting?(msg), question?(msg)} do
      {true, true} -> "Calm down, I know what I'm doing!"
      {true, false} -> "Whoa, chill out!"
      {false, true} -> "Sure."
      {false, false} -> "Whatever."
    end
  end

  defp shouting?(msg), do: String.upcase(msg) == msg and String.downcase(msg) != msg
  defp question?(msg), do: String.ends_with?(msg, "?")
end
