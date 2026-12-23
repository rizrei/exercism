defmodule AffineCipher.V2 do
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


:rand.seed(:exsss, {1, 2, 3})

key = %{a: 5, b: 7}

letters = ~c"abcdefghijklmnopqrstuvwxyz"
mixed = ~c"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ,.!?"

random_text = fn chars, length ->
  for _ <- 1..length, into: "", do: <<Enum.random(chars)>>
end

# {label, message, calls per measurement}
# The smaller the message, the more calls per measurement to reduce noise.
messages = [
  {"short sentence (3 chars)", "yes", 1_000},
  {"sentence (44 chars, with punctuation)", "The quick brown fox jumps over the lazy dog.", 1_000},
  {"letters only, 1 000 chars", random_text.(letters, 1_000), 100},
  {"mixed chars, 1 000 chars", random_text.(mixed, 1_000), 100},
  {"letters only, 100 000 chars", random_text.(letters, 100_000), 1}
]

encode = fn message ->
  {:ok, encoded} = AffineCipher.encode(key, message)
  encoded
end

# Decode inputs are produced by the encoder so they are always valid
encode_inputs =
  Map.new(messages, fn {label, message, reps} -> {label, {message, reps}} end)

decode_inputs =
  Map.new(messages, fn {label, message, reps} -> {label, {encode.(message), reps}} end)

# Sanity check before measuring: decode(encode(x)) must give back the normalized message
for {label, {message, _reps}} <- encode_inputs do
  expected =
    message
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]/, "")

  {:ok, decoded} = AffineCipher.decode(key, encode.(message))

  if decoded != expected, do: raise("round trip failed for: #{label}")
end

repeat = fn reps, fun -> Enum.each(1..reps, fn _ -> fun.() end) end

# Times and memory are reported for the whole batch of calls: divide by the
# number of calls to get the cost of a single call.
Benchee.run(
  %{
    "encode" => fn {message, reps} ->
      repeat.(reps, fn -> AffineCipher.encode(key, message) end)
    end,
    "encode v2" => fn {message, reps} ->
      repeat.(reps, fn -> AffineCipher.V2.encode(key, message) end)
    end,
    "encode v3" => fn {message, reps} ->
      repeat.(reps, fn -> AffineCipher.V3.encode(key, message) end)
    end
  },
  inputs: encode_inputs,
  warmup: 2,
  time: 5,
  memory_time: 2
)

Benchee.run(
  %{
    "decode" => fn {encrypted, reps} ->
      repeat.(reps, fn -> AffineCipher.decode(key, encrypted) end)
    end,
    "decode v2" => fn {encrypted, reps} ->
      repeat.(reps, fn -> AffineCipher.V2.decode(key, encrypted) end)
    end,
    "decode v3" => fn {encrypted, reps} ->
      repeat.(reps, fn -> AffineCipher.V3.decode(key, encrypted) end)
    end
  },
  inputs: decode_inputs,
  warmup: 2,
  time: 5,
  memory_time: 2
)
