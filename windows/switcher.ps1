# VAL Accounts - switch between several Claude Desktop accounts on Windows.
# Created by Virtuos Art Lab SRL. Unofficial tool, not affiliated with Anthropic. MIT License.
param(
    [switch]$CheckUpdate,                                  # verificare in fundal, fara fereastra
    [string]$RunCode, [string]$CodeDir, [string]$TabTitle  # porneste Claude Code in fereastra de terminal curenta
)
$ErrorActionPreference = 'Stop'

# ---------- Fereastra de terminal pentru Claude Code ----------
if ($RunCode) {
    $ErrorActionPreference = 'Continue'
    if ($CodeDir) { $env:CLAUDE_CONFIG_DIR = $CodeDir }
    try { if ($TabTitle) { $Host.UI.RawUI.WindowTitle = $TabTitle } } catch {}
    try {
        # Consola clasica Windows ingheata programul la un click in fereastra (QuickEdit). Oprim asta doar aici.
        $k = Add-Type -Name Con -Namespace ValAcc -PassThru -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);
'@
        $h = $k::GetStdHandle(-10); $m = [uint32]0
        if ($k::GetConsoleMode($h, [ref]$m)) { [void]$k::SetConsoleMode($h, [uint32](($m -band 0xFFFFFFBFL) -bor 0x80)) }
    } catch {}
    & $RunCode
    return
}

# ---------- Versiune si actualizari semnate ----------
$AppVersion = '1.5.2'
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
    appName='VAL Accounts'; subtitle='Alege contul în care vrei să lucrezi'; close='Închide'; add='+   Adaugă cont'
    main='Cont principal'; acc='Cont'; mainTag='profil principal'; openBtn='Deschide'; swBtn='Comută'
    on='Deschis'; off='Închis'; addEmail='Adaugă email-ul'; notSigned='Neconectat încă'; otherAcc='alt cont logat, verifică'
    cardTip='Click pentru a deschide sau a aduce în față acest cont'; editTip='Editează numele și email-ul'
    edit='Editează contul'; newAcc='Cont nou'; nameLbl='Nume (ex.: Muncă, Personal)'; emailLbl='Email-ul contului'
    cancel='Anulează'; save='Salvează'; desc='Comută între conturile Claude'; err='A apărut o eroare'; details='Detalii'
    noClaude='Nu am găsit aplicația Claude Desktop instalată.'
    updAvail='Versiune nouă: {0}'; updBtn='Actualizează'; updating='Se instalează'; updFail='Actualizarea a eșuat: {0}'
    madeBy='Creat de Virtuos Art Lab'; termTip='Deschide Claude Code în terminal, cu acest cont'
    noCode="Claude Code nu este instalat pe acest calculator.`n`nDeschid pagina oficială de instalare?"
    notifyLbl='Anunță-mă când apare o versiune nouă'; notifyTip='Verifică o dată pe zi în fundal, printr-o sarcină programată Windows'
    toastBody='Click pentru a deschide panoul și a actualiza.'; onTitle='Notificările sunt active'; onBody='Vei fi anunțat aici când apare o versiune nouă. Le poți opri din panou.'
} } else { @{
    appName='VAL Accounts'; subtitle='Pick the account you want to work in'; close='Close'; add='+   Add account'
    main='Main account'; acc='Account'; mainTag='main profile'; openBtn='Open'; swBtn='Switch'
    on='Running'; off='Not running'; addEmail='Add the email'; notSigned='Not signed in yet'; otherAcc='different account signed in, check'
    cardTip='Click to open this account or bring it to the front'; editTip='Edit name and email'
    edit='Edit account'; newAcc='New account'; nameLbl='Name (e.g. Work, Personal)'; emailLbl='Account email'
    cancel='Cancel'; save='Save'; desc='Switch between your Claude accounts'; err='An error occurred'; details='Details'
    noClaude='Claude Desktop does not seem to be installed.'
    updAvail='New version: {0}'; updBtn='Update'; updating='Installing'; updFail='Update failed: {0}'
    madeBy='Created by Virtuos Art Lab'; termTip='Open Claude Code in a terminal with this account'
    noCode="Claude Code is not installed on this computer.`n`nOpen the official install page?"
    notifyLbl='Notify me about new versions'; notifyTip='Checks once a day in the background, using a Windows scheduled task'
    toastBody='Click to open the panel and update.'; onTitle='Notifications are on'; onBody='You will be told here when a new version is available. You can turn this off in the panel.'
} }
$LogPath    = Join-Path $env:TEMP 'claude-conturi-log.txt'
function Log([string]$m) { try { Add-Content -Path $LogPath -Value "$(Get-Date -Format s) $m" } catch {} }

