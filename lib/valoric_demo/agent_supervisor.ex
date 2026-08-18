defmodule ValoricDemo.AgentSupervisor do
  @moduledoc "Dynamic supervisor for agent processes — one agent = one supervised process."

  use DynamicSupervisor

  def start_link(init_arg) do
    DynamicSupervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @doc "Start a new agent under supervision."
  def start_agent(name, provider_chain \\ [{:stub, "default"}]) do
    spec = %{
      id: name,
      start: {ValoricDemo.Agent, :start_link, [[id: name, name: name, provider_chain: provider_chain]]},
      restart: :transient
    }

    DynamicSupervisor.start_child(__MODULE__, spec)
  end

  @doc "Get all running agents with their state."
  def list_agents do
    DynamicSupervisor.which_children(__MODULE__)
    |> Enum.map(fn {_id, pid, :worker, _} ->
      agent = ValoricDemo.Agent.get_info(pid)
      %{id: agent.name, state: agent.state, spend: agent.spend}
    end)
  end

  @impl true
  def init(_init_arg) do
    DynamicSupervisor.init(strategy: :one_for_one)
  end
end
