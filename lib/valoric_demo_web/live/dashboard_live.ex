defmodule ValoricDemoWeb.DashboardLive do
  @moduledoc "Real-time agent fleet dashboard — LiveView + PubSub."

  use ValoricDemoWeb, :live_view

  alias ValoricDemo.AgentSupervisor
  alias ValoricDemo.Agent

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(ValoricDemo.PubSub, "agents")
    end

    agents = load_agents()

    {:ok,
     assign(socket,
       agents: agents,
       tab: "fleet",
       total_agents: length(agents),
       active_agents: count_active(agents),
       total_spend: sum_spend(agents),
       total_tokens: sum_tokens(agents),
       form: to_form(%{"name" => ""})
     )}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("change_tab", %{"tab" => tab}, socket) do
    {:noreply, assign(socket, tab: tab)}
  end

  @impl true
  def handle_event("create_agent", %{"name" => name}, socket) when byte_size(name) > 0 do
    AgentSupervisor.start_agent(name)
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       total_agents: length(agents),
       active_agents: count_active(agents),
       tab: "fleet"
     )}
  end

  def handle_event("create_agent", _params, socket) do
    {:noreply, socket}
  end

  def handle_event("process_prompt", %{"agent_id" => id, "prompt" => prompt}, socket)
      when byte_size(prompt) > 0 do
    Agent.process_prompt(id, prompt)
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       total_spend: sum_spend(agents),
       total_tokens: sum_tokens(agents)
     )}
  end

  def handle_event("crash_agent", %{"agent_id" => id}, socket) do
    Agent.crash(id)
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       active_agents: count_active(agents)
     )}
  end

  def handle_event("pause_agent", %{"agent_id" => id}, socket) do
    Agent.pause(id)
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       active_agents: count_active(agents)
     )}
  end

  def handle_event("resume_agent", %{"agent_id" => id}, socket) do
    Agent.resume(id)
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       active_agents: count_active(agents)
     )}
  end

  @impl true
  def handle_info({_event, _agent_id, _agent_state}, socket) do
    agents = load_agents()

    {:noreply,
     assign(socket,
       agents: agents,
       total_agents: length(agents),
       active_agents: count_active(agents),
       total_spend: sum_spend(agents),
       total_tokens: sum_tokens(agents)
     )}
  end

  # ── Private ─────────────────────────────────────────────────────

  defp load_agents do
    DynamicSupervisor.which_children(ValoricDemo.AgentSupervisor)
    |> Enum.map(fn {_id, pid, :worker, _} ->
      agent = Agent.get_info(pid)
      %{id: agent.name, state: agent.state, spend: agent.spend}
    end)
  end

  defp count_active(agents), do: Enum.count(agents, &(&1.state == :idle || &1.state == :running))
  defp sum_spend(agents), do: Enum.reduce(agents, 0.0, &(&1.spend.dollars + &2))
  defp sum_tokens(agents), do: Enum.reduce(agents, 0, &(&1.spend.tokens + &2))

  @impl true
  def render(assigns) do
    ~H"""
    <div class="pa4 mw9 center">
      <header class="flex items-center justify-between mb5 pb3 bb b--light-gray">
        <div>
          <h1 class="f3 f2-ns ma0 fw6 near-black">Valoric</h1>
          <p class="f6 gray ma0 mt1">Agentic Infrastructure — Supervised Agents on the BEAM</p>
        </div>
        <div class="flex items-center gap3">
          <span class="f6 gray">BEAM <%= System.otp_release() %></span>
          <span class="bg-green white f7 ph2 pv1 br-pill">● Nominal</span>
        </div>
      </header>

      <section class="grid grid-cols-2 grid-cols-4-ns gap3 mb5">
        <div class="bg-white pa3 br2 shadow-1 tc">
          <div class="f2 f1-ns fw6 near-black"><%= @total_agents %></div>
          <div class="f6 gray ttu tracked">Total Agents</div>
        </div>
        <div class="bg-white pa3 br2 shadow-1 tc">
          <div class="f2 f1-ns fw6 dark-green"><%= @active_agents %></div>
          <div class="f6 gray ttu tracked">Active</div>
        </div>
        <div class="bg-white pa3 br2 shadow-1 tc">
          <div class="f2 f1-ns fw6 near-black">$<%= Float.round(@total_spend, 4) %></div>
          <div class="f6 gray ttu tracked">Total Spend</div>
        </div>
        <div class="bg-white pa3 br2 shadow-1 tc">
          <div class="f2 f1-ns fw6 near-black"><%= format_number(@total_tokens) %></div>
          <div class="f6 gray ttu tracked">Tokens</div>
        </div>
      </section>

      <nav class="flex gap3 mb4 bb b--light-gray pb2">
        <button
          class={"bg-transparent bn f6 fw6 pointer #{if @tab == "fleet", do: "dark-blue", else: "gray"}"}
          phx-click="change_tab"
          phx-value-tab="fleet"
        >
          Fleet
        </button>
        <button
          class={"bg-transparent bn f6 fw6 pointer #{if @tab == "create", do: "dark-blue", else: "gray"}"}
          phx-click="change_tab"
          phx-value-tab="create"
        >
          Deploy
        </button>
      </nav>

      <%= if @tab == "fleet" do %>
        <%= if @agents == [] do %>
          <div class="tc pa6 gray">
            <p class="f4">No agents deployed.</p>
            <p class="f6">Switch to the Deploy tab to spawn your first agent.</p>
          </div>
        <% else %>
          <div class="overflow-auto">
            <table class="f6 w-100 collapse">
              <thead>
                <tr class="bg-light-gray">
                  <th class="tl pa2 fw6">ID</th>
                  <th class="tl pa2 fw6">State</th>
                  <th class="tr pa2 fw6">Tokens</th>
                  <th class="tr pa2 fw6">Cost</th>
                  <th class="tr pa2 fw6">Actions</th>
                </tr>
              </thead>
              <tbody>
                <%= for agent <- @agents do %>
                  <tr class="bb b--light-gray">
                    <td class="pa2"><span class="mono f7"><%= agent.id %></span></td>
                    <td class="pa2">
                      <span class={"f7 ph2 pv1 br-pill #{state_class(agent.state)}"}>
                        <%= Atom.to_string(agent.state) %>
                      </span>
                    </td>
                    <td class="pa2 tr mono"><%= format_number(agent.spend.tokens) %></td>
                    <td class="pa2 tr mono">$<%= Float.round(agent.spend.dollars, 4) %></td>
                    <td class="pa2 tr">
                      <form phx-submit="process_prompt" class="dib">
                        <input type="hidden" name="agent_id" value={agent.id} />
                        <input
                          class="f7 input-reset ba b--light-gray pa1 w5"
                          name="prompt"
                          placeholder="Prompt..."
                        />
                      </form>
                      <button
                        class="f7 bg-red white bn br1 ph2 pv1 ml2 pointer"
                        phx-click="crash_agent"
                        phx-value-agent_id={agent.id}
                      >
                        Boom
                      </button>
                    </td>
                  </tr>
                <% end %>
              </tbody>
            </table>
          </div>
        <% end %>
      <% end %>

      <%= if @tab == "create" do %>
        <form phx-submit="create_agent" class="bg-white pa4 br2 shadow-1 mw6">
          <label class="db f6 fw6 mb2">Agent Name</label>
          <input
            class="f6 input-reset ba b--light-gray pa2 w-100 mb3"
            name="name"
            placeholder="e.g. support-triage"
            autofocus
          />
          <button class="f6 bg-dark-blue white bn br2 ph3 pv2 pointer">
            Deploy Agent
          </button>
        </form>
      <% end %>

      <footer class="mt5 pt3 bt b--light-gray f7 gray tc">
        Valoric B2B — Supervised agents on the BEAM. Zero-downtime. Tenant-isolated. Cost-attributed.
      </footer>
    </div>
    """
  end

  defp state_class(:idle), do: "bg-light-green dark-green"
  defp state_class(:running), do: "bg-yellow near-black"
  defp state_class(:paused), do: "bg-light-yellow near-black"
  defp state_class(:failed), do: "bg-light-red dark-red"
  defp state_class(:completed), do: "bg-light-blue dark-blue"
  defp state_class(_), do: "bg-light-gray gray"

  defp format_number(n) when is_integer(n) do
    n |> Integer.to_string() |> String.reverse() |> String.graphemes() |> Enum.chunk_every(3) |> Enum.join(",") |> String.reverse()
  end
end
