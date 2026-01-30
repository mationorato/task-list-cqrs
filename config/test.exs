import Config

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :task_list, TaskList.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "task_list_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :task_list, TaskList.EventStore,
  serializer: Commanded.Serialization.JsonSerializer,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "task_list_eventstore_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool_size: 10

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :task_list, TaskListWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "YAuAqz2QTZI/iiMFYBFUZuknwgizZY0aLUwVEU2pEhlyulCyE5LDSxPNjImz1I14",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime
