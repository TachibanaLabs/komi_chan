defmodule KomiChan.Threads do
  @moduledoc """
  The Threads context.
  """

  alias KomiChan.Repo

  alias KomiChan.Threads.Thread

  import Ecto.Query

  @default_limit 100

  @doc """
  Returns the list of threads, ordered by sticky (desc) then recency (desc).

  Optionally filters to a single board.

  ## Examples

      iex> list_threads()
      [%Thread{}, ...]

      iex> list_threads(board.id)
      [%Thread{}, ...]

  """
  def list_threads(board_id \\ nil, opts \\ []) do
    Thread
    |> maybe_filter_by_board(board_id)
    |> order_by([t], desc: t.sticky, desc: t.inserted_at)
    |> preload(:board)
    |> limit(^Keyword.get(opts, :limit, @default_limit))
    |> Repo.all()
  end

  defp maybe_filter_by_board(query, nil), do: query
  defp maybe_filter_by_board(query, board_id), do: where(query, [t], t.board_id == ^board_id)

  @doc """
  Gets a single thread.

  Returns `nil` if the Thread does not exist.

  ## Examples

      iex> get_thread(123)
      %Thread{}

      iex> get_thread(456)
      nil

  """
  def get_thread(id), do: Repo.get(Thread, id)

  @doc """
  Gets a single thread.

  Raises `Ecto.NoResultsError` if the Thread does not exist.

  ## Examples

      iex> get_thread!(123)
      %Thread{}

      iex> get_thread!(456)
      ** (Ecto.NoResultsError)

  """
  def get_thread!(id), do: Repo.get!(Thread, id)

  @doc """
  Creates a thread.

  ## Examples

      iex> create_thread(%{field: value})
      {:ok, %Thread{}}

      iex> create_thread(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_thread(attrs) do
    %Thread{}
    |> Thread.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a thread.

  ## Examples

      iex> update_thread(thread, %{field: new_value})
      {:ok, %Thread{}}

      iex> update_thread(thread, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_thread(%Thread{} = thread, attrs) do
    thread
    |> Thread.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a thread.

  ## Examples

      iex> delete_thread(thread)
      {:ok, %Thread{}}

      iex> delete_thread(thread)
      {:error, %Ecto.Changeset{}}

  """
  def delete_thread(%Thread{} = thread) do
    Repo.delete(thread)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking thread changes.

  ## Examples

      iex> change_thread(thread)
      %Ecto.Changeset{data: %Thread{}}

  """
  def change_thread(%Thread{} = thread, attrs \\ %{}) do
    Thread.changeset(thread, attrs)
  end
end
