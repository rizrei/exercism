defmodule OcrNumbers do
  @spec convert([String.t()]) :: {:ok, String.t()} | {:error, String.t()}
  def convert(input), do: do_convert(input, "")

  defp do_convert([], acc), do: {:ok, acc}

  defp do_convert([r1, r2, r3, r4 | t], acc) do
    with {:ok, row} <- row(r1, r2, r3, r4) do
      separator = if acc == "", do: "", else: ","
      do_convert(t, acc <> separator <> row)
    end
  end

  defp do_convert(_, _), do: {:error, "invalid line count"}

  defp row(r1, r2, r3, r4, acc \\ "")
  defp row("", "", "", "", acc), do: {:ok, acc}

  defp row(
         <<chunk1::binary-size(3), rest1::binary>>,
         <<chunk2::binary-size(3), rest2::binary>>,
         <<chunk3::binary-size(3), rest3::binary>>,
         <<chunk4::binary-size(3), rest4::binary>>,
         acc
       ) do
    row(rest1, rest2, rest3, rest4, acc <> digit(chunk1, chunk2, chunk3, chunk4))
  end

  defp row(_, _, _, _, _), do: {:error, "invalid column count"}

  defp digit(" _ ", "| |", "|_|", "   "), do: "0"
  defp digit("   ", "  |", "  |", "   "), do: "1"
  defp digit(" _ ", " _|", "|_ ", "   "), do: "2"
  defp digit(" _ ", " _|", " _|", "   "), do: "3"
  defp digit("   ", "|_|", "  |", "   "), do: "4"
  defp digit(" _ ", "|_ ", " _|", "   "), do: "5"
  defp digit(" _ ", "|_ ", "|_|", "   "), do: "6"
  defp digit(" _ ", "  |", "  |", "   "), do: "7"
  defp digit(" _ ", "|_|", "|_|", "   "), do: "8"
  defp digit(" _ ", "|_|", " _|", "   "), do: "9"
  defp digit(_, _, _, _), do: "?"
end
