extends SceneTree
## Headless unit test runner for MCP Toolkit pure-logic internals.
##
## Run: timeout 30 godot --headless --script test/run_unit_tests.gd
##
## Exit code: 0 = all passed, 1 = failures detected.
## The final banner is always printed for environments where exit codes
## are unreliable (Windows Godot).

const Testing := preload("res://test/units/testing.gd")
const SecurityTests := preload("res://test/units/security_tests.gd")
const DeleteCommandsTests := preload("res://test/units/delete_commands_tests.gd")
const SaveGuardTests := preload("res://test/units/save_guard_tests.gd")
const RegistryCommandTests := preload("res://test/units/registry_command_tests.gd")
const RegistryStoreTests := preload("res://test/units/registry_store_tests.gd")
const ExtensionMetaTests := preload("res://test/units/extension_meta_tests.gd")
const OptionsTests := preload("res://test/units/options_tests.gd")
const DispatchLaneTests := preload("res://test/units/dispatch_lane_tests.gd")
const SignalResolverTests := preload("res://test/units/signal_resolver_tests.gd")
const SceneOpsTests := preload("res://test/units/scene_ops_tests.gd")
const PropertyEditTests := preload("res://test/units/property_edit_tests.gd")
const DebugSessionTrackerTests := preload("res://test/units/debug_session_tracker_tests.gd")
const DebugBridgeTests := preload("res://test/units/debug_bridge_tests.gd")
const PlaytestTests := preload("res://test/units/playtest_tests.gd")
const PlaytestDiagnosisTests := preload("res://test/units/playtest_diagnosis_tests.gd")
const RemoteDeployDetectorTests := preload("res://test/units/remote_deploy_detector_tests.gd")
const NodeManageTests := preload("res://test/units/node_manage_tests.gd")
const UndoRedoTests := preload("res://test/units/undo_redo_tests.gd")
const ErrorContractTests := preload("res://test/units/error_contract_tests.gd")
const PathsVersioningTests := preload("res://test/units/paths_versioning_tests.gd")
const LogBufferTests := preload("res://test/units/log_buffer_tests.gd")
const ProceduralAssetTests := preload("res://test/units/procedural_asset_tests.gd")
const TextInputTests := preload("res://test/units/text_input_tests.gd")
const SerializeIoTests := preload("res://test/units/serialize_io_tests.gd")
const DeclaredTypeFitterTests := preload("res://test/units/declared_type_fitter_tests.gd")
const BarePathCheckTests := preload("res://test/units/bare_path_check_tests.gd")
const AutoloadHealTests := preload("res://test/units/autoload_heal_tests.gd")
const PortConfigTests := preload("res://test/units/port_config_tests.gd")
const WsTransportTests := preload("res://test/units/ws_transport_tests.gd")
const McpJsonBuildTests := preload("res://test/units/mcp_json_build_tests.gd")
const McpJsonPinTests := preload("res://test/units/mcp_json_pin_tests.gd")
const ServerPinPolicyTests := preload("res://test/units/server_pin_policy_tests.gd")
const ServerPinMoveTests := preload("res://test/units/server_pin_move_tests.gd")
const LspStatusTests := preload("res://test/units/lsp_status_tests.gd")
const ScreenshotClassifyTests := preload("res://test/units/screenshot_classify_tests.gd")
const ScreenshotResponseTests := preload("res://test/units/screenshot_response_tests.gd")
const RuntimeScreenshotTests := preload("res://test/units/runtime_screenshot_tests.gd")
const EditorScreenshotWaitTests := preload("res://test/units/editor_screenshot_wait_tests.gd")
const RuntimeLifecycleTests := preload("res://test/units/runtime_lifecycle_tests.gd")
const NodejsCheckTests := preload("res://test/units/nodejs_check_tests.gd")
const DockSettingsSyncTests := preload("res://test/units/dock_settings_sync_tests.gd")
const ResponseLimitsTests := preload("res://test/units/response_limits_tests.gd")
const InfoDialogTests := preload("res://test/units/info_dialog_tests.gd")
const DockLayoutTests := preload("res://test/units/dock_layout_tests.gd")
const DockThemeOverrideTests := preload("res://test/units/dock_theme_override_tests.gd")
const InputMapTests := preload("res://test/units/input_map_tests.gd")
const ScriptCheckTests := preload("res://test/units/script_check_tests.gd")
const CompileProbeTests := preload("res://test/units/compile_probe_tests.gd")
const GDScriptScannerTests := preload("res://test/units/gdscript_scanner_tests.gd")
const NetworkPathLiteralsTests := preload("res://test/units/network_path_literals_tests.gd")
const DeprecatedApiNamesTests := preload("res://test/units/deprecated_api_names_tests.gd")
const SpriteframesLoopTests := preload("res://test/units/spriteframes_loop_tests.gd")
const TileOccluderTests := preload("res://test/units/tile_occluder_tests.gd")
const TilemapNodeTests := preload("res://test/units/tilemap_node_tests.gd")
const NodeWriterIntTests := preload("res://test/units/node_writer_int_tests.gd")
const NodeSetScriptTests := preload("res://test/units/node_set_script_tests.gd")
const ScriptReloadTests := preload("res://test/units/script_reload_tests.gd")
const ScriptEditTests := preload("res://test/units/script_edit_tests.gd")
const VersionFloorTests := preload("res://test/units/version_floor_tests.gd")
const EngineSettingNamesTests := preload("res://test/units/engine_setting_names_tests.gd")
const PeerCompatTests := preload("res://test/units/peer_compat_tests.gd")
const UpdateCheckTests := preload("res://test/units/update_check_tests.gd")
const ContentHashTests := preload("res://test/units/content_hash_tests.gd")
const ReleaseAssetsTests := preload("res://test/units/release_assets_tests.gd")
const ReleaseManifestTests := preload("res://test/units/release_manifest_tests.gd")
const ReleaseSignatureTests := preload("res://test/units/release_signature_tests.gd")
const TrustChainTests := preload("res://test/units/trust_chain_tests.gd")
const TrustPinnedTests := preload("res://test/units/trust_pinned_tests.gd")
const TrustFolderTests := preload("res://test/units/trust_folder_tests.gd")
const ReleaseArchiveTests := preload("res://test/units/release_archive_tests.gd")
const ReleaseFileListTests := preload("res://test/units/release_file_list_tests.gd")
const InstallPlanTests := preload("res://test/units/install_plan_tests.gd")
const InstallGuardsTests := preload("res://test/units/install_guards_tests.gd")
const InstallModeTests := preload("res://test/units/install_mode_tests.gd")
const SettingsRegistrationTests := preload("res://test/units/settings_registration_tests.gd")
const StageRunnerTests := preload("res://test/units/stage_runner_tests.gd")
const StageStepperTests := preload("res://test/units/stage_stepper_tests.gd")
const UpdateLifecycleTests := preload("res://test/units/update_lifecycle_tests.gd")
const UpdateFolderTests := preload("res://test/units/update_folder_tests.gd")
const UpdateFolderGuardTests := preload("res://test/units/update_folder_guard_tests.gd")
const UpdateJournalTests := preload("res://test/units/update_journal_tests.gd")
const FolderFilesTests := preload("res://test/units/folder_files_tests.gd")
const UpdateApplierTests := preload("res://test/units/update_applier_tests.gd")
const RecoveryJournalTests := preload("res://test/units/recovery_journal_tests.gd")
const RecoveryActionsTests := preload("res://test/units/recovery_actions_tests.gd")
const UpdateSettlerTests := preload("res://test/units/update_settler_tests.gd")
const UpdateDownloaderTests := preload("res://test/units/update_downloader_tests.gd")
const UpdateInstallerTests := preload("res://test/units/update_installer_tests.gd")
const RecoveryFilesTests := preload("res://test/units/recovery_files_tests.gd")
const RestartGateTests := preload("res://test/units/restart_gate_tests.gd")
const UpdateCheckFailureTests := preload("res://test/units/update_check_failure_tests.gd")
const UpdateTrustWalkTests := preload("res://test/units/update_trust_walk_tests.gd")
const KeptReleaseTests := preload("res://test/units/kept_release_tests.gd")
const UpdateNoticeTests := preload("res://test/units/update_notice_tests.gd")
const ReleaseVerifierTests := preload("res://test/units/release_verifier_tests.gd")
const UpdatePromptTests := preload("res://test/units/update_prompt_tests.gd")
const ServerVersionGapTests := preload("res://test/units/server_version_gap_tests.gd")
const DockStatusPanelTests := preload("res://test/units/dock_status_panel_tests.gd")
const UpdateCheckRunnerTests := preload("res://test/units/update_check_runner_tests.gd")
const DockUpdateBadgeTests := preload("res://test/units/dock_update_badge_tests.gd")
const DockUpdateBadgeStatusTests := preload("res://test/units/dock_update_badge_status_tests.gd")
const SetupWizardTests := preload("res://test/units/setup_wizard_tests.gd")
const SetupWizardStepSpecTests := preload("res://test/units/setup_wizard_step_spec_tests.gd")
const ExtensionCatalogFetcherTests := preload("res://test/units/extension_catalog_fetcher_tests.gd")
const EditorAccessTests := preload("res://test/units/editor_access_tests.gd")
const EditorScreenshotSwitchTests := preload("res://test/units/editor_screenshot_switch_tests.gd")
const MCPAuth := preload("res://addons/godot_mcp_toolkit/security/auth.gd")


