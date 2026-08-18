defmodule ValoricDemoWeb.Router do
  @moduledoc "Router — single page dashboard."

  use Phoenix.Router
  import Phoenix.LiveView.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ValoricDemoWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  scope "/", ValoricDemoWeb do
    pipe_through :browser
    live "/", DashboardLive, :index
  end
end
