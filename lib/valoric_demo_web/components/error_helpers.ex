defmodule ValoricDemoWeb.ErrorHelpers do
  @moduledoc "Minimal form error helpers — not used in demo, kept for completeness."

  def error_tag(form, field) do
    Enum.map(Keyword.get_values(form.errors, field), fn error ->
      "<span class=\"f7 red db mt1\">#{translate_error(error)}</span>"
    end)
  end

  defp translate_error({msg, opts}) do
    Enum.reduce(opts, msg, fn {key, value}, acc ->
      String.replace(acc, "%{#{key}}", fn _ -> to_string(value) end)
    end)
  end
end
