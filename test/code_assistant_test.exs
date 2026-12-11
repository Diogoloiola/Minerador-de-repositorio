defmodule CodeAssistantTest do
  use ExUnit.Case

  test "cria embedding local determinístico" do
    assert {:ok, first} = CodeAssistant.Embeddings.Hash.embed("parser de PDF", [])
    assert {:ok, second} = CodeAssistant.Embeddings.Hash.embed("parser de PDF", [])
    assert first == second
    assert length(first) == 128
  end
end
