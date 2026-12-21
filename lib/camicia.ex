defmodule Camicia do
  defstruct [
    :hand,
    :opponent,
    current_player: 0,
    pile: [],
    cards: 0,
    tricks: 0,
    penalty: nil,
    visited: %{}
  ]

  @type cards :: non_neg_integer()
  @type tricks :: non_neg_integer()
  @type result :: {:finished | :loop, cards(), tricks()}

  @typep card :: 0..4 | nil
  @typep penalty :: non_neg_integer() | nil
  @opaque t :: %__MODULE__{
            hand: [card()],
            opponent: [card()],
            current_player: 0 | 1,
            pile: [card()],
            penalty: penalty(),
            cards: cards(),
            tricks: tricks(),
            visited: %{{[card()], [card()], 0 | 1} => true}
          }

  @cards ~w(J Q K A) |> Enum.with_index(1) |> Map.new()

  defguardp is_visited(s) when is_map_key(s.visited, {s.hand, s.opponent, s.current_player})
  defguardp is_finished(s) when s.pile == [] and s.opponent == []
  defguardp is_loop(s) when s.pile == [] and is_visited(s)

  @doc """
    Simulate a card game between two players.
    Each player has a deck of cards represented as a list of strings.
    Returns a tuple with the result of the game:
    - `{:finished, cards, tricks}` if the game finishes with a winner
    - `{:loop, cards, tricks}` if the game enters a loop
    `cards` is the number of cards played.
    `tricks` is the number of central piles collected.

    ## Examples

      iex> Camicia.simulate(["2"], ["3"])
      {:finished, 2, 1}

      iex> Camicia.simulate(["J", "2", "3"], ["4", "J", "5"])
      {:loop, 8, 3}
  """
  @spec simulate([String.t()], [String.t()]) :: result()
  def simulate(player_a, player_b) do
    simulate(%__MODULE__{hand: build_deck(player_a), opponent: build_deck(player_b)})
  end

  defp simulate(%__MODULE__{} = s) when is_finished(s), do: {:finished, s.cards, s.tricks}
  defp simulate(%__MODULE__{} = s) when is_loop(s), do: {:loop, s.cards, s.tricks}

  # If a player runs out of cards and is unable to play a card (either while paying a penalty or when it is their turn),
  # the other player collects the central pile.
  defp simulate(%__MODULE__{hand: []} = s) do
    simulate(%{
      s
      | hand: s.opponent ++ Enum.reverse(s.pile),
        opponent: [],
        current_player: 1 - s.current_player,
        pile: [],
        penalty: nil,
        tricks: s.tricks + 1
    })
  end

  # If the penalty is fully paid without interruption, the player who placed the last payment card collects the central pile
  # and places it at the bottom of their deck. That player then starts the next round.
  defp simulate(%__MODULE__{penalty: 0} = s) do
    simulate(%{
      s
      | hand: s.opponent ++ Enum.reverse(s.pile),
        opponent: s.hand,
        current_player: 1 - s.current_player,
        pile: [],
        penalty: nil,
        tricks: s.tricks + 1
    })
  end

  # If the player paying a penalty does not reveal a payment card, they keep playing.
  defp simulate(%__MODULE__{hand: [nil | hand], penalty: penalty} = s) when penalty != nil do
    simulate(%{
      s
      | visited: Map.put(s.visited, {s.hand, s.opponent, s.current_player}, true),
        hand: hand,
        pile: [nil | s.pile],
        cards: s.cards + 1,
        penalty: penalty - 1
    })
  end

  # If there is no ongoing penalty or if the player paying a penalty reveals a payment card, the other player has to play.
  defp simulate(%__MODULE__{hand: [card | hand]} = s) do
    simulate(%{
      s
      | visited: Map.put(s.visited, {s.hand, s.opponent, s.current_player}, true),
        hand: s.opponent,
        opponent: hand,
        pile: [card | s.pile],
        cards: s.cards + 1,
        current_player: 1 - s.current_player,
        penalty: card
    })
  end

  defp build_deck(cards), do: Enum.map(cards, &Map.get(@cards, &1))
end
