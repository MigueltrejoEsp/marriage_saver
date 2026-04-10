defmodule MarriageSaver.Couple do
  use Ecto.Schema
  import Ecto.Changeset

  alias MarriageSaver.Accounts.User
  alias MarriageSaver.CoupleMembership

  schema "couples" do
    field :name, :string
    belongs_to :user, User

    has_many :couple_memberships, CoupleMembership

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(couple, attrs, user_scope) do
    couple
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> put_change(:user_id, user_scope.user.id)
    |> assoc_constraint(:user)
  end
end
