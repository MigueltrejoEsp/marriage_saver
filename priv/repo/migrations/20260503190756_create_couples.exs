defmodule MarriageSaver.Repo.Migrations.CreateCouples do
  use Ecto.Migration

  def change do
    create table(:couples) do
      add :name, :string
      add :joined_at, :utc_datetime
      add :user_id, references(:users, type: :id, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:couples, [:user_id])
  end
end
