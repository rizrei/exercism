defmodule BoutiqueSuggestions do
  def get_combinations(tops, bottoms, options \\ []) do
    maximum_price = Keyword.get(options, :maximum_price, 100.00)

    for t <- tops,
        b <- bottoms,
        t.base_color != b.base_color,
        maximum_price >= t.price + b.price,
        do: {t, b}
  end
end

defmodule BoutiqueSuggestions.V2 do
  def get_combinations(tops, bottoms, options \\ []) do
    max_price = Keyword.get(options, :maximum_price, 100)

    for %{base_color: top_base_color, price: top_price} = top <- tops,
        %{base_color: bottom_base_color, price: bottom_price} = bottom <- bottoms,
        top_base_color != bottom_base_color,
        top_price + bottom_price <= max_price,
        do: {top, bottom}
  end
end

defmodule BoutiqueSuggestions.V3 do
  def get_combinations(tops, bottoms, options \\ []) do
    max_price = Keyword.get(options, :maximum_price, 100)
    outer(tops, bottoms, max_price, [])
  end

  defp outer([], _bottoms, _max, acc), do: Enum.reverse(acc)

  defp outer([%{base_color: color, price: price} = h | t], bottoms, max, acc) do
    acc = inner(bottoms, h, color, price, max, acc)
    outer(t, bottoms, max, acc)
  end

  defp inner([], _top, _color, _price, _max, acc), do: acc

  defp inner([%{base_color: c, price: p} = h | t], top, color, price, max, acc)
       when c != color and price + p <= max do
    inner(t, top, color, price, max, [{top, h} | acc])
  end

  defp inner([_ | t], top, color, price, max, acc),
    do: inner(t, top, color, price, max, acc)
end

:rand.seed(:exsss, {1, 2, 3})
colors = ~w(red green blue black white)

items = fn n ->
  for i <- 1..n do
    %{item_name: "item #{i}", base_color: Enum.random(colors), price: :rand.uniform(100)}
  end
end

inputs =
  for n <- [10, 100, 1000], {label, max} <- [{"few pairs", 30}, {"about half", 100}, {"all pairs", 200}], into: %{} do
    # The smaller the input, the more calls per measurement: n=10 -> 1000, n=100 -> 10, n=1000 -> 1
    reps = max(div(100_000, n * n), 1)
    {"n=#{n}, #{label}, calls: #{reps}", {items.(n), items.(n), [maximum_price: max], reps}}
  end

# Check that both versions return the same result
for {_, {t, b, o, _reps}} <- inputs do
  true = BoutiqueSuggestions.get_combinations(t, b, o) == BoutiqueSuggestions.V2.get_combinations(t, b, o)
end

repeat = fn reps, fun -> Enum.each(1..reps, fn _ -> fun.() end) end

Benchee.run(
  %{
    "for" => fn {t, b, o, reps} ->
      repeat.(reps, fn -> BoutiqueSuggestions.get_combinations(t, b, o) end)
    end,
    "for V2" => fn {t, b, o, reps} ->
      repeat.(reps, fn -> BoutiqueSuggestions.V2.get_combinations(t, b, o) end)
    end,
    "recursion" => fn {t, b, o, reps} ->
      repeat.(reps, fn -> BoutiqueSuggestions.V3.get_combinations(t, b, o) end)
    end
  },
  inputs: inputs,
  warmup: 2,
  time: 5,
  memory_time: 1
)
