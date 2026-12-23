# defmodule AffineCipher.Alphabet do
#   @enforce_keys [:size, :alphabet_tuple, :codepoints]
#   defstruct [:size, :alphabet_tuple, :codepoints]

#   @type codepoints :: %{(codepoint :: integer()) => alphabet_index :: integer()}
#   @type t :: %__MODULE__{
#           size: pos_integer(),
#           alphabet_tuple: tuple(),
#           codepoints: codepoints()
#         }

#   @spec new(String.t()) :: t()
#   def new(alphabet) do
#     alphabet = String.downcase(alphabet)
#     codepoints = alphabet |> String.upcase() |> build_codepoints(build_codepoints(alphabet))
#     alphabet_tuple = List.to_tuple(for <<codepoint::utf8 <- alphabet>>, do: codepoint)

#     %__MODULE__{
#       size: tuple_size(alphabet_tuple),
#       alphabet_tuple: alphabet_tuple,
#       codepoints: codepoints
#     }
#   end

#   @spec index(t(), pos_integer()) :: pos_integer() | nil
#   def index(%__MODULE__{codepoints: codepoints}, utf8_codepoint) do
#     Map.get(codepoints, utf8_codepoint)
#   end

#   @spec lower_codepoint(t(), pos_integer()) :: pos_integer() | nil
#   def lower_codepoint(%__MODULE__{alphabet_tuple: tuple}, index) do
#     if index >= 0 and index < tuple_size(tuple), do: elem(tuple, index)
#   end

#   defp build_codepoints(alphabet, codepoints \\ %{}) do
#     alphabet
#     |> String.to_charlist()
#     |> Enum.with_index()
#     |> Enum.reduce(codepoints, fn {utf8, index}, acc -> Map.put(acc, utf8, index) end)
#   end
# end

# defmodule AffineCipher.Key do
#   alias AffineCipher.Alphabet

#   @enforce_keys [:a, :b, :alphabet]
#   defstruct [:a, :b, :alphabet]

#   @type t :: %__MODULE__{a: non_neg_integer(), b: non_neg_integer(), alphabet: Alphabet.t()}

#   @spec new(%{a: integer(), b: integer()}, Alphabet.t()) :: {:ok, t()} | {:error, String.t()}
#   def new(%{a: a, b: b}, %Alphabet{size: size} = alphabet) do
#     if coprime?(a, size) do
#       {:ok, %__MODULE__{a: Integer.mod(a, size), b: Integer.mod(b, size), alphabet: alphabet}}
#     else
#       {:error, "a and m must be coprime."}
#     end
#   end

#   defp coprime?(a, b), do: Integer.gcd(a, b) == 1
# end

# defmodule AffineCipher.Encoder do
#   alias AffineCipher.{Alphabet, Key}

#   @chunk_size 5

#   @spec encode(Key.t(), String.t()) :: String.t()
#   def encode(%Key{} = key, message), do: do_encode(message, key, {<<>>, 0})

#   defp do_encode(<<>>, _key, {encoded_message, _size}), do: encoded_message

#   defp do_encode(<<codepoint::utf8, rest::binary>>, key, {encoded_message, chunk_size}) do
#     new_acc =
#       case {chunk_size, shift(key, codepoint)} do
#         {_, nil} -> {encoded_message, chunk_size}
#         {@chunk_size, encoded} -> {<<encoded_message::binary, ?\s, encoded::utf8>>, 1}
#         {_, encoded} -> {<<encoded_message::binary, encoded::utf8>>, chunk_size + 1}
#       end

#     do_encode(rest, key, new_acc)
#   end

#   defp shift(_key, codepoint) when codepoint in ?0..?9, do: codepoint

#   defp shift(%Key{a: a, b: b, alphabet: alphabet}, codepoint) do
#     case Alphabet.index(alphabet, codepoint) do
#       nil -> nil
#       index -> Alphabet.lower_codepoint(alphabet, Integer.mod(a * index + b, alphabet.size))
#     end
#   end
# end

# defmodule AffineCipher.Decoder do
#   alias AffineCipher.{Alphabet, Key}

#   @spec decode(Key.t(), String.t()) :: String.t()
#   def decode(%Key{a: a, alphabet: alphabet} = key, message) do
#     a_inverse = mmi(a, alphabet.size)

#     for <<codepoint::utf8 <- message>>,
#         decoded = unshift(key, a_inverse, codepoint),
#         decoded != nil,
#         into: "",
#         do: <<decoded::utf8>>
#   end

