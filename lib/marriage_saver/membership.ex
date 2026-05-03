defmodule MarriageSaver.Membership do
  use Ecto.Schema
  import Ecto.Changeset

  schema "memberships" do
    field :name, :string

    belongs_to :user, MarriageSaver.Accounts.User
    belongs_to :couple, MarriageSaver.Couple

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(membership, attrs) do
    membership
    |> cast(attrs, [:name])
    |> validate_required([:name])
  end
end
