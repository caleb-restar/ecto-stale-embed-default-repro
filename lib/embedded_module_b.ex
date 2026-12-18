defmodule Repro.EmbeddedModuleB do
  use Ecto.Schema

  @primary_key false
  embedded_schema do
    field :field_a, :boolean, default: false
  end

  def changeset(embedded_b, params), do: Ecto.Changeset.cast(embedded_b, params, [:field_a])
end
