# Downloads the runtime DLLs this build needs from their official sources and checks each file's SHA-256.
# Microsoft Agility SDK 1.620.2 (nuget.org), DXC 1.9.2609 (github.com/microsoft/DirectXShaderCompiler),
# Intel XeSS SDK 2.1.1 (github.com/intel/xess). Run once from the folder this script is in:
#   powershell -ExecutionPolicy Bypass -File .\get-runtime.ps1
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = $PSScriptRoot
$tmp = Join-Path $env:TEMP ("meowpc-runtime-" + [guid]::NewGuid())
New-Item -ItemType Directory -Force $tmp, "$root\D3D12", "$root\xess" | Out-Null

$packages = @(
    @{ Name = 'Agility SDK 1.620.2'; Url = 'https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.d3d12/1.620.2/microsoft.direct3d.d3d12.1.620.2.nupkg'
       Files = @( @{ From = 'build\native\bin\x64\D3D12Core.dll'; To = 'D3D12\D3D12Core.dll'; Sha = '70a6d47d335b4a15180544c01a35b84474522a369dc582d85fe057313a3aeaa0' } ) },
    @{ Name = 'DXC 1.9.2609'; Url = 'https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.9.2609/dxc_2026_09_29.zip'
       Files = @( @{ From = 'bin\x64\dxil.dll'; To = 'dxil.dll'; Sha = '64be2368211d257a038a7d4ea6bb3e24c878eb8d588c7b8414fccf759b69c2ac' },
                  @{ From = 'bin\x64\dxcompiler.dll'; To = 'dxcompiler.dll'; Sha = '0689e2fee0a1c9df8662a59680469f24e2a3ad7ce6bbbcc9284f7a83172bfc59' } ) },
    @{ Name = 'XeSS SDK 2.1.1'; Url = 'https://github.com/intel/xess/releases/download/v2.1.1/XeSS_SDK_2.1.1.zip'
       Files = @( @{ From = 'bin\libxess.dll'; To = 'xess\libxess.dll'; Sha = '251659dd84a3e84de67c886a4186e01f3eca49b00641906fe38bb6b807e5d5b7' },
                  @{ From = 'bin\libxell.dll'; To = 'xess\libxell.dll'; Sha = '7d1133af79d1ef02e214a91680d6622037583eee09b0667544bb92e3553118a9' },
                  @{ From = 'bin\libxess_fg.dll'; To = 'xess\libxess_fg.dll'; Sha = 'e042a111df5e4d3e5fe9d1779b54890f42a54d3ea47487673b07003b931f2568' } ) }
)

try {
    foreach ($p in $packages) {
        $done = $true
        foreach ($f in $p.Files) {
            $dest = Join-Path $root $f.To
            if (-not (Test-Path $dest) -or (Get-FileHash $dest -Algorithm SHA256).Hash -ne $f.Sha.ToUpper()) { $done = $false }
        }
        if ($done) { Write-Host "$($p.Name): already in place"; continue }
        Write-Host "$($p.Name): downloading..."
        $zip = Join-Path $tmp 'package.zip'
        Invoke-WebRequest -Uri $p.Url -OutFile $zip -UseBasicParsing
        $out = Join-Path $tmp ([guid]::NewGuid())
        Expand-Archive -Path $zip -DestinationPath $out -Force
        foreach ($f in $p.Files) {
            $src = Join-Path $out $f.From
            if (-not (Test-Path $src)) { throw "$($f.From) is not in the $($p.Name) package" }
            $hash = (Get-FileHash $src -Algorithm SHA256).Hash
            if ($hash -ne $f.Sha.ToUpper()) { throw "$($f.From): SHA-256 $hash does not match the expected file" }
            Copy-Item $src (Join-Path $root $f.To) -Force
            Write-Host "  $($f.To) OK"
        }
        Remove-Item $zip, $out -Recurse -Force
    }
    Write-Host ""
    Write-Host "Runtime files are ready. Next: drag your game_scarlett_master.exe onto PREBUILD.cmd, then run PLAY.cmd."
} finally {
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
