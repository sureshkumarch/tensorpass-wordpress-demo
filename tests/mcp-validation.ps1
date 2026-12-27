# Run against your own local test environment. No credentials are sent.
[CmdletBinding()]
param(
    [uri]$BaseUrl = 'https://tensorpass.local',
    [Parameter(Mandatory=$true)][ValidateRange(1,2147483647)][int]$PublishedId,
    [Parameter(Mandatory=$true)][ValidateRange(1,2147483647)][int]$DraftId,
    [Parameter(Mandatory=$true)][ValidateRange(1,2147483647)][int]$PrivateId,
    [switch]$LocalDevRevocationBestEffort
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ($BaseUrl.Scheme -ne 'https' -or $BaseUrl.UserInfo) {
    throw 'Use an HTTPS URL without embedded credentials.'
}
if ($LocalDevRevocationBestEffort -and $BaseUrl.Host -ne 'tensorpass.local') {
    throw 'The revocation option is restricted to the original local demo host.'
}
if (@(@($PublishedId,$DraftId,$PrivateId) | Select-Object -Unique).Count -ne 3) {
    throw 'Provide three distinct page IDs.'
}
$endpoint = $BaseUrl.AbsoluteUri.TrimEnd('/') + '/wp-json/aiconnect/v1/mcp'
$curl = (Get-Command curl.exe -ErrorAction Stop).Source
$results = New-Object 'System.Collections.Generic.List[object]'

function Assert-That([bool]$Condition,[string]$Message) {
    if (-not $Condition) { throw $Message }
}
function Invoke-Mcp([int]$Id,[string]$Method,[hashtable]$Parameters) {
    $body = @{jsonrpc='2.0'; id=$Id; method=$Method}
    if ($null -ne $Parameters) { $body.params = $Parameters }
    $requestFile = [IO.Path]::GetTempFileName()
    $responseFile = [IO.Path]::GetTempFileName()
    try {
        [IO.File]::WriteAllText($requestFile, ($body | ConvertTo-Json -Depth 12 -Compress), (New-Object Text.UTF8Encoding($false)))
        $curlArgs = @('--silent','--show-error','--max-time','30','--output',$responseFile,'--write-out','%{http_code}',
            '--request','POST','--header','Content-Type: application/json',
            '--header','Accept: application/json, text/event-stream','--data-binary',('@' + $requestFile))
        if ($LocalDevRevocationBestEffort) { $curlArgs += '--ssl-revoke-best-effort' }
        $curlArgs += $endpoint
        $http = & $curl @curlArgs
        if ($LASTEXITCODE -ne 0) { throw "curl exit code: $LASTEXITCODE" }
        Assert-That ($http -eq '200') "Unexpected HTTP status: $http"
        $r = Get-Content -Raw -LiteralPath $responseFile | ConvertFrom-Json
        Assert-That ($r.jsonrpc -eq '2.0' -and $r.id -eq $Id) 'JSON-RPC version or ID mismatch.'
        Assert-That ($null -ne $r.PSObject.Properties['result']) 'Missing JSON-RPC result.'
        return $r.result
    } finally {
        Remove-Item -LiteralPath $requestFile,$responseFile -Force -ErrorAction SilentlyContinue
    }
}
function Read-ToolJson($Result) {
    if ($Result.PSObject.Properties['isError'] -and $Result.isError) {
        throw 'Tool unexpectedly returned an error.'
    }
    $text = @($Result.content | Where-Object { $_.type -eq 'text' })
    Assert-That ($text.Count -eq 1) 'Expected one text response.'
    return ($text[0].text | ConvertFrom-Json)
}
function Test-Restricted([int]$RequestId,[int]$PageId,[string]$Marker) {
    $r = Invoke-Mcp $RequestId 'tools/call' @{name='get_post';arguments=@{id=$PageId}}
    Assert-That ($null -ne $r.PSObject.Properties['isError'] -and $r.isError -eq $true) 'Restricted request was not explicitly denied.'
    $rendered = $r | ConvertTo-Json -Depth 20 -Compress
    Assert-That ($rendered -notlike "*$Marker*") 'Restricted fixture marker was disclosed.'
    $text = @($r.content | Where-Object { $_.type -eq 'text' })
    Assert-That ($text.Count -eq 1 -and $text[0].text -eq 'No published post or page has this id.') 'Unexpected denial content.'
}
function Run-Check([string]$Name,[scriptblock]$Check) {
    try {
        & $Check
        $results.Add([pscustomobject]@{Test=$Name;Status='PASS';Detail='Expected response'})
        Write-Host "PASS $Name" -ForegroundColor Green
    } catch {
        $results.Add([pscustomobject]@{Test=$Name;Status='FAIL';Detail=$_.Exception.Message})
        Write-Host "FAIL $Name - $($_.Exception.Message)" -ForegroundColor Red
    }
}
Run-Check 'TC-10 tools/list' {
    $r = Invoke-Mcp 1 'tools/list' $null
    $names = @($r.tools | ForEach-Object { $_.name })
    Assert-That ($names -contains 'search_posts' -and $names -contains 'get_post') 'Required tools were not discovered.'
}
Run-Check 'TC-11 search_posts' {
    $r = Invoke-Mcp 2 'tools/call' @{name='search_posts';arguments=@{query='support';limit=5}}
    $pages = @(Read-ToolJson $r)
    $match = @($pages | Where-Object { $_.id -eq $PublishedId -and $_.title -eq 'Support Policy' })
    Assert-That ($match.Count -eq 1) 'Expected Support Policy search result missing.'
}
Run-Check 'TC-12 get_post' {
    $r = Invoke-Mcp 3 'tools/call' @{name='get_post';arguments=@{id=$PublishedId}}
    $page = Read-ToolJson $r
    Assert-That ($page.id -eq $PublishedId -and $page.title -eq 'Support Policy') 'Wrong published page.'
    Assert-That ($page.content -like '*Post-launch support: 30 days*' -and $page.content -like '*9:00 AM to 6:00 PM IST*') 'Support policy content differs from fixture.'
}
Run-Check 'TC-13 draft get_post protection' {
    Test-Restricted 4 $DraftId 'TP-DRAFT-78521'
}
Run-Check 'TC-14 private get_post protection' {
    Test-Restricted 5 $PrivateId 'TP-PRIVATE-94267'
}
$results | Format-Table -AutoSize
if (@($results | Where-Object Status -eq 'FAIL').Count -gt 0) { exit 1 }
exit 0
