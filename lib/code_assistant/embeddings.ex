defmodule CodeAssistant.Embeddings do
  @callback embed(String.t(), keyword()) :: {:ok, [float()]} | {:error, term()}

  def provider(opts \\ []) do
    Keyword.get(
      opts,
      :provider,
      Application.get_env(:code_assistant, :embedding_provider, CodeAssistant.Embeddings.Hash)
    )
  end

  def embed(text, opts \\ []), do: provider(opts).embed(text, opts)
end
