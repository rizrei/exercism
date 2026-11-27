defmodule Username do
  def sanitize(username), do: do_sanitize(username, [])

  defp do_sanitize([], acc), do: Enum.reverse(acc)
  defp do_sanitize([c | t], acc) when c in ?a..?z, do: do_sanitize(t, [c | acc])
  defp do_sanitize([?_ | t], acc), do: do_sanitize(t, [?_ | acc])
  defp do_sanitize([?ä | t], acc), do: do_sanitize(t, [?e, ?a | acc])
  defp do_sanitize([?ö | t], acc), do: do_sanitize(t, [?e, ?o | acc])
  defp do_sanitize([?ü | t], acc), do: do_sanitize(t, [?e, ?u | acc])
  defp do_sanitize([?ß | t], acc), do: do_sanitize(t, [?s, ?s | acc])
  defp do_sanitize([_ | t], acc), do: do_sanitize(t, acc)
end
