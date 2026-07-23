$litDir = "D:\ccl尝试\TIV_Literatrue_Project\literature"
$outDir = "D:\CC——matlab\TIV_manuscript_Code\matlab_code"

$pdfs = Get-ChildItem -Path "$litDir\pdf" -File | Where-Object { $_.Extension -eq '.pdf' }
$txts_main = Get-ChildItem -Path "$litDir\txt" -File | Where-Object { $_.Extension -eq '.txt' }
$txts_tmp  = Get-ChildItem -Path "$litDir\notes\tmp_txt" -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.txt' }
$allTxts = @($txts_main) + @($txts_tmp)

Write-Output "PDFs: $($pdfs.Count), TXTs (main): $($txts_main.Count), TXTs (tmp): $($txts_tmp.Count)"

# PDF-TXT matching
$matches = New-Object System.Collections.ArrayList
$matchedBaseNames = New-Object System.Collections.ArrayList

foreach ($pdf in $pdfs) {
    $base = [IO.Path]::GetFileNameWithoutExtension($pdf.Name)
    $matched = $allTxts | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) -eq $base }
    if ($matched) {
        [void]$matchedBaseNames.Add($base)
        [void]$matches.Add([PSCustomObject]@{
            BaseName = $base
            PDF_File = $pdf.Name
            PDF_Size_KB = [math]::Round($pdf.Length/1024, 1)
            TXT_File = ($matched | Select-Object -First 1).Name
            TXT_Dir = ($matched | Select-Object -First 1).Directory.Name
            TXT_Size_KB = [math]::Round(($matched | Select-Object -First 1).Length/1024, 1)
        })
    }
}

$matches | Export-Csv -Path "$outDir\03_duplicate_literature_mapping.csv" -Encoding UTF8 -NoTypeInformation
Write-Output "PDF-TXT matches: $($matches.Count)"

# PDFs without TXT
$pdfsNoTxt = $pdfs | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) -notin $matchedBaseNames }
Write-Output "PDFs WITHOUT matching TXT: $($pdfsNoTxt.Count)"
$pdfsNoTxt | ForEach-Object { Write-Output "  [NO TXT] $($_.Name) ($([math]::Round($_.Length/1024,1)) KB)" }

# TXTs without PDF
$txtBaseNames = $allTxts | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) }
$pdfBaseNames = $pdfs | ForEach-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) }
$txtsNoPdf = $allTxts | Where-Object { [IO.Path]::GetFileNameWithoutExtension($_.Name) -notin $pdfBaseNames }
Write-Output "TXTs WITHOUT matching PDF: $($txtsNoPdf.Count)"
$txtsNoPdf | ForEach-Object { Write-Output "  [NO PDF] $($_.Name)" }
