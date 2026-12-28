defmodule SecretHandshake do
  @moduledoc """
  Determine the actions of a secret handshake based on the binary
  representation of the given `code`.

  If the following bits are set, include the corresponding action in your list
  of commands, in order from lowest to highest.

  1 = wink
  10 = double blink
  100 = close your eyes
  1000 = jump

  10_000 = Reverse the order of the operations in the secret handshake
  """

  @spec commands(code :: integer) :: list(String.t())
  def commands(code) when code in 1..31, do: do_commands(code, 0, [])
  def commands(_), do: []

  defp do_commands(0, _index, acc), do: Enum.reverse(acc)

  defp do_commands(code, index, acc) do
    new_acc =
      case {rem(code, 2), index} do
        {1, 0} -> ["wink" | acc]
        {1, 1} -> ["double blink" | acc]
        {1, 2} -> ["close your eyes" | acc]
        {1, 3} -> ["jump" | acc]
        {1, 4} -> Enum.reverse(acc)
        _ -> acc
      end

    do_commands(div(code, 2), index + 1, new_acc)
  end
end
