# Đóng gói Lovy thành .exe cài đặt (Inno Setup)

## 0. Build Flutter Release

```powershell
fvm flutter clean
fvm flutter pub get
fvm flutter build windows --release -t lib/main.dart --dart-define=ENV=prod
```

Kiểm tra `build\windows\x64\runner\Release\` có đủ file `.dll` tương ứng với plugin trong `pubspec.yaml` (connectivity_plus, firebase_core, flutter_secure_storage, url_launcher, share_plus, package_info_plus, device_info_plus, flutter_local_notifications, sqlite3_flutter_libs...). Thiếu DLL nào thì build lại từ đầu (`flutter clean` trước).

## 1. Cài Inno Setup

Tải và cài Inno Setup 6 từ https://jrsoftware.org/isinfo.php (đã cài sẵn tại `C:\Program Files (x86)\Inno Setup 6\`).

## 2. Script `installer.iss`

Đặt tại `c:\lovy\installer.iss` (root project):

```iss
#define MyAppName "Lovy"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "JustCode"
#define MyAppExeName "lovy.exe"
#define MyReleaseDir "build\windows\x64\runner\Release"

[Setup]
AppId={{92882EC6-BA20-43F5-B1FD-B538CD5275B0}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=installer_output
OutputBaseFilename={#MyAppName}Setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"

[Files]
Source: "{#MyReleaseDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent
```

`AppId` GUID cố định — đổi thì user cũ nhận app là "khác", mất update-in-place. Chỉ đổi nếu chủ động muốn vậy.

Version bump: sửa `MyAppVersion` khớp `pubspec.yaml` (`version:` field) trước khi build.

## 3. Compile bằng CLI

```powershell
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer.iss
```

Output: `installer_output\LovySetup-1.0.0.exe`

## 4. Test

Chạy installer trên máy sạch (không có Flutter SDK) để xác nhận app khởi động, không thiếu DLL, không lỗi Firebase init.
