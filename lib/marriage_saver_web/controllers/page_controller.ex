defmodule MarriageSaverWeb.PageController do
  use MarriageSaverWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
