defmodule CodeAssistant.Repo.Migrations.CreateCommitDocuments do
  use Ecto.Migration

  def change do
    create table(:commit_documents) do
      add :sha, :string, null: false
      add :message, :text, null: false
      add :author, :string
      add :authored_at, :utc_datetime
      add :files, {:array, :string}, null: false, default: []
      add :patch, :text, null: false, default: ""
      add :document, :text, null: false
      add :embedding, {:array, :float}, null: false, default: []
      timestamps(type: :utc_datetime)
    end

    create unique_index(:commit_documents, [:sha])
  end
end
