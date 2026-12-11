defmodule CodeAssistant.Git do
  alias CodeAssistant.Commit

  def commits(repo_path, opts \\ []) do
    limit = Keyword.get(opts, :limit, 500)
    args = ["-C", repo_path, "log", "--format=%H%x1f%an%x1f%aI%x1f%s%x1e", "-n", to_string(limit)]

    with {:ok, output} <- run(args), {:ok, records} <- parse_log(output) do
      records
      |> Enum.reduce_while({:ok, []}, fn record, {:ok, commits} ->
        case load_commit(repo_path, record) do
          {:ok, commit} -> {:cont, {:ok, [commit | commits]}}
          {:error, reason} -> {:halt, {:error, reason}}
        end
      end)
      |> case do
        {:ok, commits} -> {:ok, Enum.reverse(commits)}
        error -> error
      end
    end
  end

  defp load_commit(repo_path, metadata) do
    with {:ok, patch} <-
           run(["-C", repo_path, "show", "--format=", "--find-renames", metadata.sha, "--"]),
         {:ok, names} <-
           run(["-C", repo_path, "show", "--format=", "--name-only", metadata.sha, "--"]) do
      files = names |> String.split("\n", trim: true) |> Enum.uniq()

      text = """
      Commit: #{metadata.sha}
      Autor: #{metadata.author}
      Data: #{metadata.authored_at}
      Mensagem: #{metadata.message}
      Arquivos alterados:
      #{Enum.join(files, "\n")}

      Diff:
      #{patch}
      """

      {:ok,
       %Commit{
         sha: metadata.sha,
         message: metadata.message,
         author: metadata.author,
         authored_at: metadata.authored_at,
         files: files,
         patch: patch,
         text: text
       }}
    end
  end

  defp parse_log(output) do
    records =
      output
      |> String.split(<<0x1E>>, trim: true)
      |> Enum.map(fn record ->
        case String.split(record, <<0x1F>>, parts: 4) do
          [sha, author, authored_at, message] ->
            %{
              sha: String.trim(sha),
              author: String.trim(author),
              authored_at: String.trim(authored_at),
              message: String.trim(message)
            }

          _ ->
            nil
        end
      end)
      |> Enum.reject(&is_nil/1)

    {:ok, records}
  end

  defp run(args) do
    case System.cmd("git", args, stderr_to_stdout: true) do
      {output, 0} -> {:ok, output}
      {output, status} -> {:error, {:git_failed, status, output}}
    end
  end
end
