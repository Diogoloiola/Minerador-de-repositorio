defmodule CodeAssistant.Embeddings.OpenAI do
  @behaviour CodeAssistant.Embeddings

  @impl true
  def embed(text, opts) do
    api_key = Keyword.get(opts, :api_key, System.get_env("OPENAI_API_KEY"))
    model = Keyword.get(opts, :model, "text-embedding-3-small")

    if is_nil(api_key) or api_key == "" do
      {:error, :missing_openai_api_key}
    else
      case Req.post("https://api.openai.com/v1/embeddings",
             auth: {:bearer, api_key},
             json: %{model: model, input: text}
           ) do
        {:ok, %{status: 200, body: %{"data" => [%{"embedding" => embedding} | _]}}} ->
          {:ok, embedding}

        {:ok, %{status: status, body: body}} ->
          {:error, {:embedding_request_failed, status, body}}

        {:error, reason} ->
          {:error, {:embedding_request_failed, reason}}
      end
    end
  end
end
