defmodule ValoricDemo.Seeds do
  @moduledoc "Demo agents — runs on startup for hackathon presentation."

  alias ValoricDemo.AgentSupervisor

  def seed do
    # Wait for AgentSupervisor to be ready
    :timer.sleep(500)

    demo_agents = [
      {"support-triage", [{:stub, "default"}]},
      {"code-reviewer", [{:stub, "default"}]},
      {"data-analyst", [{:stub, "default"}]}
    ]

    Enum.each(demo_agents, fn {name, chain} ->
      AgentSupervisor.start_agent(name, chain)
    end)
  end
end
