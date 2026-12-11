defmodule CodeAssistant.CommitRecord do
  use Ecto.Schema
  import Ecto.Changeset

  schema "commit_documents" do
    field(:sha, :string)
    field(:message, :string)
    field(:author, :string)
    field(:authored_at, :utc_datetime)
    field(:files, {:array, :string}, default: [])
    field(:patch, :string)
    field(:document, :string)
    field(:embedding, {:array, :float}, default: [])
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [:sha, :message, :author, :authored_at, :files, :patch, :document, :embedding])
    |> validate_required([:sha, :message, :document, :embedding])
    |> unique_constraint(:sha)
  end
end
