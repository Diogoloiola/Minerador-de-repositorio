defmodule CodeAssistant.Gemini do
  @moduledoc "Geração de respostas usando a Gemini Developer API."

  @behaviour CodeAssistant.Generator

  @endpoint "https://generativelanguage.googleapis.com/v1beta/models/"

  @impl true
  def generate(prompt, opts) do
    api_key = Keyword.get(opts, :api_key, System.get_env("GEMINI_API_KEY"))

    model =
      Keyword.get(
        opts,
        :generation_model,
        Keyword.get(
          opts,
          :model,
          System.get_env("GEMINI_GENERATION_MODEL", "gemini-3.1-flash-lite")
        )
      )

    if is_nil(api_key) or api_key == "" do
      {:error, :missing_gemini_api_key}
    else
      case Req.post("#{@endpoint}#{model}:generateContent",
             headers: [{"x-goog-api-key", api_key}],
             json: %{contents: [%{role: "user", parts: [%{text: prompt}]}]}
           ) do
        {:ok, %{status: 200, body: %{"candidates" => [%{"content" => %{"parts" => parts}} | _]}}} ->
          extract_text(parts)

        {:ok, %{status: status, body: body}} ->
          {:error, {:generation_request_failed, status, body}}

        {:error, reason} ->
          {:error, {:generation_request_failed, reason}}
      end
    end
  end

  defp extract_text(parts) do
    text =
      parts
      |> Enum.flat_map(fn part -> if is_binary(part["text"]), do: [part["text"]], else: [] end)
      |> Enum.join("")

    if text == "", do: {:error, :empty_generation}, else: {:ok, text}
  end
end
