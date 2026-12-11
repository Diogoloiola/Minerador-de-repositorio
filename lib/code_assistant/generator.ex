defmodule CodeAssistant.Generator do
  @callback generate(String.t(), keyword()) :: {:ok, String.t()} | {:error, term()}
end
