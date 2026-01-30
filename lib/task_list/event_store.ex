defmodule TaskList.EventStore do
  use EventStore, otp_app: :task_list

  def init(config) do
    {:ok, config}
  end
end
