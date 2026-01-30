defmodule TaskListWeb.CommandController do
  use TaskListWeb, :controller

  alias TaskList.App
  alias TaskList.TaskLists.Commands.{
    CreateTaskList,
    CreateTask,
    CompleteTask,
    UncompleteTask,
    ArchiveTask
  }

  action_fallback TaskListWeb.FallbackController

  # Simple in-memory idempotency store (use ETS or database in production)
  @idempotency_table :command_idempotency

  def init_idempotency_store do
    case :ets.whereis(@idempotency_table) do
      :undefined ->
        :ets.new(@idempotency_table, [:set, :public, :named_table])
      _ref ->
        :ok
    end
  end

  def execute(conn, %{"command_id" => command_id, "type" => type, "payload" => payload}) do
    init_idempotency_store()

    case check_idempotency(command_id) do
      :ok ->
        with {:ok, command} <- build_command(type, payload),
             :ok <- App.dispatch(command) do
          mark_processed(command_id)

          conn
          |> put_status(:accepted)
          |> render(:accepted, command_id: command_id)
        end

      :duplicate ->
        conn
        |> put_status(:ok)
        |> render(:accepted, command_id: command_id, duplicate: true)
    end
  end

  def execute(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Invalid command format. Required: command_id, type, payload")
  end

  defp check_idempotency(command_id) do
    case :ets.lookup(@idempotency_table, command_id) do
      [] -> :ok
      _ -> :duplicate
    end
  end

  defp mark_processed(command_id) do
    :ets.insert(@idempotency_table, {command_id, DateTime.utc_now()})
  end

  defp build_command("CreateTaskList", %{"task_list_id" => id, "name" => name}) do
    {:ok, %CreateTaskList{task_list_id: id, name: name}}
  end

  defp build_command("CreateTask", %{"task_list_id" => list_id, "task_id" => task_id, "title" => title}) do
    {:ok, %CreateTask{task_list_id: list_id, task_id: task_id, title: title}}
  end

  defp build_command("CompleteTask", %{"task_list_id" => list_id, "task_id" => task_id}) do
    {:ok, %CompleteTask{task_list_id: list_id, task_id: task_id}}
  end

  defp build_command("UncompleteTask", %{"task_list_id" => list_id, "task_id" => task_id}) do
    {:ok, %UncompleteTask{task_list_id: list_id, task_id: task_id}}
  end

  defp build_command("ArchiveTask", %{"task_list_id" => list_id, "task_id" => task_id}) do
    {:ok, %ArchiveTask{task_list_id: list_id, task_id: task_id}}
  end

  defp build_command(_type, _payload) do
    {:error, :invalid_command_type}
  end
end
