defmodule TaskList.TaskLists.Commands.UncompleteTask do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id]
end
