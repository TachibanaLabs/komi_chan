defmodule KomiChan.ThreadsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `KomiChan.Threads` context.
  """

  @doc """
  Generate a thread.
  """
  def thread_fixture(attrs \\ %{}) do
    board_id = Map.get(attrs, :board_id) || default_board_id()

    {:ok, thread} =
      attrs
      |> Enum.into(%{
        title: "some title",
        sticky: true,
        board_id: board_id
      })
      |> KomiChan.Threads.create_thread()

    thread
  end

  defp default_board_id do
    {:ok, board} = KomiChan.Boards.create_board(%{name: unique_board_name()})
    board.id
  end

  defp unique_board_name, do: "board-#{System.unique_integer([:positive])}"
end
