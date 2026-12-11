defmodule CodeAssistant.Rag do
  @moduledoc "Busca commits relacionados e pede ao Gemini um diagnóstico."

  alias CodeAssistant.{Gemini, Search}

  def ask(query, opts \\ []) do
    search_opts = Keyword.put_new(opts, :limit, 5)

    with results when is_list(results) <- Search.similar(query, search_opts),
         {:ok, answer} <- Gemini.generate(build_prompt(query, results), opts) do
      {:ok, %{answer: answer, sources: sources(results)}}
    end
  end

  defp build_prompt(query, results) do
    context =
      results
      |> Enum.with_index(1)
      |> Enum.map_join("\n\n", fn {result, index} ->
        commit = result.commit

        """
        ## Referência #{index} (similaridade: #{Float.round(result.score, 4)})
        SHA: #{commit.sha}
        Mensagem: #{commit.message}
        Arquivos: #{Enum.join(commit.files, ", ")}
        Diff:
        #{commit.patch}
        """
      end)

    """
    Você é um assistente de engenharia de software para um projeto Elixir/Phoenix.
    Analise o problema usando somente o histórico Git fornecido abaixo.
    Não invente arquivos, commits ou fatos que não estejam no contexto.

    Problema atual:
    #{query}

    Histórico Git relacionado:
    #{context}

    Responda em português com:
    1. causa provável;
    2. referência aos commits usados;
    3. arquivos que devem ser investigados;
    4. sugestão de correção;
    5. testes recomendados.
    """
  end

  defp sources(results) do
    Enum.map(results, fn result ->
      %{
        score: result.score,
        sha: result.commit.sha,
        message: result.commit.message,
        files: result.commit.files
      }
    end)
  end
end
