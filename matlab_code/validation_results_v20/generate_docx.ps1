# Generate DOCX from Markdown using Word COM
param(
    [string]$MdPath = "D:\CC——matlab\TIV_manuscript_Code\matlab_code\validation_results_v20\15_final_report\ThermalResponseAnalysisSystem_v20_完整验证报告.md",
    [string]$DocxPath = "D:\CC——matlab\TIV_manuscript_Code\matlab_code\validation_results_v20\15_final_report\ThermalResponseAnalysisSystem_v20_完整验证报告.docx"
)

Write-Output "Reading markdown from: $MdPath"
$content = Get-Content -Path $MdPath -Encoding UTF8 -Raw
$lines = $content -split "`r?`n"
Write-Output "Loaded $($lines.Count) lines."

Write-Output "Starting Word application..."
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = [Microsoft.Office.Interop.Word.WdAlertLevel]::wdAlertsNone

$doc = $word.Documents.Add()
$selection = $word.Selection

# Page setup
$doc.PageSetup.TopMargin = 25.4
$doc.PageSetup.BottomMargin = 25.4
$doc.PageSetup.LeftMargin = 28.4
$doc.PageSetup.RightMargin = 28.4

function Add-FormattedText {
    param([string]$Text, [string]$Style = "Normal", [bool]$Bold = $false, [int]$FontSize = 11, [string]$FontName = "Times New Roman")
    $selection.Style = $Style
    $selection.Font.Name = $FontName
    $selection.Font.Size = $FontSize
    $selection.Font.Bold = $Bold
    $selection.TypeText($Text)
    $selection.TypeParagraph()
}

function Add-Paragraph {
    param([string]$Text)
    $selection.Style = "Normal"
    $selection.Font.Name = "Times New Roman"
    $selection.Font.Size = 11
    $selection.Font.Bold = $false
    $selection.TypeText($Text)
    $selection.TypeParagraph()
}

function Add-BulletItem {
    param([string]$Text)
    $selection.Style = "List Bullet"
    $selection.Font.Name = "Times New Roman"
    $selection.Font.Size = 11
    $selection.TypeText($Text)
    $selection.TypeParagraph()
}

$inTable = $false
$inCode = $false
$tableData = @()
$isFirstTableRow = $true

