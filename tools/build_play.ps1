# Builds the file for Google Play (AAB), signed with YOUR upload key. Run it yourself: it asks for the key's password and
# never stores or shows it. The first time it offers to make the key.
#   powershell -ExecutionPolicy Bypass -File tools\build_play.ps1
param(
	[string]$Key = "G:\Godot-Proj\keys\lompat-nusantara-upload.keystore",
	[string]$Out = "",
	[string]$Tools = "G:\Godot-Proj\JkacClaudeVersion\Jkacau\.build-tools"
)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$godot = "$Tools\godot\Godot.exe"
$java = (Get-ChildItem "$Tools\jdk17" -Directory | Select-Object -First 1).FullName
$name = "lompat"
function Read-Hidden([string]$text) {
	$s = Read-Host $text -AsSecureString
	$p = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
	try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($p) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($p) }
}
$preset = (Get-Content "$root\export_presets.cfg" -Raw) -split '\[preset\.1\]' | Select-Object -Last 1
$code = [regex]::Match($preset, 'version/code=(\d+)').Groups[1].Value
$ver = [regex]::Match($preset, 'version/name="([^"]+)"').Groups[1].Value
if ($Out -eq "") { $Out = "$root\builds\lompat-nusantara-$ver-code$code-play.aab" }
Write-Host "Lompat Nusantara $ver, code $code"
try {
	if (-not (Test-Path $Key)) {
		Write-Host "There is no upload key yet at $Key"
		Write-Host "I can make one. KEEP the file and the password safe: every later update needs them."
		if (-not $env:LOMPAT_PW) {
			$a = Read-Hidden "New password (at least 8 letters or digits)"; $b = Read-Hidden "The same password again"
			if ($a -cne $b) { throw "The two passwords are not the same. Nothing was made." }
			if ($a -notmatch '^[A-Za-z0-9]{8,}$') { throw "Use at least 8 letters and digits, nothing else. Nothing was made." }
			$env:LOMPAT_PW = $a
		}
		New-Item -ItemType Directory -Force (Split-Path $Key -Parent) | Out-Null
		& "$java\bin\keytool.exe" -genkeypair -keystore $Key -storetype PKCS12 -alias $name -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Zlay Studio" "-storepass:env" LOMPAT_PW
		if ($LASTEXITCODE -ne 0) { throw "The key could not be made." }
		Write-Host "Key made: $Key"
	} elseif (-not $env:LOMPAT_PW) { $env:LOMPAT_PW = Read-Hidden "Password of the upload key" }
	& "$java\bin\keytool.exe" -list -keystore $Key -alias $name "-storepass:env" LOMPAT_PW | Out-Null
	if ($LASTEXITCODE -ne 0) { throw "Wrong password, or this is not the Lompat Nusantara key." }
	$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $Key
	$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $name
	$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = $env:LOMPAT_PW
	$env:GRADLE_OPTS = "-Dorg.gradle.daemon=false"          # no helper program stays open with the password
	$start = Get-Date
	Write-Host "Building, about 2 minutes..."
	$p = Start-Process $godot -ArgumentList '--headless', '--path', "`"$root`"", '--export-release', '"Google Play Testing"', "`"$Out`"" -NoNewWindow -Wait -PassThru -RedirectStandardOutput "$env:TEMP\lompat_build.txt" -RedirectStandardError "$env:TEMP\lompat_build_errors.txt"
	if ($p.ExitCode -ne 0 -or -not (Test-Path $Out) -or (Get-Item $Out).LastWriteTime -lt $start) { throw "The build failed. Tell Claude: look at $env:TEMP\lompat_build_errors.txt" }
	$check = & "$java\bin\jarsigner.exe" -verify $Out
	if (($check -join " ") -notmatch "jar verified") { throw "The file is not signed correctly." }
	Write-Host ""
	Write-Host "READY for Google Play: $Out" -ForegroundColor Green
} finally {
	foreach ($v in "LOMPAT_PW", "GODOT_ANDROID_KEYSTORE_RELEASE_PATH", "GODOT_ANDROID_KEYSTORE_RELEASE_USER", "GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD", "GRADLE_OPTS") { Remove-Item "Env:$v" -ErrorAction SilentlyContinue }
}