func _init() -> void:
	print("=== MCP Toolkit Unit Tests ===")
	print("")

	if not _guard_addon_classes():
		quit(1)
		return

	var testing := Testing.new()
	SecurityTests.run(testing)
	await DeleteCommandsTests.run(testing)  # each case awaits registry.call_command → coroutine
	await SaveGuardTests.run(testing)  # each case awaits registry.call_command → coroutine
	RegistryCommandTests.run(testing)
	RegistryStoreTests.run(testing)
	await ExtensionMetaTests.run(testing)  # M3 holds group 6 (path-guard) await → coroutine
	OptionsTests.run(testing)
	DispatchLaneTests.run(testing)
	SignalResolverTests.run(testing)
	SceneOpsTests.run(testing)
	PropertyEditTests.run(testing)
	DebugSessionTrackerTests.run(testing)  # before PlaytestTests: its red run on a reader without the tracker must see no earlier game_start mark
	DebugBridgeTests.run(testing)
	PlaytestTests.run(testing)
	PlaytestDiagnosisTests.run(testing)
	RemoteDeployDetectorTests.run(testing)
	NodeManageTests.run(testing)
	UndoRedoTests.run(testing)
	await ErrorContractTests.run(testing)  # M10 holds group 40 (response-validation) await → coroutine
	PathsVersioningTests.run(testing)
	await LogBufferTests.run(testing, self)  # the warning group awaits frames → coroutine
	ProceduralAssetTests.run(testing)
	TextInputTests.run(testing)
	SerializeIoTests.run(testing)
	DeclaredTypeFitterTests.run(testing)
	BarePathCheckTests.run(testing)
	AutoloadHealTests.run(testing)
	PortConfigTests.run(testing)
	await WsTransportTests.run(testing, self)  # each socket wait awaits frames → coroutine
	McpJsonBuildTests.run(testing)
	McpJsonPinTests.run(testing)
	ServerPinPolicyTests.run(testing)
	ServerPinMoveTests.run(testing)
	LspStatusTests.run(testing)
	ScreenshotClassifyTests.run(testing)
	ScreenshotResponseTests.run(testing)
	RuntimeScreenshotTests.run(testing)
	await EditorScreenshotWaitTests.run(testing, self)  # each frame-wait group awaits the bounded wait → coroutine
	await RuntimeLifecycleTests.run(testing, self)  # the in-tree group awaits a frame → coroutine
	NodejsCheckTests.run(testing)
	DockSettingsSyncTests.run(testing)
	await ResponseLimitsTests.run(testing, self)  # the in-tree and transport groups await frames → coroutine
	InfoDialogTests.run(testing)
	await DockLayoutTests.run(testing, self)  # the in-tree groups await frames → coroutine
	await DockThemeOverrideTests.run(testing, self)  # the tree's root is usable after a frame → coroutine
	InputMapTests.run(testing)
	ScriptCheckTests.run(testing)
	CompileProbeTests.run(testing)
	GDScriptScannerTests.run(testing)
	NetworkPathLiteralsTests.run(testing)
	DeprecatedApiNamesTests.run(testing)
	SpriteframesLoopTests.run(testing)
	TileOccluderTests.run(testing)
	TilemapNodeTests.run(testing)
	NodeWriterIntTests.run(testing)
	NodeSetScriptTests.run(testing)
	ScriptReloadTests.run(testing)
	await ScriptEditTests.run(testing)  # the handler groups await script.edit → coroutine
	VersionFloorTests.run(testing)
	EngineSettingNamesTests.run(testing)
	PeerCompatTests.run(testing)
	UpdateCheckTests.run(testing)
	ContentHashTests.run(testing)
	ReleaseAssetsTests.run(testing)
	ReleaseManifestTests.run(testing)
	ReleaseSignatureTests.run(testing)
	TrustChainTests.run(testing)
	TrustPinnedTests.run(testing)
	TrustFolderTests.run(testing)
	ReleaseArchiveTests.run(testing)
	ReleaseFileListTests.run(testing)
	InstallPlanTests.run(testing)
	InstallGuardsTests.run(testing)
	InstallModeTests.run(testing)
	SettingsRegistrationTests.run(testing)
	StageStepperTests.run(testing)
	await StageRunnerTests.run(testing, self)  # one file a frame in a live tree → coroutine
	UpdateLifecycleTests.run(testing)
	UpdateFolderTests.run(testing)
	await UpdateFolderGuardTests.run(testing)  # each tool case awaits registry.call_command → coroutine
	UpdateJournalTests.run(testing)
	FolderFilesTests.run(testing)
	UpdateApplierTests.run(testing)
	RecoveryJournalTests.run(testing)
	RecoveryActionsTests.run(testing)
	UpdateSettlerTests.run(testing)
	await UpdateDownloaderTests.run(testing, self)  # fetches through loopback listeners → coroutine
	await UpdateInstallerTests.run(testing, self)  # waits for a live tree → coroutine
	await RecoveryFilesTests.run(testing, self)  # waits for a live tree → coroutine
	await RestartGateTests.run(testing, self)  # a scan holds a restart across frames → coroutine
	UpdateCheckFailureTests.run(testing)
	await UpdateTrustWalkTests.run(testing, self)  # fetches through loopback listeners → coroutine
	KeptReleaseTests.run(testing)
	UpdateNoticeTests.run(testing)
	await ReleaseVerifierTests.run(testing, self)  # fetches through loopback listeners → coroutine
	UpdatePromptTests.run(testing, self)
	ServerVersionGapTests.run(testing)
	DockStatusPanelTests.run(testing)
	UpdateCheckRunnerTests.run(testing)
	await DockUpdateBadgeTests.run(testing, self)  # waits for a live tree → coroutine
	DockUpdateBadgeStatusTests.run(testing)
	await SetupWizardTests.run(testing, self)  # the run-ending groups await frames → coroutine
	SetupWizardStepSpecTests.run(testing)
	await ExtensionCatalogFetcherTests.run(testing, self)  # the in-tree group awaits a frame → coroutine
	await EditorAccessTests.run(testing, self)  # the tree's root is usable after a frame → coroutine
	await EditorScreenshotSwitchTests.run(testing, self)  # the tree's root is usable after a frame → coroutine
	_test_published_token_path(testing)

	var failed := testing.report()
	quit(0 if failed == 0 else 1)


