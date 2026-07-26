param(
  [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$uiRoot = Join-Path $ProjectRoot 'lib\src\ui'
$files = Get-ChildItem -Path $uiRoot -Recurse -Filter '*.dart'

foreach ($file in $files) {
  $content = Get-Content -Raw -Encoding utf8 $file.FullName
  $updated = [regex]::Replace(
    $content,
    '(?<![A-Za-z0-9_.])Text\(',
    'AppText('
  )
  if ($updated -eq $content) { continue }
  if ($updated -notmatch "localization/app_locale\.dart") {
    $relativeImport = if ($file.DirectoryName -eq $uiRoot) {
      "../localization/app_locale.dart"
    } else {
      "../../localization/app_locale.dart"
    }
    $materialImport = "import 'package:flutter/material.dart';"
    $updated = $updated.Replace(
      $materialImport,
      "$materialImport`r`n`r`nimport '$relativeImport';"
    )
  }
  [System.IO.File]::WriteAllText(
    $file.FullName,
    $updated,
    [System.Text.UTF8Encoding]::new($false)
  )
}
