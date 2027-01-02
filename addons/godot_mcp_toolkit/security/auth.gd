@tool
extends RefCounted
## Session-token authentication for the MCP WebSocket transport.
##
## On each server start a fresh 32-byte hex token is generated, written
## to user://addons/godot_mcp_toolkit/project_instance_<hash>/mcp_token
## (optionally relocated with GODOT_MCP_TOKEN_ROOT or GODOT_MCP_TOKEN_PATH),
## and required as the first WebSocket message
## from every connecting client.

const ProjectPaths := preload("res://addons/godot_mcp_toolkit/paths/project_paths.gd")


## Generate a fresh 64-char hex token (32 random bytes).
static func generate_token() -> String:
	return Crypto.new().generate_random_bytes(32).hex_encode()


## The token path — a user:// path per-instance under
## user://…/project_instance_<hash>/mcp_token (two worktrees of the same
## repo get distinct files), optionally rooted under GODOT_MCP_TOKEN_ROOT.
## GODOT_MCP_TOKEN_PATH takes precedence over both locations.
static func get_token_path() -> String:
	var env_path := OS.get_environment("GODOT_MCP_TOKEN_PATH")
	if not env_path.is_empty():
		return env_path
	var default_path: String = ProjectPaths.instance_dir() + "mcp_token"
	var root: String = OS.get_environment("GODOT_MCP_TOKEN_ROOT")
	if root.is_empty():
		return default_path
	var is_windows: bool = OS.get_name() == "Windows"
	if is_windows:
		root = root.replace("\\", "/")
	var drive: String = root.left(1).to_lower()
	var is_drive_absolute: bool = is_windows and root.substr(1, 2) == ":/" and drive >= "a" and drive <= "z"
	var has_root_slash: bool = root.begins_with("//" if is_windows else "/")
	if not (has_root_slash or is_drive_absolute) or ".." in root.split("/"):
		return ""
	return root.path_join(default_path.trim_prefix("user://"))


## The token path in REGISTRY-PUBLISH form: an absolute, globalized path the
## out-of-engine server opens directly. globalize_path() reads use_custom_user_dir
## live, so a relocated user:// is honored and the server never re-derives the user
## dir. In-engine callers use get_token_path()'s user:// form; the registry publish
## sites use this absolute form.
static func get_published_token_path() -> String:
	return ProjectSettings.globalize_path(get_token_path())


## Write token to disk. Returns OK or an error code.
static func write_token(token: String) -> int:
	var path := get_token_path()
	if path.is_empty():
		push_error("[MCPAuth] GODOT_MCP_TOKEN_ROOT must be an absolute filesystem path without '..' components.")
		return ERR_INVALID_PARAMETER
	if OS.get_environment("GODOT_MCP_TOKEN_PATH").is_empty() and not OS.get_environment("GODOT_MCP_TOKEN_ROOT").is_empty():
		var dir_error: Error = DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		if dir_error != OK:
			push_error("[MCPAuth] Cannot create token directory for GODOT_MCP_TOKEN_ROOT: %s (%s)." % [path.get_base_dir(), error_string(dir_error)])
			return dir_error
	else:
		ProjectPaths.ensure_dirs()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		var open_error: Error = FileAccess.get_open_error()
		push_error("[MCPAuth] Cannot open token file for writing: %s (%s)." % [path, error_string(open_error)])
		return open_error
	file.store_string(token)
	file.close()
	# File permissions: Godot 4.x has no cross-platform chmod API.
	# On Unix the user-data directory (~/.local/share/godot/...) is
	# already owner-restricted; on Windows %APPDATA% is user-scoped.
	# Documented as a known limitation — no sensitive data leaks beyond
	# the current OS user boundary.
	return OK


## Validate a parsed auth message. Returns true if the token matches.
static func validate(message: Dictionary, expected_token: String) -> bool:
	return str(message.get("auth", "")) == expected_token
