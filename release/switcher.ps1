# Claude Accounts / Conturi Claude - switch between several Claude Desktop accounts on Windows.
# Created by Virtuos Art Lab SRL. Unofficial tool, not affiliated with Anthropic. MIT License.
param([switch]$CheckUpdate)   # -CheckUpdate: verificare in fundal, fara fereastra
$ErrorActionPreference = 'Stop'

# ---------- Versiune si actualizari semnate ----------
$AppVersion = '1.3.0'
$UpdateBase      = 'https://raw.githubusercontent.com/anndrei1906/Multiple-Claude-Accounts/main/release/'
$UPDATE_PUBKEY_N = 'roHMf05on69Ufnb1/c/6dXUzrSFsHfcOQUKgP8KPKCOMaTwCfNSA7ace1X85BBh6X0RzEkF1c/fLV12lUy9hyKJttB1qmkCtmozRRgxkLcX5iqVx/piHzTEJiry6hNe+z7OqmKdw3ayiepAm/WKymmEZXYT7o3087A93BOpTsopVde+/gx6jy1Mn+Gvw0ed/6Zv2fMP7rbctfDRQXhczsmveNEuj/gQDb1x4z8IT5QwQub6FXV6BMcqRWtWJzKqE9Q2OtNQY+CB9Hnr+wuN++0ByihxvfVLy5u6iVhyL7QyQI75hObmWJLjFl3fJkV6ALGwBM1U2eTj+xMzJbboSOk5MIFnQ9M+9HjNcSuWWtroVXo7BzxJEBIi3ctZUgWzc6locGpLwtmY51ndTUy5hO4zj4xPthLb/Y6JKSMNol3k8iKFJ2qpABvQqOAB9bM3tMV5pdtSbCKHjhXorLcmw80DlMO04bDyF+0CRkWGMTyM5VpwdEF4YI6BXaL6um3TP'
$UPDATE_PUBKEY_E = 'AQAB'
if (-not $CheckUpdate) { Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml, System.Drawing }

$Here       = $PSScriptRoot
$ConfigPath = Join-Path $env:APPDATA 'Claude-Accounts.json'
$OldConfig  = Join-Path $env:APPDATA 'Claude-Conturi.json'
if (-not (Test-Path $ConfigPath) -and (Test-Path $OldConfig)) { Copy-Item $OldConfig $ConfigPath }

# ---------- Limba (RO daca sistemul e in romana, altfel EN) ----------
$IsRo = ((Get-UICulture).TwoLetterISOLanguageName -eq 'ro') -or ((Get-Culture).TwoLetterISOLanguageName -eq 'ro')
$T = if ($IsRo) { @{
    appName='Conturi Claude'; subtitle='Alege contul în care vrei să lucrezi'; close='Închide'; add='+   Adaugă cont'
    main='Cont principal'; acc='Cont'; mainTag='profil principal'; openBtn='Deschide'; swBtn='Comută'
    on='Deschis'; off='Închis'; addEmail='Adaugă email-ul'; notSigned='Neconectat încă'; otherAcc='alt cont logat, verifică'
    cardTip='Click pentru a deschide sau a aduce în față acest cont'; editTip='Editează numele și email-ul'
    edit='Editează contul'; newAcc='Cont nou'; nameLbl='Nume (ex.: Muncă, Personal)'; emailLbl='Email-ul contului'
    cancel='Anulează'; save='Salvează'; desc='Comută între conturile Claude'; err='A apărut o eroare'; details='Detalii'
    noClaude='Nu am găsit aplicația Claude Desktop instalată.'
    updAvail='Versiune nouă disponibilă: {0}'; updBtn='Actualizează'; updating='Se actualizează...'; updFail='Actualizarea a eșuat: {0}'
    madeBy='Creat de Virtuos Art Lab'
    notifyLbl='Anunță-mă când apare o versiune nouă'; notifyTip='Verifică o dată pe zi în fundal, printr-o sarcină programată Windows'
    toastBody='Click pentru a deschide panoul și a actualiza.'; onTitle='Notificările sunt active'; onBody='Vei fi anunțat aici când apare o versiune nouă. Le poți opri din panou.'
} } else { @{
    appName='Claude Accounts'; subtitle='Pick the account you want to work in'; close='Close'; add='+   Add account'
    main='Main account'; acc='Account'; mainTag='main profile'; openBtn='Open'; swBtn='Switch'
    on='Running'; off='Not running'; addEmail='Add the email'; notSigned='Not signed in yet'; otherAcc='different account signed in, check'
    cardTip='Click to open this account or bring it to the front'; editTip='Edit name and email'
    edit='Edit account'; newAcc='New account'; nameLbl='Name (e.g. Work, Personal)'; emailLbl='Account email'
    cancel='Cancel'; save='Save'; desc='Switch between your Claude accounts'; err='An error occurred'; details='Details'
    noClaude='Claude Desktop does not seem to be installed.'
    updAvail='New version available: {0}'; updBtn='Update'; updating='Updating...'; updFail='Update failed: {0}'
    madeBy='Created by Virtuos Art Lab'
    notifyLbl='Notify me about new versions'; notifyTip='Checks once a day in the background, using a Windows scheduled task'
    toastBody='Click to open the panel and update.'; onTitle='Notifications are on'; onBody='You will be told here when a new version is available. You can turn this off in the panel.'
} }
$LogPath    = Join-Path $env:TEMP 'claude-conturi-log.txt'
function Log([string]$m) { try { Add-Content -Path $LogPath -Value "$(Get-Date -Format s) $m" } catch {} }

$AppUserModelId = 'ClaudeAccounts.Switcher'
$InstallDir = Join-Path $env:LOCALAPPDATA 'Programs\Claude Accounts'
$PsExe      = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$StatePath  = Join-Path $env:APPDATA 'Claude-Accounts-updates.json'
$TaskName   = 'Claude Accounts - update check'
$ClassesKey = 'HKCU:\Software\Classes'

