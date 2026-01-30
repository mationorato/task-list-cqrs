defmodule TaskList.TaskLists.Projections.Task do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: false}
  @foreign_key_type :binary_id

  schema "tasks" do
    field :title, :string
    field :completed, :boolean, default: false
    field :archived, :boolean, default: false

    belongs_to :task_list, TaskList.TaskLists.Projections.TaskList

    timestamps(type: :utc_datetime)
  end

  def changeset(task, attrs) do
    task
    |> cast(attrs, [:id, :task_list_id, :title, :completed, :archived])
    |> validate_required([:id, :task_list_id, :title])
  end
end
