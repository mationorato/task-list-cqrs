defmodule TaskList.TaskLists.Events.TaskArchived do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id]
end
