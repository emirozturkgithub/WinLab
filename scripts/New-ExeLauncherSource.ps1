<#
.SYNOPSIS
    ExeOlustur.bat için UAC manifest (requireAdministrator) ve AssemblyInfo metadata'lı
    C# tek-dosya .exe başlatıcı kaynak dosyalarını UTF-8 olarak üretir.
#>
param(
    [Parameter(Mandatory = $true)][string]$CsOutPath,
    [Parameter(Mandatory = $true)][string]$ManifestOutPath,
    [string]$UpdateConfigPath = ""
)

$ErrorActionPreference = "Stop"

$appName = "WinLab"
$infoVer = "0.1.0-beta"
$asmVer  = "0.1.0.0"

if ($UpdateConfigPath -and (Test-Path -LiteralPath $UpdateConfigPath)) {
    try {
        $uCfg = Get-Content -LiteralPath $UpdateConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($uCfg.appName) { $appName = [string]$uCfg.appName }
        if ($uCfg.currentVersion) {
            $rawV = ([string]$uCfg.currentVersion).Trim().TrimStart('v', 'V')
            $infoVer = $rawV
            $core = $rawV.Split('-')[0].Split('+')[0]
            $parts = @($core.Split('.') | Where-Object { $_ -match '^\d+$' })
            while ($parts.Count -lt 4) { $parts += "0" }
            $asmVer = ($parts[0..3] -join ".")
        }
    }
    catch { }
}

