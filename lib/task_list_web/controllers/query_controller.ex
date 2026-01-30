defmodule TaskListWeb.QueryController do
  use TaskListWeb, :controller

  alias TaskList.TaskLists.Queries.TaskListQueries

  action_fallback TaskListWeb.FallbackController

  def list_task_lists(conn, _params) do
    task_lists = TaskListQueries.list_task_lists()

    conn
    |> put_status(:ok)
    |> render(:task_lists, task_lists: task_lists)
  end

  def get_task_list(conn, %{"id" => id}) do
    case TaskListQueries.get_task_list(id) do
      nil ->
        {:error, :task_list_not_found}

      task_list ->
        conn
        |> put_status(:ok)
        |> render(:task_list, task_list: task_list)
    end
  end

  def get_archived_tasks(conn, %{"id" => id}) do
    tasks = TaskListQueries.get_archived_tasks(id)

    conn
    |> put_status(:ok)
    |> render(:tasks, tasks: tasks)
  end
end
