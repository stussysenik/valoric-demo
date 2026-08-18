defmodule ValoricDemo.Providers do
  @moduledoc """
  Provider gateway — routes prompts through a chain with failover.
  Stub adapter for demo (no API keys needed).
  """

  @type provider :: :stub | :anthropic | :openai | :gemini
  @type model_id :: String.t()
  @type entry :: {provider(), model_id()}

  @doc "Process a prompt through the provider chain with automatic failover."
  @spec process_prompt(list(entry()), String.t()) ::
          {:ok, map()} | {:error, atom()}
  def process_prompt(chain, prompt) do
    Enum.reduce_while(chain, {:error, :all_providers_failed}, fn {provider, model}, _acc ->
      case send_request(provider, model, prompt) do
        {:ok, response} -> {:halt, {:ok, response}}
        {:error, reason} -> {:cont, {:error, reason}}
      end
    end)
  end

  # ── Stub Adapter ────────────────────────────────────────────────

  defp send_request(:stub, model, prompt) do
    response = %{
      content: generate_response(prompt),
      tokens_used: String.length(prompt) |> div(4) |> max(10),
      cost_usd: 0.0,
      provider: :stub,
      model: model,
      latency_ms: 1
    }

    {:ok, response}
  end

  defp send_request(provider, _model, _prompt) do
    {:error, {:provider_not_configured, provider}}
  end

  defp generate_response(prompt) do
    cond do
      String.contains?(prompt, ["calculate", "compute", "math"]) ->
        "The result is 42. (stub response — configure a real provider for actual computation.)"

      String.contains?(prompt, ["write", "story", "creative"]) ->
        "In the BEAM's soft glow, agents live and die and live again. (stub response)"

      String.contains?(prompt, ["analyze", "explain", "why"]) ->
        "The core pattern involves a trade-off between throughput and consistency. (stub response)"

      true ->
        "Agent received: \"#{String.slice(prompt, 0, 80)}...\" — running in stub mode. Set a provider API key for real responses."
    end
  end
end
