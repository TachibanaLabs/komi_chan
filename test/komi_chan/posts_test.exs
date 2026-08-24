defmodule KomiChan.PostsTest do
  use KomiChan.DataCase, async: true

  alias KomiChan.Posts

  describe "posts" do
    alias KomiChan.Posts.Post

    import KomiChan.PostsFixtures

    @invalid_attrs %{name: nil, text: nil, subject: nil, thread_id: nil}

    test "list_posts/0 returns all posts" do
      post = post_fixture()
      assert [listed] = Posts.list_posts()
      assert listed.id == post.id
      assert listed.thread.id == post.thread_id
    end

    test "list_posts/1 filters posts by thread and applies limit" do
      post = post_fixture()
      assert [listed] = Posts.list_posts(post.thread_id)
      assert listed.id == post.id
      assert Posts.list_posts(post.thread_id, limit: 0) == []
    end

    test "get_post!/1 returns the post with given id" do
      post = post_fixture()
      assert Posts.get_post!(post.id) == post
    end

    test "get_post/1 returns nil for unknown id" do
      assert is_nil(Posts.get_post(0))
    end

    test "create_post/1 with valid data creates a post" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "test board"})

      {:ok, thread} =
        KomiChan.Threads.create_thread(%{title: "test", sticky: false, board_id: board.id})

      valid_attrs = %{
        name: "some name",
        text: "some text",
        subject: "some subject",
        thread_id: thread.id
      }

      assert {:ok, %Post{} = post} = Posts.create_post(valid_attrs)
      assert post.name == "some name"
      assert post.text == "some text"
      assert post.subject == "some subject"
    end

    test "create_post/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Posts.create_post(@invalid_attrs)
    end

    test "create_post/1 with non-existent thread_id returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               Posts.create_post(%{
                 name: "some name",
                 subject: "",
                 text: "some text",
                 thread_id: 0
               })
    end

    test "create_post/1 without a subject creates a post" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "test board"})

      {:ok, thread} =
        KomiChan.Threads.create_thread(%{title: "test", sticky: false, board_id: board.id})

      assert {:ok, %Post{} = post} =
               Posts.create_post(%{
                 name: "some name",
                 subject: "",
                 text: "some text",
                 thread_id: thread.id
               })

      assert is_nil(post.subject)
    end

    test "create_post/1 with text over 5000 chars returns error changeset" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "test board"})

      {:ok, thread} =
        KomiChan.Threads.create_thread(%{title: "test", sticky: false, board_id: board.id})

      assert {:error, %Ecto.Changeset{}} =
               Posts.create_post(%{
                 name: "some name",
                 subject: "some subject",
                 text: String.duplicate("a", 5001),
                 thread_id: thread.id
               })
    end

    test "update_post/2 with valid data updates the post" do
      post = post_fixture()

      update_attrs = %{
        name: "some updated name",
        text: "some updated text",
        subject: "some updated subject"
      }

      assert {:ok, %Post{} = post} = Posts.update_post(post, update_attrs)
      assert post.name == "some updated name"
      assert post.text == "some updated text"
      assert post.subject == "some updated subject"
    end

    test "update_post/2 with invalid data returns error changeset" do
      post = post_fixture()
      assert {:error, %Ecto.Changeset{}} = Posts.update_post(post, @invalid_attrs)
      assert post == Posts.get_post!(post.id)
    end

    test "delete_post/1 deletes the post" do
      post = post_fixture()
      assert {:ok, %Post{}} = Posts.delete_post(post)
      assert_raise Ecto.NoResultsError, fn -> Posts.get_post!(post.id) end
    end

    test "change_post/1 returns a post changeset" do
      post = post_fixture()
      assert %Ecto.Changeset{} = Posts.change_post(post)
    end
  end
end
