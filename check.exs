IO.puts("%Repro.EmbeddedModuleA{}.embedded_b:         #{inspect(%Repro.EmbeddedModuleA{}.embedded_b)}")
IO.puts("%Repro.ModuleA{}.embedded_a.embedded_b:      #{inspect(%Repro.ModuleA{}.embedded_a.embedded_b)}")

result =
  try do
    %Repro.ModuleA{}
    |> Repro.ModuleA.changeset(%{embedded_a: %{embedded_b: %{field_a: true}}})
    |> Ecto.Changeset.apply_action(:insert)
  rescue
    error -> {:raised, error}
  end

case result do
  {:ok, module_a} ->
    IO.puts("OK: #{inspect(module_a.embedded_a.embedded_b)}")

  {:raised, error} ->
    IO.puts("FAIL: " <> Exception.format(:error, error))
    System.halt(1)
end
