@tool
extends EditorPlugin
var exporter := Exporter.new()
func _enter_tree() -> void: add_export_plugin(exporter)
func _exit_tree() -> void: remove_export_plugin(exporter)

class Exporter extends EditorExportPlugin:
	const GONE := ["com.google.android.gms.permission.AD_ID", "android.permission.AD_ID", "android.permission.ACCESS_ADSERVICES_AD_ID", "android.permission.ACCESS_ADSERVICES_ATTRIBUTION", "android.permission.ACCESS_ADSERVICES_TOPICS"]
	func _get_name() -> String: return "FamilyAds"
	func _supports_platform(platform: EditorExportPlatform) -> bool: return platform is EditorExportPlatformAndroid
	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		var out := ""
		for p in GONE: out += '    <uses-permission android:name="%s" tools:node="remove" />\n' % p
		return out
