-- Pull in the wezterm API
local wezterm = require("wezterm") ---@type Wezterm
local ws = wezterm.plugin.require("https://github.com/MLFlexer/smart_workspace_switcher.wezterm")
local sessions = wezterm.plugin.require("https://github.com/abidibo/wezterm-sessions")
local act = wezterm.action
local mux = wezterm.mux

-- This table will hold the configuration.
-- local config = wezterm.config_builder()

-- In newer versions of wezterm, use the config_builder which will
-- help provide clearer error messages
if wezterm.config_builder then
	config = wezterm.config_builder()
end

-- This is where you actually apply your config choices

-- For example, changing the color scheme:
config.color_scheme = "Tokyo Night"
-- config.front_end = "WebGpu"

-- Spawn a fish shell in login mode
-- WEZTERM_EXE_DIR: directory of the running wezterm binary. The shell setup
-- prepends it to PATH when it isn't already there, so `wezterm` resolves to the
-- build in use. Lua drops the key when wezterm.executable_dir is absent.
config.set_environment_variables = {
  prompt = '$P',
  WEZTERM_EXE_DIR = wezterm.executable_dir,
}
config.default_prog = { "C:\\Program Files\\Git\\bin\\bash.exe", "-c", "zsh" }
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"
config.window_background_opacity = 0.85
config.window_decorations = "RESIZE"
config.audible_bell = "Disabled"
config.leader = { key = "a", mods = "CTRL" }
config.window_padding = {
  left = 0,
  right = 0,
  top = 0,
  bottom = 0,
}

config.keys = {
  {
    key = "Enter",
    mods = "ALT",
    action = act.DisableDefaultAssignment,
  },
  {
    key = "x",
    mods = "CTRL|ALT",
    action = act.ActivateCopyMode,
  },
  {
    key = "I",
    mods = "SHIFT|CTRL",
    escape = true,
    action = act.SendString "\027[6 q",
  },
  {
    key = "S",
    mods = "SHIFT|CTRL",
    action = act.Search { CaseInSensitiveString="" },
  },
	{
		key = "t",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab{
      cwd = '~',
      domain = 'DefaultDomain',
		},
	},
	{
		key = "1",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab({
			args = { "pwsh" },
		}),
	},
	{
		key = "2",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab({
			args = { "wsl" },
		}),
	},
	-- WSL as a selected user: the shortcut was removed, these are the options if
	-- it ever comes back. `wsl -u <user>` needs no password; `sudo -iu` inside
	-- the distro does, unless sudoers is NOPASSWD.
	--
	-- 1. Per-distro default (no config change here): set `[user] default=<name>`
	--    in /etc/wsl.conf, then plain `{ "wsl" }` opens as that user.
	-- 2. Hardcoded flag: `args = { "wsl", "-u", "<user>" }`. Simplest, per machine,
	--    and the one downside is that a name lives in this repo.
	-- 3. Env var: `args = { "wsl", "-u", os.getenv("ZERO_WSL_USER") }`. Export
	--    ZERO_WSL_USER in the Windows environment and the config stays generic.
	-- 4. Wrapper on PATH: a `wsl-as` script reading ZERO_WSL_USER and exec'ing
	--    `wsl -u "$ZERO_WSL_USER"`; the key entry becomes `{ "wsl-as" }`.
	-- 5. Picker at press time: InputSelector with a fixed `choices` list, its
	--    action a wezterm.action_callback that spawns `wsl -u <chosen>`.
	-- 6. Dynamic picker: at config load, wezterm.run_child_process({ "wsl", "-e",
	--    "bash", "-lc", "getent passwd | awk -F: '$3>=1000 && $3<65534 {print $1}'" })
	--    to build the choices; or generate one key per user at startup.
	{
		key = "4",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab({
			args = { "C:\\Program Files\\Git\\bin\\bash.exe", "-c", "zsh" },
		}),
	},
	{
		key = "5",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab({
			args = { "cmd.exe ", "/c", "C:\\msys64\\msys2_shell.cmd -defterm -here -no-start -ucrt64 -shell bash -c zsh" },
		}),
	},
	{
		key = "f",
		mods = "CTRL|ALT",
		action = act.SpawnCommandInNewTab({
			args = { "lf" },
		}),
	},
	{
		key = " ",
		mods = "CTRL",
		action = act.SendKey({
			key = " ",
			mods = "CTRL",
		}),
	},
	{
		key = "d",
		mods = "CTRL",
		action = act.SendKey({
			key = "d",
			mods = "CTRL",
		}),
	},
	{
		key = "Enter",
		mods = "SHIFT",
		action = act.SendKey({
			key = "Enter",
			mods = "SHIFT",
		}),
	},
	{
		key = " ",
		mods = "CTRL|SHIFT",
		action = act.SendKey({
			key = " ",
			mods = "CTRL|SHIFT",
		}),
	},
  {
    key = "DownArrow",
    mods = "ALT",
    action = act.SendKey({
      key = "DownArrow",
      mods = "ALT",
    }),
  },
  {
    key = "s",
    mods = "ALT",
    action = ws.switch_workspace(),
  },
  {
    name = "Save Session",
    description = "Save the current session",
    key = "s",
    mods = "LEADER",
    action = act({ EmitEvent = "save_session" }),
  },
  {
    name = 'Load Session',
    description = 'Load a saved session',
    key = 'l',
    mods = 'LEADER',
    action = act({ EmitEvent = "load_session" }),
  },
  {
    name = 'Restore Session',
    description = 'Restore the last saved session',
    key = 'r',
    mods = 'LEADER',
    action = act({ EmitEvent = "restore_session" }),
  },
  {
    name = 'Delete Session',
    description = 'Delete a saved session',
    key = 'd',
    mods = 'CTRL|SHIFT',
    action = act({ EmitEvent = "delete_session" }),
  },
  {
    name = 'Edit Session',
    description = 'Edit a saved session',
    key = 'e',
    mods = 'CTRL|SHIFT',
    action = act({ EmitEvent = "edit_session" }),
  },
  {
    name = 'Toggle Window Decorations',
    description = 'Toggle the window border and tab bar (RESIZE <-> NONE) for this window',
    key = 'b',
    mods = 'LEADER',
    action = act({ EmitEvent = 'toggle_window_decorations' }),
  },
-- Prompt for a name to use for a new workspace and switch to it.
  {
    name = 'New Workspace With Name',
    description = 'Create a new workspace with a specified name',
    key = 'n',
    mods = 'LEADER',
    action = act.PromptInputLine {
      description = wezterm.format {
        { Attribute = { Intensity = 'Bold' } },
        { Foreground = { AnsiColor = 'Fuchsia' } },
        { Text = 'Enter name for new workspace' },
      },
      action = wezterm.action_callback(function(window, pane, line)
        -- line will be `nil` if they hit escape without entering anything
        -- An empty string if they just hit enter
        -- Or the actual line of text they wrote
        if line then
          window:perform_action(
            act.SwitchToWorkspace {
              name = line,
              spawn = {
                domain = 'DefaultDomain',
                cwd = '~',
              },
            },
            pane
          )
        end
      end),
    },
  },
}