# Pins that the REGISTRY-PUBLISH token path tracks a relocated user:// dir.
# globalize_path("user://…") reads application/config/use_custom_user_dir live, so
# the published absolute path follows a custom user dir instead of the default
# app_userdata location, which is what lets such projects authenticate. GDScript
# has no try/finally, so the relocated setting is restored BEFORE any check runs:
# a failure can never leave the project settings dirty.
func _test_published_token_path(testing: Testing) -> void:
	testing.begin("Published token path honors use_custom_user_dir")
	# Variant source (ProjectSettings.get_setting) → explicit coercion, not inference.
	var prev_use: bool = bool(ProjectSettings.get_setting("application/config/use_custom_user_dir", false))
	var prev_name: String = str(ProjectSettings.get_setting("application/config/custom_user_dir_name", ""))

	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "godot_mcp_toolkit_unit_test")

	var published: String = MCPAuth.get_published_token_path()

	ProjectSettings.set_setting("application/config/use_custom_user_dir", prev_use)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", prev_name)

	testing.ok(published.contains("godot_mcp_toolkit_unit_test"), "relocated user dir honored at publish")
	testing.ok(published.begins_with("/") or published.substr(1, 2) == ":/", "absolute path (POSIX or Windows drive)")
	testing.ok(published.contains("project_instance_"), "per-instance segment present")
	testing.ok(published.ends_with("/mcp_token"), "token filename suffix")
	print("")


# --- Guards ----------------------------------------------------------------

func _guard_addon_classes() -> bool:
	# If any class_name is unavailable (addon not enabled), Godot throws a
	# parse error before _init() runs. This runtime check is defence-in-depth
	# for unexpected constructor failures.
	var registry := MCPToolkitCommandRegistry.new()
	var options := MCPToolkitCommandOptions.new()
	var extension_options := MCPToolkitExtensionOptions.new("guard")
	var tool_context := MCPToolkitToolContext.new()
	if registry == null or options == null or extension_options == null or tool_context == null:
		print("FAIL: addon classes not accessible — is the addon enabled in project.godot?")
		return false
	print("Guard: all 4 addon classes accessible")
	print("")
	return true