$safeAppName = $appName.Replace('\', '\\').Replace('"', '\"')
$safeInfoVer = $infoVer.Replace('\', '\\').Replace('"', '\"')

$manifestContent = @"
<?xml version="1.0" encoding="utf-8"?>
<assembly manifestVersion="1.0" xmlns="urn:schemas-microsoft-com:asm.v1">
  <assemblyIdentity version="$asmVer" name="WinLab.Launcher"/>
  <description>WinLab - Windows 10/11 Optimizasyon ve Debloat Araci</description>
  <trustInfo xmlns="urn:schemas-microsoft-com:asm.v2">
    <security>
      <requestedPrivileges xmlns="urn:schemas-microsoft-com:asm.v3">
        <requestedExecutionLevel level="requireAdministrator" uiAccess="false"/>
      </requestedPrivileges>
    </security>
  </trustInfo>
  <compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1">
    <application>
      <supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}"/>
      <supportedOS Id="{1f676c76-80e1-4239-95bb-83d0f6d0da78}"/>
    </application>
  </compatibility>
  <application xmlns="urn:schemas-microsoft-com:asm.v3">
    <windowsSettings>
      <dpiAware xmlns="http://schemas.microsoft.com/SMI/2005/WindowsSettings">true/PM</dpiAware>
    </windowsSettings>
  </application>
</assembly>
"@

$csContent = @"
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Security.Principal;
using System.Text;
using System.Windows.Forms;

[assembly: AssemblyTitle("$safeAppName")]
[assembly: AssemblyDescription("Windows 10/11 Sistem Optimizasyon, Gizlilik ve Debloat Araci")]
[assembly: AssemblyConfiguration("")]
[assembly: AssemblyCompany("Emir \u00D6zt\u00FCrk")]
[assembly: AssemblyProduct("$safeAppName")]
[assembly: AssemblyCopyright("\u00A9 2026 Emir \u00D6zt\u00FCrk")]
[assembly: AssemblyTrademark("")]
[assembly: AssemblyCulture("")]
[assembly: AssemblyVersion("$asmVer")]
[assembly: AssemblyFileVersion("$asmVer")]
[assembly: AssemblyInformationalVersion("$safeInfoVer")]

internal static class Program
{
    private static bool IsAdministrator()
    {
        try
        {
            using (WindowsIdentity id = WindowsIdentity.GetCurrent())
            {
                WindowsPrincipal principal = new WindowsPrincipal(id);
                return principal.IsInRole(WindowsBuiltInRole.Administrator);
            }
        }
        catch
        {
            return false;
        }
    }

    private static string QuoteArg(string arg)
    {
        if (string.IsNullOrEmpty(arg)) return "\"\"";
        bool needsQuotes = false;
        for (int i = 0; i < arg.Length; i++)
        {
            char c = arg[i];
            if (char.IsWhiteSpace(c) || c == '"')
            {
                needsQuotes = true;
                break;
            }
        }
        if (!needsQuotes) return arg;

        StringBuilder sb = new StringBuilder();
        sb.Append('"');
        int backslashes = 0;
        for (int i = 0; i < arg.Length; i++)
        {
            char c = arg[i];
            if (c == '\\')
            {
                backslashes++;
            }
            else if (c == '"')
            {
                sb.Append('\\', backslashes * 2 + 1);
                sb.Append('"');
                backslashes = 0;
            }
            else
            {
                if (backslashes > 0)
                {
                    sb.Append('\\', backslashes);
                    backslashes = 0;
                }
                sb.Append(c);
            }
        }
        if (backslashes > 0) sb.Append('\\', backslashes * 2);
        sb.Append('"');
        return sb.ToString();
    }

    private static bool NeedsRebuild(string projectRoot, string ps1, string compilePs1)
    {
        if (!File.Exists(ps1)) return true;
        DateTime outTime = File.GetLastWriteTimeUtc(ps1);
        if (File.Exists(compilePs1) && File.GetLastWriteTimeUtc(compilePs1) > outTime) return true;

        string iconPath = Path.Combine(projectRoot, @"assets\winlab.ico");
        if (!File.Exists(iconPath)) return true;

        string[] dirs = new string[] { "config", "xaml", "scripts", "functions", "assets" };
        foreach (string d in dirs)
        {
            string full = Path.Combine(projectRoot, d);
            if (!Directory.Exists(full)) continue;
            foreach (string f in Directory.GetFiles(full, "*.*", SearchOption.AllDirectories))
            {
                if (File.GetLastWriteTimeUtc(f) > outTime) return true;
            }
        }
        return false;
    }

    [STAThread]
    private static int Main(string[] args)
    {
        string baseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\', '/');
        string projectRoot = baseDir;

        if (!File.Exists(Path.Combine(projectRoot, "Compile.ps1")))
        {
            DirectoryInfo parent = Directory.GetParent(baseDir);
            if (parent != null && File.Exists(Path.Combine(parent.FullName, "Compile.ps1")))
            {
                projectRoot = parent.FullName;
            }
        }

        string compilePs1 = Path.Combine(projectRoot, "Compile.ps1");
        string ps1 = Path.Combine(baseDir, "winlab.ps1");
        if (!File.Exists(ps1))
        {
            string distPs1 = Path.Combine(projectRoot, @"dist\winlab.ps1");
            if (File.Exists(distPs1) || File.Exists(compilePs1))
            {
                ps1 = distPs1;
            }
        }

        bool isSilent = false;
        if (args != null)
        {
            for (int i = 0; i < args.Length; i++)
            {
                if (string.Equals(args[i], "-Silent", StringComparison.OrdinalIgnoreCase))
                {
                    isSilent = true;
                    break;
                }
            }
        }

        try
        {
            if (File.Exists(compilePs1) && NeedsRebuild(projectRoot, ps1, compilePs1))
            {
                ProcessStartInfo cp = new ProcessStartInfo(
                    "powershell.exe",
                    "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File " + QuoteArg(compilePs1)
                );
                cp.UseShellExecute = false;
                cp.CreateNoWindow = true;
                cp.WorkingDirectory = projectRoot;
                using (Process p0 = Process.Start(cp))
                {
                    if (p0 != null) p0.WaitForExit();
                }
            }

            if (!File.Exists(ps1))
            {
                MessageBox.Show(
                    "Derlenmis betik bulunamadi:\n" + ps1,
                    "WinLab",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
                return 1;
            }

            StringBuilder psArgs = new StringBuilder();
            psArgs.Append("-NoProfile -ExecutionPolicy Bypass ");
            if (!isSilent)
            {
                psArgs.Append("-NoExit ");
            }
            psArgs.Append("-File ");
            psArgs.Append(QuoteArg(ps1));

            if (args != null && args.Length > 0)
            {
                for (int i = 0; i < args.Length; i++)
                {
                    psArgs.Append(' ');
                    psArgs.Append(QuoteArg(args[i]));
                }
            }

            ProcessStartInfo psi = new ProcessStartInfo("powershell.exe", psArgs.ToString());
            psi.WorkingDirectory = projectRoot;

            if (isSilent)
            {
                psi.UseShellExecute = false;
                psi.CreateNoWindow = false;
                using (Process p = Process.Start(psi))
                {
                    if (p != null)
                    {
                        p.WaitForExit();
                        return p.ExitCode;
                    }
                }
                return 0;
            }
            else
            {
                psi.UseShellExecute = true;
                if (!IsAdministrator())
                {
                    psi.Verb = "runas";
                }
                Process.Start(psi);
                return 0;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "WinLab baslatilamadi:\n" + ex.Message,
                "WinLab",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning
            );
            return 1;
        }
    }
}
"@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$utf8Bom   = New-Object System.Text.UTF8Encoding($true)
[System.IO.File]::WriteAllText($ManifestOutPath, $manifestContent, $utf8NoBom)
[System.IO.File]::WriteAllText($CsOutPath, $csContent, $utf8Bom)
Write-Host ("[OK] Exe kaynaklari hazirlandi: v{0} (AssemblyVersion: {1})" -f $infoVer, $asmVer) -ForegroundColor Cyan
