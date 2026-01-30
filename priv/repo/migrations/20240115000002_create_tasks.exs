defmodule TaskList.Repo.Migrations.CreateTasks do
  use Ecto.Migration

  def change do
    create table(:tasks, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :task_list_id, references(:task_lists, type: :binary_id, on_delete: :delete_all), null: false
      add :title, :string, null: false
      add :completed, :boolean, default: false, null: false
      add :archived, :boolean, default: false, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:tasks, [:task_list_id])
    create index(:tasks, [:task_list_id, :archived])
  end
end
