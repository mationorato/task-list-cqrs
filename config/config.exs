# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :task_list,
  ecto_repos: [TaskList.Repo],
  event_stores: [TaskList.EventStore],
  generators: [timestamp_type: :utc_datetime]

# Configures the endpoint
config :task_list, TaskListWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: TaskListWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: TaskList.PubSub,
  live_view: [signing_salt: "PHTPb3tQ"]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
