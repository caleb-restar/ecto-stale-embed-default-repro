defmodule Repro.EmbeddedModuleC do
  use Ecto.Schema

  @primary_key false
  embedded_schema do
    field :field_a, :boolean, default: false
    field :field_b, :integer
  end

  def changeset(embedded_c, params), do: Ecto.Changeset.cast(embedded_c, params, [:field_a, :field_b])
end
