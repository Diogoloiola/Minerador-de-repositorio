defmodule CodeAssistant.Repo.Migrations.CreateCommitDocuments do
  use Ecto.Migration

  def up do
    execute "CREATE EXTENSION IF NOT EXISTS vector"

    create table(:commit_documents) do
      add :sha, :string, null: false
      add :message, :text, null: false
      add :author, :string
      add :authored_at, :utc_datetime
      add :files, {:array, :string}, null: false, default: []
      add :patch, :text, null: false, default: ""
      add :document, :text, null: false
      add :embedding, :halfvec, size: 3072, null: false
      timestamps(type: :utc_datetime)
    end

    create unique_index(:commit_documents, [:sha])

    create index(:commit_documents, ["embedding halfvec_cosine_ops"],
      using: :hnsw
    )
  end

  def down do
    drop table(:commit_documents)
    execute "DROP EXTENSION IF EXISTS vector"
  end
end
