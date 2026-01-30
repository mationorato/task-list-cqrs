defmodule TaskListWeb.FallbackController do
  use TaskListWeb, :controller

  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Not found")
  end

  def call(conn, {:error, :task_list_not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task list not found")
  end

  def call(conn, {:error, :task_not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task not found")
  end

  def call(conn, {:error, :task_list_already_exists}) do
    conn
    |> put_status(:conflict)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task list already exists")
  end

  def call(conn, {:error, :task_already_completed}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task is already completed")
  end

  def call(conn, {:error, :task_not_completed}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task is not completed")
  end

  def call(conn, {:error, :task_archived}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task is archived")
  end

  def call(conn, {:error, :task_already_archived}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Task is already archived")
  end

  def call(conn, {:error, :invalid_command_type}) do
    conn
    |> put_status(:bad_request)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: "Invalid command type")
  end

  def call(conn, {:error, :duplicate_command}) do
    conn
    |> put_status(:ok)
    |> put_view(json: TaskListWeb.CommandJSON)
    |> render(:accepted, message: "Command already processed")
  end

  def call(conn, {:error, reason}) when is_atom(reason) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: to_string(reason))
  end

  def call(conn, {:error, reason}) do
    conn
    |> put_status(:internal_server_error)
    |> put_view(json: TaskListWeb.ErrorJSON)
    |> render(:error, message: inspect(reason))
  end
end
