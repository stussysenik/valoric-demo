defmodule ValoricDemo.Repo do
  @moduledoc "Ecto repo — SQLite backend, zero setup."

  use Ecto.Repo,
    otp_app: :valoric_demo,
    adapter: Ecto.Adapters.SQLite3
end
