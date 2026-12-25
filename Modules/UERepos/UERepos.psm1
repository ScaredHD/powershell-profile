$script:Templates = Import-PowerShellDataFile (Join-Path $PSScriptRoot 'templates.psd1')
$localFile = Join-Path $PSScriptRoot 'repos.local.psd1'
$script:Repos = if (Test-Path $localFile) { Import-PowerShellDataFile $localFile } else { @{} }

function Resolve-UEPath([string]$Repo, [string]$Target, [string]$SubPath) {
    $r = $script:Repos[$Repo]
    if (-not $Target) { throw "请指定目标: $Repo <target> [subpath]" }

    $path = if ($r.ContainsKey($Target)) {
        $r[$Target]
    } elseif ($script:Templates.ContainsKey($Target)) {
        $t = $script:Templates[$Target]
        if (-not $r.ContainsKey($t.Base)) { throw "仓库 '$Repo' 未配置 '$($t.Base)'" }
        $base = $r[$t.Base]
        if ($t.Path -match '[*?]') {
            (Get-ChildItem -LiteralPath $base -Filter $t.Path -ErrorAction SilentlyContinue | Select-Object -First 1).FullName
        } else {
            Join-Path $base $t.Path
        }
    } else {
        throw "仓库 '$Repo' 未知目标: '$Target'"
    }

    if (-not $path) { throw "仓库 '$Repo' 目标 '$Target' 未找到路径" }
    if ($SubPath) { Join-Path $path $SubPath } else { $path }
}

function ubuild([string]$Repo, [string]$Target, [string]$Platform = 'Win64', [string]$Config = 'Development') {
    if (-not $Repo -or -not $Target) { throw '用法: ubuild <仓库> <Target> [Platform] [Config] [UBT 参数...]' }
    if (-not $script:Repos.ContainsKey($Repo)) { throw "未知仓库: '$Repo'" }

    $bat = Resolve-UEPath $Repo build
    $project = ''
    if ($script:Repos[$Repo].ContainsKey('uproject') -or $script:Repos[$Repo].ContainsKey('game')) {
        # \" survives the .bat round trip, so UBT still sees a quoted path.
        $project = " -Project=\`"$(Resolve-UEPath $Repo uproject)\`""
    }

    $targets = @("-Target=$Target $Platform $Config$project")
    # SCW is always Development. Skipped on -Clean so that cleaning a target does not wipe it too.
    if ($Target -ne 'ShaderCompileWorker' -and $args -notcontains '-Clean') {
        $targets += "-Target=ShaderCompileWorker Win64 Development$project -Quiet"
    }
    & $bat @targets @args
}

$handler = {
    param([string]$Target, [string]$SubPath)
    Resolve-UEPath $MyInvocation.MyCommand.Name $Target $SubPath
}

$script:Registered = @()
foreach ($name in $script:Repos.Keys) {
    if (Get-Command $name -ErrorAction SilentlyContinue) {
        Write-Warning "仓库名 '$name' 与已有命令冲突，已跳过。"
        continue
    }
    Set-Item "Function:\global:$name" $handler
    $script:Registered += $name
}

$MyInvocation.MyCommand.ScriptBlock.Module.OnRemove = {
    $script:Registered | ForEach-Object { Remove-Item "Function:\$_" -ErrorAction SilentlyContinue }
}
