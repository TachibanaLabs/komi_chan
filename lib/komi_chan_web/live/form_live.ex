defmodule KomiChanWeb.FormLive do
  defmacro __using__(_opts) do
    quote do
      use KomiChanWeb, :live_view

      @impl true
      def mount(params, _session, socket) do
        {:ok,
         socket
         |> assign(:return_to, return_to(params["return_to"]))
         |> apply_action(socket.assigns.live_action, params)}
      end

      defp return_to("show"), do: "show"
      defp return_to(_), do: "index"
    end
  end
end