for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i].Trim()

    if ([string]::IsNullOrEmpty($line)) {
        if ($inTable -and $tableData.Count -gt 0) {
            # Write table
            $rows = $tableData.Count
            $cols = ($tableData[0] -split '\|' | Where-Object { $_ -ne '' }).Count
            $tblRange = $selection.Range
            $tbl = $doc.Tables.Add($tblRange, $rows, $cols)
            $tbl.Borders.Enable = $true
            $tbl.Range.Font.Name = "Times New Roman"
            $tbl.Range.Font.Size = 9

            for ($r = 1; $r -le $rows; $r++) {
                $cells = $tableData[$r-1] -split '\|'
                $cells = $cells | Where-Object { $_.Trim() -ne '' }
                $c = 1
                foreach ($cell in $cells) {
                    $clean = $cell.Trim() -replace '\*\*', '' -replace '`', '' -replace '\*', ''
                    $tbl.Cell($r, $c).Range.Text = $clean
                    if ($r -eq 1) {
                        $tbl.Cell($r, $c).Range.Font.Bold = $true
                        $tbl.Cell($r, $c).Shading.BackgroundPatternColor = 0xe0e0e0
                    }
                    $c++
                }
            }
            $selection.EndKey(6)  # wdStory
            $selection.TypeParagraph()
            $tableData = @()
        }
        $inTable = $false
        $selection.TypeParagraph()
        continue
    }

    if ($line.StartsWith('```')) {
        $inCode = -not $inCode
        $selection.TypeParagraph()
        continue
    }

    if ($inCode) {
        $selection.Style = "Normal"
        $selection.Font.Name = "Consolas"
        $selection.Font.Size = 8
        $selection.Font.Bold = $false
        $clean = $line -replace '&', '&amp;' -replace '<', '&lt;' -replace '>', '&gt;'
        $selection.TypeText($clean)
        $selection.TypeParagraph()
        continue
    }

    if ($line.StartsWith('# ') -and -not $line.StartsWith('## ')) {
        $text = $line.Substring(2)
        Add-FormattedText -Text $text -Style "Heading 1" -Bold $true -FontSize 16
    }
    elseif ($line.StartsWith('## ') -and -not $line.StartsWith('### ')) {
        $text = $line.Substring(3)
        Add-FormattedText -Text $text -Style "Heading 2" -Bold $true -FontSize 14
    }
    elseif ($line.StartsWith('### ')) {
        $text = $line.Substring(4)
        Add-FormattedText -Text $text -Style "Heading 3" -Bold $true -FontSize 12
    }
    elseif ($line.StartsWith('---')) {
        $selection.TypeParagraph()
    }
    elseif ($line.StartsWith('|')) {
        $inTable = $true
        # Skip separator rows like |---|---|
        if ($line -match '^\|[\s\-:]+\|') { continue }
        $tableData += $line
    }
    elseif ($line.StartsWith('- ')) {
        $text = $line.Substring(2) -replace '\*\*(.+?)\*\*', '$1' -replace '`(.+?)`', '$1' -replace '\*(.+?)\*', '$1'
        Add-BulletItem -Text $text
    }
    elseif ($line.StartsWith('> ')) {
        $text = $line.Substring(2)
        $selection.Style = "Normal"
        $selection.Font.Name = "Times New Roman"
        $selection.Font.Size = 10
        $selection.Font.Italic = $true
        $selection.Font.Color = 0x555555
        $clean = $text -replace '\*\*(.+?)\*\*', '$1' -replace '`(.+?)`', '$1'
        $selection.TypeText($clean)
        $selection.TypeParagraph()
        $selection.Font.Italic = $false
        $selection.Font.Color = 0x000000
    }
    else {
        $clean = $line -replace '\*\*(.+?)\*\*', '$1' -replace '`(.+?)`', '$1' -replace '\*(.+?)\*', '$1' -replace '\[(.+?)\]\(.+?\)', '$1'
        if ($clean.Length -gt 0) {
            Add-Paragraph -Text $clean
        }
    }

    # Progress
    if ($i % 50 -eq 0) {
        Write-Output "Processing line $i / $($lines.Count)..."
    }
}

# Write any remaining table
if ($inTable -and $tableData.Count -gt 0) {
    $rows = $tableData.Count
    $cols = ($tableData[0] -split '\|' | Where-Object { $_ -ne '' }).Count
    $tblRange = $selection.Range
    $tbl = $doc.Tables.Add($tblRange, $rows, $cols)
    $tbl.Borders.Enable = $true
    $tbl.Range.Font.Name = "Times New Roman"
    $tbl.Range.Font.Size = 9
    for ($r = 1; $r -le $rows; $r++) {
        $cells = $tableData[$r-1] -split '\|' | Where-Object { $_.Trim() -ne '' }
        $c = 1
        foreach ($cell in $cells) {
            $clean = $cell.Trim() -replace '\*\*', '' -replace '`', '' -replace '\*', ''
            $tbl.Cell($r, $c).Range.Text = $clean
            if ($r -eq 1) {
                $tbl.Cell($r, $c).Range.Font.Bold = $true
                $tbl.Cell($r, $c).Shading.BackgroundPatternColor = 0xe0e0e0
            }
            $c++
        }
    }
    $selection.EndKey(6)
}

Write-Output "Saving document to: $DocxPath"
try {
    $doc.SaveAs2($DocxPath, 16)  # wdFormatDocumentDefault
    Write-Output "DOCX saved successfully!"
} catch {
    Write-Output "SaveAs2 failed, trying SaveAs: $_"
    $doc.SaveAs($DocxPath, 16)
}

$doc.Close()
$word.Quit()

# Release COM
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($selection) | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($doc) | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
[System.GC]::Collect()
[System.GC]::WaitForPendingFinalizers()

Write-Output "DOCX report generation complete!"
