defmodule TaskList.TaskLists.Events.TaskCreated do
  @derive Jason.Encoder
  defstruct [:task_list_id, :task_id, :title]
end
