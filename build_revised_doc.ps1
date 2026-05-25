#Requires -Version 5.1
<#
.SYNOPSIS
    將原始 Word 報告修訂為「可操作原型、正確性檢查與學習設計」版本。

.DESCRIPTION
    讀取來源 .docx，修正以下問題後輸出修訂版：
      1. 替換容易誤導的「中文→手語順序」描述
      2. 補充 AI 辨識限制聲明
      3. 新增五節修訂附錄（正確性、流程、學習設計、原型說明、資料來源）

.PARAMETER Source
    來源 .docx 路徑（預設：$env:USERPROFILE\Downloads\AI_手語學習與動作辨識系統_統整報告.docx）

.EXAMPLE
    .\build_revised_doc.ps1
    .\build_revised_doc.ps1 -Source "D:\reports\原始報告.docx"
#>
param(
    [string]$Source = "$env:USERPROFILE\Downloads\AI_手語學習與動作辨識系統_統整報告.docx"
)

$ErrorActionPreference = "Stop"

$root   = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$output = Join-Path $root "AI_手語學習與動作辨識系統_統整報告_修訂版.docx"

$wNs   = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
$xmlNs = "http://www.w3.org/XML/1998/namespace"

# ── 輔助函式 ────────────────────────────────────────────

function New-WElement ([xml]$Document, [string]$Name) {
    return $Document.CreateElement("w", $Name, $wNs)
}

function Set-WAttr ([System.Xml.XmlElement]$Element, [string]$Name, [string]$Value) {
    $attr       = $Element.OwnerDocument.CreateAttribute("w", $Name, $wNs)
    $attr.Value = $Value
    [void]$Element.Attributes.Append($attr)
}

function New-Run ([xml]$Document, [string]$Text) {
    $r          = New-WElement $Document "r"
    $t          = New-WElement $Document "t"
    $spaceAttr  = $Document.CreateAttribute("xml", "space", $xmlNs)
    $spaceAttr.Value = "preserve"
    [void]$t.Attributes.Append($spaceAttr)
    $t.InnerText = $Text
    [void]$r.AppendChild($t)
    return $r
}

function Add-Paragraph {
    param(
        [xml]$Document,
        [System.Xml.XmlElement]$Body,
        [System.Xml.XmlElement]$BeforeNode,
        [string]$Text,
        [ValidateSet("Normal", "Title", "Heading", "Subheading")]
        [string]$Style = "Normal"
    )

    $p = New-WElement $Document "p"

    if ($Style -ne "Normal") {
        $pPr = New-WElement $Document "pPr"
        $rPr = New-WElement $Document "rPr"
        $b   = New-WElement $Document "b"
        $sz  = New-WElement $Document "sz"
        $szVal = switch ($Style) {
            "Title"      { "32" }
            "Heading"    { "28" }
            "Subheading" { "24" }
        }
        Set-WAttr $sz "val" $szVal
        [void]$rPr.AppendChild($b)
        [void]$rPr.AppendChild($sz)
        [void]$pPr.AppendChild($rPr)
        [void]$p.AppendChild($pPr)
    }

    [void]$p.AppendChild((New-Run $Document $Text))

    if ($null -ne $BeforeNode) {
        [void]$Body.InsertBefore($p, $BeforeNode)
    } else {
        [void]$Body.AppendChild($p)
    }
}

function Add-Blank ([xml]$Document, [System.Xml.XmlElement]$Body, [System.Xml.XmlElement]$BeforeNode) {
    Add-Paragraph -Document $Document -Body $Body -BeforeNode $BeforeNode -Text ""
}

function Add-PageBreak ([xml]$Document, [System.Xml.XmlElement]$Body, [System.Xml.XmlElement]$BeforeNode) {
    $p  = New-WElement $Document "p"
    $r  = New-WElement $Document "r"
    $br = New-WElement $Document "br"
    Set-WAttr $br "type" "page"
    [void]$r.AppendChild($br)
    [void]$p.AppendChild($r)
    if ($null -ne $BeforeNode) {
        [void]$Body.InsertBefore($p, $BeforeNode)
    } else {
        [void]$Body.AppendChild($p)
    }
}

function Set-ParagraphText ([xml]$Document, [System.Xml.XmlElement]$Paragraph, [string]$Text) {
    $children = @($Paragraph.ChildNodes)
    foreach ($child in $children) {
        if ($child.LocalName -ne "pPr") {
            [void]$Paragraph.RemoveChild($child)
        }
    }
    [void]$Paragraph.AppendChild((New-Run $Document $Text))
}

