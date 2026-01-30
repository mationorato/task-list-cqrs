defmodule TaskList.TaskLists.Commands.CreateTask do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id, :title]
end
