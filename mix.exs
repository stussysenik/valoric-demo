defmodule ValoricDemo.MixProject do
  use Mix.Project

  def project do
    [
      app: :valoric_demo,
      version: "0.1.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger, :runtime_tools],
      mod: {ValoricDemo.Application, []}
    ]
  end

  defp deps do
    [
      {:phoenix, "~> 1.7"},
      {:phoenix_live_view, "~> 0.20"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_html_helpers, "~> 1.0"},
      {:phoenix_pubsub, "~> 2.1"},
      {:ecto_sqlite3, "~> 0.12"},
      {:ecto, "~> 3.11"},
      {:jason, "~> 1.4"},
      {:swoosh, "~> 1.15"},
      {:finch, "~> 0.18"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 0.22"},
      {:hackney, "~> 1.20"},
      {:plug_cowboy, "~> 2.6"},
      {:plug, "~> 1.15"}
    ]
  end
end
