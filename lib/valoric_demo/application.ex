defmodule ValoricDemo.Application do
  @moduledoc "Top-level OTP application — the supervision tree IS the product."

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ValoricDemo.Repo,
      {Phoenix.PubSub, name: ValoricDemo.PubSub},
      ValoricDemoWeb.Endpoint,
      ValoricDemo.AgentSupervisor
    ]

    result = Supervisor.start_link(children, strategy: :one_for_one, name: ValoricDemo.Supervisor)

    # Seed demo agents for hackathon presentation (async to avoid blocking startup)
    Task.start(fn ->
      :timer.sleep(1000)
      ValoricDemo.Seeds.seed()
    end)

    result
  end

  @impl true
  def config_change(changed, _new, removed) do
    ValoricDemoWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
