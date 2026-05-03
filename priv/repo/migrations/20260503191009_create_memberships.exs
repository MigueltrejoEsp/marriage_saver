defmodule MarriageSaver.Repo.Migrations.CreateMemberships do
  use Ecto.Migration

  def change do
    create table(:memberships) do
      add :name, :string
      add :user_id, references(:users, on_delete: :nothing)
      add :couple_id, references(:couples, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:memberships, [:user_id])
    create index(:memberships, [:couple_id])
  end
end
