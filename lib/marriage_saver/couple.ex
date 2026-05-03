defmodule MarriageSaver.Couple do
  use Ecto.Schema
  import Ecto.Changeset

  schema "couples" do
    field :name, :string
    field :joined_at, :utc_datetime

    belongs_to :user, MarriageSaver.Accounts.User
    has_many :memberships, MarriageSaver.Membership
    many_to_many :users, MarriageSaver.Accounts.User, join_through: MarriageSaver.Membership

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(couple, attrs, user_scope) do
    couple
    |> cast(attrs, [:name, :joined_at])
    |> validate_required([:name, :joined_at])
    |> put_change(:user_id, user_scope.user.id)
  end
end
