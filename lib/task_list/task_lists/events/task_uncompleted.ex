defmodule TaskList.TaskLists.Events.TaskUncompleted do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id]
end
