defmodule ValoricDemo do
  @moduledoc """
  Valoric public API — the context boundary.
  """

  alias ValoricDemo.AgentSupervisor
  alias ValoricDemo.Agent

  @doc "Deploy a new agent under supervision."
  def deploy_agent(name, provider_chain \\ [{:stub, "default"}]) do
    AgentSupervisor.start_agent(name, provider_chain)
  end

  @doc "List all running agents."
  def list_agents do
    AgentSupervisor.list_agents()
  end

  @doc "Process a prompt through an agent."
  def invoke(agent_id, prompt) do
    Agent.process_prompt(agent_id, prompt)
  end

  @doc "Simulate an agent crash (demo only)."
  def crash(agent_id) do
    Agent.crash(agent_id)
  end
end
