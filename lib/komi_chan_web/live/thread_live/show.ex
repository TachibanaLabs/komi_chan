defmodule KomiChanWeb.ThreadLive.Show do
  use KomiChanWeb, :live_view

  alias KomiChan.Posts
  alias KomiChan.Threads

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Thread {@thread.id}
        <:subtitle>This is a thread record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/threads"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/threads/#{@thread}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit thread
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Title">{@thread.title}</:item>
        <:item title="Sticky">{@thread.sticky}</:item>
      </.list>

      <.header>
        Posts
        <:actions>
          <.button variant="primary" navigate={~p"/posts/new"}>
            <.icon name="hero-plus" /> New Post
          </.button>
        </:actions>
      </.header>

      <%= if @posts_empty? do %>
        <div class="text-sm text-base-content/60">No posts yet.</div>
      <% end %>

      <div id="thread-posts" phx-update="stream">
        <div
          :for={{id, post} <- @streams.posts}
          id={id}
          class="rounded-box border border-base-300 bg-base-200 p-4 space-y-1"
        >
          <div class="flex items-baseline gap-2">
            <span class="text-sm font-semibold">{post.name}</span>
            <span class="text-sm text-base-content/70">{subject_display(post.subject)}</span>
          </div>
          <p class="text-sm whitespace-pre-line">{post.text}</p>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    case Threads.get_thread(id) do
      nil ->
        {:ok, socket |> put_flash(:error, "Thread not found") |> push_navigate(to: ~p"/threads")}

      thread ->
        posts = Posts.list_posts(thread.id)

        {:ok,
         socket
         |> assign(:page_title, "Show Thread")
         |> assign(:thread, thread)
         |> assign(:posts_empty?, posts == [])
         |> stream(:posts, posts)}
    end
  end

  defp subject_display(subject) when subject in [nil, ""], do: "(no subject)"
  defp subject_display(subject), do: subject
end
