defmodule CodeAssistant.Embeddings.Hash do
  @behaviour CodeAssistant.Embeddings
  @dimensions 128

  @impl true
  def embed(text, _opts) do
    vector =
      text
      |> String.downcase()
      |> String.split(~r/[^\p{L}\p{N}_]+/u, trim: true)
      |> Enum.reduce(List.duplicate(0.0, @dimensions), fn token, acc ->
        List.update_at(acc, :erlang.phash2(token, @dimensions), &(&1 + 1.0))
      end)

    norm = :math.sqrt(Enum.reduce(vector, 0.0, &(&1 * &1 + &2)))
    {:ok, if(norm == 0.0, do: vector, else: Enum.map(vector, &(&1 / norm)))}
  end
end
