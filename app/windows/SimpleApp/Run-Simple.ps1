$ErrorActionPreference = "Continue"
$profileFile = Join-Path $PSScriptRoot "Microsoft.PowerShell_profile.ps1"

try {
    if (!(Test-Path -LiteralPath $profileFile -PathType Leaf)) {
        throw "Microsoft.PowerShell_profile.ps1 is missing."
    }

    . $profileFile
    [Console]::Out.WriteLine("Simple PowerShell profile loaded.")
    [Console]::Out.WriteLine("Type simple help to see commands.")
}
catch {
    [Console]::Out.WriteLine("Simple startup error: " + $_.Exception.Message)
}

while ($true) {
    $commandLine = [Console]::In.ReadLine()
    if ($null -eq $commandLine) { break }
    if ($commandLine -eq "__SIMPLE_APP_EXIT__") { break }
    if ([string]::IsNullOrWhiteSpace($commandLine)) { continue }

    try {
        $result = Invoke-Expression -Command $commandLine 2>&1 | Out-String -Width 180
        if (![string]::IsNullOrEmpty($result)) {
            [Console]::Out.Write($result)
        }
    }
    catch {
        [Console]::Out.WriteLine("ERROR: " + $_.Exception.Message)
    }

    [Console]::Out.WriteLine("")
}