defmodule AffineCipher do
  @type key() :: %{a: integer(), b: integer()}

  @m 26

  @mmi (for a <- 1..(@m - 1), Integer.gcd(a, @m) == 1, into: %{} do
          {a, Enum.find(1..(@m - 1), &(rem(a * &1, @m) == 1))}
        end)

  @spec encode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def encode(%{a: a, b: b}, message) do
    a = Integer.mod(a, @m)

    if is_map_key(@mmi, a) do
      {:ok, do_encode(message, <<>>, 0, a, Integer.mod(b, @m))}
    else
      {:error, "a and m must be coprime."}
    end
  end

  defp do_encode(<<>>, acc, _n, _a, _b), do: acc

  defp do_encode(<<c, rest::binary>>, acc, n, a, b) when c in ?a..?z,
    do: put(rest, acc, n, ?a + rem(a * (c - ?a) + b, @m), a, b)

  defp do_encode(<<c, rest::binary>>, acc, n, a, b) when c in ?A..?Z,
    do: put(rest, acc, n, ?a + rem(a * (c - ?A) + b, @m), a, b)

  defp do_encode(<<c, rest::binary>>, acc, n, a, b) when c in ?0..?9,
    do: put(rest, acc, n, c, a, b)

  defp do_encode(<<_, rest::binary>>, acc, n, a, b), do: do_encode(rest, acc, n, a, b)

  defp put(rest, acc, 5, ch, a, b), do: do_encode(rest, <<acc::binary, ?\s, ch>>, 1, a, b)
  defp put(rest, acc, n, ch, a, b), do: do_encode(rest, <<acc::binary, ch>>, n + 1, a, b)

  @spec decode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def decode(%{a: a, b: b}, encrypted) do
    case Map.fetch(@mmi, Integer.mod(a, @m)) do
      {:ok, mmi} -> {:ok, do_decode(encrypted, <<>>, mmi, Integer.mod(-b, @m))}
      :error -> {:error, "a and m must be coprime."}
    end
  end

  defp do_decode(<<>>, acc, _mmi, _nb), do: acc

  defp do_decode(<<c, rest::binary>>, acc, mmi, nb) when c in ?a..?z,
    do: do_decode(rest, <<acc::binary, ?a + rem(mmi * (c - ?a + nb), @m)>>, mmi, nb)

  defp do_decode(<<c, rest::binary>>, acc, mmi, nb) when c in ?A..?Z,
    do: do_decode(rest, <<acc::binary, ?a + rem(mmi * (c - ?A + nb), @m)>>, mmi, nb)

  defp do_decode(<<c, rest::binary>>, acc, mmi, nb) when c in ?0..?9,
    do: do_decode(rest, <<acc::binary, c>>, mmi, nb)

  defp do_decode(<<_, rest::binary>>, acc, mmi, nb), do: do_decode(rest, acc, mmi, nb)
end
