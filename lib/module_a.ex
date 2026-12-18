defmodule Repro.ModuleA do
  use Ecto.Schema

  schema "module_a" do
    embeds_one :embedded_a, Repro.EmbeddedModuleA, defaults_to_struct: true, on_replace: :update
  end

  def changeset(module_a, params) do
    module_a
    |> Ecto.Changeset.cast(params, [])
    |> Ecto.Changeset.cast_embed(:embedded_a)
  end
end
