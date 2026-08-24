defmodule KomiChanWeb.PostLive.Index do
  use KomiChanWeb, :live_view

  alias KomiChan.Posts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Posts
        <:actions>
          <.button variant="primary" navigate={~p"/posts/new"}>
            <.icon name="hero-plus" /> New Post
          </.button>
        </:actions>
      </.header>

      <.table
        id="posts"
        rows={@streams.posts}
        row_click={fn {_id, post} -> JS.navigate(~p"/posts/#{post}") end}
      >
        <:col :let={{_id, post}} label="Name">{post.name}</:col>
        <:col :let={{_id, post}} label="Subject">{subject_display(post.subject)}</:col>
        <:col :let={{_id, post}} label="Thread">{post.thread.title}</:col>
        <:col :let={{_id, post}} label="Text">
          <span class="line-clamp-2">{post.text}</span>
        </:col>
        <:action :let={{_id, post}}>
          <div class="sr-only">
            <.link navigate={~p"/posts/#{post}"}>Show</.link>
          </div>
          <.link navigate={~p"/posts/#{post}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, post}}>
          <.link
            phx-click={JS.push("delete", value: %{id: post.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Posts")
     |> stream(:posts, list_posts())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    case Posts.get_post(id) do
      nil ->
        {:noreply, put_flash(socket, :error, "Post not found")}

      post ->
        case Posts.delete_post(post) do
          {:ok, _} -> {:noreply, stream_delete(socket, :posts, post)}
          {:error, _} -> {:noreply, put_flash(socket, :error, "Could not delete post")}
        end
    end
  end

  defp subject_display(subject) when subject in [nil, ""], do: "(no subject)"
  defp subject_display(subject), do: subject

  defp list_posts do
    Posts.list_posts()
  end
end
