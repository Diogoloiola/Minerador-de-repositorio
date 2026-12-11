import Config

config :code_assistant, ecto_repos: [CodeAssistant.Repo]

config :code_assistant, CodeAssistant.Repo,
  types: CodeAssistant.PostgrexTypes,
  username: System.get_env("CODE_ASSISTANT_DB_USER", "postgres"),
  password: System.get_env("CODE_ASSISTANT_DB_PASSWORD", "postgres"),
  hostname: System.get_env("CODE_ASSISTANT_DB_HOST", "localhost"),
  database: System.get_env("CODE_ASSISTANT_DB_NAME", "code_assistant_dev"),
  port: String.to_integer(System.get_env("CODE_ASSISTANT_DB_PORT", "5432")),
  pool_size: 10

import_config "#{config_env()}.exs"
