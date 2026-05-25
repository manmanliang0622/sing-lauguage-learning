#Requires -Version 5.1
<#
.SYNOPSIS
    將原始 Word 報告修訂為「主題式台灣手語學習系統」版本。

.DESCRIPTION
    讀取來源 .docx，修正以下問題後輸出主題式修訂版：
      1. 將系統定位從行政手語改為完整主題式台灣手語學習
      2. 修正手語轉換相關描述
      3. 新增五節附錄（系統定位、學習安排、功能對照、限制、資料來源）

.PARAMETER Source
    來源 .docx 路徑（預設：$env:USERPROFILE\Downloads\AI_手語學習與動作辨識系統_統整報告.docx）

.EXAMPLE
    .\build_thematic_doc.ps1
    .\build_thematic_doc.ps1 -Source "D:\reports\原始報告.docx"
#>
param(
    [string]$Source = "$env:USERPROFILE\Downloads\AI_手語學習與動作辨識系統_統整報告.docx"
)

$ErrorActionPreference = "Stop"

$root   = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$output = Join-Path $root "AI_手語學習與動作辨識系統_統整報告_主題式修訂版.docx"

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
    $r         = New-WElement $Document "r"
    $t         = New-WElement $Document "t"
    $spAttr    = $Document.CreateAttribute("xml", "space", $xmlNs)
    $spAttr.Value = "preserve"
    [void]$t.Attributes.Append($spAttr)
    $t.InnerText = $Text
    [void]$r.AppendChild($t)
    return $r
}

function Set-ParagraphText ([xml]$Document, [System.Xml.XmlElement]$Paragraph, [string]$Text) {
    $children = @($Paragraph.ChildNodes)
    foreach ($child in $children) {
        if ($child.LocalName -ne "pPr") { [void]$Paragraph.RemoveChild($child) }
    }
    [void]$Paragraph.AppendChild((New-Run $Document $Text))
}

