defmodule CodeAssistant.Search do
  import Ecto.Query
  alias CodeAssistant.{CommitRecord, Embeddings, Repo}

  def similar(query, opts \\ []) do
    limit = Keyword.get(opts, :limit, 5)

    with {:ok, query_embedding} <- Embeddings.embed(query, opts) do
      query_vector = Pgvector.HalfVector.new(query_embedding)

      CommitRecord
      |> where([record], not is_nil(record.embedding))
      |> order_by([record], asc: fragment("? <=> ?", record.embedding, ^query_vector))
      |> limit(^limit)
      |> select([record], {record, fragment("1 - (? <=> ?)", record.embedding, ^query_vector)})
      |> Repo.all()
      |> Enum.map(fn {record, score} -> %{score: score, commit: record} end)
    end
  end

  def count, do: Repo.aggregate(from(record in CommitRecord), :count, :id)
end
