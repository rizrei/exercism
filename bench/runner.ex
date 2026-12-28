defmodule Runner do
  @enforce_keys [:iterations]
  defstruct @enforce_keys

  def new(iterations \\ 1_000), do: %__MODULE__{iterations: iterations}

  def run(runner, m, f, a), do: Enum.each(1..runner.iterations, fn _ -> apply(m, f, a) end)
end
