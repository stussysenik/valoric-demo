defmodule ValoricDemoWeb.Layouts do
  @moduledoc "Root layout — Tachyons + Alpine.js via CDN, zero build."

  use ValoricDemoWeb, :html

  def root(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en" class="h-full">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Valoric — Agentic Infrastructure</title>
        <meta name="csrf-token" content={get_csrf_token()} />
        <link
          rel="stylesheet"
          href="https://unpkg.com/tachyons@4.12.0/css/tachyons.min.css"
        />
        <script defer src="https://unpkg.com/alpinejs@3.x.x/dist/cdn.min.js">
        </script>
      </head>
      <body class="h-full bg-near-white sans-serif">
        <%= @inner_content %>
      </body>
    </html>
    """
  end

  def app(assigns) do
    ~H"""
    <%= @inner_content %>
    """
  end
end
