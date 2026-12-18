defmodule Repro.EmbeddedModuleA do
  use Ecto.Schema

  @primary_key false
  embedded_schema do
    embeds_one :embedded_b, Repro.EmbeddedModuleB, defaults_to_struct: true, on_replace: :update
  end

  def changeset(embedded_a, params) do
    embedded_a
    |> Ecto.Changeset.cast(params, [])
    |> Ecto.Changeset.cast_embed(:embedded_b)
  end
end
