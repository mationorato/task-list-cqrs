defmodule TaskList.TaskLists.Events.TaskListCreated do
  @derive Jason.Encoder
  defstruct [:task_list_id, :name]
end
