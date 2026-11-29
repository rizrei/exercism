defmodule Atbash do
  @moduledoc """
  Encode a given plaintext to the corresponding ciphertext

  ## Examples
      iex> Atbash.encode("completely insecure")
      "xlnko vgvob rmhvx fiv"

      iex> Atbash.decode("xlnko vgvob rmhvx fiv")
      "completelyinsecure"
  """

  defguardp is_alphanum(char) when char in ?a..?z or char in ?A..?Z or char in ?0..?9

  @max_chunk 5

  @spec encode(String.t()) :: String.t()
  def encode(plaintext), do: plaintext |> do_encode(0, []) |> Enum.reverse() |> List.to_string()

  defp do_encode("", _, acc), do: acc

  defp do_encode(<<h, t::binary>>, @max_chunk, acc) when is_alphanum(h),
    do: do_encode(t, 1, [swap(h), ?\s | acc])

  defp do_encode(<<h, t::binary>>, chunk, acc) when is_alphanum(h),
    do: do_encode(t, chunk + 1, [swap(h) | acc])

  defp do_encode(<<_, t::binary>>, chunk, acc), do: do_encode(t, chunk, acc)

  defp swap(c) when c in ?a..?z, do: ?z - (c - ?a)
  defp swap(c) when c in ?A..?Z, do: ?z - (c - ?A)
  defp swap(c), do: c

  @spec decode(String.t()) :: String.t()
  def decode(cipher) do
    for <<c <- cipher>>, c in ?a..?z or c in ?0..?9, into: "", do: <<swap(c)>>
  end
end
