defmodule MarriageSaver.Repo do
  use Ecto.Repo,
    otp_app: :marriage_saver,
    adapter: Ecto.Adapters.Postgres
end
