# defmodule SecretHandshake.V2 do
#   @moduledoc """
#   Determine the actions of a secret handshake based on the binary
#   representation of the given `code`.

#   If the following bits are set, include the corresponding action in your list
#   of commands, in order from lowest to highest.

#   1 = wink
#   10 = double blink
#   100 = close your eyes
#   1000 = jump

#   10_000 = Reverse the order of the operations in the secret handshake
#   """

#   import Bitwise, only: [|||: 2, <<<: 2]

#   @actions [{0, "wink"}, {1, "double blink"}, {2, "close your eyes"}, {3, "jump"}]

#   @spec commands(code :: integer) :: list(String.t())
#   def commands(code) when code in 1..31 do
#     acc = for {index, action} <- @actions, action?(code, index), do: action
#     if action?(code, 4), do: Enum.reverse(acc), else: acc
#   end

#   def commands(_), do: []

#   defp action?(code, index), do: (code ||| 1 <<< index) == code
# end


defmodule SecretHandshake.V2 do
  @spec commands(code :: integer) :: list(String.t())
  def commands(code),
    do: with(
      on = fn
              commands, flag, :reverse -> if(Bitwise.band(code, flag) > 0, do: commands, else: Enum.reverse(commands))
              commands, flag, command -> if(Bitwise.band(code, flag) > 0, do: [command | commands], else: commands)
            end,
      do: []
          |> on.(0b00001, "wink")
          |> on.(0b00010, "double blink")
          |> on.(0b00100, "close your eyes")
          |> on.(0b01000, "jump")
          |> on.(0b10000, :reverse))

end


runner = Runner.new(10000)

inputs = %{
  "0" => [0],
  "15" => [15],
  "23" => [19],
  "31" => [31]
}

Benchee.run(
  %{
    "recursion" => fn input -> Runner.run(runner, SecretHandshake, :commands, input) end,
    "for" => fn input -> Runner.run(runner, SecretHandshake.V2, :commands, input) end
  },
  inputs: inputs,
  time: 3
)
