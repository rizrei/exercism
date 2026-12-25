# defmodule CoinTable do
#   @moduledoc """
#   Best known change for every amount from 1 to `max_amount`.

#   The table is mutable: `put/3` updates it in place.
#   """

#   @enforce_keys [:counts, :last_coin]
#   defstruct @enforce_keys

#   @opaque t :: %__MODULE__{counts: :atomics.atomics_ref(), last_coin: :atomics.atomics_ref()}

#   @spec new(pos_integer()) :: t()
#   def new(max_amount) do
#     %__MODULE__{
#       # minimum number of coins for each amount, 0 means "unreachable"
#       counts: :atomics.new(max_amount, signed: false),
#       # the coin used last to make each amount
#       last_coin: :atomics.new(max_amount, signed: false)
#     }
#   end

#   @spec put(t(), pos_integer(), pos_integer()) :: :ok
#   def put(%__MODULE__{} = table, amount, coin) when coin <= amount do
#     previous = count(table, amount - coin)

#     # any integer is less than nil, so an empty cell is always updated
#     if previous && previous + 1 < count(table, amount) do
#       :atomics.put(table.counts, amount, previous + 1)
#       :atomics.put(table.last_coin, amount, coin)
#     end

#     :ok
#   end

#   @spec get(t(), pos_integer()) :: {:ok, [pos_integer()]} | :error
#   def get(%__MODULE__{} = table, amount) do
#     if count(table, amount), do: {:ok, do_get(table, amount, [])}, else: :error
#   end

#   defp do_get(_table, 0, coins), do: coins

#   defp do_get(table, amount, coins) do
#     coin = :atomics.get(table.last_coin, amount)
#     do_get(table, amount - coin, [coin | coins])
#   end

#   # amount 0 needs no coins and has no cell
#   defp count(_table, 0), do: 0

#   defp count(table, amount) do
#     case :atomics.get(table.counts, amount) do
#       0 -> nil
#       count -> count
#     end
#   end
# end

# defmodule Change do
#   @moduledoc """
#   Makes change using the smallest possible number of coins.
#   """

#   @doc """
#   Returns `{:ok, coins}` with the fewest coins summing to `target`,
#   or `{:error, "cannot change"}`.

#   `coins` must be sorted in ascending order; the result is then ascending too.
#   """
#   @spec generate([pos_integer()], integer()) :: {:ok, [pos_integer()]} | {:error, String.t()}
#   def generate(_coins, 0), do: {:ok, []}
#   def generate(_coins, target) when target < 0, do: {:error, "cannot change"}

#   def generate(coins, target) do
#     table = CoinTable.new(target)
#     for coin <- coins, amount <- coin..target//1, do: CoinTable.put(table, amount, coin)

#     case CoinTable.get(table, target) do
#       {:ok, coins} -> {:ok, coins}
#       _ -> {:error, "cannot change"}
#     end
#   end
# end

defmodule Change do
  @moduledoc """
  Makes change using the smallest possible number of coins.
  """

  @doc """
  Returns `{:ok, coins}` with the fewest coins summing to `target`,
  or `{:error, "cannot change"}`.

  `coins` must be sorted in ascending order; the result is then ascending too.
  """
  @spec generate([pos_integer()], integer()) :: {:ok, [pos_integer()]} | {:error, String.t()}
  def generate(_coins, 0), do: {:ok, []}

  def generate(coins, target) do
    fn -> do_generate(coins, target) end
    |> Task.async()
    |> Task.await()
    |> case do
      {0, []} -> {:error, "cannot change"}
      {_count, change} -> {:ok, change}
    end
  end

  defp do_generate(coins, target) do
    Process.get(target) ||
      coins
      |> try_coins(target, coins, {0, []})
      |> tap(&Process.put(target, &1))
  end

  defp try_coins([coin | _], coin, _coins, _best), do: {1, [coin]}

  defp try_coins([coin | rest], target, coins, best) when coin < target do
    best =
      case {best, do_generate(coins, target - coin)} do
        # the rest cannot be changed
        {_, {0, []}} -> best
        # the current best is not worse
        {{count, _}, {rest_count, _}} when count > 0 and count <= rest_count + 1 -> best
        # first or shorter solution
        {_, {rest_count, change}} -> {rest_count + 1, [coin | change]}
      end

    try_coins(rest, target, coins, best)
  end

  defp try_coins(_rest, _target, _coins, best), do: best
end
