defmodule CodeAssistant.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children =
      if Application.get_env(:code_assistant, :start_repo, true),
        do: [CodeAssistant.Repo],
        else: []

    Supervisor.start_link(children, strategy: :one_for_one, name: CodeAssistant.Supervisor)
  end
end
