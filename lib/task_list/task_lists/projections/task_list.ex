defmodule TaskList.TaskLists.Projections.TaskList do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: false}
  @foreign_key_type :binary_id

  schema "task_lists" do
    field :name, :string

    has_many :tasks, TaskList.TaskLists.Projections.Task, foreign_key: :task_list_id

    timestamps(type: :utc_datetime)
  end

  def changeset(task_list, attrs) do
    task_list
    |> cast(attrs, [:id, :name])
    |> validate_required([:id, :name])
  end
end
