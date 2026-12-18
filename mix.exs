defmodule Repro.MixProject do
  use Mix.Project

  def project do
    [app: :repro, version: "0.1.0", elixir: "~> 1.15", deps: [{:ecto, "3.15.0"}]]
  end
end
