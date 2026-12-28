@tool
extends RefCounted
## Access layer to editor services, anchored on the stored EditorPlugin reference.
##
## Wraps the editor singletons (undo/redo, toaster, theme) and the main-screen switch
## the plugin needs so callers reach them through one place. Editor-only by design — only ever used
## from editor code via the hub const Modules.EditorAccess.

## Where a main screen stands, as [method main_screen_state] reports it.
enum MainScreenState {
	## The lookup does not find it among the main-screen tabs: no such screen, its tab
	## is out of them, or the lookup cannot tell, as on Godot 4.2.
	ABSENT,
	## The lookup finds it among the tabs, and another screen is the current one.
	AVAILABLE,
	## It is the current screen. An expanded bottom panel can still cover it.
	SHOWN,
}

# The theme variation the editor gives its main-screen tab buttons.
const _MAIN_SCREEN_BUTTON_VARIATION := &"MainScreenButton"
# The theme variation of the tab container that holds the main screens as docks.
const _MAIN_SCREEN_TABS_VARIATION := &"MainScreenContainer"

## Stores the EditorPlugin instance so that EditorUndoRedoManager is accessible
## on ALL Godot 4.x versions via plugin.get_undo_redo() — not just 4.4+ where
## EditorInterface.get_editor_undo_redo() was added.
static var _plugin: EditorPlugin


## Inject the EditorPlugin instance to enable editor-service access (pair with [method clear_plugin]).
static func set_plugin(plugin: EditorPlugin) -> void:
	_plugin = plugin


## Clear the stored plugin reference at teardown (pairs with [method set_plugin]).
static func clear_plugin() -> void:
	_plugin = null


## True once the plugin reference has been injected (editor context, plugin loaded).
static func has_plugin() -> bool:
	return _plugin != null


## Get EditorUndoRedoManager via the stored plugin reference.
## Returns the singleton on ALL Godot 4.x versions in editor context.
## Returns null only in headless mode (no plugin loaded).
static func get_undo_redo():
	if _plugin != null:
		return _plugin.get_undo_redo()
	return null


## Safely get EditorToaster via dynamic dispatch.
## The editor toaster is only available on Godot 4.4+, so guard the call and
## return null on earlier versions where the method doesn't exist.
static func get_toaster():
	if EditorInterface.has_method("get_editor_toaster"):
		return EditorInterface.call("get_editor_toaster")
	return null


## Get the editor Theme.
## EditorInterface.get_editor_theme() is bound on every supported version (4.2+),
## so no guard is needed.
static func get_editor_theme() -> Theme:
	return EditorInterface.get_editor_theme()


## Switches the editor to the main screen named [param screen_name], the title of
## its tab in the editor's top bar.
##
## The switch is asked for only when [method main_screen_state] finds the screen,
## because the editor reports an unknown name as an engine error. Returns
## [code]true[/code] when that screen is now current: it already was, or
## [signal EditorPlugin.main_screen_changed] named it during the switch. Returns
## [code]false[/code] before [method set_plugin], when the screen reads absent, or when
## the editor did not confirm the switch.
static func select_main_screen(screen_name: String) -> bool:
	if _plugin == null:
		return false
	var state := main_screen_state(EditorInterface, screen_name)
	if state == MainScreenState.ABSENT:
		return false
	if state == MainScreenState.SHOWN:
		return true
	var switched := [false]
	var on_screen_changed := func(changed_name: String) -> void:
		if changed_name == screen_name:
			switched[0] = true
	_plugin.main_screen_changed.connect(on_screen_changed)
	request_main_screen(EditorInterface, screen_name)
	_plugin.main_screen_changed.disconnect(on_screen_changed)
	return switched[0]


## Asks [param interface], the [EditorInterface] singleton or a stand-in, to switch to the
## main screen [param screen_name]. The caller checks first that the screen can be shown.
##
## An editor built without deprecated APIs lacks
## [code]EditorInterface.set_main_screen_editor[/code] from Godot 4.8 on, so there the
## tab of the screen's dock is selected instead. The method is called by name because a
## script that names it does not compile in such an editor.
static func request_main_screen(interface: Object, screen_name: String) -> void:
	if interface.has_method("set_main_screen_editor"):
		interface.call("set_main_screen_editor", screen_name)
		return
	var dock: Control = interface.call("get_dock_by_name", screen_name)
	var tabs := _main_screen_tabs_of(dock)
	if tabs != null:
		# EditorDock.make_visible is no substitute: it does nothing while the current screen
		# disallows a switch, as the Script screen can and the Game screen does.
		tabs.current_tab = tabs.get_tab_idx_from_control(dock)


## Whether [param interface], the [EditorInterface] singleton or a stand-in, holds the
## main screens as docks, as Godot 4.8 does and has
## [code]EditorInterface.get_dock_by_name[/code] for. Earlier versions have tab buttons.
static func main_screens_are_docks(interface: Object) -> bool:
	return interface.has_method("get_dock_by_name")


## Where the main screen titled [param screen_name] stands in [param interface], the
## [EditorInterface] singleton or a stand-in with the methods it reads. Returns a
## [enum MainScreenState] value.
##
## The tab buttons of versions before Godot 4.8 are found by the
## [code]"MainScreenButton"[/code] theme variation the editor gives them from Godot 4.3
## on. On 4.2 no tab carries it, so every screen reads absent there, though the editor
## can switch to it.
static func main_screen_state(interface: Object, screen_name: String) -> MainScreenState:
	if main_screens_are_docks(interface):
		return _main_screen_dock_state(interface, screen_name)
	var tab_button := _find_main_screen_button(interface, screen_name)
	if tab_button == null:
		return MainScreenState.ABSENT
	return MainScreenState.SHOWN if tab_button.button_pressed else MainScreenState.AVAILABLE


# The lookup reads every dock, but set_main_screen_editor reads only the main-screen
# tabs and reports anything else as an engine error, so a closed or floating dock
# counts as absent. The title is the dock's untranslated name, which is also what
# set_main_screen_editor and main_screen_changed use, so this holds in a translated
# editor. The current tab decides shown, not visibility: an expanded bottom panel hides
# every tab, and asking to switch to the current one changes nothing and confirms nothing.
static func _main_screen_dock_state(interface: Object, screen_name: String) -> MainScreenState:
	var dock: Control = interface.call("get_dock_by_name", screen_name)
	var tabs := _main_screen_tabs_of(dock)
	if tabs == null:
		return MainScreenState.ABSENT
	return MainScreenState.SHOWN if tabs.get_current_tab_control() == dock else MainScreenState.AVAILABLE


# The main-screen tabs that hold dock, or null when it is null or sits anywhere else.
static func _main_screen_tabs_of(dock: Control) -> TabContainer:
	if dock == null:
		return null
	var tabs := dock.get_parent() as TabContainer
	if tabs == null or tabs.theme_type_variation != _MAIN_SCREEN_TABS_VARIATION:
		return null
	return tabs


# The editor's visible main-screen tab button titled screen_name, or null. The
# button text is the main-screen plugin's untranslated name, which is also what
# set_main_screen_editor matches, so the lookup holds in a translated editor. The
# theme variation exists from Godot 4.3, so on 4.2 this finds nothing.
static func _find_main_screen_button(interface: Object, screen_name: String) -> Button:
	var base: Control = interface.call("get_base_control")
	if base == null:
		return null
	for node in base.find_children("*", "Button", true, false):
		var button: Button = node
		if (button.text == screen_name and button.visible
				and button.theme_type_variation == _MAIN_SCREEN_BUTTON_VARIATION):
			return button
	return null
