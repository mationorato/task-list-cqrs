defmodule TaskListWeb.CommandJSON do
  def accepted(%{command_id: command_id, duplicate: true}) do
    %{
      status: "accepted",
      command_id: command_id,
      message: "Command already processed"
    }
  end

  def accepted(%{command_id: command_id}) do
    %{
      status: "accepted",
      command_id: command_id
    }
  end
end
