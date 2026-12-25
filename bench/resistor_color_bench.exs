defmodule Colors do
  def all, do: [:black, :brown, :red, :orange, :yellow, :green, :blue, :violet, :grey, :white]
end

defmodule ResistorColor.V2 do
  @doc """
  Return the value of a color band
  """
  @spec code(atom) :: integer()

  @colors [
    :black,
    :brown,
    :red,
    :orange,
    :yellow,
    :green,
    :blue,
    :violet,
    :grey,
    :white,
  ]

  def code(color), do: Enum.find_index(@colors, &(&1 == color))

end

modules = [ResistorColor, ResistorColor.V2]


# один вызов слишком быстр для точного замера, поэтому берём пачку из 1000
inputs = %{
  "1) first (:black)" => List.duplicate(:black, 1_000),
  "2) last (:white)" => List.duplicate(:white, 1_000),
  "3) unknown (:pink)" => List.duplicate(:pink, 1_000),
  "4) random" => Enum.map(1..1_000, fn _ -> Enum.random(Colors.all()) end)
}

jobs =
  Map.new(modules, fn module ->
    {inspect(module), fn colors -> Enum.each(colors, &module.code/1) end}
  end)

Benchee.run(jobs, inputs: inputs, warmup: 1, time: 3)
