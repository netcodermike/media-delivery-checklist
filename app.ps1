param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Convert-Inventory($inventory) {
    if ($inventory -isnot [System.Collections.IDictionary]) { throw 'Provide path-to-size maps' }
    $paths = @{}
    foreach ($entry in $inventory.GetEnumerator()) {
        $relative = $entry.Key.Replace([char]92,[char]47).ToLowerInvariant()
        if ($relative -match '^/|(^|/)[.]{1,2}(/|$)|[:]|//|/$' -or !$relative.Trim() -or
            $entry.Value -isnot [ValueType] -or $entry.Value -is [bool] -or [decimal]$entry.Value -lt 0 -or
            [decimal]$entry.Value -ne [math]::Floor([decimal]$entry.Value) -or $paths.ContainsKey($relative)) {
            throw 'Paths must be unique, relative, and paired with nonnegative whole byte counts'
        }
        $paths[$relative] = [long]$entry.Value
    }
    return $paths
}
function Invoke-Analysis($data) {
    $expected = Convert-Inventory $data['expected']
    $received = Convert-Inventory $data['received']
    $sizeConflicts = foreach ($path in ($expected.Keys | Sort-Object)) {
        if ($received.ContainsKey($path) -and $received[$path] -ne $expected[$path]) {
            @{ path = $path; expected = $expected[$path]; received = $received[$path] }
        }
    }
    @{
        matched_files = @($expected.Keys | Where-Object { $received.ContainsKey($_) -and $received[$_] -eq $expected[$_] } | Sort-Object)
        missing = @($expected.Keys | Where-Object { !$received.ContainsKey($_) } | Sort-Object)
        unexpected = @($received.Keys | Where-Object { !$expected.ContainsKey($_) } | Sort-Object)
        size_conflicts = @($sizeConflicts | Where-Object { $null -ne $_ })
    }
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable -NoEnumerate
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
