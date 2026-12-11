defmodule CodeAssistant.Search do
  import Ecto.Query
  alias CodeAssistant.{CommitRecord, Embeddings, Repo}

  def similar(query, opts \\ []) do
    limit = Keyword.get(opts, :limit, 5)

    with {:ok, query_embedding} <- Embeddings.embed(query, opts) do
      CommitRecord
      |> Repo.all()
      |> Enum.map(fn record -> {cosine(query_embedding, record.embedding), record} end)
      |> Enum.sort_by(&elem(&1, 0), :desc)
      |> Enum.take(limit)
      |> Enum.map(fn {score, record} -> %{score: score, commit: record} end)
    end
  end

  def count, do: Repo.aggregate(from(record in CommitRecord), :count, :id)

  defp cosine(left, right) when length(left) == length(right) and length(left) > 0 do
    dot = Enum.zip(left, right) |> Enum.reduce(0.0, fn {a, b}, acc -> acc + a * b end)
    left_norm = :math.sqrt(Enum.reduce(left, 0.0, &(&1 * &1 + &2)))
    right_norm = :math.sqrt(Enum.reduce(right, 0.0, &(&1 * &1 + &2)))
    if left_norm == 0.0 or right_norm == 0.0, do: 0.0, else: dot / (left_norm * right_norm)
  end

  defp cosine(_left, _right), do: 0.0
end
