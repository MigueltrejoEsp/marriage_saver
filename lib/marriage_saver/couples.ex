defmodule MarriageSaver.Couples do
  @moduledoc """
  The Couples context.

  Enforces business rules:
    - A user can belong to at most one couple at a time (enforced at DB level
      via unique index on couple_memberships.user_id).
    - A couple can have at most two members (enforced here via a transactional
      advisory lock to prevent race conditions).
  """

  import Ecto.Query, warn: false

  alias MarriageSaver.Repo
  alias MarriageSaver.Couple
  alias MarriageSaver.CoupleMembership

  @max_members 2

  @doc """
  Creates a couple and adds the creating user as the first member,
  within a single transaction.

  Returns `{:ok, %Couple{}}` on success, or `{:error, changeset}` on failure.
  """
  def create_couple(attrs, user_scope) do
    Repo.transact(fn ->
      with {:ok, couple} <- do_insert_couple(attrs, user_scope),
           {:ok, _membership} <- do_add_member(couple.id, user_scope.user.id) do
        {:ok, couple}
      end
    end)
  end

  @doc """
  Adds a user to an existing couple.

  Returns `{:ok, %CoupleMembership{}}` on success.
  Returns `{:error, :couple_full}` if the couple already has #{@max_members} members.
  Returns `{:error, changeset}` if the user is already in a couple.
  """
  def add_member_to_couple(couple_id, user_scope) do
    Repo.transact(fn ->
      # Advisory lock scoped to this transaction; automatically released on
      # commit or rollback. Serializes concurrent membership inserts for the
      # same couple to prevent the count-then-insert race condition.
      Repo.query!("SELECT pg_advisory_xact_lock($1)", [couple_id])

      member_count =
        Repo.aggregate(
          from(m in CoupleMembership, where: m.couple_id == ^couple_id),
          :count
        )

      if member_count >= @max_members do
        {:error, :couple_full}
      else
        do_add_member(couple_id, user_scope.user.id)
      end
    end)
  end

  @doc """
  Returns the couple the given user belongs to, or nil if they have none.
  """
  def get_couple_for_user(user_scope) do
    Repo.one(
      from c in Couple,
        join: m in CoupleMembership,
        on: m.couple_id == c.id,
        where: m.user_id == ^user_scope.user.id
    )
  end

  # Private helpers

  defp do_insert_couple(attrs, user_scope) do
    %Couple{}
    |> Couple.changeset(attrs, user_scope)
    |> Repo.insert()
  end

  defp do_add_member(couple_id, user_id) do
    %CoupleMembership{}
    |> CoupleMembership.changeset(%{
        couple_id: couple_id,
        user_id: user_id,
        joined_at: DateTime.utc_now(:second)
      })
    |> Repo.insert()
  end
end
