defmodule KomiChan.ThreadsTest do
  use KomiChan.DataCase, async: true

  alias KomiChan.Threads

  describe "threads" do
    alias KomiChan.Threads.Thread

    import KomiChan.ThreadsFixtures

    @invalid_attrs %{title: nil, sticky: nil, board_id: nil}

    test "list_threads/0 returns all threads" do
      thread = thread_fixture()
      assert [listed] = Threads.list_threads()
      assert listed.id == thread.id
      assert listed.board.id == thread.board_id
    end

    test "list_threads/1 filters threads by board" do
      thread = thread_fixture()
      assert [listed] = Threads.list_threads(thread.board_id)
      assert listed.id == thread.id
    end

    test "list_threads/0 orders sticky threads first and applies limit" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "order board"})

      {:ok, regular} =
        KomiChan.Threads.create_thread(%{title: "regular", sticky: false, board_id: board.id})

      {:ok, sticky} =
        KomiChan.Threads.create_thread(%{title: "sticky", sticky: true, board_id: board.id})

      assert [first, second] = Threads.list_threads(board.id)
      assert first.id == sticky.id
      assert second.id == regular.id
      assert [_] = Threads.list_threads(board.id, limit: 1)
    end

    test "get_thread!/1 returns the thread with given id" do
      thread = thread_fixture()
      assert Threads.get_thread!(thread.id) == thread
    end

    test "get_thread/1 returns nil for unknown id" do
      assert is_nil(Threads.get_thread(0))
    end

    test "create_thread/1 with valid data creates a thread" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "test board"})
      valid_attrs = %{title: "some title", sticky: true, board_id: board.id}

      assert {:ok, %Thread{} = thread} = Threads.create_thread(valid_attrs)
      assert thread.title == "some title"
      assert thread.sticky == true
    end

    test "create_thread/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Threads.create_thread(@invalid_attrs)
    end

    test "create_thread/1 with non-existent board_id returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               Threads.create_thread(%{title: "some title", sticky: false, board_id: 0})
    end

    test "create_thread/1 with title over 200 chars returns error changeset" do
      {:ok, board} = KomiChan.Boards.create_board(%{name: "test board"})

      assert {:error, %Ecto.Changeset{}} =
               Threads.create_thread(%{
                 title: String.duplicate("a", 201),
                 sticky: false,
                 board_id: board.id
               })
    end

    test "update_thread/2 with valid data updates the thread" do
      thread = thread_fixture()
      update_attrs = %{title: "updated title", sticky: false}

      assert {:ok, %Thread{} = thread} = Threads.update_thread(thread, update_attrs)
      assert thread.title == "updated title"
      assert thread.sticky == false
    end

    test "update_thread/2 with invalid data returns error changeset" do
      thread = thread_fixture()
      assert {:error, %Ecto.Changeset{}} = Threads.update_thread(thread, @invalid_attrs)
      assert thread == Threads.get_thread!(thread.id)
    end

    test "delete_thread/1 deletes the thread" do
      thread = thread_fixture()
      assert {:ok, %Thread{}} = Threads.delete_thread(thread)
      assert_raise Ecto.NoResultsError, fn -> Threads.get_thread!(thread.id) end
    end

    test "delete_thread/1 cascades to posts" do
      thread = thread_fixture()

      {:ok, post} =
        KomiChan.Posts.create_post(%{
          name: "some name",
          subject: "some subject",
          text: "some text",
          thread_id: thread.id
        })

      assert {:ok, _} = Threads.delete_thread(thread)
      assert_raise Ecto.NoResultsError, fn -> KomiChan.Posts.get_post!(post.id) end
    end

    test "change_thread/1 returns a thread changeset" do
      thread = thread_fixture()
      assert %Ecto.Changeset{} = Threads.change_thread(thread)
    end
  end
end
