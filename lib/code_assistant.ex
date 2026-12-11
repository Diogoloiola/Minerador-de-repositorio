defmodule CodeAssistant do
  @moduledoc """
  Indexa o histórico de um repositório Git e encontra correções semelhantes.

  A fonte de conhecimento deste projeto é exclusivamente o Git: mensagens,
  metadados, arquivos alterados e diffs dos commits.
  """

  alias CodeAssistant.{Indexer, Rag, Search}

  def index(repo_path, opts \\ []), do: Indexer.index(repo_path, opts)
  def search(query, opts \\ []), do: Search.similar(query, opts)
  def ask(query, opts \\ []), do: Rag.ask(query, opts)
end