$AppUserModelId = 'ClaudeAccounts.Switcher'
# Folderul si identificatorii interni raman cei vechi, ca actualizarile si profilurile sa functioneze in continuare
$InstallDir = Join-Path $env:LOCALAPPDATA 'Programs\Claude Accounts'
$PsExe      = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
$StatePath  = Join-Path $env:APPDATA 'Claude-Accounts-updates.json'
$TaskName   = 'VAL Accounts - update check'
$OldTask    = 'Claude Accounts - update check'   # numele folosit pana la 1.4.0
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
    $ico = Join-Path $InstallDir 'app.ico'
    if (Test-Path $ico) { Set-ItemProperty -Path $k -Name 'IconUri' -Value $ico }
    # Click pe notificare: deschide panoul. Comanda nu preia nimic din adresa (fara %1), deci un site nu poate trimite argumente.
    $u = "$ClassesKey\claude-accounts"
    New-Item -Path "$u\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path $u -Name '(default)' -Value 'URL:VAL Accounts'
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
    Unregister-ScheduledTask -TaskName $OldTask -Confirm:$false -ErrorAction SilentlyContinue
    Register-ScheduledTask -TaskName $TaskName -Action $act -Trigger $trg -Settings $set -Description 'VAL Accounts: checks once a day for a signed new version. Turn it off in the VAL Accounts panel.' -Force | Out-Null
}
function Disable-UpdateNotifications {
    foreach ($n in @($TaskName, $OldTask)) { Unregister-ScheduledTask -TaskName $n -Confirm:$false -ErrorAction SilentlyContinue }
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
if (-not ('ClaudeFx.Backdrop' -as [type])) { try {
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

      // doua conturi care isi schimba locul pe o orbita
      double cx = w - 78, cy = 50, rx = 30, ry = 13, a0 = t * 0.45;
      var ring = new Pen(new SolidColorBrush(Color.FromArgb(46, 255, 255, 255)), 1); ring.Freeze();
      dc.DrawEllipse(null, ring, new Point(cx, cy), rx, ry);
      Color[] cols = { Color.FromRgb(0x6A, 0x9B, 0xD8), Accent };
      for (int k = 0; k < 2; k++) {
        double a = a0 + k * Math.PI, depth = 0.5 + 0.5 * Math.Sin(a);
        var pt = new Point(cx + Math.Cos(a) * rx, cy + Math.Sin(a) * ry);
        double rr = 4.5 + 3.5 * depth;
        dc.DrawEllipse(Glow(cols[k], 0.35), null, pt, rr * 2.6, rr * 2.6);
        var disc = new SolidColorBrush(Color.FromArgb((byte)(120 + 100 * depth), cols[k].R, cols[k].G, cols[k].B)); disc.Freeze();
        dc.DrawEllipse(disc, null, pt, rr, rr);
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
} catch { Log "fundal: $($_.Exception.Message)" } }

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

$IconPath = Join-Path $Here 'app.ico'
$IconB64  = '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obdqWXVo4fAqOeywF5r7tlWNypaVIhexuXN7jVNdQHyyNraQfzM+deKgccpi9lNzaGvQvmDER7eGN5x3NGECof1Q8BEfj2w+ABjedxjLHwP3OXJyRI/HtjcAJPM5NW/WSqyv0haSIGyZ8/dOnJcf0e/pYBoIPqIimBan+uASSPtJkvRTujMgdIPTlwBA3WvmPF5089W6jJt1r/v3Lxko9UbWGowvdYYiz+lVxSnXfZ0N9lW1wa742aeDf9bkuvTpYBhGz2+cwMHHSXX8A/ijKD5MdNn9AAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAABgFBMVEUmJiQAAADYdlb19e9pmtcoKCMaGhobISDje1rTbk1uouMjIRxMNy4hHRfntqOuxuIaGhcmJiQzMzWxZUvs6+cmJiQ2Q1FtRjgnJyTdiWx0otvx4tiRVkLkqJInJyYmJiQmJiQ/Pz9NaoxFWXEyO0Tu1cldhLWQtN1Xe6fN2ufhnITrx7coKBRVVVWiXkdijMHafmA8TWFHR0Xe5eo2NgA+UGVTc5pektRnZmOATj270upVVQBbW1hIYH5gir6bm5eWueOnp6Pfk3rgln0mJh5/fwCEg36FrNy1tLDHxsLb2tblsJwAAFUYHyAfIB9AQD1/f39idImHUj+iop6/wLzJxLvogF4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6P1leAAAAgHRSTlP+AP///ysS/////////////83///+v//9K//////8PcY8E/////////////w8D////////BP///////wP//////////yEC////////A////wL///////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFOMl+MAAAeKSURBVHhe7VtZl9o2GBWyGRtsM2DAwLAGmH0yW5JJZrI0S9s0Tfft//+UHkm2JX2SbNOC3Z6T+8SDD7q636oN1SoGqnh8M4Efnm6V2iPTv+kViD+/uNjbBmZscD0Hkwnqw0W/g7aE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'
try {
    if (-not (Test-Path $IconPath)) { [IO.File]::WriteAllBytes($IconPath, [Convert]::FromBase64String($IconB64)) }
    # Versiunile vechi foloseau iconita Claude; o inlocuim si pentru scurtaturile deja fixate pe taskbar
    $oldIcon = Join-Path $Here 'claude.ico'
    if (Test-Path $oldIcon) { Copy-Item $IconPath $oldIcon -Force }
} catch { Log "icon: $($_.Exception.Message)" }

try {
    $progs = [Environment]::GetFolderPath('Programs')
    foreach ($old in @('Conturi Claude.lnk', 'Claude Accounts.lnk')) { Remove-Item (Join-Path $progs $old) -Force -ErrorAction SilentlyContinue }
    $un = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ClaudeAccounts'
    if (Test-Path $un) { Set-ItemProperty -Path $un -Name 'DisplayName' -Value $T.appName; Set-ItemProperty -Path $un -Name 'DisplayVersion' -Value $AppVersion }
    $menuLnk = Join-Path $progs "$($T.appName).lnk"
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

# ---------- Claude Code in terminal, cu login separat pentru fiecare cont ----------
function Find-ClaudeCode {
    foreach ($c in @(Get-Command 'claude' -All -CommandType Application -ErrorAction SilentlyContinue)) {
        # .exe sau .cmd; sarim peste aplicatia Desktop, care se numeste tot claude.exe
        if ($c.Source -match '\.(exe|cmd)$' -and $c.Source -notmatch '\\(AnthropicClaude|WindowsApps)\\') { return $c.Source }
    }
    foreach ($p in @("$env:USERPROFILE\.local\bin\claude.exe", "$env:APPDATA\npm\claude.cmd")) { if (Test-Path $p) { return $p } }
    return $null
}
function Get-CodeDir([string]$id) { Join-Path $env:USERPROFILE ('.claude-' + $id.ToLower()) }

function Open-Terminal([string]$id) {
    $exe = Find-ClaudeCode
    if (-not $exe) {
        if ([System.Windows.MessageBox]::Show($script:Window, $T.noCode, $T.appName, 'YesNo', 'Information') -eq 'Yes') { Start-Process 'https://code.claude.com/docs/en/setup' }
        return
    }
    $title = ((Get-DisplayName $id) -replace '[^\p{L}\p{Nd} ._-]', '').Trim()
    # CLAUDE_CONFIG_DIR e metoda documentata de Anthropic pentru conturi paralele. Contul principal foloseste ~/.claude.
    $a = "-NoLogo -NoProfile -NoExit -ExecutionPolicy Bypass -File `"$PSCommandPath`" -RunCode `"$exe`" -TabTitle `"$title - Claude Code`""
    try {
        if ($id -ne 'Main') {
            $dir = Get-CodeDir $id
            New-Item -ItemType Directory -Force -Path $dir | Out-Null
            $a += " -CodeDir `"$dir`""
        }
        if (Get-Command 'wt.exe' -ErrorAction SilentlyContinue) {
            # Windows Terminal, daca exista: afiseaza corect toate simbolurile
            Start-Process -FilePath 'wt.exe' -ArgumentList "new-tab --title `"$title - Claude Code`" -d `"$env:USERPROFILE`" `"$PsExe`" $a"
        } else {
            Start-Process -FilePath $PsExe -ArgumentList $a -WorkingDirectory $env:USERPROFILE
        }
    } catch { Log "terminal: $($_.Exception.Message)" }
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
<Window $NS Title="$($T.appName)" Width="456" SizeToContent="Height" WindowStyle="None" AllowsTransparency="True"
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
      <Border x:Name="UpdBar" Visibility="Collapsed" BorderBrush="#66D97757" BorderThickness="1" CornerRadius="12" Margin="0,0,0,12">
        <Border.Background>
          <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#F0452E24" Offset="0"/><GradientStop Color="#E02C2B29" Offset="1"/>
          </LinearGradientBrush>
        </Border.Background>
        <StackPanel>
          <Grid Margin="12">
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <Grid Width="40" Height="40" Margin="0,0,12,0" VerticalAlignment="Center">
              <Ellipse Fill="#33D97757"/>
              <TextBlock Text="&#xE896;" FontFamily="Segoe MDL2 Assets" FontSize="17" Foreground="#F2B89E" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Grid>
            <StackPanel Grid.Column="1" VerticalAlignment="Center">
              <TextBlock x:Name="UpdText" Foreground="#F5F4EE" FontSize="14" FontWeight="SemiBold" TextWrapping="Wrap"/>
              <TextBlock x:Name="UpdNotes" Foreground="#C9C7BF" FontSize="12" TextWrapping="Wrap" Margin="0,2,0,0"/>
            </StackPanel>
            <Button x:Name="UpdBtn" Grid.Column="2" Style="{StaticResource Accent}" Content="$($T.updBtn)" MinWidth="92" VerticalAlignment="Center" Margin="12,0,0,0"/>
          </Grid>
          <ProgressBar x:Name="UpdProg" Visibility="Collapsed" IsIndeterminate="True" Height="3" Margin="12,0,12,10" BorderThickness="0" Background="#22FFFFFF" Foreground="#D97757"/>
        </StackPanel>
      </Border>
      <StackPanel x:Name="List"/>
      <Button x:Name="AddBtn" Style="{StaticResource Ghost}" Margin="0,4,0,0" Padding="14,10" Content="$($T.add)"/>
      <Grid Margin="2,10,2,0">
        <CheckBox x:Name="NotifyBox" Content="$($T.notifyLbl)" ToolTip="$($T.notifyTip)" Foreground="#9C9A92" FontSize="11" HorizontalAlignment="Left" VerticalContentAlignment="Center" Cursor="Hand"/>
        <TextBlock Text="v$AppVersion" Foreground="#6B6A66" FontSize="10" HorizontalAlignment="Right" VerticalAlignment="Center"/>
      </Grid>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,12,0,0">
        <Image x:Name="Brand" Width="20" Height="20" Margin="0,0,7,0" RenderOptions.BitmapScalingMode="HighQuality"/>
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
      <ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/>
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
    <Button x:Name="Term" Grid.Column="2" Style="{DynamicResource Icon}" Content="&#xE756;" FontSize="14" VerticalAlignment="Center" Margin="4,0,0,0"/>
    <Button x:Name="Ren" Grid.Column="3" Style="{DynamicResource Icon}" Content="&#xE70F;" VerticalAlignment="Center" Margin="0,0,4,0"/>
    <Button x:Name="Go" Grid.Column="4" Style="{DynamicResource Accent}" VerticalAlignment="Center" MinWidth="92"/>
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
$BrandPng = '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'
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
        $card.ToolTip = if ($i -lt 9) { "$($T.cardTip) ($($i + 1))" } else { $T.cardTip }
        $card.Tag = $id
        $go  = $card.FindName('Go');  $go.Tag  = $id
        $ren = $card.FindName('Ren'); $ren.Tag = $id
        $term = $card.FindName('Term'); $term.Tag = $id; $term.ToolTip = $T.termTip
        $term.Add_Click({ Open-Terminal ([string]$this.Tag) })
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
$Window.Add_KeyDown({
    if ($_.Key -eq 'Escape') { $script:Window.Close(); return }
    # Tastele 1-9 deschid contul de pe pozitia respectiva; cu Ctrl, in terminal
    if ([string]$_.Key -match '^(?:D|NumPad)([1-9])$') {
        $ids = @(Get-Profiles); $n = [int]$Matches[1] - 1
        if ($n -lt $ids.Count) {
            if ([System.Windows.Input.Keyboard]::Modifiers -eq 'Control') { Open-Terminal $ids[$n] } else { Open-Account $ids[$n]; Update-Status }
        }
    }
})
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

# Atentie: PowerShell nu face diferenta intre litere mari si mici. O variabila locala $t ar ascunde textele din $T.
function Show-UpdateBar($m) {
    $script:UpdManifest = $m
    $script:Window.FindName('UpdText').Text = ($T.updAvail -f $m.version)
    $notes = if ($IsRo) { [string]$m.notes.ro } else { [string]$m.notes.en }
    $nb = $script:Window.FindName('UpdNotes')
    $nb.Text = $notes
    if (-not $notes) { $nb.Visibility = 'Collapsed' }
    $script:Window.FindName('UpdBtn').Content = $T.updBtn
    $script:Window.FindName('UpdBar').Visibility = 'Visible'
}

function Complete-UpdateCheck {
    $script:UpdTicks++
    $dl = $script:UpdTasks
    if (-not ($dl[0].IsCompleted -and $dl[1].IsCompleted)) {
        if ($script:UpdTicks -gt 40) { $script:UpdTimer.Stop(); Log 'update check: timeout' }
        return
    }
    $script:UpdTimer.Stop()
    try {
        if ($dl[0].IsFaulted -or $dl[1].IsFaulted) { Log 'update check: download failed'; return }
        $m = Read-SignedManifest ([byte[]]$dl[0].Result) ([string]$dl[1].Result)
        if ($m) { Show-UpdateBar $m }
    } catch { Log "update check: $($_.Exception.Message)" }
}

function Set-UpdateBusy([bool]$busy) {
    $btn = $script:Window.FindName('UpdBtn')
    $btn.IsEnabled = -not $busy
    $btn.Content = if ($busy) { $T.updating } else { $T.updBtn }
    $script:Window.FindName('UpdProg').Visibility = if ($busy) { 'Visible' } else { 'Collapsed' }
}

function Stop-Update([string]$reason) {
    Log "update failed: $reason"
    Set-UpdateBusy $false
    $script:Window.FindName('UpdText').Text = ($T.updFail -f $reason)
}

function Install-Update {
    Set-UpdateBusy $true
    try {
        $f = $script:UpdManifest.files.windows
        if ($f.file -notmatch '^[A-Za-z0-9._-]+$') { throw 'invalid file name' }
        $script:InstDl = (New-Object System.Net.WebClient).DownloadDataTaskAsync($UpdateBase + $f.file + '?t=' + [DateTimeOffset]::UtcNow.ToUnixTimeSeconds())
        $script:InstTicks = 0
        $script:InstTimer = New-Object System.Windows.Threading.DispatcherTimer
        $script:InstTimer.Interval = [TimeSpan]::FromMilliseconds(200)
        $script:InstTimer.Add_Tick({ Complete-Install })
        $script:InstTimer.Start()
    } catch { Stop-Update $_.Exception.Message }
}

function Complete-Install {
    $script:InstTicks++
    $dl = $script:InstDl
    if (-not $dl.IsCompleted) {
        if ($script:InstTicks -gt 300) { $script:InstTimer.Stop(); Stop-Update 'timeout' }
        return
    }
    $script:InstTimer.Stop()
    try {
        if ($dl.IsFaulted) { throw $dl.Exception.GetBaseException().Message }
        $bytes = [byte[]]$dl.Result
        if ((Get-Sha256Hex $bytes) -ne ([string]$script:UpdManifest.files.windows.sha256).ToLower()) { throw 'SHA-256 mismatch' }
        $target = $PSCommandPath
        $tmp = "$target.new"
        [IO.File]::WriteAllBytes($tmp, $bytes)
        Copy-Item -Path $target -Destination "$target.bak" -Force
        Move-Item -Path $tmp -Destination $target -Force
        Log "updated to $($script:UpdManifest.version)"
        Start-Process -FilePath $PsExe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$target`"" -WorkingDirectory $Here
        $script:Window.Close()
    } catch { Stop-Update $_.Exception.Message }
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
        $script:UpdState.setup = if ($on) { 2 } else { 0 }
        Save-UpdState $script:UpdState
    } catch {
        Log "notify toggle: $($_.Exception.Message)"
        $this.IsChecked = -not $on
    }
})
$Window.Add_ContentRendered({
    Start-UpdateCheck
    # La prima pornire a acestei versiuni: activeaza verificarea zilnica si anunta utilizatorul printr-o notificare
    if ($script:UpdState.notify -and [int]$script:UpdState.setup -lt 2) {
        try {
            $first = [int]$script:UpdState.setup -lt 1   # 1 = activat deja sub numele vechi: doar il refacem, fara notificare
            Enable-UpdateNotifications
            $script:UpdState.setup = 2
            Save-UpdState $script:UpdState
            if ($first) { Show-Toast $T.onTitle $T.onBody }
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