function Add-Paragraph {
    param(
        [xml]$Document,
        [System.Xml.XmlElement]$Body,
        [System.Xml.XmlElement]$BeforeNode,
        [string]$Text,
        [ValidateSet("Normal","Title","Heading","Subheading")]
        [string]$Style = "Normal"
    )
    $p = New-WElement $Document "p"
    if ($Style -ne "Normal") {
        $pPr = New-WElement $Document "pPr"
        $rPr = New-WElement $Document "rPr"
        $b   = New-WElement $Document "b"
        $sz  = New-WElement $Document "sz"
        Set-WAttr $sz "val" (switch ($Style) {
            "Title"      { "32" }
            "Heading"    { "28" }
            "Subheading" { "24" }
        })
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
    [xml]$doc = $xmlText

    $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
    $ns.AddNamespace("w", $wNs)
    $body   = $doc.SelectSingleNode("//w:body", $ns)
    $sectPr = $body.SelectSingleNode("w:sectPr", $ns)

    # ── 段落層級修正 ──
    Write-Host "修正段落描述..." -ForegroundColor Cyan
    foreach ($p in $doc.SelectNodes("//w:body/w:p", $ns)) {
        $line = ($p.SelectNodes(".//w:t", $ns) | ForEach-Object { $_."#text" }) -join ""
        switch -Wildcard ($line) {
            "*中文→手語順序*" {
                Set-ParagraphText $doc $p "教學模式：主題式學習路徑→TWTSL 官方影片→倍速/暫停觀察→跟做→匯入每日練習影片→AI/規則評分→明日主題與複習。"
            }
            "*中文輸入→手語轉換*" {
                Set-ParagraphText $doc $p "口語句輸入→斷詞查詢 TWTSL 詞項→教學版手語語序建議→顯示對應手語影片→教師/聾人專家校對後納入正式課程"
            }
            "*校園行政情境*" {
                Set-ParagraphText $doc $p "MVP 建議採主題式學習：從零基礎問候與自我指稱開始，依序進入時間疑問、飲食生活、人物關係、地點移動、感受與句型。"
            }
            "*前端: React*" {
                Set-ParagraphText $doc $p "技術架構：前端可用 React/Vite/TypeScript 或目前 HTML/CSS/JS 原型；影片來源使用 TWTSL 官方影片 URL；動作辨識以匯入影片→MediaPipe landmarks→LSTM/GRU/BiGRU 或規則比對；後端可用 FastAPI；資料庫保存詞項、影片 URL、學習進度與評分紀錄。"
            }
            "*MediaPipe 可提供*" {
                Set-ParagraphText $doc $p "MediaPipe Hand Landmarker 可提供每手 21 個 landmarks 與 x、y、z 座標；TWTSL 第五版提供大量臺灣手語詞彙與影片作為教學來源；LSTM/GRU 可處理序列。以上支持技術路線可行，但辨識準確率仍須由標註資料與實驗結果驗證。"
            }
            "*光線、遮擋*" {
                Set-ParagraphText $doc $p "光線、遮擋、多手干擾、資料集不足、語序轉換錯誤、影片授權與使用者影像隱私都會影響系統可用性。"
            }
            "*MediaPipe Hands: On-device*" {
                Set-ParagraphText $doc $p "1. TWTSL 台灣手語線上辭典  2. Tsay 2019  3. MediaPipe Hand Landmarker  4. FastAPI  5. ACTFL Can-Do Statements  6. Babbel Review  7. Memrise SRS  8. Busuu Study Plan"
            }
            "*期末專題範圍內具有可完成性*" {
                Set-ParagraphText $doc $p "此專題若採主題式 MVP、使用 TWTSL 官方影片、明確標示 AI 辨識限制，具備可操作展示價值；正式化時需補足授權、語序校對、標註資料與模型驗證。"
            }
        }
    }

    # ── 新增主題式修訂附錄 ──
    Write-Host "新增修訂附錄..." -ForegroundColor Cyan

    Add-PageBreak $doc $body $sectPr
    Add-Paragraph -Document $doc -Body $body -BeforeNode $sectPr `
        -Text "主題式修訂版：手語學習系統、TWTSL 影片與使用體驗改善" -Style "Title"
    Add-Paragraph -Document $doc -Body $body -BeforeNode $sectPr `
        -Text "修訂日期：2026-05-25。此版依新需求將系統從行政情境改為完整主題式台灣手語學習，並對齊可操作原型 index.html、styles.css、app.js。"
    Add-Blank $doc $body $sectPr

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "一、系統定位修正" `
        -Items @(
            "1. 主題不再侷限行政手語，改為從零開始的主題式台灣手語學習。",
            "2. 課程順序由簡到難：入門問候→時間疑問→飲食生活→人物關係→地點移動→感受與句型。",
            "3. 影片來源以國立中正大學 TWTSL 台灣手語線上辭典為主。原型已查證並使用 TWTSL 詞項 clip 欄位組成影片 URL。",
            "4. 句子查詢功能可把口語句拆成詞彙，產生教學版手語語序建議並顯示所有對應影片；正式版需由臺灣手語教師或聾人專家校對語序。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "二、主題式學習安排" `
        -Items @(
            "第 1 天：入門與問候。詞彙：手語、我、你、好、謝謝、再見。目標：認識手語作為視覺語言，完成基本問候。",
            "第 2 天：時間與疑問。詞彙：今天、明天、昨天、嗎。目標：能表達時間並用疑問詞組成短問句。",
            "第 3 天：飲食生活。詞彙：吃、喝、水、飯、飽。目標：能描述日常飲食需求並組成短句。",
            "第 4 天：人物與關係。詞彙：名字、朋友、我、你。目標：能介紹自己與朋友，練習空間指涉。",
            "第 5 天：地點與移動。詞彙：家、學校、去、來。目標：能說出地點並把地點放進句子。",
            "第 6 天：感受與句型。詞彙：喜歡、會、懂、嗎。目標：能表達感受，練習主題先行與問答。",
            "每課流程：看 1x 完整影片→0.5x 觀察手型/位置/動作/方向/表情→暫停跟做→錄製每日練習→取得評分與建議→明日先複習再學新主題。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "三、可操作功能對照" `
        -Items @(
            "今日學習：今日主題、明日主題、連續天數、詞彙清單、TWTSL 官方影片、1x/0.75x/0.5x/0.25x 倍速與暫停。",
            "學習路徑：今日課程可完整學習；下一日為「明日預習」；下下日起「鎖定」，完成今日上傳分析後才逐步解鎖。",
            "影片查詢：輸入口語句（如「你好今天吃飽了嗎」），系統拆成詞彙並顯示對應 TWTSL 示範影片。",
            "上傳辨識：匯入每日練習影片，取得清晰度、節奏、完整度、表情分項評分與修改建議（MVP 為模擬評分）。",
            "進度頁：顯示今日完成度、明日要學主題、XP、複習排程與每主題完成狀態。",
            "使用體驗設計：參考 Babbel 複習排程、Memrise 影片學習、Busuu 學習計畫；以今日解鎖/明日預習/後續鎖定降低初學者負荷。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "四、正確性與限制" `
        -Items @(
            "1. TWTSL 是詞典資料，不等於完整句法生成器；語序轉換只能作為學習輔助，正式版需專家校對。",
            "2. 精確比對：「你好」等複合詞在 TWTSL 應採斷詞精確比對，避免誤用影片。",
            "3. 上傳辨識為 MVP 模擬；不可宣稱真實 AI 準確率，正式版需標註影片、訓練/測試切分與使用者隱私設計。",
            "4. 影片來源涉及授權，正式產品需確認 TWTSL 使用條款與必要授權後才可上線。"
        )

    Add-Section -Document $doc -Body $body -BeforeNode $sectPr `
        -Title "五、資料來源" `
        -Items @(
            "TWTSL 台灣手語線上辭典：https://twtsl.ccu.edu.tw/",
            "Tsay 2019 PDF：https://twtsl.ccu.edu.tw/files/Tsay_2019.pdf",
            "MediaPipe Hand Landmarker Web：https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker/web_js",
            "FastAPI：https://fastapi.tiangolo.com/",
            "PyTorch LSTM：https://docs.pytorch.org/docs/main/generated/torch.nn.LSTM.html",
            "PyTorch GRU：https://docs.pytorch.org/docs/main/generated/torch.nn.GRU.html",
            "NIDCD American Sign Language：https://www.nidcd.nih.gov/health/american-sign-language",
            "NAD What is ASL：https://www.nad.org/resources/american-sign-language/what-is-american-sign-language/",
            "ACTFL Can-Do Statements：https://www.actfl.org/educator-resources/ncssfl-actfl-can-do-statements",
            "Cepeda et al. 2006：https://doi.org/10.1037/0033-2909.132.3.354",
            "Karpicke & Blunt 2011：https://pubmed.ncbi.nlm.nih.gov/21252317/",
            "Hattie & Timperley 2007：https://journals.sagepub.com/doi/10.3102/003465430298487",
            "Babbel Review Help：https://support.babbel.com/hc/en-gb/articles/205600228-Review",
            "Memrise SRS Help：https://memrise.zendesk.com/hc/en-us/articles/360015889057-How-does-the-spaced-repetition-system-work",
            "Busuu Study Plan：https://help.busuu.com/hc/en-us/articles/16097312171153-What-s-a-Study-Plan-How-do-I-make-one",
            "Busuu Methodology：https://www.busuu.com/en/it-works/busuu-methodology"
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
