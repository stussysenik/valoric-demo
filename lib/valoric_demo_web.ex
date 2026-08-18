defmodule ValoricDemoWeb do
  @moduledoc "Web layer entrypoint."

  def html do
    quote do
      use Phoenix.Component
      import Phoenix.Controller, only: [get_csrf_token: 0]
      import Phoenix.HTML
      import Phoenix.HTML.Form
      alias Phoenix.LiveView.JS
    end
  end

  def live_view do
    quote do
      use Phoenix.LiveView, layout: {ValoricDemoWeb.Layouts, :root}
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      import Phoenix.HTML
      import Phoenix.HTML.Form
      import ValoricDemoWeb.ErrorHelpers
      alias Phoenix.LiveView.JS
    end
  end

  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
