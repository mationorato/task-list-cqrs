defmodule TaskListWeb.Router do
  use TaskListWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
    plug CORSPlug, origin: ["http://localhost:3000"]
  end

  scope "/api", TaskListWeb do
    pipe_through :api

    # Commands (write side)
    post "/commands", CommandController, :execute

    # Queries (read side)
    get "/queries/task-lists", QueryController, :list_task_lists
    get "/queries/task-lists/:id", QueryController, :get_task_list
    get "/queries/task-lists/:id/archived", QueryController, :get_archived_tasks
  end
end
