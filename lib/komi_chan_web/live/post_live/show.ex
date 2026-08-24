defmodule KomiChanWeb.PostLive.Show do
  use KomiChanWeb, :live_view

  alias KomiChan.Posts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Post {@post.id}
        <:subtitle>This is a post record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/posts"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/posts/#{@post}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit post
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@post.name}</:item>
        <:item title="Subject">{subject_display(@post.subject)}</:item>
        <:item title="Text">{@post.text}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Posts.get_post(id) do
      nil ->
        {:ok, socket |> put_flash(:error, "Post not found") |> push_navigate(to: ~p"/posts")}

      post ->
        {:ok,
         socket
         |> assign(:page_title, "Show Post")
         |> assign(:post, post)}
    end
  end

  defp subject_display(subject) when subject in [nil, ""], do: "(no subject)"
  defp subject_display(subject), do: subject
end
