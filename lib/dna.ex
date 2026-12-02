defmodule DNA do
  @type nucleotide() :: ?A | ?C | ?G | ?T | ?\s
  @type nucleotide_code() :: 0 | 1 | 2 | 4 | 8

  @nucleic_acids %{
    ?\s => 0,
    ?A => 1,
    ?C => 2,
    ?G => 4,
    ?T => 8
  }

  @codes Map.new(@nucleic_acids, fn {k, v} -> {v, k} end)

  @spec encode_nucleotide(nucleotide()) :: nucleotide_code()
  def encode_nucleotide(nucleotide), do: Map.get(@nucleic_acids, nucleotide)

  @spec decode_nucleotide(nucleotide_code()) :: nucleotide()
  def decode_nucleotide(code), do: Map.get(@codes, code)

  @spec encode([nucleotide()]) :: bitstring()
  def encode(dna), do: do_encode(dna, "")

  defp do_encode([], acc), do: acc
  defp do_encode([h | t], acc), do: do_encode(t, <<acc::bitstring, encode_nucleotide(h)::4>>)

  @spec decode(bitstring()) :: [nucleotide()]
  def decode(dna), do: for(<<code::4 <- dna>>, do: decode_nucleotide(code))
end
