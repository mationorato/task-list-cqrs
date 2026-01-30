defmodule TaskListWeb.QueryJSON do
  alias TaskList.TaskLists.Projections.{TaskList, Task}

  def task_lists(%{task_lists: task_lists}) do
    %{data: Enum.map(task_lists, &task_list_summary/1)}
  end

  def task_list(%{task_list: task_list}) do
    %{data: task_list_detail(task_list)}
  end

  def tasks(%{tasks: tasks}) do
    %{data: Enum.map(tasks, &task/1)}
  end

  defp task_list_summary(%TaskList{} = tl) do
    %{
      id: tl.id,
      name: tl.name,
      inserted_at: tl.inserted_at,
      updated_at: tl.updated_at
    }
  end

  defp task_list_detail(%TaskList{} = tl) do
    %{
      id: tl.id,
      name: tl.name,
      tasks: Enum.map(tl.tasks, &task/1),
      inserted_at: tl.inserted_at,
      updated_at: tl.updated_at
    }
  end

  defp task(%Task{} = t) do
    %{
      id: t.id,
      task_list_id: t.task_list_id,
      title: t.title,
      completed: t.completed,
      archived: t.archived,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at
    }
  end
end
