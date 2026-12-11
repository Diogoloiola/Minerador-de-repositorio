defmodule CodeAssistant.Indexer do
  alias CodeAssistant.{CommitRecord, Embeddings, Git, Repo}

  def index(repo_path, opts \\ []) do
    with {:ok, commits} <- Git.commits(repo_path, opts) do
      results = Enum.map(commits, &index_commit(&1, opts))
      indexed = Enum.count(results, &match?({:ok, _}, &1))
      errors = Enum.filter(results, &match?({:error, _, _}, &1))

      if indexed == 0 and errors != [] do
        {:error, {:no_commits_indexed, Enum.map(errors, &error_details/1)}}
      else
        {:ok,
         %{indexed: indexed, failed: length(errors), errors: Enum.map(errors, &error_details/1)}}
      end
    end
  end

  defp index_commit(commit, opts) do
    with {:ok, embedding} <- Embeddings.embed(commit.text, opts),
         {:ok, authored_at, _offset} <- DateTime.from_iso8601(commit.authored_at),
         {:ok, _record} <-
           %CommitRecord{}
           |> CommitRecord.changeset(%{
             sha: commit.sha,
             message: commit.message,
             author: commit.author,
             authored_at: authored_at,
             files: commit.files,
             patch: commit.patch,
             document: commit.text,
             embedding: embedding
           })
           |> Repo.insert(
             on_conflict:
               {:replace,
                [
                  :message,
                  :author,
                  :authored_at,
                  :files,
                  :patch,
                  :document,
                  :embedding,
                  :updated_at
                ]},
             conflict_target: :sha
           ) do
      {:ok, commit.sha}
    else
      {:error, reason} -> {:error, commit.sha, reason}
    end
  end

  defp error_details({:error, sha, reason}), do: %{sha: sha, reason: reason}
end