# ---------- Verificare semnatura RSA + SHA-256 ----------
function Test-UpdateSignature([byte[]]$data, [byte[]]$sig) {
    $p = New-Object System.Security.Cryptography.RSAParameters
    $p.Modulus  = [Convert]::FromBase64String($UPDATE_PUBKEY_N)
    $p.Exponent = [Convert]::FromBase64String($UPDATE_PUBKEY_E)
    try {
        $rsa = New-Object System.Security.Cryptography.RSACng
        $rsa.ImportParameters($p)
        return $rsa.VerifyData($data, $sig, [System.Security.Cryptography.HashAlgorithmName]::SHA256,
                               [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    } catch {
        $rsa = New-Object System.Security.Cryptography.RSACryptoServiceProvider
        $rsa.ImportParameters($p)
        return $rsa.VerifyData($data, 'SHA256', $sig)
    }
}

function Get-Sha256Hex([byte[]]$bytes) {
    $h = [System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
    return ([BitConverter]::ToString($h) -replace '-', '').ToLower()
}

function Read-SignedManifest([byte[]]$data, [string]$sigText) {
    # Intoarce manifestul doar daca e semnat corect si contine o versiune mai noua; altfel $null
    $sig = [Convert]::FromBase64String($sigText.Trim())
    if (-not (Test-UpdateSignature $data $sig)) { Log 'update check: INVALID signature, ignored'; return $null }
    $m = [Text.Encoding]::UTF8.GetString($data) | ConvertFrom-Json
    if ($m.app -ne 'claude-accounts' -or -not $m.files.windows) { return $null }
    if ([version]$m.version -le [version]$AppVersion) { return $null }
    return $m
}

# ---------- Notificari Windows ----------
function Load-UpdState {
    $st = @{ notify = $true; setup = 0; lastVersion = ''; lastTime = '' }
    if (Test-Path $StatePath) {
        try {
            $o = Get-Content $StatePath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($k in @($st.Keys)) { if ($null -ne $o.$k) { $st[$k] = $o.$k } }
        } catch { Log "state: $($_.Exception.Message)" }
    }
    return $st
}
function Save-UpdState($st) { $st | ConvertTo-Json | Set-Content -Path $StatePath -Encoding UTF8 }

function Get-ToastXml([string]$title, [string]$body) {
    $t = [Security.SecurityElement]::Escape($title); $b = [Security.SecurityElement]::Escape($body)
    return "<toast activationType=`"protocol`" launch=`"claude-accounts:open`"><visual><binding template=`"ToastGeneric`"><text>$t</text><text>$b</text></binding></visual></toast>"
}
function Show-Toast([string]$title, [string]$body) {
    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
    $x = New-Object Windows.Data.Xml.Dom.XmlDocument
    $x.LoadXml((Get-ToastXml $title $body))
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($AppUserModelId).Show([Windows.UI.Notifications.ToastNotification]::new($x))
}

function Enable-UpdateNotifications {
    $script = Join-Path $InstallDir 'switcher.ps1'
    # Numele si iconita afisate in notificare
    $k = "$ClassesKey\AppUserModelId\$AppUserModelId"
    New-Item -Path $k -Force | Out-Null
    Set-ItemProperty -Path $k -Name 'DisplayName' -Value $T.appName
    $ico = Join-Path $InstallDir 'claude.ico'
    if (Test-Path $ico) { Set-ItemProperty -Path $k -Name 'IconUri' -Value $ico }
    # Click pe notificare: deschide panoul. Comanda nu preia nimic din adresa (fara %1), deci un site nu poate trimite argumente.
    $u = "$ClassesKey\claude-accounts"
    New-Item -Path "$u\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path $u -Name '(default)' -Value 'URL:Claude Accounts'
    Set-ItemProperty -Path $u -Name 'URL Protocol' -Value ''
    Set-ItemProperty -Path "$u\shell\open\command" -Name '(default)' -Value "`"$PsExe`" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""
    # Verificare zilnica, la o ora aleatorie intre 10 si 18; daca PC-ul e oprit, ruleaza la prima ocazie
    $psArgs = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`" -CheckUpdate"
    if ([Environment]::OSVersion.Version.Build -ge 17763) {
        $act = New-ScheduledTaskAction -Execute "$env:WINDIR\System32\conhost.exe" -Argument "--headless `"$PsExe`" $psArgs"
    } else {
        $act = New-ScheduledTaskAction -Execute $PsExe -Argument $psArgs
    }
    $trg = New-ScheduledTaskTrigger -Daily -At ([DateTime]::Today.AddMinutes((Get-Random -Minimum 600 -Maximum 1080)))
    $set = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
    Register-ScheduledTask -TaskName $TaskName -Action $act -Trigger $trg -Settings $set -Description 'Claude Accounts: checks once a day for a signed new version. Turn it off in the Claude Accounts panel.' -Force | Out-Null
}
function Disable-UpdateNotifications {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
}

# ---------- Modul de fundal: verifica, anunta si iese ----------
if ($CheckUpdate) {
    try {
        $st = Load-UpdState
        if (-not $st.notify) { exit 0 }
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $bust = '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        $wc = New-Object System.Net.WebClient
        $m = Read-SignedManifest ($wc.DownloadData($UpdateBase + 'version.json' + $bust)) ($wc.DownloadString($UpdateBase + 'version.json.sig' + $bust))
        if ($m) {
            # Aceeasi versiune: reaminteste cel mult o data la 7 zile
            $recent = $false
            if ($st.lastVersion -eq $m.version -and $st.lastTime) {
                $recent = ([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - [long]$st.lastTime) -lt 604800
            }
            if (-not $recent) {
                $notes = if ($IsRo) { [string]$m.notes.ro } else { [string]$m.notes.en }
                Show-Toast ($T.updAvail -f $m.version) ("$notes`n$($T.toastBody)".Trim())
                $st.lastVersion = [string]$m.version
                $st.lastTime = [string][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
                Save-UpdState $st
                Log "notified $($m.version)"
            }
        }
    } catch { Log "background check: $($_.Exception.Message)" }
    exit 0
}

trap {
    Log "EROARE: $($_ | Out-String)"
    [System.Windows.MessageBox]::Show("$($T.err):`n$($_.Exception.Message)`n`n$($T.details): $LogPath", $T.appName) | Out-Null
    exit 1
}

if (-not ('ClaudeSwitch.Native' -as [type])) {
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
namespace ClaudeSwitch {
  [ComImport, Guid("2e941141-7f97-4756-ba1d-9decde894a3d"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  public interface IApplicationActivationManager {
    [PreserveSig] int ActivateApplication([MarshalAs(UnmanagedType.LPWStr)] string appUserModelId,
      [MarshalAs(UnmanagedType.LPWStr)] string arguments, int options, out uint processId);
  }
  [ComImport, Guid("45BA127D-10A8-46EA-8AB7-56EA9078943C")]
  public class ApplicationActivationManager {}
  public static class Native {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    public static int Activate(string id, string args) {
      var m = (IApplicationActivationManager)new ApplicationActivationManager();
      uint pid; return m.ActivateApplication(id, args, 0, out pid);
    }
    [DllImport("shell32.dll")] public static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string id);
    [DllImport("shell32.dll")] static extern int SHGetPropertyStoreFromParsingName([MarshalAs(UnmanagedType.LPWStr)] string path,
      IntPtr pbc, int flags, ref Guid iid, out IPropertyStore store);
    public static void SetShortcutAppId(string lnk, string appId) {
      Guid iid = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99");
      IPropertyStore st;
      int hr = SHGetPropertyStoreFromParsingName(lnk, IntPtr.Zero, 2, ref iid, out st);
      if (hr != 0) Marshal.ThrowExceptionForHR(hr);
      var key = new PropertyKey { fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"), pid = 5 };
      var pv = new PropVariant { vt = 31, p = Marshal.StringToCoTaskMemUni(appId) };
      try { st.SetValue(ref key, ref pv); st.Commit(); }
      finally { Marshal.FreeCoTaskMem(pv.p); Marshal.ReleaseComObject(st); }
    }
  }
  [StructLayout(LayoutKind.Sequential)] public struct PropertyKey { public Guid fmtid; public uint pid; }
  [StructLayout(LayoutKind.Explicit, Size = 24)] public struct PropVariant {
    [FieldOffset(0)] public ushort vt; [FieldOffset(8)] public IntPtr p;
  }
  [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  public interface IPropertyStore {
    [PreserveSig] int GetCount(out uint c);
    [PreserveSig] int GetAt(uint i, out PropertyKey k);
    [PreserveSig] int GetValue(ref PropertyKey k, out PropVariant v);
    [PreserveSig] int SetValue(ref PropertyKey k, ref PropVariant v);
    [PreserveSig] int Commit();
  }
}
"@
}

# ---------- Fundal animat (randat in C# pentru fluiditate) ----------
if (-not ('ClaudeFx.Backdrop' -as [type])) {
$refs = @([System.Windows.Window].Assembly.Location, [System.Windows.Media.Visual].Assembly.Location,
          [System.Windows.DependencyObject].Assembly.Location, [System.Xaml.XamlType].Assembly.Location)
Add-Type -ReferencedAssemblies $refs -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media;
namespace ClaudeFx {
  public class Backdrop : FrameworkElement {
    class P { public double x, y, vx, vy, r, ph; }
    readonly List<P> ps = new List<P>();
    readonly Random rnd = new Random();
    TimeSpan last = TimeSpan.Zero;
    double t = 0;
    bool ready = false;
    static readonly Color Accent = Color.FromRgb(0xD9, 0x77, 0x57);
    static readonly Color Violet = Color.FromRgb(0x7A, 0x6B, 0xE0);
    static readonly Color Teal   = Color.FromRgb(0x3F, 0xB8, 0xC8);
    static readonly Color Light  = Color.FromRgb(0xF2, 0xB8, 0x9E);

    public Backdrop() {
      IsHitTestVisible = false;
      Loaded   += (s, e) => CompositionTarget.Rendering += OnFrame;
      Unloaded += (s, e) => CompositionTarget.Rendering -= OnFrame;
    }

    void Init() {
      double w = ActualWidth, h = ActualHeight;
      for (int i = 0; i < 26; i++) {
        ps.Add(new P { x = rnd.NextDouble() * w, y = rnd.NextDouble() * h,
          vx = (rnd.NextDouble() - 0.5) * 16, vy = (rnd.NextDouble() - 0.5) * 16,
          r = 1.0 + rnd.NextDouble() * 1.6, ph = rnd.NextDouble() * 6.283 });
      }
      ready = true;
    }

    void OnFrame(object sender, EventArgs e) {
      var re = e as RenderingEventArgs;
      if (re == null) return;
      if (last == TimeSpan.Zero) { last = re.RenderingTime; return; }
      double dt = (re.RenderingTime - last).TotalSeconds;
      if (dt < 1.0 / 30) return;
      last = re.RenderingTime;
      if (dt > 0.1) dt = 0.1;
      t += dt;
      double w = ActualWidth, h = ActualHeight;
      if (w < 1 || h < 1) return;
      if (!ready) Init();
      foreach (var p in ps) {
        p.x += p.vx * dt; p.y += p.vy * dt;
        if (p.x < -10) p.x = w + 10; else if (p.x > w + 10) p.x = -10;
        if (p.y < -10) p.y = h + 10; else if (p.y > h + 10) p.y = -10;
      }
      InvalidateVisual();
    }

    static Brush Glow(Color c, double alpha) {
      var b = new RadialGradientBrush();
      b.GradientStops.Add(new GradientStop(Color.FromArgb((byte)(alpha * 255), c.R, c.G, c.B), 0));
      b.GradientStops.Add(new GradientStop(Color.FromArgb((byte)(alpha * 90), c.R, c.G, c.B), 0.45));
      b.GradientStops.Add(new GradientStop(Color.FromArgb(0, c.R, c.G, c.B), 1));
      b.Freeze();
      return b;
    }

    protected override void OnRender(DrawingContext dc) {
      double w = ActualWidth, h = ActualHeight;
      if (w < 1 || h < 1) return;

      // aura
      double r1 = w * 0.70, r2 = w * 0.65, r3 = w * 0.45;
      dc.DrawEllipse(Glow(Accent, 0.30), null, new Point(w * (0.78 + 0.14 * Math.Sin(t * 0.21)), h * (0.15 + 0.10 * Math.Cos(t * 0.17))), r1, r1);
      dc.DrawEllipse(Glow(Violet, 0.20), null, new Point(w * (0.18 + 0.12 * Math.Cos(t * 0.15)), h * (0.88 + 0.08 * Math.Sin(t * 0.23))), r2, r2);
      dc.DrawEllipse(Glow(Teal, 0.08), null, new Point(w * (0.50 + 0.30 * Math.Sin(t * 0.11 + 1)), h * (0.50 + 0.25 * Math.Cos(t * 0.13))), r3, r3);

      // scanteie cu raze, rotire lenta
      var c = new Point(w - 70, 62);
      double rot = t * 0.12, pulse = 0.75 + 0.25 * Math.Sin(t * 1.3);
      for (int i = 0; i < 12; i++) {
        double a = rot + i * Math.PI / 6;
        double len = (i % 2 == 0 ? 34 : 20) * pulse;
        var pen = new Pen(new SolidColorBrush(Color.FromArgb((byte)(i % 2 == 0 ? 46 : 28), Accent.R, Accent.G, Accent.B)), i % 2 == 0 ? 3 : 2);
        pen.StartLineCap = PenLineCap.Round; pen.EndLineCap = PenLineCap.Round; pen.Freeze();
        dc.DrawLine(pen, new Point(c.X + Math.Cos(a) * 7, c.Y + Math.Sin(a) * 7), new Point(c.X + Math.Cos(a) * (7 + len), c.Y + Math.Sin(a) * (7 + len)));
      }

      // retea de particule
      const double D = 110;
      for (int i = 0; i < ps.Count; i++) {
        for (int j = i + 1; j < ps.Count; j++) {
          double dx = ps[i].x - ps[j].x, dy = ps[i].y - ps[j].y;
          double d = Math.Sqrt(dx * dx + dy * dy);
          if (d < D) {
            var pen = new Pen(new SolidColorBrush(Color.FromArgb((byte)((1 - d / D) * 70), Light.R, Light.G, Light.B)), 0.7);
            pen.Freeze();
            dc.DrawLine(pen, new Point(ps[i].x, ps[i].y), new Point(ps[j].x, ps[j].y));
          }
        }
      }
      foreach (var p in ps) {
        double f = 0.55 + 0.45 * Math.Sin(t * 2.0 + p.ph);
        dc.DrawEllipse(Glow(Light, 0.22 * f), null, new Point(p.x, p.y), p.r * 5, p.r * 5);
        var core = new SolidColorBrush(Color.FromArgb((byte)(140 + 100 * f), Light.R, Light.G, Light.B)); core.Freeze();
        dc.DrawEllipse(core, null, new Point(p.x, p.y), p.r, p.r);
      }

      // unda de lumina care trece de sus in jos
      double period = 7.0, band = 90;
      double y = ((t % period) / period) * (h + band * 2) - band;
      var lg = new LinearGradientBrush { StartPoint = new Point(0, 0), EndPoint = new Point(0, 1) };
      lg.GradientStops.Add(new GradientStop(Color.FromArgb(0, Accent.R, Accent.G, Accent.B), 0));
      lg.GradientStops.Add(new GradientStop(Color.FromArgb(20, Accent.R, Accent.G, Accent.B), 0.5));
      lg.GradientStops.Add(new GradientStop(Color.FromArgb(0, Accent.R, Accent.G, Accent.B), 1));
      lg.Freeze();
      dc.DrawRectangle(lg, null, new Rect(0, y, w, band));
    }
  }
}
"@
}

# ---------- Aplicatia Claude ----------
$pkg = Get-AppxPackage -Name 'Claude' -ErrorAction SilentlyContinue | Select-Object -First 1
$Aumid = $null; $ClaudeExe = $null
if ($pkg) {
    # Instalare din Microsoft Store / MSIX: se porneste prin activarea pachetului
    $appId     = @((Get-AppxPackageManifest $pkg).Package.Applications.Application)[0].Id
    $Aumid     = "$($pkg.PackageFamilyName)!$appId"
    $ClaudeExe = Join-Path $pkg.InstallLocation 'app\claude.exe'
} else {
    # Instalare clasica (installer .exe)
    $sq = Join-Path $env:LOCALAPPDATA 'AnthropicClaude'
    $cands = @()
    if (Test-Path $sq) { $cands += Get-ChildItem $sq -Directory -Filter 'app-*' | Sort-Object LastWriteTime -Descending | ForEach-Object { Join-Path $_.FullName 'claude.exe' } }
    $cands += @((Join-Path $sq 'claude.exe'), (Join-Path $env:LOCALAPPDATA 'Programs\Claude\Claude.exe'), (Join-Path $env:ProgramFiles 'Claude\Claude.exe'))
    $ClaudeExe = $cands | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
    if (-not $ClaudeExe) { throw $T.noClaude }
}

# ---------- Instalare in %LOCALAPPDATA%\Programs + scurtatura in Start ----------
if ($Here.TrimEnd('\') -ne $InstallDir.TrimEnd('\')) {
    # Prima rulare dintr-un alt loc (ex. Desktop): copiaza programul in folderul de instalare si reporneste de acolo
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Copy-Item -Path $PSCommandPath -Destination (Join-Path $InstallDir 'switcher.ps1') -Force
    Unblock-File -Path (Join-Path $InstallDir 'switcher.ps1') -ErrorAction SilentlyContinue
    $oldIco = Join-Path $Here 'claude.ico'
    if (Test-Path $oldIco) { Copy-Item $oldIco (Join-Path $InstallDir 'claude.ico') -Force }
    $desk = [Environment]::GetFolderPath('Desktop')
    $progs = [Environment]::GetFolderPath('Programs')
    foreach ($p in @((Join-Path $desk 'Conturi Claude.lnk'), (Join-Path $progs 'Conturi Claude.lnk'), (Join-Path $progs 'Claude Accounts.lnk'), (Join-Path $desk 'Claude - Conturi.bat'))) {
        if (Test-Path $p) { Remove-Item $p -Force -ErrorAction SilentlyContinue }
    }
    Log "Mutat in $InstallDir din $Here"
    Start-Process -FilePath $PsExe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$(Join-Path $InstallDir 'switcher.ps1')`"" -WorkingDirectory $InstallDir
    # Sterge vechile instalari ale acestui instrument (nu folderul descarcat de utilizator)
    $oldInstall = Join-Path $env:LOCALAPPDATA 'Programs\Conturi Claude'
    if ((Test-Path $oldInstall) -and ($oldInstall -ne $InstallDir)) { Remove-Item $oldInstall -Recurse -Force -ErrorAction SilentlyContinue }
    if ((Split-Path $Here -Leaf) -in @('.claude-conturi', 'Conturi Claude')) {
        Start-Sleep -Milliseconds 500
        Remove-Item -Path $Here -Recurse -Force -ErrorAction SilentlyContinue
    }
    exit 0
}

[void][ClaudeSwitch.Native]::SetCurrentProcessExplicitAppUserModelID($AppUserModelId)

$IconPath = Join-Path $Here 'claude.ico'
try {
    if (-not (Test-Path $IconPath)) {
        $i = [System.Drawing.Icon]::ExtractAssociatedIcon($ClaudeExe)
        $fs = [IO.File]::Create($IconPath); $i.Save($fs); $fs.Close()
    }
} catch { Log "icon: $($_.Exception.Message)" }

try {
    $menuLnk = Join-Path ([Environment]::GetFolderPath('Programs')) "$($T.appName).lnk"
    if (-not (Test-Path $menuLnk)) {
        $ws = New-Object -ComObject WScript.Shell
        $s = $ws.CreateShortcut($menuLnk)
        $s.TargetPath       = $PsExe
        $s.Arguments        = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`""
        $s.WorkingDirectory = $Here
        $s.WindowStyle      = 7
        $s.IconLocation     = if (Test-Path $IconPath) { "$IconPath,0" } else { "$ClaudeExe,0" }
        $s.Description      = $T.desc
        $s.Save()
        try { [ClaudeSwitch.Native]::SetShortcutAppId($menuLnk, $AppUserModelId) } catch { Log "appid: $($_.Exception.Message)" }
    }
} catch { Log "scurtatura: $($_.Exception.Message)" }

# ---------- Date ----------
function Load-Accounts {
    $h = @{}
    if (Test-Path $ConfigPath) {
        try {
            $o = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($o.accounts) {
                foreach ($p in $o.accounts.PSObject.Properties) {
                    $h[$p.Name] = @{ name = [string]$p.Value.name; email = [string]$p.Value.email; uuid = [string]$p.Value.uuid }
                }
            } elseif ($o.names) {
                foreach ($p in $o.names.PSObject.Properties) { $h[$p.Name] = @{ name = [string]$p.Value; email = ''; uuid = '' } }
            }
        } catch { Log "config: $($_.Exception.Message)" }
    }
    $h
}
function Save-Accounts { @{ accounts = $script:Accounts } | ConvertTo-Json -Depth 4 | Set-Content -Path $ConfigPath -Encoding UTF8 }
$script:Accounts = Load-Accounts

function Get-Acc([string]$id) {
    if (-not $script:Accounts.ContainsKey($id)) { $script:Accounts[$id] = @{ name = ''; email = ''; uuid = '' } }
    $script:Accounts[$id]
}

function Get-DisplayName([string]$id) {
    $a = Get-Acc $id
    if ($a.name) { return $a.name }
    if ($id -eq 'Main') { return $T.main }
    return ($id -replace '^Cont', "$($T.acc) ")
}

# ID-ul contului logat in profil (Claude il pastreaza in config.json; email-ul nu e stocat local)
function Get-AccountUuid([string]$id) {
    $folder = if ($id -eq 'Main') { 'Claude' } else { "Claude-$id" }
    $paths = @(
        (Join-Path $env:APPDATA "$folder\config.json")
    )
    if ($pkg) { $paths = @(Join-Path $env:LOCALAPPDATA "Packages\$($pkg.PackageFamilyName)\LocalCache\Roaming\$folder\config.json") + $paths }
    foreach ($p in $paths) {
        try {
            if (Test-Path $p) {
                $t = Get-Content $p -Raw -ErrorAction Stop
                if ($t -match '"lastKnownAccountUuid"\s*:\s*"([0-9a-fA-F-]{36})"') { return $Matches[1] }
                if ($t -match '"accountUuid"\s*:\s*"([0-9a-fA-F-]{36})"') { return $Matches[1] }
            }
        } catch {}
    }
    return ''
}

function Get-Profiles {
    $list = @('Main')
    Get-ChildItem $env:APPDATA -Directory -Filter 'Claude-Cont*' -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^Claude-Cont\d+$' } |
        Sort-Object { [int]($_.Name -replace '\D', '') } |
        ForEach-Object { $list += ($_.Name -replace '^Claude-', '') }
    $list
}

function Get-Running {
    $map = @{}
    foreach ($p in @(Get-CimInstance Win32_Process -Filter "Name='claude.exe'" -ErrorAction SilentlyContinue)) {
        $cl = [string]$p.CommandLine
        if ($cl -like '*--type=*') { continue }
        if ($cl -match 'Claude-(Cont\d+)') { $map[$Matches[1]] = [int]$p.ProcessId }
        elseif (-not $map.ContainsKey('Main')) { $map['Main'] = [int]$p.ProcessId }
    }
    $map
}

function Open-Account([string]$id) {
    $running = Get-Running
    if ($running.ContainsKey($id)) {
        try {
            $h = (Get-Process -Id $running[$id]).MainWindowHandle
            if ($h -ne [IntPtr]::Zero) {
                if ([ClaudeSwitch.Native]::IsIconic($h)) { [void][ClaudeSwitch.Native]::ShowWindow($h, 9) }
                [void][ClaudeSwitch.Native]::SetForegroundWindow($h)
                return
            }
        } catch {}
    }
    $a = ''
    if ($id -ne 'Main') {
        $dir = Join-Path $env:APPDATA "Claude-$id"
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $a = "--user-data-dir=`"$dir`""
    }
    if ($Aumid) {
        $hr = [ClaudeSwitch.Native]::Activate($Aumid, $a)
        Log "Activate $id hr=$hr"
    } elseif ($a) {
        Start-Process -FilePath $ClaudeExe -ArgumentList $a
    } else {
        Start-Process -FilePath $ClaudeExe
    }
}

# ---------- Interfata ----------
$Styles = @'
<Window.Resources>
  <Style x:Key="Accent" TargetType="Button">
    <Setter Property="Foreground" Value="White"/>
    <Setter Property="Background" Value="#D97757"/>
    <Setter Property="FontSize" Value="13"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Padding" Value="14,7"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="BorderThickness" Value="0"/>
    <Setter Property="Template">
      <Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.85"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value>
    </Setter>
  </Style>
  <Style x:Key="Ghost" TargetType="Button" BasedOn="{StaticResource Accent}">
    <Setter Property="Background" Value="#B03A3936"/>
    <Setter Property="Foreground" Value="#E8E6DF"/>
    <Setter Property="FontWeight" Value="Normal"/>
  </Style>
  <Style x:Key="Icon" TargetType="Button" BasedOn="{StaticResource Accent}">
    <Setter Property="Background" Value="#00000000"/>
    <Setter Property="Foreground" Value="#9C9A92"/>
    <Setter Property="FontFamily" Value="Segoe MDL2 Assets"/>
    <Setter Property="FontSize" Value="12"/>
    <Setter Property="FontWeight" Value="Normal"/>
    <Setter Property="Padding" Value="9"/>
  </Style>
</Window.Resources>
'@

$NS = 'xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"'

$MainXaml = @"
<Window $NS Title="$($T.appName)" Width="420" SizeToContent="Height" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="NoResize" WindowStartupLocation="CenterScreen" FontFamily="Segoe UI">
$Styles
  <Grid Margin="14">
  <Border Background="#1E1D1C" CornerRadius="14">
    <Border.Effect><DropShadowEffect BlurRadius="22" ShadowDepth="0" Opacity="0.55"/></Border.Effect>
  </Border>
  <Border Background="#1E1D1C" CornerRadius="14" BorderBrush="#3A3936" BorderThickness="1">
   <Grid x:Name="Root">
    <StackPanel Margin="18,16,18,18">
      <Grid x:Name="Header" Background="#00000000" Margin="0,0,0,14">
        <StackPanel>
          <TextBlock Text="$($T.appName)" Foreground="#F5F4EE" FontSize="18" FontWeight="SemiBold"/>
          <TextBlock Text="$($T.subtitle)" Foreground="#9C9A92" FontSize="12" Margin="0,2,0,0"/>
        </StackPanel>
        <Button x:Name="CloseBtn" Style="{StaticResource Icon}" Content="&#xE8BB;" ToolTip="$($T.close)"
                HorizontalAlignment="Right" VerticalAlignment="Top"/>
      </Grid>
      <Border x:Name="UpdBar" Visibility="Collapsed" Background="#E0382A23" BorderBrush="#D97757" BorderThickness="1" CornerRadius="10" Padding="12,9" Margin="0,0,0,10">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <StackPanel VerticalAlignment="Center">
            <TextBlock x:Name="UpdText" Foreground="#F5F4EE" FontSize="13" FontWeight="SemiBold" TextWrapping="Wrap"/>
            <TextBlock x:Name="UpdNotes" Foreground="#C9C7BF" FontSize="11" TextWrapping="Wrap" Margin="0,2,0,0"/>
          </StackPanel>
          <Button x:Name="UpdBtn" Grid.Column="1" Style="{StaticResource Accent}" VerticalAlignment="Center" Margin="10,0,0,0"/>
        </Grid>
      </Border>
      <StackPanel x:Name="List"/>
      <Button x:Name="AddBtn" Style="{StaticResource Ghost}" Margin="0,4,0,0" Padding="14,10" Content="$($T.add)"/>
      <Grid Margin="2,10,2,0">
        <CheckBox x:Name="NotifyBox" Content="$($T.notifyLbl)" ToolTip="$($T.notifyTip)" Foreground="#9C9A92" FontSize="11" HorizontalAlignment="Left" VerticalContentAlignment="Center" Cursor="Hand"/>
        <TextBlock Text="v$AppVersion" Foreground="#6B6A66" FontSize="10" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,12,0,0">
        <Image x:Name="Brand" Width="18" Height="18" Margin="0,0,7,0" RenderOptions.BitmapScalingMode="HighQuality"/>
        <TextBlock Text="$($T.madeBy)" Foreground="#9C9A92" FontSize="11" VerticalAlignment="Center"/>
      </StackPanel>
    </StackPanel>
   </Grid>
  </Border>
  </Grid>
</Window>
"@

$CardXaml = @"
<Border $NS Background="#C42C2B29" BorderBrush="#33FFFFFF" BorderThickness="1" CornerRadius="10" Padding="12" Margin="0,0,0,8" Cursor="Hand">
  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/>
    </Grid.ColumnDefinitions>
    <Grid Width="40" Height="40" Margin="0,0,12,0">
      <Ellipse x:Name="Av"/>
      <TextBlock x:Name="Ini" Foreground="White" FontSize="16" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
    </Grid>
    <StackPanel Grid.Column="1" VerticalAlignment="Center">
      <TextBlock x:Name="Nm" Foreground="#F5F4EE" FontSize="14" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
      <TextBlock x:Name="Em" Foreground="#C9C7BF" FontSize="12" Margin="0,2,0,0" TextTrimming="CharacterEllipsis"/>
      <StackPanel Orientation="Horizontal" Margin="0,3,0,0">
        <Ellipse x:Name="Dot" Width="7" Height="7" VerticalAlignment="Center" Margin="0,0,6,0"/>
        <TextBlock x:Name="St" Foreground="#9C9A92" FontSize="12"/>
      </StackPanel>
    </StackPanel>
    <Button x:Name="Ren" Grid.Column="2" Style="{DynamicResource Icon}" Content="&#xE70F;" VerticalAlignment="Center" Margin="4,0"/>
    <Button x:Name="Go" Grid.Column="3" Style="{DynamicResource Accent}" VerticalAlignment="Center" MinWidth="92"/>
  </Grid>
</Border>
"@

$DialogXaml = @"
<Window $NS WindowStyle="None" AllowsTransparency="True" Background="Transparent" SizeToContent="WidthAndHeight"
        WindowStartupLocation="CenterOwner" ResizeMode="NoResize" ShowInTaskbar="False" FontFamily="Segoe UI">
$Styles
  <Border Background="#262624" CornerRadius="12" BorderBrush="#3A3936" BorderThickness="1" Padding="20" Width="330" Margin="12">
    <Border.Effect><DropShadowEffect BlurRadius="18" ShadowDepth="0" Opacity="0.55"/></Border.Effect>
    <StackPanel>
      <TextBlock x:Name="T" Foreground="#F5F4EE" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,14"/>
      <TextBlock Text="$($T.nameLbl)" Foreground="#9C9A92" FontSize="12" Margin="0,0,0,4"/>
      <TextBox x:Name="Box" FontSize="14" Padding="8,6" Background="#1F1E1D" Foreground="#F5F4EE" BorderBrush="#4A4945" CaretBrush="#F5F4EE"/>
      <TextBlock Text="$($T.emailLbl)" Foreground="#9C9A92" FontSize="12" Margin="0,12,0,4"/>
      <TextBox x:Name="Mail" FontSize="14" Padding="8,6" Background="#1F1E1D" Foreground="#F5F4EE" BorderBrush="#4A4945" CaretBrush="#F5F4EE"/>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,16,0,0">
        <Button x:Name="Cancel" Style="{StaticResource Ghost}" Content="$($T.cancel)" IsCancel="True" Margin="0,0,8,0"/>
        <Button x:Name="Ok" Style="{StaticResource Accent}" Content="$($T.save)" IsDefault="True"/>
      </StackPanel>
    </StackPanel>
  </Border>
</Window>
"@

$bc      = New-Object System.Windows.Media.BrushConverter
$Palette = @('#D97757', '#6A9BD8', '#7DB87C', '#B98AD8', '#D8B25E', '#5EC4C4')
$Green   = $bc.ConvertFromString('#4CC38A')
$Grey    = $bc.ConvertFromString('#6B6A66')
$Amber   = $bc.ConvertFromString('#E0A84E')
$EmailFg = $bc.ConvertFromString('#C9C7BF')
$CardBg  = $bc.ConvertFromString('#C42C2B29')
$CardHov = $bc.ConvertFromString('#E03A3936')

$script:Window = [Windows.Markup.XamlReader]::Parse($MainXaml)
try { if (Test-Path $IconPath) { $script:Window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([Uri]$IconPath) } } catch {}
$BrandPng = 'iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAMAAABg3Am1AAABgFBMVEX8/fwNhlAHOzdtt1MRlU0QeGYKRToKeUvP5tQMZlTZ5+MNV0tUl0sQSkNKh0xlp1NoxWxTynH///9O1IkAAAA0pUw30YTM2NULWDsTg2RPqUvl6+g0dUgozXuu2LMnh3BCeU3+/v4JaDsriVJtu2cgTUpZs1K018kIhz0kVk8vzoFL0H2Sya78/Pz+/v7+/f4raUYtlWtruJFn1YyHxHHY9OMRbWEKdjmPyo+26s3T8d0cynclnko20HxMm22R04+O4rBIqW5umIdmwF0FkT5Nj4VQnI5hm1R1opZt3aKQu4ypvLmo1ZkALisiWz0pYzlDamZReWlatoFqq2t4tKl5w5p84K6Ep5qHunWkyrSy577B37fD4Lg9ZWEwcjc6gTohmz84pGlCkj1Ss3xVwl9ihoBinHuTqaaEvq2e1a2e6cOmz8fAzcvh7t7i8NsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAhrpfNAAAAgHRSTlP+//////////7//v////////8B/wD///7////+//////+X/////v////7///8tfNn////////////////////////////////////////////////////////////+//////////////////////8AAAAAAAAAAAAAAAAAAAAAAM583joAAAQPSURBVHhelZZXd9s4EIUvCIqgJFIkJZEWaUlWs6zi3h3bcY0Tp9fNZrO99///uGcGkK2cdU7i+ySA8+HODACRqJbL1aX2Cj6plfYSxaJcri5/MthouVouo1xtf2480C6XUV3GLElT179u1nIVS8A3lu9bzzni9Gm9VSp5QSBlE8BGpVK5BLA1GiVJowJgCW3g0RPLsp48IsB9ulpvlTwvCHoAmlE0PtwCcLnfaDQadygpUH+eW5ZlDdniwTNyuB8EXwOIoqhxDGBvf9QY7X9Bz3U7/7Ysy7F+4yLqdQa+BHAURRGlgUpjNGok01W9sBzHKvLMw2+phswF7oRhFH0F4M9G0hjt700DM5bjONZbniqVPM9jg7Mw2qCZJElG+2x1rV+IKHJv333neZ4LuDIMIxfA8WGSJFzxlAqO49ScU57xPO8hgE0Znh1RSxOK54qnderUarUOLYjmj9k/ZCDPzmjZjcNKkuiEpl1mi7VavvMrzwfaQMrH1NKoUqkc6opNHbMFGryt5Ttqhy3cWeC9lFLSIIzGlTHXjmPT2Rmder2j1M7dSZoUT4ej+XMUjce029gyiaGQ53UXO0qJnQVNNDMpN9kgDMOIdhu4PDQpFTp63e6OEgNj0e9LScscSSL48d64MgFUZ4ZX3RFCDCgP7Mb9jAxcKWXYp90GNqYAk/rJQAhxQNnGcZZRD6lVcldXHI31vgMFJRSnvjcQwh4sAusHcUxhTYrn1LAVRdEVIIRaY/RE2LZtw7XjOKMxx9Nm0MkNw0gXg4IQQnHqLgGDNy/t2P6DKskmmwG3T8VPAUJbrLOFbdsnhGfUK7pIQCh7vV5vGlCLxkwDVFMvzvp93gw8JquepGtrUhJibtriJ6r4IM4yukjAv1yMvALSNM2l6ncmbLagsPgg1r0CNgOtiUOOlfKzRSFs8YZ+nMemV3ifGeCVSUkD6jUP14SwKU/bPoi/594hyILAIwUfALkcH/N3QlD9L89Nr4BdDvZKpdL9D4H8A21BHV64KgWuiSYZYDuf397ezuVy3JIFaumasO3zdX7+qkuLl1qtVn0C5LW28xd6BSqdzwipOeh26/V6fXV19VnLOBSLxaImzPVBKmw+hQDuds36rVb9xRSgmXt6Zl0JW/wwsfufCr5P8UywhStIXNCNKvgsJviAXKhUCF3xRwDHcTRRJOAvlabm9H4EcOiPVRN0uedyaarW3YlmpmSKduj14Ph+0aeiX6s0TbkKoZTqdGo1+mdn+QbgARMFgE+WAYRS+XztmmBgBS7zjuNbdDYu8teA0oAzsfApvI0Z7efwW26B4nNKqRsyIqCNJRTm/fn5+eHQp/fovdycUZfER2I4HM6T/CG9dj//w4G0XL39p8OtP05u+/nzH2rIcR71u9rjAAAAAElFTkSuQmCC'
try {
    $bi = New-Object System.Windows.Media.Imaging.BitmapImage
    $bi.BeginInit()
    $bi.CacheOption = 'OnLoad'
    $bi.StreamSource = New-Object System.IO.MemoryStream(,[Convert]::FromBase64String($BrandPng))
    $bi.EndInit()
    $script:Window.FindName('Brand').Source = $bi
} catch { Log "logo: $($_.Exception.Message)" }
$Root = $script:Window.FindName('Root')
try { $Root.Children.Insert(0, (New-Object ClaudeFx.Backdrop)) } catch { Log "fundal: $($_.Exception.Message)" }
$Root.Add_SizeChanged({ $this.Clip = New-Object System.Windows.Media.RectangleGeometry((New-Object System.Windows.Rect(0, 0, $this.ActualWidth, $this.ActualHeight)), 13, 13) })
$List   = $Window.FindName('List')
$script:Cards = @{}

function Show-AccountDialog([string]$title, [string]$name, [string]$email) {
    $d = [Windows.Markup.XamlReader]::Parse($DialogXaml)
    $d.Owner = $script:Window
    $d.FindName('T').Text = $title
    $d.FindName('Box').Text = $name
    $d.FindName('Mail').Text = $email
    $script:DlgResult = $null
    $d.FindName('Ok').Add_Click({
        $w = [System.Windows.Window]::GetWindow($this)
        $n = $w.FindName('Box').Text.Trim()
        if (-not $n) { [void]$w.FindName('Box').Focus(); return }
        $script:DlgResult = @{ name = $n; email = $w.FindName('Mail').Text.Trim() }
        $w.Close()
    })
    $d.Add_ContentRendered({ $b = $this.FindName('Box'); [void]$b.Focus(); $b.SelectAll() })
    $d.Add_MouseLeftButtonDown({ try { $this.DragMove() } catch {} })
    [void]$d.ShowDialog()
    return $script:DlgResult
}

function Edit-Account([string]$id, [string]$title) {
    $a = Get-Acc $id
    $r = Show-AccountDialog $title (Get-DisplayName $id) $a.email
    if (-not $r) { return $false }
    $a.name  = $r.name
    $a.email = $r.email
    $a.uuid  = Get-AccountUuid $id
    Save-Accounts
    return $true
}

function Update-Email([string]$id, $tb) {
    $a = Get-Acc $id
    $cur = Get-AccountUuid $id
    if (-not $a.email) {
        $tb.Text = if ($cur -or $id -eq 'Main') { $T.addEmail } else { $T.notSigned }
        $tb.Foreground = $Grey
        $tb.FontStyle = [System.Windows.FontStyles]::Italic
        return
    }
    $tb.FontStyle = [System.Windows.FontStyles]::Normal
    if (-not $a.uuid -and $cur) { $a.uuid = $cur; Save-Accounts }
    if ($a.uuid -and $cur -and $a.uuid -ne $cur) {
        $tb.Text = "$($a.email)  ·  $($T.otherAcc)"
        $tb.Foreground = $Amber
    } else {
        $tb.Text = $a.email
        $tb.Foreground = $EmailFg
    }
}

function Update-Status {
    $r = Get-Running
    foreach ($id in @($script:Cards.Keys)) {
        $c  = $script:Cards[$id]
        $on = $r.ContainsKey($id)
        $tag = if ($id -eq 'Main') { $T.mainTag } else { $id }
        $c.Dot.Fill  = if ($on) { $Green } else { $Grey }
        $c.St.Text   = if ($on) { "$($T.on)  ·  $tag" } else { "$($T.off)  ·  $tag" }
        $c.Go.Content = if ($on) { $T.swBtn } else { $T.openBtn }
        Update-Email $id $c.Em
    }
}

function Build-List {
    $List.Children.Clear()
    $script:Cards.Clear()
    $i = 0
    foreach ($id in Get-Profiles) {
        $card = [Windows.Markup.XamlReader]::Parse($CardXaml)
        $name = Get-DisplayName $id
        $card.FindName('Nm').Text  = $name
        $card.FindName('Ini').Text = $name.Substring(0, 1).ToUpper()
        $card.FindName('Av').Fill  = $bc.ConvertFromString($Palette[$i % $Palette.Count])
        $card.ToolTip = $T.cardTip
        $card.Tag = $id
        $go  = $card.FindName('Go');  $go.Tag  = $id
        $ren = $card.FindName('Ren'); $ren.Tag = $id
        $go.Add_Click({ Open-Account ([string]$this.Tag); Start-Sleep -Milliseconds 300; Update-Status })
        $card.Add_MouseLeftButtonUp({ Open-Account ([string]$this.Tag); Start-Sleep -Milliseconds 300; Update-Status })
        $card.Add_MouseEnter({ $this.Background = $CardHov })
        $card.Add_MouseLeave({ $this.Background = $CardBg })
        $ren.ToolTip = $T.editTip
        $ren.Add_Click({
            if (Edit-Account ([string]$this.Tag) $T.edit) { Build-List }
        })
        $script:Cards[$id] = @{ Dot = $card.FindName('Dot'); St = $card.FindName('St'); Go = $go; Em = $card.FindName('Em') }
        [void]$List.Children.Add($card)
        $i++
    }
    Update-Status
}

$Window.FindName('Header').Add_MouseLeftButtonDown({ try { $script:Window.DragMove() } catch {} })
$Window.FindName('CloseBtn').Add_Click({ $script:Window.Close() })
$Window.Add_KeyDown({ if ($_.Key -eq 'Escape') { $script:Window.Close() } })
$Window.FindName('AddBtn').Add_Click({
    $k = 2
    while (Test-Path (Join-Path $env:APPDATA "Claude-Cont$k")) { $k++ }
    $id = "Cont$k"
    if (-not (Edit-Account $id $T.newAcc)) { $script:Accounts.Remove($id); return }
    New-Item -ItemType Directory -Force -Path (Join-Path $env:APPDATA "Claude-$id") | Out-Null
    (Get-Acc $id).uuid = ''
    Save-Accounts
    Build-List
    Open-Account $id
})

# ---------- Actualizari in panou ----------
function Start-UpdateCheck {
    if ($UpdateBase -like '*OWNER/REPO*' -or $UPDATE_PUBKEY_N -eq 'PUBKEY_MODULUS') { return }
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $bust = '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        $script:UpdTasks = @(
            (New-Object System.Net.WebClient).DownloadDataTaskAsync($UpdateBase + 'version.json' + $bust),
            (New-Object System.Net.WebClient).DownloadStringTaskAsync($UpdateBase + 'version.json.sig' + $bust)
        )
        $script:UpdTicks = 0
        $script:UpdTimer = New-Object System.Windows.Threading.DispatcherTimer
        $script:UpdTimer.Interval = [TimeSpan]::FromMilliseconds(500)
        $script:UpdTimer.Add_Tick({ Complete-UpdateCheck })
        $script:UpdTimer.Start()
    } catch { Log "update check: $($_.Exception.Message)" }
}

function Complete-UpdateCheck {
    $script:UpdTicks++
    $t = $script:UpdTasks
    if (-not ($t[0].IsCompleted -and $t[1].IsCompleted)) {
        if ($script:UpdTicks -gt 40) { $script:UpdTimer.Stop(); Log 'update check: timeout' }
        return
    }
    $script:UpdTimer.Stop()
    try {
        if ($t[0].IsFaulted -or $t[1].IsFaulted) { Log 'update check: download failed'; return }
        $data = [byte[]]$t[0].Result
        $m = Read-SignedManifest $data ([string]$t[1].Result)
        if (-not $m) { return }
        $script:UpdManifest = $m
        $script:Window.FindName('UpdText').Text = ($T.updAvail -f $m.version)
        $notes = if ($IsRo) { $m.notes.ro } else { $m.notes.en }
        $nb = $script:Window.FindName('UpdNotes')
        $nb.Text = [string]$notes
        if (-not $notes) { $nb.Visibility = 'Collapsed' }
        $btn = $script:Window.FindName('UpdBtn')
        $btn.Content = $T.updBtn
        $script:Window.FindName('UpdBar').Visibility = 'Visible'
    } catch { Log "update check: $($_.Exception.Message)" }
}

function Install-Update {
    $btn = $script:Window.FindName('UpdBtn')
    $btn.IsEnabled = $false
    $btn.Content = $T.updating
    $script:Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
    try {
        $f = $script:UpdManifest.files.windows
        if ($f.file -notmatch '^[A-Za-z0-9._-]+$') { throw 'invalid file name' }
        $wc = New-Object System.Net.WebClient
        $bytes = $wc.DownloadData($UpdateBase + $f.file + '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds())
        if ((Get-Sha256Hex $bytes) -ne ([string]$f.sha256).ToLower()) { throw 'SHA-256 mismatch' }
        $target = $PSCommandPath
        $tmp = "$target.new"
        [IO.File]::WriteAllBytes($tmp, $bytes)
        Copy-Item -Path $target -Destination "$target.bak" -Force
        Move-Item -Path $tmp -Destination $target -Force
        Log "updated to $($script:UpdManifest.version)"
        Start-Process -FilePath $PsExe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$target`"" -WorkingDirectory $Here
        $script:Window.Close()
    } catch {
        Log "update failed: $($_.Exception.Message)"
        $script:Window.FindName('UpdText').Text = ($T.updFail -f $_.Exception.Message)
        $btn.Content = $T.updBtn
        $btn.IsEnabled = $true
    }
}

$Window.FindName('UpdBtn').Add_Click({ Install-Update })
$script:UpdState = Load-UpdState
$NotifyBox = $Window.FindName('NotifyBox')
$NotifyBox.IsChecked = [bool]$script:UpdState.notify
$NotifyBox.Add_Click({
    $on = [bool]$this.IsChecked
    try {
        if ($on) { Enable-UpdateNotifications; Show-Toast $T.onTitle $T.onBody } else { Disable-UpdateNotifications }
        $script:UpdState.notify = $on
        $script:UpdState.setup = if ($on) { 1 } else { 0 }
        Save-UpdState $script:UpdState
    } catch {
        Log "notify toggle: $($_.Exception.Message)"
        $this.IsChecked = -not $on
    }
})
$Window.Add_ContentRendered({
    Start-UpdateCheck
    # La prima pornire a acestei versiuni: activeaza verificarea zilnica si anunta utilizatorul printr-o notificare
    if ($script:UpdState.notify -and [int]$script:UpdState.setup -lt 1) {
        try {
            Enable-UpdateNotifications
            $script:UpdState.setup = 1
            Save-UpdState $script:UpdState
            Show-Toast $T.onTitle $T.onBody
        } catch { Log "notify setup: $($_.Exception.Message)" }
    }
})

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(3)
$timer.Add_Tick({ Update-Status })
$timer.Start()

Build-List
[void]$Window.ShowDialog()
$timer.Stop()
