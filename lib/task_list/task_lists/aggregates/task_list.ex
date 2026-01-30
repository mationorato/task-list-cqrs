defmodule TaskList.TaskLists.Aggregates.TaskList do
  defstruct [:task_list_id, :name, tasks: %{}]

  alias TaskList.TaskLists.Commands.{
    CreateTaskList,
    CreateTask,
    CompleteTask,
    UncompleteTask,
    ArchiveTask
  }

  alias TaskList.TaskLists.Events.{
    TaskListCreated,
    TaskCreated,
    TaskCompleted,
    TaskUncompleted,
    TaskArchived
  }

  # Execute commands

  def execute(%__MODULE__{task_list_id: nil}, %CreateTaskList{} = cmd) do
    %TaskListCreated{
      task_list_id: cmd.task_list_id,
      name: cmd.name
    }
  end

  def execute(%__MODULE__{task_list_id: nil}, _cmd) do
    {:error, :task_list_not_found}
  end

  def execute(%__MODULE__{}, %CreateTaskList{}) do
    {:error, :task_list_already_exists}
  end

  def execute(%__MODULE__{task_list_id: task_list_id}, %CreateTask{} = cmd) do
    %TaskCreated{
      task_list_id: task_list_id,
      task_id: cmd.task_id,
      title: cmd.title
    }
  end

  def execute(%__MODULE__{task_list_id: task_list_id, tasks: tasks}, %CompleteTask{} = cmd) do
    case Map.get(tasks, cmd.task_id) do
      nil ->
        {:error, :task_not_found}

      %{completed: true} ->
        {:error, :task_already_completed}

      %{archived: true} ->
        {:error, :task_archived}

      _task ->
        %TaskCompleted{
          task_list_id: task_list_id,
          task_id: cmd.task_id
        }
    end
  end

  def execute(%__MODULE__{task_list_id: task_list_id, tasks: tasks}, %UncompleteTask{} = cmd) do
    case Map.get(tasks, cmd.task_id) do
      nil ->
        {:error, :task_not_found}

      %{completed: false} ->
        {:error, :task_not_completed}

      %{archived: true} ->
        {:error, :task_archived}

      _task ->
        %TaskUncompleted{
          task_list_id: task_list_id,
          task_id: cmd.task_id
        }
    end
  end

  def execute(%__MODULE__{task_list_id: task_list_id, tasks: tasks}, %ArchiveTask{} = cmd) do
    case Map.get(tasks, cmd.task_id) do
      nil ->
        {:error, :task_not_found}

      %{archived: true} ->
        {:error, :task_already_archived}

      _task ->
        %TaskArchived{
          task_list_id: task_list_id,
          task_id: cmd.task_id
        }
    end
  end

  # Apply events

  def apply(%__MODULE__{} = state, %TaskListCreated{} = event) do
    %__MODULE__{
      state
      | task_list_id: event.task_list_id,
        name: event.name
    }
  end

  def apply(%__MODULE__{tasks: tasks} = state, %TaskCreated{} = event) do
    task = %{
      task_id: event.task_id,
      title: event.title,
      completed: false,
      archived: false
    }

    %__MODULE__{state | tasks: Map.put(tasks, event.task_id, task)}
  end

  def apply(%__MODULE__{tasks: tasks} = state, %TaskCompleted{} = event) do
    updated_tasks = update_in(tasks, [event.task_id, :completed], fn _ -> true end)
    %__MODULE__{state | tasks: updated_tasks}
  end

  def apply(%__MODULE__{tasks: tasks} = state, %TaskUncompleted{} = event) do
    updated_tasks = update_in(tasks, [event.task_id, :completed], fn _ -> false end)
    %__MODULE__{state | tasks: updated_tasks}
  end

  def apply(%__MODULE__{tasks: tasks} = state, %TaskArchived{} = event) do
    updated_tasks = update_in(tasks, [event.task_id, :archived], fn _ -> true end)
    %__MODULE__{state | tasks: updated_tasks}
  end
end
