defmodule KomiChan.Posts do
  @moduledoc """
  The Posts context.
  """

  alias KomiChan.Repo

  alias KomiChan.Posts.Post

  import Ecto.Query

  @default_limit 100

  @doc """
  Returns the list of posts, ordered by recency (asc).

  Optionally filters to a single thread.

  ## Examples

      iex> list_posts()
      [%Post{}, ...]

      iex> list_posts(thread.id)
      [%Post{}, ...]

  """
  def list_posts(thread_id \\ nil, opts \\ []) do
    Post
    |> maybe_filter_by_thread(thread_id)
    |> order_by([p], asc: p.inserted_at)
    |> preload(:thread)
    |> limit(^Keyword.get(opts, :limit, @default_limit))
    |> Repo.all()
  end

  defp maybe_filter_by_thread(query, nil), do: query
  defp maybe_filter_by_thread(query, thread_id), do: where(query, [p], p.thread_id == ^thread_id)

  @doc """
  Gets a single post.

  Returns `nil` if the Post does not exist.

  ## Examples

      iex> get_post(123)
      %Post{}

      iex> get_post(456)
      nil

  """
  def get_post(id), do: Repo.get(Post, id)

  @doc """
  Gets a single post.

  Raises `Ecto.NoResultsError` if the Post does not exist.

  ## Examples

      iex> get_post!(123)
      %Post{}

      iex> get_post!(456)
      ** (Ecto.NoResultsError)

  """
  def get_post!(id), do: Repo.get!(Post, id)

  @doc """
  Creates a post.

  ## Examples

      iex> create_post(%{field: value})
      {:ok, %Post{}}

      iex> create_post(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_post(attrs) do
    %Post{}
    |> Post.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a post.

  ## Examples

      iex> update_post(post, %{field: new_value})
      {:ok, %Post{}}

      iex> update_post(post, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_post(%Post{} = post, attrs) do
    post
    |> Post.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a post.

  ## Examples

      iex> delete_post(post)
      {:ok, %Post{}}

      iex> delete_post(post)
      {:error, %Ecto.Changeset{}}

  """
  def delete_post(%Post{} = post) do
    Repo.delete(post)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking post changes.

  ## Examples

      iex> change_post(post)
      %Ecto.Changeset{data: %Post{}}

  """
  def change_post(%Post{} = post, attrs \\ %{}) do
    Post.changeset(post, attrs)
  end
end
