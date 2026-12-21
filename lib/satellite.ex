defmodule Satellite do
  @moduledoc """
  Build a tree from the elements given in a pre-order and in-order style
  """

  @errors %{
    length: "traversals must have the same length",
    elements: "traversals must have the same elements",
    unique: "traversals must contain unique items"
  }

  @typedoc """
  A tree, which can be empty, or made from a left branch, a node and a right branch
  """
  @type tree :: {} | {tree, any, tree}

  @spec build_tree(preorder :: [any], inorder :: [any]) :: {:ok, tree()} | {:error, String.t()}
  def build_tree(preorder, inorder) do
    with :ok <- validate_length(preorder, inorder),
         :ok <- validate_elements(preorder, inorder),
         :ok <- validate_unique(preorder) do
      {:ok, do_build_tree(preorder, inorder)}
    end
  end

  defp validate_unique(items) do
    if Enum.uniq(items) == items, do: :ok, else: {:error, @errors.unique}
  end

  defp validate_length(preorder, inorder) when length(preorder) == length(inorder), do: :ok
  defp validate_length(_, _), do: {:error, @errors.length}

  defp validate_elements(preorder, inorder) do
    if Enum.sort(preorder) == Enum.sort(inorder), do: :ok, else: {:error, @errors.elements}
  end

  defp do_build_tree([], []), do: {}
  defp do_build_tree([value], [value]), do: {{}, value, {}}

  defp do_build_tree([root | rest], inorder) do
    {l_inorder, [_ | r_inorder]} = Enum.split_while(inorder, &(&1 != root))
    {l_preorder, r_preorder} = Enum.split(rest, Enum.count(l_inorder))

    {do_build_tree(l_preorder, l_inorder), root, do_build_tree(r_preorder, r_inorder)}
  end
end
