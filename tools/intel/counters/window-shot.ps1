# Saves what the larp window shows (that window only, even behind others) and prints its mean brightness, 0-1.
param([string]$Out, [int]$Id = 0)
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public struct LwR{public int l,t,r,b;} public class LwW{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out LwR r);[DllImport("user32.dll")]public static extern bool PrintWindow(IntPtr h,IntPtr dc,uint f);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}' -ErrorAction SilentlyContinue
[void][LwW]::SetProcessDPIAware()
$p = if ($Id) { Get-Process -Id $Id -ErrorAction SilentlyContinue } else { Get-Process larp -ErrorAction SilentlyContinue | Select-Object -First 1 }
if (-not $p -or $p.MainWindowHandle -eq 0) { return -1 }
$r = New-Object LwR; [void][LwW]::GetWindowRect($p.MainWindowHandle, [ref]$r)
$b = New-Object Drawing.Bitmap ($r.r - $r.l), ($r.b - $r.t)
$g = [Drawing.Graphics]::FromImage($b); $d = $g.GetHdc()
[void][LwW]::PrintWindow($p.MainWindowHandle, $d, 2); $g.ReleaseHdc($d)
$s = New-Object Drawing.Bitmap $b, 960, 540
if ($Out) { $s.Save($Out) }
$sum = 0; 0..19 | ForEach-Object { $x = $_; 0..19 | ForEach-Object { $sum += $s.GetPixel($x * 48, $_ * 27).GetBrightness() } }
[math]::Round($sum / 400, 3)
