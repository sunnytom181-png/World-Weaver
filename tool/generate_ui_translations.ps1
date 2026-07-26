param(
  [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$sourceRoot = Join-Path $ProjectRoot 'lib\src'
$outputPath = Join-Path $ProjectRoot 'lib\src\localization\translations_en_generated.dart'
$files = Get-ChildItem -Path $sourceRoot -Recurse -Filter '*.dart' |
  Where-Object {
    $_.FullName -notlike '*\localization\*' -and
    $_.Name -notlike '*.g.dart'
  }
$values = [System.Collections.Generic.HashSet[string]]::new()
$options = [System.Text.RegularExpressions.RegexOptions]::Singleline
$singlePattern = "'(?<value>(?:\\.|[^'\\])*[\p{IsCJKUnifiedIdeographs}](?:\\.|[^'\\])*)'"
$doublePattern = '"(?<value>(?:\\.|[^"\\])*[\p{IsCJKUnifiedIdeographs}](?:\\.|[^"\\])*)"'

function ConvertFrom-DartLiteral([string]$value) {
  return $value.
    Replace('\n', "`n").
    Replace('\r', "`r").
    Replace('\t', "`t").
    Replace("\'", "'").
    Replace('\"', '"').
    Replace('\\', '\')
}

foreach ($file in $files) {
  $content = Get-Content -Raw -Encoding utf8 $file.FullName
  foreach ($pattern in @($singlePattern, $doublePattern)) {
    foreach ($match in [regex]::Matches($content, $pattern, $options)) {
      $value = ConvertFrom-DartLiteral $match.Groups['value'].Value
      if (-not [string]::IsNullOrWhiteSpace($value)) {
        $null = $values.Add($value)
      }
    }
  }
}

$sourceStrings = @($values | Sort-Object)
$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$headers = @{
  'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/127.0 Safari/537.36'
  'Referer' = 'https://www.bing.com/translator'
}
$page = Invoke-WebRequest `
  -Uri 'https://www.bing.com/translator?from=zh-Hans&to=en' `
  -UseBasicParsing `
  -WebSession $session `
  -Headers $headers
$ig = [regex]::Match($page.Content, 'IG:"([^"]+)"').Groups[1].Value
$iidBase = [regex]::Match($page.Content, 'data-iid="([^"]+)"').Groups[1].Value
$abuse = [regex]::Match(
  $page.Content,
  'params_AbusePreventionHelper\s*=\s*\[([0-9]+),"([^"]+)"'
)
$key = $abuse.Groups[1].Value
$token = $abuse.Groups[2].Value
if ([string]::IsNullOrWhiteSpace($ig) -or
    [string]::IsNullOrWhiteSpace($iidBase) -or
    [string]::IsNullOrWhiteSpace($key) -or
    [string]::IsNullOrWhiteSpace($token)) {
  throw 'Could not initialize the Bing Translator development session.'
}

function Protect-Placeholders([string]$text, [ref]$placeholders) {
  $items = [System.Collections.Generic.List[string]]::new()
  $protected = [regex]::Replace(
    $text,
    '\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_.]*',
    {
      param($match)
      $index = $items.Count
      $items.Add($match.Value)
      return "[[PH$index]]"
    }
  )
  $placeholders.Value = @($items)
  return $protected
}

function Restore-Placeholders([string]$text, [string[]]$placeholders) {
  $restored = $text
  for ($index = 0; $index -lt $placeholders.Count; $index++) {
    $restored = $restored.Replace("[[PH$index]]", $placeholders[$index])
    $restored = $restored.Replace("[PH$index]", $placeholders[$index])
  }
  return $restored
}

$requestNumber = 0
function Invoke-Translation([string]$text) {
  $script:requestNumber++
  $body = @{
    fromLang = 'zh-Hans'
    to = 'en'
    text = $text
    token = $script:token
    key = $script:key
  }
  $uri = "https://www.bing.com/ttranslatev3?isVertical=1&IG=$script:ig&IID=$script:iidBase.$script:requestNumber"
  $response = Invoke-RestMethod `
    -Uri $uri `
    -Method Post `
    -Body $body `
    -Headers $script:headers `
    -WebSession $script:session
  return [string]$response[0].translations[0].text
}

$translations = [ordered]@{}
$batch = [System.Collections.Generic.List[object]]::new()
$batchLength = 0

function Submit-Batch {
  if ($script:batch.Count -eq 0) { return }
  $lines = [System.Collections.Generic.List[string]]::new()
  for ($index = 0; $index -lt $script:batch.Count; $index++) {
    $lines.Add("[[WW$index]] $($script:batch[$index].Protected)")
  }
  $translatedBlock = Invoke-Translation ($lines -join "`n")
  $parsed = [regex]::Matches(
    $translatedBlock,
    '\[\[WW([0-9]+)\]\]\s*(.*?)(?=\[\[WW[0-9]+\]\]|$)',
    $options
  )
  if ($parsed.Count -eq $script:batch.Count) {
    foreach ($match in $parsed) {
      $index = [int]$match.Groups[1].Value
      $item = $script:batch[$index]
      $translated = $match.Groups[2].Value.Trim()
      $script:translations[$item.Source] = Restore-Placeholders `
        $translated `
        $item.Placeholders
    }
  } else {
    foreach ($item in $script:batch) {
      $translated = Invoke-Translation $item.Protected
      $script:translations[$item.Source] = Restore-Placeholders `
        $translated.Trim() `
        $item.Placeholders
    }
  }
  $script:batch.Clear()
  $script:batchLength = 0
  Start-Sleep -Milliseconds 140
}

foreach ($source in $sourceStrings) {
  $placeholders = @()
  $protected = Protect-Placeholders $source ([ref]$placeholders)
  $nextLength = $batchLength + $protected.Length + 12
  if ($batch.Count -gt 0 -and $nextLength -gt 850) {
    Submit-Batch
  }
  $batch.Add([pscustomobject]@{
    Source = $source
    Protected = $protected
    Placeholders = [string[]]$placeholders
  })
  $batchLength += $protected.Length + 12
}
Submit-Batch

function ConvertTo-DartString([string]$value) {
  return $value.
    Replace('\', '\\').
    Replace("'", "\'").
    Replace('$', '\$').
    Replace("`r", '\r').
    Replace("`n", '\n').
    Replace("`t", '\t')
}

$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('// Generated by tool/generate_ui_translations.ps1.')
$lines.Add('// Review user-facing release flows after regeneration.')
$lines.Add('')
$lines.Add('const generatedEnglishTranslations = <String, String>{')
foreach ($entry in $translations.GetEnumerator()) {
  $source = ConvertTo-DartString ([string]$entry.Key)
  $translation = ConvertTo-DartString ([string]$entry.Value)
  $lines.Add("  '$source': '$translation',")
}
$lines.Add('};')
[System.IO.File]::WriteAllLines(
  $outputPath,
  $lines,
  [System.Text.UTF8Encoding]::new($false)
)
Write-Output "Generated $($translations.Count) translations at $outputPath"
