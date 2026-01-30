defmodule TaskList.TaskLists.Queries.TaskListQueries do
  import Ecto.Query
  alias TaskList.Repo
  alias TaskList.TaskLists.Projections.{TaskList, Task}

  def list_task_lists do
    Repo.all(TaskList)
  end

  def get_task_list(id) do
    TaskList
    |> Repo.get(id)
    |> Repo.preload(tasks: from(t in Task, where: t.archived == false, order_by: [asc: t.inserted_at]))
  end

  def get_archived_tasks(task_list_id) do
    Task
    |> where([t], t.task_list_id == ^task_list_id and t.archived == true)
    |> order_by([t], asc: t.inserted_at)
    |> Repo.all()
  end
end
