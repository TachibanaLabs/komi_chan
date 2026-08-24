defmodule KomiChanWeb.BoardLive.Show do
  use KomiChanWeb, :live_view

  alias KomiChan.Boards
  alias KomiChan.Threads

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Board {@board.id}
        <:subtitle>This is a board record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/boards"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/boards/#{@board}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit board
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@board.name}</:item>
      </.list>

      <.header>
        Threads
        <:actions>
          <.button variant="primary" navigate={~p"/threads/new"}>
            <.icon name="hero-plus" /> New Thread
          </.button>
        </:actions>
      </.header>

      <.table
        id="board-threads"
        rows={@streams.threads}
        row_click={fn {_id, thread} -> JS.navigate(~p"/threads/#{thread}") end}
      >
        <:col :let={{_id, thread}} label="Title">{thread.title}</:col>
        <:col :let={{_id, thread}} label="Sticky">{thread.sticky}</:col>
        <:action :let={{_id, thread}}>
          <.link navigate={~p"/threads/#{thread}"}>Show</.link>
          <.link navigate={~p"/threads/#{thread}/edit"}>Edit</.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Boards.get_board(id) do
      nil ->
        {:ok, socket |> put_flash(:error, "Board not found") |> push_navigate(to: ~p"/boards")}

      board ->
        {:ok,
         socket
         |> assign(:page_title, "Show Board")
         |> assign(:board, board)
         |> stream(:threads, Threads.list_threads(board.id))}
    end
  end
end
