defmodule Change.V2 do
  @doc """
    Determine the least number of coins to be given to the user such
    that the sum of the coins' value would equal the correct amount of change.
    It returns {:error, "cannot change"} if it is not possible to compute the
    right amount of coins. Otherwise returns the tuple {:ok, list_of_coins}

    Implementation notes:
    * This is a dynamic programming solution
    * It does NOT take the usual approach of filling an c*m table
    * Instead it starts from the value and retrieves a and stores the least value by finding the least count
      for the value after given by subtracting every coin recursively until 0 is reached.
    * The dynamic part is that it stores least_value(n)

    ## Examples

      iex> Change.generate([5, 10, 15], 3)
      {:error, "cannot change"}

      iex> Change.generate([1, 5, 10], 18)
      {:ok, [1, 1, 1, 5, 10]}

      iex> Change.generate([1,2,5,9,20,33,50,100],132)
      {:ok, [33, 33, 33, 33]}

  """
  @spec generate(list, integer) :: {:ok, list} | {:error, String.t()}
  def generate(coin_values, value) do
    case Task.await(Task.async(fn -> least_coins(value, Enum.sort(coin_values, :desc)) end)) do
      {_least_count, coins} when is_list(coins) ->
        {:ok, Enum.sort(coins)}
      :no_solution ->
        {:error, "cannot change"}
    end
  end

  defp least_coins(0, _coins), do: {0, []}
  defp least_coins(value, coins) do
    case Process.get(value) do
      nil ->
        Enum.reduce(coins, :no_solution, fn
            ^value, _ ->
              {1, [value]}
            coin_too_big, least when coin_too_big > value ->
              least
            coin, :no_solution ->
              case least_coins(value - coin, coins) do
                {count, coins_before_this} ->
                  {count + 1, [coin | coins_before_this]}
                :no_solution ->
                  :no_solution
              end
            coin, {least_count, least_coins} = least ->
              case least_coins(value - coin, coins) do
                {count, coins_before_this} when count + 1 < least_count ->
                  {count + 1, [coin | coins_before_this]}
                _ ->
                  least
              end
          end)
        |> tap(&Process.put(value, &1))
      cached_least -> cached_least
    end
  end
end
implementations = %{
  "v1" => Change,
  "v2" => Change.V2,
}

inputs = %{
  "1) small: 999" => {[1, 5, 10, 25, 100], 999},
  "2) medium: 10_000" => {[1, 5, 10, 25, 100], 10_000},
  "3) large: 100_000" => {[1, 5, 10, 25, 100], 100_000},
  "4) no ones: 100_000" => {[2, 5, 10, 20, 50], 100_000},
  "5) big coins: 100_000" => {[500, 1000, 1700], 100_000}
}

# Сверка до замера: у всех реализаций одинаковое число монет
for {name, {coins, target}} <- inputs do
  results =
    for {_, module} <- implementations do
      case module.generate(coins, target) do
        {:ok, change} ->
          ^target = Enum.sum(change)
          {:ok, length(change)}

        error ->
          error
      end
    end

  [result] = Enum.uniq(results)
  IO.puts("#{name}: #{inspect(result)}")
end

jobs =
  Map.new(implementations, fn {name, module} ->
    {name, fn {coins, target} -> module.generate(coins, target) end}
  end)

Benchee.run(jobs, inputs: inputs, warmup: 1, time: 3, memory_time: 1)
