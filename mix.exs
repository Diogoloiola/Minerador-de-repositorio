defmodule CodeAssistant.MixProject do
  use Mix.Project

  def project do
    [
      app: :code_assistant,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {CodeAssistant.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ecto_sql, "~> 3.13"},
      {:pgvector, "~> 0.4.0"},
      {:postgrex, ">= 0.0.0"},
      {:req, "~> 0.5"}
    ]
  end
end
