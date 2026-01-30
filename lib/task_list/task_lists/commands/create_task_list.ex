defmodule TaskList.TaskLists.Commands.CreateTaskList do
  @derive Jason.Encoder
  defstruct [:task_list_id, :name]
end
