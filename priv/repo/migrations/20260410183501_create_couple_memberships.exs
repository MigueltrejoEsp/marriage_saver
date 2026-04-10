defmodule MarriageSaver.Repo.Migrations.CreateCoupleMemberships do
  use Ecto.Migration

  def change do
    create table(:couple_memberships) do
      add :joined_at, :utc_datetime
      add :couple_id, references(:couples, on_delete: :delete_all)
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:couple_memberships, [:couple_id])
    create unique_index(:couple_memberships, [:user_id])
  end
end
