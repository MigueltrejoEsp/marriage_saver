defmodule MarriageSaverWeb.DaisyUIComponents do
  @doc false
  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(helpers())
    end
  end

  @doc false
  def component do
    quote do
      use Phoenix.Component

      unquote(helpers())
    end
  end

  defp helpers() do
    quote do
      import MarriageSaverWeb.DaisyUIComponents.Utils
      import MarriageSaverWeb.DaisyUIComponents.JSHelpers

      alias Phoenix.LiveView.JS
    end
  end

  @doc """
  Used for functional or live components
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end

  defmacro __using__(opts) do
    core_components = Keyword.get(opts, :core_components, true)

    quote do
      unquote(
        if core_components do
          quote do
            import MarriageSaverWeb.DaisyUIComponents.Button
            import MarriageSaverWeb.DaisyUIComponents.Flash
            import MarriageSaverWeb.DaisyUIComponents.Form
            import MarriageSaverWeb.DaisyUIComponents.Icon
            import MarriageSaverWeb.DaisyUIComponents.Header
            import MarriageSaverWeb.DaisyUIComponents.Input
            import MarriageSaverWeb.DaisyUIComponents.JSHelpers
            import MarriageSaverWeb.DaisyUIComponents.List
            import MarriageSaverWeb.DaisyUIComponents.Table
          end
        end
      )

      import MarriageSaverWeb.DaisyUIComponents.Accordion
      import MarriageSaverWeb.DaisyUIComponents.Alert
      import MarriageSaverWeb.DaisyUIComponents.Avatar
      import MarriageSaverWeb.DaisyUIComponents.Back
      import MarriageSaverWeb.DaisyUIComponents.Badge
      import MarriageSaverWeb.DaisyUIComponents.Breadcrumbs
      import MarriageSaverWeb.DaisyUIComponents.Card
      import MarriageSaverWeb.DaisyUIComponents.Checkbox
      import MarriageSaverWeb.DaisyUIComponents.Collapse
      import MarriageSaverWeb.DaisyUIComponents.Drawer
      import MarriageSaverWeb.DaisyUIComponents.Dropdown
      import MarriageSaverWeb.DaisyUIComponents.Fieldset
      import MarriageSaverWeb.DaisyUIComponents.Footer
      import MarriageSaverWeb.DaisyUIComponents.Hero
      import MarriageSaverWeb.DaisyUIComponents.Indicator
      import MarriageSaverWeb.DaisyUIComponents.Join
      import MarriageSaverWeb.DaisyUIComponents.Label
      import MarriageSaverWeb.DaisyUIComponents.Loading
      import MarriageSaverWeb.DaisyUIComponents.Menu
      import MarriageSaverWeb.DaisyUIComponents.Modal
      import MarriageSaverWeb.DaisyUIComponents.Navbar
      import MarriageSaverWeb.DaisyUIComponents.Pagination
      import MarriageSaverWeb.DaisyUIComponents.Progress
      import MarriageSaverWeb.DaisyUIComponents.Radio
      import MarriageSaverWeb.DaisyUIComponents.Range
      import MarriageSaverWeb.DaisyUIComponents.Select
      import MarriageSaverWeb.DaisyUIComponents.Sidebar
      import MarriageSaverWeb.DaisyUIComponents.Stat
      import MarriageSaverWeb.DaisyUIComponents.Swap
      import MarriageSaverWeb.DaisyUIComponents.Tabs
      import MarriageSaverWeb.DaisyUIComponents.TextInput
      import MarriageSaverWeb.DaisyUIComponents.Textarea
      import MarriageSaverWeb.DaisyUIComponents.Toggle
      import MarriageSaverWeb.DaisyUIComponents.Tooltip
    end
  end
end
