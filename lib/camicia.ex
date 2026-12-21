# defmodule Camicia do
#   @moduledoc """
#   Simulation of the Camicia card game (a Beggar-My-Neighbour variant).
#   """

#   @payment %{"J" => 1, "Q" => 2, "K" => 3, "A" => 4}

#   @type card :: 0..4
#   @type cards :: non_neg_integer()
#   @type tricks :: non_neg_integer()
#   @type result :: {:finished | :loop, cards(), tricks()}

#   @typep t :: %__MODULE__{
#            hand: [card()],
#            opponent: [card()],
#            turn: 0 | 1,
#            pile: [card()],
#            penalty: pos_integer() | nil,
#            cards: cards(),
#            tricks: tricks(),
#            seen: %{optional({[card()], [card()], 0 | 1}) => true}
#          }

#   @enforce_keys [:hand, :opponent]
#   defstruct [:hand, :opponent, turn: 0, pile: [], penalty: nil, cards: 0, tricks: 0, seen: %{}]

#   defguardp is_finished(s) when s.pile == [] and s.opponent == []
#   defguardp is_loop(s) when s.pile == [] and is_map_key(s.seen, {s.hand, s.opponent, s.turn})

#   @doc """
#   Simulates a game between two players. Returns:

#     * `{:finished, cards, tricks}` - one player collected all cards
#     * `{:loop, cards, tricks}` - the game entered a cycle

#   `cards` is the number of cards played, `tricks` the number of piles collected.

#   ## Examples

#       iex> Camicia.simulate(["2"], ["3"])
#       {:finished, 2, 1}

#       iex> Camicia.simulate(["J", "2", "3"], ["4", "J", "5"])
#       {:loop, 8, 3}
#   """
#   @spec simulate([String.t()], [String.t()]) :: result()
#   def simulate(player_a, player_b) do
#     play(%__MODULE__{hand: deck(player_a), opponent: deck(player_b)})
#   end

#   defp deck(cards), do: Enum.map(cards, &Map.get(@payment, &1, 0))

#   @spec play(t()) :: result()
#   # defp play(%__MODULE__{hand: [], pile: []} = s), do: {:finished, s.cards, s.tricks}
#   defp play(%__MODULE__{} = s) when is_finished(s), do: {:finished, s.cards, s.tricks}
#   defp play(%__MODULE__{} = s) when is_loop(s), do: {:loop, s.cards, s.tricks}

#   defp play(%__MODULE__{pile: []} = s) do
#     step(%{s | seen: Map.put(s.seen, {s.hand, s.opponent, s.turn}, true)})
#   end

#   defp play(s), do: step(s)

#   @spec step(t()) :: result()
#   defp step(%__MODULE__{hand: hand, penalty: penalty} = s) when hand == [] or penalty == 0 do
#     play(%{
#       s
#       | hand: s.opponent ++ Enum.reverse(s.pile),
#         opponent: hand,
#         turn: 1 - s.turn,
#         pile: [],
#         penalty: nil,
#         tricks: s.tricks + 1
#     })
#   end

#   defp step(%__MODULE__{hand: [0 | rest], penalty: penalty} = s) when is_integer(penalty) do
#     play(%{s | hand: rest, pile: [0 | s.pile], cards: s.cards + 1, penalty: penalty - 1})
#   end

#   defp step(%__MODULE__{hand: [0 | rest], opponent: opponent, penalty: nil} = s) do
#     play(%{
#       s
#       | hand: opponent,
#         opponent: rest,
#         pile: [0 | s.pile],
#         cards: s.cards + 1,
#         turn: 1 - s.turn
#     })
#   end

#   defp step(%__MODULE__{hand: [card | rest], opponent: opponent} = s) do
#     play(%{
#       s
#       | hand: opponent,
#         opponent: rest,
#         pile: [card | s.pile],
#         cards: s.cards + 1,
#         turn: 1 - s.turn,
#         penalty: card
#     })
#   end
# end

