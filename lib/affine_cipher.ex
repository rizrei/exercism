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

# defmodule AffineCipher do
#   defmodule Alphabet do
#     @enforce_keys [:size, :first_lower, :first_upper]
#     defstruct [:size, :first_lower, :first_upper]

#     @type t :: %__MODULE__{
#             size: pos_integer(),
#             first_lower: non_neg_integer(),
#             first_upper: non_neg_integer()
#           }

#     @spec new(pos_integer(), non_neg_integer(), non_neg_integer()) :: t()
#     def new(size, first_lower, first_upper) when size > 1,
#       do: %__MODULE__{size: size, first_lower: first_lower, first_upper: first_upper}

#     @spec latin() :: t()
#     def latin, do: new(26, ?a, ?A)

#     @spec index(t(), non_neg_integer()) :: non_neg_integer() | nil
#     def index(%__MODULE__{size: s, first_lower: l}, c) when c >= l and c < l + s, do: c - l
#     def index(%__MODULE__{size: s, first_upper: u}, c) when c >= u and c < u + s, do: c - u
#     def index(%__MODULE__{}, _char), do: nil
#   end

#   defmodule Encoder do
#     @enforce_keys [:a, :b, :alphabet]
#     defstruct [:a, :b, :alphabet]

#     @type t :: %__MODULE__{a: non_neg_integer(), b: non_neg_integer(), alphabet: Alphabet.t()}

#     @spec new(integer(), integer(), Alphabet.t()) :: t()
#     def new(a, b, %Alphabet{size: m} = alphabet),
#       do: %__MODULE__{a: Integer.mod(a, m), b: Integer.mod(b, m), alphabet: alphabet}

#     @spec encode(t(), String.t()) :: String.t()
#     def encode(encoder, message), do: do_encode(message, encoder, {<<>>, 0})

#     defp do_encode(<<>>, _encoder, {encoded_message, _size}), do: encoded_message

#     defp do_encode(<<char::utf8, rest::binary>>, encoder, {encoded_message, chunk_size}) do
#       new_acc =
#         case {chunk_size, shift(encoder, char)} do
#           {_, nil} -> {encoded_message, chunk_size}
#           {5, encoded} -> {<<encoded_message::binary, ?\s, encoded::utf8>>, 1}
#           {_, encoded} -> {<<encoded_message::binary, encoded::utf8>>, chunk_size + 1}
#         end

#       do_encode(rest, encoder, new_acc)
#     end

#     defp do_encode(<<_, rest::binary>>, encoder, acc), do: do_encode(rest, encoder, acc)

#     defp shift(_encoder, char) when char in ?0..?9, do: char

#     defp shift(%{a: a, b: b, alphabet: alphabet}, char) do
#       case Alphabet.index(alphabet, char) do
#         nil -> nil
#         i -> alphabet.first_lower + Integer.mod(a * i + b, alphabet.size)
#       end
#     end
#   end

#   defmodule Decoder do
#     @enforce_keys [:mmi, :neg_b, :alphabet]
#     defstruct [:mmi, :neg_b, :alphabet]

#     @type t :: %__MODULE__{mmi: pos_integer(), neg_b: non_neg_integer(), alphabet: Alphabet.t()}

#     @spec new(non_neg_integer(), integer(), Alphabet.t()) :: t()
#     def new(mmi, b, %Alphabet{size: m} = alphabet),
#       do: %__MODULE__{mmi: mmi, neg_b: Integer.mod(-b, m), alphabet: alphabet}

#     @spec decode(t(), String.t()) :: String.t()
#     def decode(decoder, message), do: do_decode(message, decoder, <<>>)

#     defp do_decode(<<>>, _decoder, decoded_message), do: decoded_message

#     defp do_decode(<<char::utf8, rest::binary>>, decoder, decoded_message) do
#       new_acc =
#         case shift(decoder, char) do
#           nil -> decoded_message
#           decoded -> <<decoded_message::binary, decoded::utf8>>
#         end

#       do_decode(rest, decoder, new_acc)
#     end

#     defp do_decode(<<_, rest::binary>>, decoder, acc), do: do_decode(rest, decoder, acc)

#     defp shift(_decoder, char) when char in ?0..?9, do: char

#     defp shift(%{mmi: mmi, neg_b: nb, alphabet: alphabet}, char) do
#       case Alphabet.index(alphabet, char) do
#         nil -> nil
#         i -> alphabet.first_lower + Integer.mod(mmi * (i + nb), alphabet.size)
#       end
#     end
#   end

#   @type key() :: %{a: integer(), b: integer()}

#   @latin Alphabet.latin()

#   @spec encode(key(), String.t(), Alphabet.t()) :: {:ok, String.t()} | {:error, String.t()}
#   def encode(%{a: a, b: b}, message, alphabet \\ @latin) when is_integer(a) and is_integer(b) do
#     with {:ok, _mmi} <- inverse(a, alphabet.size) do
#       {:ok, Encoder.encode(Encoder.new(a, b, alphabet), message)}
#     end
#   end

#   @spec decode(key(), String.t(), Alphabet.t()) :: {:ok, String.t()} | {:error, String.t()}
#   def decode(%{a: a, b: b}, encrypted, alphabet \\ @latin) when is_integer(a) and is_integer(b) do
#     with {:ok, mmi} <- inverse(a, alphabet.size) do
#       {:ok, Decoder.decode(Decoder.new(mmi, b, alphabet), encrypted)}
#     end
#   end

#   defp inverse(a, m) do
#     case egcd(Integer.mod(a, m), m) do
#       {1, x, _y} -> {:ok, Integer.mod(x, m)}
#       _ -> {:error, "a and m must be coprime."}
#     end
#   end

#   defp egcd(a, 0), do: {a, 1, 0}

#   defp egcd(a, b) do
#     {g, x, y} = egcd(b, rem(a, b))
#     {g, y, x - div(a, b) * y}
#   end
# end
