defmodule CodeAssistant.Embeddings.Gemini do
  @moduledoc "Embedding textual usando a Gemini Developer API."

  @behaviour CodeAssistant.Embeddings

  @endpoint "https://generativelanguage.googleapis.com/v1beta/models/"
  @default_model "gemini-embedding-2"

  @impl true
  def embed(text, opts) do
    api_key = Keyword.get(opts, :api_key, System.get_env("GEMINI_API_KEY"))

    model =
      Keyword.get(
        opts,
        :embedding_model,
        Keyword.get(opts, :model, System.get_env("GEMINI_EMBEDDING_MODEL", @default_model))
      )

    if is_nil(api_key) or api_key == "" do
      {:error, :missing_gemini_api_key}
    else
      case Req.post("#{@endpoint}#{model}:embedContent",
             params: [key: api_key],
             json: %{content: %{parts: [%{text: text}]}}
           ) do
        {:ok, %{status: 200, body: %{"embedding" => %{"values" => values}}}}
        when is_list(values) ->
          {:ok, values}

        {:ok, %{status: status, body: body}} ->
          {:error, {:embedding_request_failed, status, body}}

        {:error, reason} ->
          {:error, {:embedding_request_failed, reason}}
      end
    end
  end
end
