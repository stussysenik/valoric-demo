import Config

config :valoric_demo,
  generators: [timestamp_type: :utc_datetime]

config :valoric_demo, ValoricDemoWeb.Endpoint,
  url: [host: "localhost"],
  http: [port: 4100],
  adapter: Phoenix.Endpoint.Cowboy2Adapter,
  secret_key_base: "dev_secret_key_base_valoric_demo_2024_dev_secret_key_base_valoric_demo_2024_dev_secret_key_base_valoric_demo_2024",
  render_errors: [
    formats: [html: ValoricDemoWeb.ErrorHTML],
    layout: false
  ],
  pubsub_server: ValoricDemo.PubSub,
  live_view: [signing_salt: "dev_salt_valoric_2024"]

config :valoric_demo, ValoricDemo.Repo,
  database: "priv/repo/valoric_demo.db",
  pool_size: 5,
  stacktrace: true

config :phoenix, :json_library, Jason

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :template_engines,
  heex: Phoenix.LiveView.HTMLEngine
