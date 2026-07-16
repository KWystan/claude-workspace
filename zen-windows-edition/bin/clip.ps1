#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Cross-platform clipboard writer for Windows.
    Reads stdin and copies to the Windows clipboard.
    Equivalent to macOS pbcopy — pipe text in, it lands on your clipboard.
#>
$input = [Console]::In.ReadToEnd()
if ($input) {
    $input | Set-Clipboard
}
