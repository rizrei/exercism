defmodule MatchingBrackets do
  @openers ~c"([{"
  @closers ~c")]}"

  def check_brackets(str), do: check_brackets(str, [])

  defp check_brackets("", acc), do: acc == []
  defp check_brackets(<<h, t::binary>>, acc) when h in @openers, do: check_brackets(t, [h | acc])
  defp check_brackets(<<?], t::binary>>, [?[ | acc]), do: check_brackets(t, acc)
  defp check_brackets(<<?}, t::binary>>, [?{ | acc]), do: check_brackets(t, acc)
  defp check_brackets(<<?), t::binary>>, [?( | acc]), do: check_brackets(t, acc)
  defp check_brackets(<<h, _::binary>>, _acc) when h in @closers, do: false
  defp check_brackets(<<_h, t::binary>>, acc), do: check_brackets(t, acc)
end
