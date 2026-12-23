defmodule Camicia do
  defstruct [
    :hand,
    :opponent,
    current_player: 0,
    pile: [],
    cards: 0,
    tricks: 0,
    penalty: 0,
    round: nil,
    visited: %{}
  ]

  @type cards :: non_neg_integer()
  @type tricks :: non_neg_integer()
  @type result :: {:finished | :loop, cards(), tricks()}

  @typep card :: 0..4
  @typep penalty :: non_neg_integer()
  @typep round :: {[card()], [card()], 0 | 1}

  @opaque t :: %__MODULE__{
            hand: [card()],
            opponent: [card()],
            current_player: 0 | 1,
            pile: [card()],
            penalty: penalty(),
            cards: cards(),
            tricks: tricks(),
            round: round() | nil,
            visited: %{optional(round()) => true}
          }

  @cards ~w(J Q K A) |> Enum.with_index(1) |> Map.new()

  defguardp is_finished(s) when s.pile == [] and s.opponent == []
  defguardp is_loop(s) when is_map_key(s.visited, s.round)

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
    hand = build_deck(player_a)
    opponent = build_deck(player_b)
    round = {hand, opponent, 0}

    simulate(%__MODULE__{hand: hand, opponent: opponent, round: round})
  end

  defp simulate(%__MODULE__{} = s) when is_finished(s), do: {:finished, s.cards, s.tricks}
  defp simulate(%__MODULE__{} = s) when is_loop(s), do: {:loop, s.cards, s.tricks}

  # A player runs out of cards and cannot continue.
  # The opponent collects the central pile.
  defp simulate(%__MODULE__{hand: []} = s) do
    current_player = 1 - s.current_player
    new_hand = s.opponent ++ Enum.reverse(s.pile)

    simulate(%{
      s
      | hand: new_hand,
        opponent: [],
        current_player: current_player,
        pile: [],
        penalty: 0,
        tricks: s.tricks + 1,
        round: {new_hand, [], current_player},
        visited: Map.put(s.visited, s.round, true)
    })
  end

  # If the penalty is fully paid without interruption,
  # the player who placed the face card collects the pile.
  defp simulate(%__MODULE__{hand: [0 | hand], penalty: 1} = s) do
    current_player = 1 - s.current_player
    new_hand = s.opponent ++ Enum.reverse([0 | s.pile])

    simulate(%{
      s
      | hand: new_hand,
        opponent: hand,
        current_player: current_player,
        pile: [],
        penalty: 0,
        cards: s.cards + 1,
        tricks: s.tricks + 1,
        round: {new_hand, hand, current_player},
        visited: Map.put(s.visited, s.round, true)
    })
  end

  # The player pays part of the penalty without revealing a face card.
  defp simulate(%__MODULE__{hand: [0 | hand], penalty: penalty} = s) when penalty > 1 do
    simulate(%{s | hand: hand, pile: [0 | s.pile], cards: s.cards + 1, penalty: penalty - 1})
  end

  # A card is played. The opponent gets the next turn.
  defp simulate(%__MODULE__{hand: [card | hand]} = s) do
    simulate(%{
      s
      | hand: s.opponent,
        opponent: hand,
        pile: [card | s.pile],
        cards: s.cards + 1,
        current_player: 1 - s.current_player,
        penalty: card
    })
  end

  defp build_deck(cards), do: Enum.map(cards, &Map.get(@cards, &1, 0))
end
