defmodule TaskList.TaskLists.Projectors.TaskListProjector do
  use Commanded.Projections.Ecto,
    application: TaskList.App,
    repo: TaskList.Repo,
    name: "TaskList.TaskLists.Projectors.TaskListProjector"

  alias TaskList.TaskLists.Events.{
    TaskListCreated,
    TaskCreated,
    TaskCompleted,
    TaskUncompleted,
    TaskArchived
  }

  alias TaskList.TaskLists.Projections.{TaskList, Task}

  project(%TaskListCreated{} = event, _metadata, fn multi ->
    Ecto.Multi.insert(
      multi,
      :task_list,
      %TaskList{
        id: event.task_list_id,
        name: event.name
      },
      on_conflict: :nothing
    )
  end)

  project(%TaskCreated{} = event, _metadata, fn multi ->
    Ecto.Multi.insert(
      multi,
      :task,
      %Task{
        id: event.task_id,
        task_list_id: event.task_list_id,
        title: event.title,
        completed: false,
        archived: false
      },
      on_conflict: :nothing
    )
  end)

  project(%TaskCompleted{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :task,
      from(t in Task, where: t.id == ^event.task_id),
      set: [completed: true, updated_at: DateTime.utc_now()]
    )
  end)

  project(%TaskUncompleted{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :task,
      from(t in Task, where: t.id == ^event.task_id),
      set: [completed: false, updated_at: DateTime.utc_now()]
    )
  end)

  project(%TaskArchived{} = event, _metadata, fn multi ->
    Ecto.Multi.update_all(
      multi,
      :task,
      from(t in Task, where: t.id == ^event.task_id),
      set: [archived: true, updated_at: DateTime.utc_now()]
    )
  end)
end
