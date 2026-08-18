defmodule ValoricDemoWeb.Endpoint do
  @moduledoc "Phoenix endpoint — HTTP + WebSocket."

  use Phoenix.Endpoint, otp_app: :valoric_demo

  @session_options [
    store: :cookie,
    key: "_valoric_demo_key",
    signing_salt: "dev_salt",
    same_site: "Lax"
  ]

  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]

  plug Plug.Static,
    at: "/",
    from: :valoric_demo,
    gzip: false,
    only: ~w(assets fonts images favicon.ico robots.txt)

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options
  plug ValoricDemoWeb.Router
end