function Add-Section {
    param(
        [xml]$Document,
        [System.Xml.XmlElement]$Body,
        [System.Xml.XmlElement]$BeforeNode,
        [string]$Title,
        [string[]]$Items
    )
    Add-Paragraph -Document $Document -Body $Body -BeforeNode $BeforeNode -Text $Title -Style "Heading"
    foreach ($item in $Items) {
        Add-Paragraph -Document $Document -Body $Body -BeforeNode $BeforeNode -Text $item
    }
    Add-Blank -Document $Document -Body $Body -BeforeNode $BeforeNode
}

# ── 主流程 ──────────────────────────────────────────────

Write-Host "複製來源檔案..." -ForegroundColor Cyan
Copy-Item -LiteralPath $Source -Destination $output -Force

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zip = [System.IO.Compression.ZipFile]::Open($output, [System.IO.Compression.ZipArchiveMode]::Update)
try {
    $entry   = $zip.GetEntry("word/document.xml")
    $reader  = [System.IO.StreamReader]::new($entry.Open())
    $xmlText = $reader.ReadToEnd()
    $reader.Close()

    # ── 文字替換 ──
    $replacements = [ordered]@{
        "教學模式：中文→手語順序→示範影片練習模式：錄影→MediaPipe 偵測→AI 分析→評分→回饋" =
            "教學模式：中文任務句→專家校對的臺灣手語 Gloss/示範影片→學習步驟。練習模式：錄影→MediaPipe 偵測 landmarks→模型或規則分析→評分→回饋（MVP 可先用模擬評分）。"

        "中文輸入→手語轉換→示範→學習錄影→骨架偵測→AI分析→比對→評分" =
            "中文任務句→審核後 Gloss/示範影片→學習安排→學習錄影→手部 landmarks 偵測→序列分析→比對→分項回饋→間隔複習"

        "模型: LSTM / GRU / BiGRU" =
            "模型: LSTM / GRU / BiGRU（需以標註序列資料訓練、驗證，不可直接宣稱可辨識所有手語）"

        "資料庫: 教學影片、Gloss、分數紀錄" =
            "資料庫: 審核後教學影片、Gloss、標註 landmarks、分數與複習紀錄"

        "MediaPipe 可提供 21 個手部 3D landmarks 與座標(x,y,z)，適合動作序列分析；LSTM/GRU 適合時間序列手勢資料；FastAPI 適合作為 AI 推論 API。" =
            "MediaPipe Hand Landmarker 可提供每手 21 個 landmarks 與 x、y、z 座標；LSTM/GRU 可處理輸入序列；FastAPI 適合作為 Python API。以上僅支持技術路線可行，實際準確率仍需資料集、標註品質、測試切分與實驗結果驗證。"
    }

    foreach ($key in $replacements.Keys) {
        $xmlText = $xmlText.Replace($key, $replacements[$key])
    }

    [xml]$doc = $xmlText
    $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
    $ns.AddNamespace("w", $wNs)
    $body    = $doc.SelectSingleNode("//w:body", $ns)
    $sectPr  = $body.SelectSingleNode("w:sectPr", $ns)

    # ── 段落層級修正 ──
    foreach ($p in $doc.SelectNodes("//w:body/w:p", $ns)) {
        $line = ($p.SelectNodes(".//w:t", $ns) | ForEach-Object { $_."#text" }) -join ""
        if ($line -like "*中文→手語順序*") {
            Set-ParagraphText $doc $p "教學模式：中文任務句→專家校對的臺灣手語 Gloss/示範影片→學習步驟。練習模式：錄影→MediaPipe 偵測 landmarks→模型或規則分析→評分→回饋（MVP 可先用模擬評分）。"
        } elseif ($line -like "*中文輸入→手語轉換*") {
            Set-ParagraphText $doc $p "中文任務句→審核後 Gloss/示範影片→學習安排→學習錄影→手部 landmarks 偵測→序列分析→比對→分項回饋→間隔複習"
        }
    }

    # ── 新增修訂附錄 ──
    Write-Host "新增修訂附錄..." -ForegroundColor Cyan

    Add-PageBreak $doc $body $sectPr
    Add-Paragraph -Document $doc -Body $body -BeforeNode $sectPr `
        -Text "修訂版：可操作原型、正確性檢查與學習設計" -Style "Title"
    Add-Paragraph -Document $doc -Body $body -BeforeNode $sectPr `
        -Text "修訂日期：2026-05-25。此版本依據已完成的本機可操作原型 index.html、資料來源查證結果，以及語言學習設計原則修訂。"
    Add-Blank $doc $body $sectPr

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "一、內容正確性與可操作性檢查" `
        -Items @(
            "1. 核心概念可行：教學、練習、手部 landmarks 偵測、分項回饋與進度紀錄可以做成 MVP。",
            "2. 需修正的描述：原本的「中文→手語順序」容易誤導。手語是自然語言，具有自己的語法與語用；正式版應採「中文任務句→審核後臺灣手語 Gloss/示範影片」，不可自動逐字轉換。",
            "3. AI 辨識限制：MediaPipe landmarks 可以作為特徵來源，LSTM/GRU/BiGRU 可以處理序列，但準確率必須由標註資料、訓練方法、測試集與錯誤分析證明。",
            "4. MVP 可操作範圍：建議先以六大主題（問候→時間→飲食→人物→地點→句型）建立教學流程與模擬評分，再逐步替換成真實示範影片、標註 landmarks 與模型推論。",
            "5. 風險補強：文件需加入資料授權、影像隱私、使用者同意、光線遮擋、左右手差異、非手部訊號與語料代表性等限制。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "二、修訂後系統流程" `
        -Items @(
            "學習者選擇主題→讀取審核後臺灣手語 Gloss 與示範影片→理解輸入→形式注意→控制練習→錄影產出→MediaPipe landmarks 偵測→序列模型或規則比對→手型/位置/動作/表情分項回饋→間隔複習。",
            "原型目前已做出四個頁面：今日學習、影片查詢、上傳辨識、進度。學習頁呈現 Can-Do 目標與五步驟；查詢頁拆詞並顯示 TWTSL 影片；辨識頁執行可操作評分模擬；進度頁呈現複習節奏。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "三、學習模式設計" `
        -Items @(
            "1. Can-Do 目標：每課使用「我能在某情境完成某任務」描述，讓學習者知道可達成的溝通功能。",
            "2. 理解輸入：先看示範影片與情境目的，不先要求記憶所有細節。",
            "3. 形式注意：聚焦手型、位置、動作、掌心方向與非手部訊號，避免只看手部動作。",
            "4. 控制練習：跟著節奏模仿，先求清楚，再逐步提高速度與自然度。",
            "5. 產出任務：不看提示錄影，讓系統或教師提供分項回饋。",
            "6. 間隔複習：同一任務安排當日、1 天、3 天、7 天回想練習，降低只會短期模仿的問題。",
            "7. 動機設計：首頁直接進入今日課程，使用簡短進度、分項回饋與完成度，而不是複雜選單。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "四、可操作原型說明" `
        -Items @(
            "檔案位置：index.html、styles.css、app.js。",
            "操作方式：以瀏覽器開啟 index.html，選擇課程後可播放示範動畫、切換學習步驟、啟動辨識、模擬錄製分析、儲存練習並查看進度。",
            "重要註記：目前分數為模擬，用於展示介面與流程，不代表真實手語辨識準確率。正式版需接入 MediaPipe Hand Landmarker、模型推論 API 與審核資料庫。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "五、資料來源" `
        -Items @(
            "MediaPipe Hand Landmarker Web：https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker/web_js",
            "FastAPI 官方文件：https://fastapi.tiangolo.com/",
            "PyTorch LSTM：https://docs.pytorch.org/docs/main/generated/torch.nn.LSTM.html",
            "PyTorch GRU：https://docs.pytorch.org/docs/main/generated/torch.nn.GRU.html",
            "NIDCD American Sign Language：https://www.nidcd.nih.gov/health/american-sign-language",
            "National Association of the Deaf, What is ASL：https://www.nad.org/resources/american-sign-language/what-is-american-sign-language/",
            "教育部常用手語辭典：https://special.moe.gov.tw/signlanguage",
            "TWTSL 台灣手語線上辭典：https://twtsl.ccu.edu.tw/",
            "NCSSFL-ACTFL Can-Do Statements：https://www.actfl.org/educator-resources/ncssfl-actfl-can-do-statements",
            "Cepeda et al. (2006)：https://doi.org/10.1037/0033-2909.132.3.354",
            "Karpicke & Blunt (2011)：https://pubmed.ncbi.nlm.nih.gov/21252317/",
            "Hattie & Timperley (2007)：https://journals.sagepub.com/doi/10.3102/003465430298487"
        )

    # ── 寫回 ZIP ──
    $entry.Delete()
    $newEntry = $zip.CreateEntry("word/document.xml")
    $writer   = [System.IO.StreamWriter]::new($newEntry.Open(), [System.Text.UTF8Encoding]::new($false))
    $doc.Save($writer)
    $writer.Close()

    Write-Host "完成！輸出位置：$output" -ForegroundColor Green
}
finally {
    $zip.Dispose()
}

Write-Output $output
