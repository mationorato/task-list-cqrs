defmodule TaskList.TaskLists.Router do
  use Commanded.Commands.Router

  alias TaskList.TaskLists.Aggregates.TaskList, as: TaskListAggregate
  alias TaskList.TaskLists.Commands.CreateTaskList
  alias TaskList.TaskLists.Commands.CreateTask
  alias TaskList.TaskLists.Commands.CompleteTask
  alias TaskList.TaskLists.Commands.UncompleteTask
  alias TaskList.TaskLists.Commands.ArchiveTask

  identify(TaskListAggregate, by: :task_list_id)

  dispatch(CreateTaskList, to: TaskListAggregate)
  dispatch(CreateTask, to: TaskListAggregate)
  dispatch(CompleteTask, to: TaskListAggregate)
  dispatch(UncompleteTask, to: TaskListAggregate)
  dispatch(ArchiveTask, to: TaskListAggregate)
end
