param(
  [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$uiRoot = Join-Path $ProjectRoot 'lib\src\ui'
$files = Get-ChildItem -Path $uiRoot -Recurse -Filter '*.dart'
$propertyPattern = @'
(?<prefix>\b(?:labelText|hintText|helperText|counterText|errorText|tooltip|semanticsLabel)\s*:\s*)(?<quote>['"])(?<value>(?:\\.|(?!\k<quote>).)*[\p{IsCJKUnifiedIdeographs}](?:\\.|(?!\k<quote>).)*)\k<quote>
'@

foreach ($file in $files) {
  $content = Get-Content -Raw -Encoding utf8 $file.FullName
  $updated = [regex]::Replace(
    $content,
    $propertyPattern,
    {
      param($match)
      $prefix = $match.Groups['prefix'].Value
      $quote = $match.Groups['quote'].Value
      $value = $match.Groups['value'].Value
      return "$prefix" + "appText(context, $quote$value$quote)"
    },
    [System.Text.RegularExpressions.RegexOptions]::Singleline
  )
  if ($updated -eq $content) { continue }
  foreach ($constructor in @(
    'InputDecoration',
    'TextField',
    'TextFormField',
    'Tooltip',
    'IconButton',
    'PopupMenuButton',
    'Semantics'
  )) {
    $updated = $updated.Replace("const $constructor(", "$constructor(")
  }
  [System.IO.File]::WriteAllText(
    $file.FullName,
    $updated,
    [System.Text.UTF8Encoding]::new($false)
  )
}
