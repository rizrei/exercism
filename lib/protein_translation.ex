defmodule ProteinTranslation do
  @moduledoc """
  Translates RNA strings into proteins.
  """

  @invalid_rna "invalid RNA"
  @codons %{
    "UGU" => "Cysteine",
    "UGC" => "Cysteine",
    "UUA" => "Leucine",
    "UUG" => "Leucine",
    "AUG" => "Methionine",
    "UUU" => "Phenylalanine",
    "UUC" => "Phenylalanine",
    "UCU" => "Serine",
    "UCC" => "Serine",
    "UCA" => "Serine",
    "UCG" => "Serine",
    "UGG" => "Tryptophan",
    "UAU" => "Tyrosine",
    "UAC" => "Tyrosine",
    "UAA" => "STOP",
    "UAG" => "STOP",
    "UGA" => "STOP"
  }

  @doc """
  Given an RNA string, returns a list of proteins specified by codons, in order.
  Translation stops at the first STOP codon.
  """
  @spec of_rna(String.t()) :: {:ok, [String.t()]} | {:error, String.t()}
  def of_rna(rna), do: translate(rna, [])

  defp translate("", acc), do: {:ok, Enum.reverse(acc)}

  defp translate(<<codon::binary-size(3), rest::binary>>, acc) do
    case of_codon(codon) do
      {:ok, "STOP"} -> {:ok, Enum.reverse(acc)}
      {:ok, protein} -> translate(rest, [protein | acc])
      {:error, _} -> {:error, @invalid_rna}
    end
  end

  defp translate(_incomplete, _acc), do: {:error, @invalid_rna}

  @doc """
  Given a codon, returns the corresponding protein (or "STOP").
  """
  @spec of_codon(String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def of_codon(codon) do
    case Map.fetch(@codons, codon) do
      {:ok, _} = ok -> ok
      :error -> {:error, "invalid codon"}
    end
  end
end
