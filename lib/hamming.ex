defmodule Hamming do
  @moduledoc """
  Returns number of differences between two strands of DNA, known as the Hamming Distance.

  ## Examples
      iex> Hamming.hamming_distance(~c"AAGTCATA", ~c"TAGCGATC")
      {:ok, 4}
  """
  @spec hamming_distance(strand1 :: [char()], strand2 :: [char()]) ::
          {:ok, non_neg_integer()} | {:error, String.t()}
  def hamming_distance(s1, s2), do: do_hamming_distance(s1, s2, 0)

  defp do_hamming_distance([], [], acc), do: {:ok, acc}
  defp do_hamming_distance([c | s1], [c | s2], acc), do: do_hamming_distance(s1, s2, acc)
  defp do_hamming_distance([_ | s1], [_ | s2], acc), do: do_hamming_distance(s1, s2, acc + 1)
  defp do_hamming_distance(_, _, _), do: {:error, "strands must be of equal length"}
end
