# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :marriage_saver, :scopes,
  user: [
    default: true,
    module: MarriageSaver.Accounts.Scope,
    assign_key: :current_scope,
    access_path: [:user, :id],
    schema_key: :user_id,
    schema_type: :id,
    schema_table: :users,
    test_data_fixture: MarriageSaver.AccountsFixtures,
    test_setup_helper: :register_and_log_in_user
  ]

config :daisy_ui_components, translate_function: &MarriageSaver.CoreComponents.translate_error/1

config :marriage_saver,
  ecto_repos: [MarriageSaver.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :marriage_saver, MarriageSaverWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: MarriageSaverWeb.ErrorHTML, json: MarriageSaverWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: MarriageSaver.PubSub,
  live_view: [signing_salt: "3FS8CnWY"]

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :marriage_saver, MarriageSaver.Mailer, adapter: Swoosh.Adapters.Local

config :esbuild,
  path: System.get_env("ESBUILD_PATH"),
  version: System.get_env("ESBUILD_VERSION")

config :tailwind,
  path: System.get_env("TAILWINDCSS_PATH"),
  version: System.get_env("TAILWINDCSS_VERSION")

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  marriage_saver: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.1.12",
  marriage_saver: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
