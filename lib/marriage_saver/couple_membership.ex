defmodule MarriageSaver.CoupleMembership do
  use Ecto.Schema
  import Ecto.Changeset

  alias MarriageSaver.Couple
  alias MarriageSaver.Accounts.User

  schema "couple_memberships" do
    field :joined_at, :utc_datetime

    belongs_to :couple, Couple
    belongs_to :user, User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(couple_membership, attrs) do
    couple_membership
    |> cast(attrs, [:joined_at, :couple_id, :user_id])
    |> validate_required([:joined_at, :couple_id, :user_id])
    |> assoc_constraint(:couple)
    |> assoc_constraint(:user)
    |> unique_constraint(:user_id,
        name: :couple_memberships_user_id_index,
        message: "user is already a member of a couple")
  end
end