#   defp unshift(_key, _a_inverse, codepoint) when codepoint in ?0..?9, do: codepoint

#   defp unshift(%Key{b: b, alphabet: alphabet}, a_inverse, codepoint) do
#     case Alphabet.index(alphabet, codepoint) do
#       nil ->
#         nil

#       index ->
#         Alphabet.lower_codepoint(alphabet, Integer.mod(a_inverse * (index - b), alphabet.size))
#     end
#   end

#   # Modular multiplicative inverse via the extended Euclidean algorithm.
#   defp mmi(a, m) do
#     {1, x, _y} = egcd(a, m)
#     Integer.mod(x, m)
#   end

#   defp egcd(a, 0), do: {a, 1, 0}

#   defp egcd(a, b) do
#     {g, x, y} = egcd(b, rem(a, b))
#     {g, y, x - div(a, b) * y}
#   end
# end

# defmodule AffineCipher do
#   alias AffineCipher.{Key, Alphabet, Encoder, Decoder}

#   @alphabet Alphabet.new("abcdefghijklmnopqrstuvwxyz")

#   @type key() :: %{a: integer(), b: integer()}

#   @spec encode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
#   def encode(key, message) do
#     with {:ok, key} <- Key.new(key, @alphabet), do: {:ok, Encoder.encode(key, message)}
#   end

#   @spec decode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
#   def decode(key, encrypted) do
#     with {:ok, key} <- Key.new(key, @alphabet), do: {:ok, Decoder.decode(key, encrypted)}
#   end
# end

defmodule AffineCipher do
  @type key() :: %{a: integer(), b: integer()}

  @alphabet_size Range.size(?a..?z)
  @chunk_size 5

  @spec encode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def encode(%{a: a, b: b}, message) do
    if coprime?(a, @alphabet_size) do
      {:ok, do_encode(message, a, b, 0, <<>>)}
    else
      {:error, "a and m must be coprime."}
    end
  end

  defp do_encode(<<>>, _a, _b, _n, acc), do: acc

  defp do_encode(<<c, rest::binary>>, a, b, chunk_size, acc) do
    {new_acc, new_chunk_size} =
      case {chunk_size, shift(a, b, c)} do
        {_, nil} -> {acc, chunk_size}
        {@chunk_size, encoded} -> {<<acc::binary, ?\s, encoded>>, 1}
        {_, encoded} -> {<<acc::binary, encoded>>, chunk_size + 1}
      end

    do_encode(rest, a, b, new_chunk_size, new_acc)
  end

  defp shift(a, b, c) when c in ?a..?z, do: ?a + Integer.mod(a * (c - ?a) + b, @alphabet_size)
  defp shift(a, b, c) when c in ?A..?Z, do: ?a + Integer.mod(a * (c - ?A) + b, @alphabet_size)
  defp shift(_, _, c) when c in ?0..?9, do: c
  defp shift(_, _, _), do: nil

  @spec decode(key(), String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def decode(%{a: a, b: b}, encrypted) do
    if coprime?(a, @alphabet_size) do
      a_inverse = mmi(a, @alphabet_size)

      {:ok, do_decode(encrypted, a_inverse, b, <<>>)}
    else
      {:error, "a and m must be coprime."}
    end
  end

  defp do_decode(<<>>, _a_inverse, _b, acc), do: acc

  defp do_decode(<<c, rest::binary>>, a_inverse, b, acc) when c in ?0..?9,
    do: do_decode(rest, a_inverse, b, <<acc::binary, c>>)

  defp do_decode(<<c, rest::binary>>, a_inverse, b, acc) when c in ?a..?z do
    new_acc = <<acc::binary, ?a + Integer.mod(a_inverse * (c - ?a - b), @alphabet_size)>>
    do_decode(rest, a_inverse, b, new_acc)
  end

  defp do_decode(<<_, rest::binary>>, a_inverse, b, acc), do: do_decode(rest, a_inverse, b, acc)

  defp coprime?(a, b), do: Integer.gcd(a, b) == 1

  # Modular multiplicative inverse via the extended Euclidean algorithm.
  defp mmi(a, m) do
    {1, x, _y} = egcd(a, m)
    Integer.mod(x, m)
  end

  defp egcd(a, 0), do: {a, 1, 0}

  defp egcd(a, b) do
    {g, x, y} = egcd(b, rem(a, b))
    {g, y, x - div(a, b) * y}
  end
end
