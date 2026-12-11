defmodule CodeAssistant.Commit do
  @enforce_keys [:sha, :message, :text]
  defstruct [:sha, :message, :author, :authored_at, :files, :patch, :text, :embedding]
end
