defmodule TaskList.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      TaskListWeb.Telemetry,
      TaskList.Repo,
      {DNSCluster, query: Application.get_env(:task_list, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: TaskList.PubSub},
      # Commanded application (starts EventStore internally)
      TaskList.App,
      # Projectors
      TaskList.TaskLists.Projectors.TaskListProjector,
      # Start to serve requests, typically the last entry
      TaskListWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: TaskList.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    TaskListWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