config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 8

-- WezTerm has no built-in action for toggling decorations, so the window-scoped
-- config override is flipped instead. Clearing the overrides on the second press
-- restores whatever `config.window_decorations` (currently "RESIZE") and the
-- default tab bar say. The tab bar goes with the border so the window ends up as
-- nothing but the terminal grid; tabs stay reachable via CTRL+Tab and CTRL|ALT 1-5.
--
-- A borderless window has no non-client frame, so Windows maximizes it to the
-- whole monitor and the taskbar then covers the bottom rows. The framed maximized
-- size (which is exactly the work area) is captured before stripping the frame and
-- re-applied as the inner size, so borderless still fills only the work area.
local borderless = {}

-- `restore` and `maximize` are queued on the GUI thread, so their effect on the
-- window size only shows up a few frames later. Poll until the window really left
-- the maximized geometry, then run `callback(was_maximized)`.
local function after_restore(window, framed, callback, tries)
  tries = tries or 20
  wezterm.time.call_after(0.05, function()
    local d = window:get_dimensions()
    local restored = d.pixel_width < framed.pixel_width - 8
      or d.pixel_height < framed.pixel_height - 8
    if restored or tries <= 0 then
      callback(restored)
    else
      after_restore(window, framed, callback, tries - 1)
    end
  end)
end

wezterm.on('toggle_window_decorations', function(window, _pane)
  local id = window:window_id()
  local overrides = window:get_config_overrides() or {}

  if overrides.window_decorations == 'NONE' then
    local was_maximized = borderless[id] and borderless[id].maximized
    borderless[id] = nil
    local current = window:get_dimensions()
    overrides.window_decorations = nil
    overrides.enable_tab_bar = nil
    window:set_config_overrides(overrides)
    if was_maximized then
      window:restore()
      after_restore(window, current, function()
        window:maximize()
      end, 4)
    end
    return
  end

  local framed = window:get_dimensions()
  local screen = wezterm.gui.screens().active or wezterm.gui.screens().main
  overrides.window_decorations = 'NONE'
  overrides.enable_tab_bar = false
  window:set_config_overrides(overrides)

  -- A no-op for a normal window; for a maximized one it drops the placement so
  -- the size afterwards tells whether the work-area fit is needed.
  window:restore()
  after_restore(window, framed, function(maximized)
    borderless[id] = { maximized = maximized }
    if not maximized or not screen then
      return
    end

    -- A native maximize would take the whole monitor and hide the bottom rows
    -- behind the taskbar, so place the window at the monitor origin and give it
    -- the framed (work area) size instead. Re-apply if the window system ignored
    -- the first request.
    local function fit(tries)
      window:set_position(screen.x, screen.y)
      window:set_inner_size(framed.pixel_width, framed.pixel_height)
      if tries <= 0 then
        return
      end
      wezterm.time.call_after(0.15, function()
        local d = window:get_dimensions()
        if math.abs(d.pixel_width - framed.pixel_width) > 4
          or math.abs(d.pixel_height - framed.pixel_height) > 4 then
          fit(tries - 1)
        end
      end)
    end

    fit(2)
  end)
end)

wezterm.on("gui-startup", function(cmd)
	local _, _, window = mux.spawn_window(cmd or {})
	window:gui_window():maximize()
end)

-- and finally, return the configuration to wezterm
return config
