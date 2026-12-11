# CodeAssistant

Indexa exclusivamente commits e diffs de um repositório Git e encontra
alterações semelhantes usando embeddings. O PostgreSQL armazena os documentos
indexados e usa `pgvector` para ordenar a busca semântica; nenhuma tabela de
outro sistema é consultada.

## Configuração

### Docker

Com Docker instalado, o projeto não exige Elixir, Erlang, PostgreSQL ou
pgvector na máquina host. Configure a chave do Gemini e suba o banco com:

```bash
export GEMINI_API_KEY="sua-chave-do-gemini"
export SOURCE_REPO_PATH="/caminho/local/do/repositorio"

docker compose up -d db
```

Aplique as migrations:

```bash
docker compose run --rm app mix ecto.migrate
```

Rode os testes:

```bash
docker compose run --rm app mix test
```

Para executar comandos Elixir, use o serviço `app`:

```bash
docker compose run --rm app mix run -e 'IO.inspect(CodeAssistant.Search.count())'
```

O diretório definido em `SOURCE_REPO_PATH` é montado no container como
`/workspace/source`, somente para leitura. Para indexá-lo:

```bash
docker compose run --rm app mix run -e \
  'IO.inspect(CodeAssistant.index("/workspace/source", provider: CodeAssistant.Embeddings.Gemini, limit: 500))'
```

Se `SOURCE_REPO_PATH` não for definido, o diretório atual será usado.

Os dados do PostgreSQL ficam no volume Docker `code_assistant_postgres_data`.
Para apagar o banco e o volume, use `docker compose down -v`.

Instale as dependências e crie o banco:

```bash
mix deps.get
mix ecto.create
mix ecto.migrate
```

O PostgreSQL precisa ter a extensão `pgvector` instalada. A migração habilita a
extensão e cria um índice HNSW para distância de cosseno. A coluna usa
`halfvec(3072)`, compatível com o embedding do Gemini e com o limite de
dimensões do índice HNSW; depois da migração, reindexe os commits.

Por padrão, o projeto usa um embedding local determinístico para permitir
testes sem API externa. Para busca semântica real, use um provedor de modelo:

```elixir
CodeAssistant.index("/caminho/do/repositorio", provider: CodeAssistant.Embeddings.OpenAI)
CodeAssistant.search("o parser não encontrou o PDF", provider: CodeAssistant.Embeddings.OpenAI)
```

Também é possível usar o Gemini para gerar os embeddings:

```bash
export GEMINI_API_KEY="sua-chave"
```

```elixir
CodeAssistant.index(
  "/caminho/do/repositorio",
  limit: 500,
  provider: CodeAssistant.Embeddings.Gemini
)
```

Esse provedor usa `gemini-embedding-2` por padrão. Para escolher outro modelo,
use `embedding_model:` ou defina `GEMINI_EMBEDDING_MODEL`. Ao trocar de modelo
ou provedor, indexe novamente os commits para substituir os vetores antigos.

O provedor OpenAI requer `OPENAI_API_KEY`. O embedding local pode ser usado com:

```elixir
CodeAssistant.index("/caminho/do/repositorio", limit: 100)
CodeAssistant.search("falha ao buscar autorização", limit: 5)
```

Para buscar os commits relacionados e pedir ao Gemini um diagnóstico:

```elixir
CodeAssistant.ask(
  "O parser não encontrou os dados do PDF",
  provider: CodeAssistant.Embeddings.Gemini,
  limit: 5
)
```

Essa operação usa Gemini em duas etapas: embeddings para recuperar commits
semelhantes e `generateContent` para explicar o problema. Os modelos podem ser
alterados com `embedding_model:`, `generation_model:`,
`GEMINI_EMBEDDING_MODEL` e `GEMINI_GENERATION_MODEL`.

Configure a chave na sessão antes de usar o provedor OpenAI:

```bash
export OPENAI_API_KEY="sua-chave"
```

Se a chave não estiver configurada, a indexação retorna
`{:error, {:no_commits_indexed, ...}}` com o motivo de cada commit, em vez de
silenciar as falhas.

O indexador grava somente SHA, mensagem, autor, data, arquivos alterados,
diff e embedding em `commit_documents`.

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `code_assistant` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:code_assistant, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/code_assistant>.

Referênca: https://www.instagram.com/p/DgzyyjfRxEz/
