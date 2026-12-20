defmodule Camicia do
  @moduledoc """
  Simulation of the Camicia card game (a Beggar-My-Neighbour variant).
  """
  @payment %{"J" => 1, "Q" => 2, "K" => 3, "A" => 4}

  @type card :: 0..4
  @type cards :: non_neg_integer()
  @type tricks :: non_neg_integer()
  @type result :: {:finished | :loop, cards(), tricks()}

  @typep t :: %__MODULE__{
           hand: [card()],
           opponent: [card()],
           turn: 0 | 1,
           pile: [card()],
           penalty: pos_integer() | nil,
           cards: cards(),
           tricks: tricks(),
           seen: %{optional({[card()], [card()], 0 | 1}) => true}
         }

  @enforce_keys [:hand, :opponent]
  defstruct [:hand, :opponent, turn: 0, pile: [], penalty: nil, cards: 0, tricks: 0, seen: %{}]

  defguardp is_loop(state) when is_map_key(state.seen, {state.hand, state.opponent, state.turn})

  @doc """
  Simulates a game between two players. Returns:

    * `{:finished, cards, tricks}` - one player collected all cards
    * `{:loop, cards, tricks}` - the game entered a cycle

  `cards` is the number of cards played, `tricks` the number of piles collected.

  ## Examples

      iex> Camicia.simulate(["2"], ["3"])
      {:finished, 2, 1}

      iex> Camicia.simulate(["J", "2", "3"], ["4", "J", "5"])
      {:loop, 8, 3}
  """
  @spec simulate([String.t()], [String.t()]) :: result()
  def simulate(player_a, player_b) do
    play(%__MODULE__{hand: deck(player_a), opponent: deck(player_b)})
  end

  defp deck(cards), do: Enum.map(cards, &Map.get(@payment, &1, 0))

  @spec play(t()) :: result()
  defp play(%__MODULE__{hand: [], pile: []} = s), do: {:finished, s.cards, s.tricks}
  defp play(%__MODULE__{opponent: [], pile: []} = s), do: {:finished, s.cards, s.tricks}
  defp play(%__MODULE__{pile: []} = s) when is_loop(s), do: {:loop, s.cards, s.tricks}

  defp play(%__MODULE__{pile: []} = s) do
    step(%{s | seen: Map.put(s.seen, {s.hand, s.opponent, s.turn}, true)})
  end

  defp play(s), do: step(s)

  @spec step(t()) :: result()
  defp step(%__MODULE__{hand: hand, penalty: penalty} = s) when hand == [] or penalty == 0 do
    play(%{
      s
      | hand: s.opponent ++ Enum.reverse(s.pile),
        opponent: hand,
        turn: 1 - s.turn,
        pile: [],
        penalty: nil,
        tricks: s.tricks + 1
    })
  end

  defp step(%__MODULE__{hand: [0 | rest], penalty: penalty} = s) when is_integer(penalty) do
    play(%{s | hand: rest, pile: [0 | s.pile], cards: s.cards + 1, penalty: penalty - 1})
  end

  defp step(%__MODULE__{hand: [0 | rest], opponent: opponent, penalty: nil} = s) do
    play(%{
      s
      | hand: opponent,
        opponent: rest,
        pile: [0 | s.pile],
        cards: s.cards + 1,
        turn: 1 - s.turn
    })
  end

  defp step(%__MODULE__{hand: [card | rest], opponent: opponent} = s) do
    play(%{
      s
      | hand: opponent,
        opponent: rest,
        pile: [card | s.pile],
        cards: s.cards + 1,
        turn: 1 - s.turn,
        penalty: card
    })
  end
end
