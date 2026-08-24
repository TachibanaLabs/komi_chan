defmodule KomiChan.BoardsTest do
  use KomiChan.DataCase, async: true

  alias KomiChan.Boards

  describe "boards" do
    alias KomiChan.Boards.Board

    import KomiChan.BoardsFixtures

    @invalid_attrs %{name: nil}

    test "list_boards/0 returns all boards" do
      board = board_fixture()
      assert Boards.list_boards() == [board]
    end

    test "list_boards/0 orders boards by name and applies limit" do
      board_b = board_fixture(name: "b-name")
      board_a = board_fixture(name: "a-name")

      assert Enum.map(Boards.list_boards(), & &1.id) == [board_a.id, board_b.id]
      assert [_] = Boards.list_boards(limit: 1)
    end

    test "get_board!/1 returns the board with given id" do
      board = board_fixture()
      assert Boards.get_board!(board.id) == board
    end

    test "get_board/1 returns nil for unknown id" do
      assert is_nil(Boards.get_board(0))
    end

    test "create_board/1 with valid data creates a board" do
      valid_attrs = %{name: "some name"}

      assert {:ok, %Board{} = board} = Boards.create_board(valid_attrs)
      assert board.name == "some name"
    end

    test "create_board/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Boards.create_board(@invalid_attrs)
    end

    test "create_board/1 with duplicate name returns error changeset" do
      board_fixture(name: "duplicate name")
      assert {:error, %Ecto.Changeset{}} = Boards.create_board(%{name: "duplicate name"})
    end

    test "create_board/1 with name over 100 chars returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               Boards.create_board(%{name: String.duplicate("a", 101)})
    end

    test "update_board/2 with valid data updates the board" do
      board = board_fixture()
      update_attrs = %{name: "some updated name"}

      assert {:ok, %Board{} = board} = Boards.update_board(board, update_attrs)
      assert board.name == "some updated name"
    end

    test "update_board/2 with invalid data returns error changeset" do
      board = board_fixture()
      assert {:error, %Ecto.Changeset{}} = Boards.update_board(board, @invalid_attrs)
      assert board == Boards.get_board!(board.id)
    end

    test "delete_board/1 deletes the board" do
      board = board_fixture()
      assert {:ok, %Board{}} = Boards.delete_board(board)
      assert_raise Ecto.NoResultsError, fn -> Boards.get_board!(board.id) end
    end

    test "delete_board/1 cascades to threads and posts" do
      board = board_fixture()

      {:ok, thread} =
        KomiChan.Threads.create_thread(%{title: "some title", sticky: false, board_id: board.id})

      {:ok, post} =
        KomiChan.Posts.create_post(%{
          name: "some name",
          subject: "some subject",
          text: "some text",
          thread_id: thread.id
        })

      assert {:ok, _} = Boards.delete_board(board)
      assert_raise Ecto.NoResultsError, fn -> KomiChan.Threads.get_thread!(thread.id) end
      assert_raise Ecto.NoResultsError, fn -> KomiChan.Posts.get_post!(post.id) end
    end

    test "change_board/1 returns a board changeset" do
      board = board_fixture()
      assert %Ecto.Changeset{} = Boards.change_board(board)
    end
  end
end
