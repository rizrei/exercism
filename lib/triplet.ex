defmodule Triplet do
  defguardp is_smallest_side_candidate(a, sum) when rem(sum * (sum - 2 * a), 2 * (sum - a)) == 0
  defguardp is_pythagorean_triplet(a, b, c) when a < b and b < c and a * a + b * b == c * c

  @doc """
  Calculates sum of a given triplet of integers.
  """
  @spec sum([non_neg_integer()]) :: non_neg_integer()
  def sum(triplet), do: Enum.sum(triplet)

  @doc """
  Calculates product of a given triplet of integers.
  """
  @spec product([non_neg_integer()]) :: non_neg_integer()
  def product(triplet), do: Enum.product(triplet)

  @doc """
  Determines if a given triplet is pythagorean. That is, do the squares of a and b add up to the square of c?
  """
  @spec pythagorean?([non_neg_integer()]) :: boolean()
  def pythagorean?([a, b, c]), do: a * a + b * b == c * c

  @doc """
  Generates a list of pythagorean triplets whose values add up to a given sum.
  """
  @spec generate(integer()) :: [[pos_integer()]]
  def generate(sum) do
    # Since a < b < c, we need a + (a + 1) + (a + 2) <= sum, i.e. a <= (sum - 3) / 3.
    max_a = div(sum - 3, 3)
    do_generate(1, max_a, sum, [])
  end

  defp do_generate(a, max_a, _sum, acc) when a > max_a, do: Enum.reverse(acc)

  # From a + b + c = sum and a² + b² = c² it follows that
  # b = sum * (sum - 2a) / (2 * (sum - a)).
  # A triplet exists if b is an integer and the order a < b < c holds.
  defp do_generate(a, max_a, sum, acc) when is_smallest_side_candidate(a, sum) do
    b = div(sum * (sum - 2 * a), 2 * (sum - a))
    c = sum - a - b
    acc = if is_pythagorean_triplet(a, b, c), do: [[a, b, c] | acc], else: acc
    do_generate(a + 1, max_a, sum, acc)
  end

  defp do_generate(a, max_a, sum, acc), do: do_generate(a + 1, max_a, sum, acc)
end
