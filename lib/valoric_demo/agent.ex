defmodule ValoricDemo.Agent do
  @moduledoc """
  The agent GenServer — supervised, state-machine-driven, cost-tracking.

  States: :idle → :running → :idle | :paused | :failed | :completed
  """

  use GenServer, restart: :transient

  alias ValoricDemo.Providers

  defstruct [
    :id,
    :name,
    :provider_chain,
    state: :idle,
    spend: %{dollars: 0.0, tokens: 0},
    context: [],
    last_output: nil
  ]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          provider_chain: list(),
          state: atom(),
          spend: map(),
          context: list(),
          last_output: String.t() | nil
        }

  # ── Client API ──────────────────────────────────────────────────

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts)
  end

  def state(pid) when is_pid(pid), do: GenServer.call(pid, :get_state)
  def spend(pid) when is_pid(pid), do: GenServer.call(pid, :get_spend)
  def get_info(pid) when is_pid(pid), do: GenServer.call(pid, :get_info)

  def process_prompt(pid, prompt) when is_pid(pid) do
    GenServer.call(pid, {:process, prompt}, 30_000)
  end

  def pause(pid) when is_pid(pid), do: GenServer.call(pid, :pause)
  def resume(pid) when is_pid(pid), do: GenServer.call(pid, :resume)

  @doc "Simulate a crash — for demo purposes."
  def crash(pid) when is_pid(pid), do: GenServer.call(pid, :crash)

  # ── Server Callbacks ────────────────────────────────────────────

  @impl true
  def init(opts) do
    state = %__MODULE__{
      id: Keyword.fetch!(opts, :id),
      name: Keyword.fetch!(opts, :name),
      provider_chain: Keyword.get(opts, :provider_chain, [{:stub, "default"}])
    }

    broadcast(state.id, :agent_started, state)
    {:ok, state}
  end

  @impl true
  def handle_call(:get_state, _from, state), do: {:reply, state.state, state}
  def handle_call(:get_spend, _from, state), do: {:reply, state.spend, state}
  def handle_call(:get_info, _from, state), do: {:reply, state, state}

  def handle_call({:process, prompt}, _from, %{state: :idle} = state) do
    broadcast(state.id, :agent_running, state)

    new_context = state.context ++ [%{role: "user", content: prompt}]

    case Providers.process_prompt(state.provider_chain, prompt) do
      {:ok, response} ->
        updated = %{
          state
          | state: :idle,
            context: new_context ++ [%{role: "assistant", content: response.content}],
            spend: %{
              dollars: state.spend.dollars + response.cost_usd,
              tokens: state.spend.tokens + response.tokens_used
            },
            last_output: response.content
        }

        broadcast(state.id, :agent_completed, updated)
        {:reply, {:ok, response}, updated}

      {:error, reason} ->
        updated = %{state | state: :failed, context: new_context}
        broadcast(state.id, :agent_failed, updated)
        {:reply, {:error, reason}, updated}
    end
  end

  def handle_call({:process, _prompt}, _from, state) do
    {:reply, {:error, :not_idle}, state}
  end

  def handle_call(:pause, _from, %{state: idle} = state) when idle in [:idle, :running] do
    {:reply, :ok, %{state | state: :paused}}
  end

  def handle_call(:pause, _from, state), do: {:reply, {:error, :not_pausable}, state}

  def handle_call(:resume, _from, %{state: :paused} = state) do
    {:reply, :ok, %{state | state: :idle}}
  end

  def handle_call(:resume, _from, state), do: {:reply, {:error, :not_paused}, state}

  def handle_call(:crash, _from, _state), do: raise("simulated agent crash")

  # ── Private ─────────────────────────────────────────────────────

  defp broadcast(agent_id, event, state) do
    Phoenix.PubSub.broadcast(
      ValoricDemo.PubSub,
      "agents",
      {event, agent_id, state}
    )
  end
end