defmodule Camicia.State do
  defguardp is_visited(s) when is_map_key(s.visited, {s.hand, s.opponent, s.current_player})

  defguard is_finished(s) when s.pile == [] and s.opponent == []
  defguard is_loop(s) when s.pile == [] and is_visited(s)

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

  @typep card :: 0..4 | nil
  @typep penalty :: non_neg_integer() | nil
  @typep t :: %__MODULE__{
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

  @spec new([String.t()], [String.t()]) :: t()
  def new(player_a, player_b) do
    %__MODULE__{hand: build_deck(player_a), opponent: build_deck(player_b)}
  end

  @spec set_hand(t(), [card()]) :: t()
  def set_hand(%__MODULE__{} = s, hand), do: %{s | hand: hand}

  @spec set_opponent(t(), [card()]) :: t()
  def set_opponent(%__MODULE__{} = s, opponent), do: %{s | opponent: opponent}

  @spec push_pile(t(), card()) :: t()
  def push_pile(%__MODULE__{} = s, card), do: %{s | pile: [card | s.pile]}

  @spec clear_pile(t()) :: t()
  def clear_pile(%__MODULE__{} = s), do: %{s | pile: []}

  @spec inc_cards(t()) :: t()
  def inc_cards(%__MODULE__{} = s), do: %{s | cards: s.cards + 1}

  @spec inc_tricks(t()) :: t()
  def inc_tricks(%__MODULE__{} = s), do: %{s | tricks: s.tricks + 1}

  @spec switch_current_player(t()) :: t()
  def switch_current_player(%__MODULE__{} = s), do: %{s | current_player: 1 - s.current_player}

  @spec decr_penalty(t()) :: t()
  def decr_penalty(%__MODULE__{} = s), do: %{s | penalty: s.penalty - 1}

  @spec clear_penalty(t()) :: t()
  def clear_penalty(%__MODULE__{} = s), do: %{s | penalty: nil}

  @spec set_penalty(t(), penalty()) :: t()
  def set_penalty(%__MODULE__{} = s, penalty), do: %{s | penalty: penalty}

  @spec update_visited(t()) :: t()
  def update_visited(%__MODULE__{} = s) do
    %{s | visited: Map.put(s.visited, {s.hand, s.opponent, s.current_player}, true)}
  end

  defp build_deck(cards), do: Enum.map(cards, &Map.get(@cards, &1))
end

defmodule Camicia do
  alias Camicia.State

  import State, only: [is_finished: 1, is_loop: 1]

  @type result :: {:finished | :loop, State.cards(), State.tricks()}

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
  def simulate(player_a, player_b), do: State.new(player_a, player_b) |> simulate()

  defp simulate(%State{} = s) when is_finished(s), do: {:finished, s.cards, s.tricks}
  defp simulate(%State{} = s) when is_loop(s), do: {:loop, s.cards, s.tricks}

  # If a player runs out of cards and is unable to play a card (either while paying a penalty or when it is their turn),
  # the other player collects the central pile.
  defp simulate(%State{hand: []} = state) do
    state
    |> State.set_hand(state.opponent ++ Enum.reverse(state.pile))
    |> State.set_opponent([])
    |> State.switch_current_player()
    |> State.clear_pile()
    |> State.clear_penalty()
    |> State.inc_tricks()
    |> simulate()
  end

  # If the penalty is fully paid without interruption, the player who placed the last payment card collects the central pile
  # and places it at the bottom of their deck. That player then starts the next round.
  defp simulate(%State{penalty: 0} = state) do
    state
    |> State.set_hand(state.opponent ++ Enum.reverse(state.pile))
    |> State.set_opponent(state.hand)
    |> State.switch_current_player()
    |> State.clear_pile()
    |> State.clear_penalty()
    |> State.inc_tricks()
    |> simulate()
  end

  # If the player paying a penalty does not reveal a payment card, they keep playing.
  defp simulate(%State{hand: [nil | hand], penalty: penalty} = state) when penalty != nil do
    state
    |> State.update_visited()
    |> State.set_hand(hand)
    |> State.push_pile(nil)
    |> State.inc_cards()
    |> State.decr_penalty()
    |> simulate()
  end

  # If there is no ongoing penalty or if the player paying a penalty reveals a payment card, the other player has to play.
  defp simulate(%State{hand: [card | hand]} = state) do
    state
    |> State.update_visited()
    |> State.set_hand(state.opponent)
    |> State.set_opponent(hand)
    |> State.push_pile(card)
    |> State.inc_cards()
    |> State.switch_current_player()
    |> State.set_penalty(card)
    |> simulate()
  end
end
