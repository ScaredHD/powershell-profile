$hi = 'hi'

oh-my-posh init pwsh --config "$env:USERPROFILE\.config\ohmyposh\catppuccin.json" | Invoke-Expression

Set-Alias -Name n -Value nvim

function y {
    $tmp = (New-TemporaryFile).FullName
    yazi $args --cwd-file="$tmp"
    $cwd = Get-Content -Path $tmp -Encoding UTF8
    if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) {
        Set-Location -LiteralPath ([System.IO.Path]::GetFullPath($cwd))
    }
    Remove-Item -Path $tmp
}


Invoke-Expression (& { (zoxide init powershell | Out-String) })

Import-Module UERepos

if ($function:prompt -and $function:prompt.ToString() -notlike '*__cursor_prompt_old*') {
    $global:__cursor_prompt_old = $function:prompt
}
function global:prompt {
    if ($null -ne $global:__cursor_prompt_old) {
        & $global:__cursor_prompt_old
    }
    [Console]::Write("`e[5 q")
}
