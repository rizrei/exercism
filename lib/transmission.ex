defmodule Transmission do
  @doc """
  Return the transmission sequence for a message.
  """
  @spec get_transmit_sequence(binary()) :: binary()
  def get_transmit_sequence(message), do: encode(message, <<>>)

  defp encode(<<>>, acc), do: acc

  defp encode(<<data::7, rest::bitstring>>, acc) do
    encode(rest, <<acc::bitstring, data::7, parity(data)::1>>)
  end

  defp encode(tail, acc), do: encode(<<tail::bitstring, 0::size(7 - bit_size(tail))>>, acc)

  @doc """
  Return the message decoded from the received transmission.
  """
  @spec decode_message(binary()) :: {:ok, binary()} | {:error, String.t()}
  def decode_message(message), do: decode(message, "")

  defp decode(<<>>, acc) when is_binary(acc), do: {:ok, acc}

  defp decode(<<>>, acc) do
    size = div(bit_size(acc), 8)
    <<message::binary-size(^size), _::bitstring>> = acc
    {:ok, message}
  end

  defp decode(<<data::7, received::1, rest::binary>>, acc) do
    case parity(data) do
      ^received -> decode(rest, <<acc::bitstring, data::7>>)
      _ -> {:error, "wrong parity"}
    end
  end

  defp parity(data), do: parity(data, 0)
  defp parity(0, acc), do: acc
  defp parity(data, acc), do: parity(div(data, 2), Bitwise.bxor(acc, rem(data, 2)))
end
