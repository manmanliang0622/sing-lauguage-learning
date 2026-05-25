$ErrorActionPreference = "Stop"

$source = "C:\Users\USER\Downloads\AI_手語學習與動作辨識系統_統整報告.docx"
$root = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$output = Join-Path $root "AI_手語學習與動作辨識系統_統整報告_修訂版.docx"

Copy-Item -LiteralPath $source -Destination $output -Force

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$wNs = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
$xmlNs = "http://www.w3.org/XML/1998/namespace"

function New-WElement {
  param([xml]$Document, [string]$Name)
  return $Document.CreateElement("w", $Name, $wNs)
}

function Set-WAttr {
  param([System.Xml.XmlElement]$Element, [string]$Name, [string]$Value)
  $attr = $Element.OwnerDocument.CreateAttribute("w", $Name, $wNs)
  $attr.Value = $Value
  [void]$Element.Attributes.Append($attr)
}

function Set-ParagraphText {
  param([xml]$Document, [System.Xml.XmlElement]$Paragraph, [string]$Text)
  $children = @($Paragraph.ChildNodes)
  foreach ($child in $children) {
    if ($child.LocalName -ne "pPr") {
      [void]$Paragraph.RemoveChild($child)
    }
  }
  $r = New-WElement $Document "r"
  $t = New-WElement $Document "t"
  $spaceAttr = $Document.CreateAttribute("xml", "space", $xmlNs)
  $spaceAttr.Value = "preserve"
  [void]$t.Attributes.Append($spaceAttr)
  $t.InnerText = $Text
  [void]$r.AppendChild($t)
  [void]$Paragraph.AppendChild($r)
}

function Insert-Paragraph {
  param(
    [xml]$Document,
    [System.Xml.XmlElement]$Body,
    [System.Xml.XmlElement]$BeforeNode,
    [string]$Text,
    [string]$Kind = "Normal"
  )
  $p = New-WElement $Document "p"
  if ($Kind -ne "Normal") {
    $pPr = New-WElement $Document "pPr"
    $rPr = New-WElement $Document "rPr"
    $b = New-WElement $Document "b"
    $sz = New-WElement $Document "sz"
    Set-WAttr $sz "val" $(if ($Kind -eq "Title") { "32" } elseif ($Kind -eq "Heading") { "28" } else { "24" })
    [void]$rPr.AppendChild($b)
    [void]$rPr.AppendChild($sz)
    [void]$pPr.AppendChild($rPr)
    [void]$p.AppendChild($pPr)
  }
  $r = New-WElement $Document "r"
  $t = New-WElement $Document "t"
  $spaceAttr = $Document.CreateAttribute("xml", "space", $xmlNs)
  $spaceAttr.Value = "preserve"
  [void]$t.Attributes.Append($spaceAttr)
  $t.InnerText = $Text
  [void]$r.AppendChild($t)
  [void]$p.AppendChild($r)
  if ($BeforeNode -ne $null) {
    [void]$Body.InsertBefore($p, $BeforeNode)
  } else {
    [void]$Body.AppendChild($p)
  }
}

function Insert-Blank {
  param([xml]$Document, [System.Xml.XmlElement]$Body, [System.Xml.XmlElement]$BeforeNode)
  Insert-Paragraph -Document $Document -Body $Body -BeforeNode $BeforeNode -Text ""
}

function Insert-PageBreak {
  param([xml]$Document, [System.Xml.XmlElement]$Body, [System.Xml.XmlElement]$BeforeNode)
  $p = New-WElement $Document "p"
  $r = New-WElement $Document "r"
  $br = New-WElement $Document "br"
  Set-WAttr $br "type" "page"
  [void]$r.AppendChild($br)
  [void]$p.AppendChild($r)
  if ($BeforeNode -ne $null) {
    [void]$Body.InsertBefore($p, $BeforeNode)
  } else {
    [void]$Body.AppendChild($p)
  }
}

$zip = [System.IO.Compression.ZipFile]::Open($output, [System.IO.Compression.ZipArchiveMode]::Update)
try {
  $entry = $zip.GetEntry("word/document.xml")
  $reader = [System.IO.StreamReader]::new($entry.Open())
  $xmlText = $reader.ReadToEnd()
  $reader.Close()
  [xml]$doc = $xmlText
  $ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
  $ns.AddNamespace("w", $wNs)
  $body = $doc.SelectSingleNode("//w:body", $ns)
  $sectPr = $body.SelectSingleNode("w:sectPr", $ns)

  foreach ($p in $doc.SelectNodes("//w:body/w:p", $ns)) {
    $texts = $p.SelectNodes(".//w:t", $ns) | ForEach-Object { $_."#text" }
    $line = ($texts -join "")
    if ($line -like "*中文→手語順序*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "教學模式：主題式學習路徑→TWTSL 官方影片→倍速/暫停觀察→跟做→匯入每日練習影片→AI/規則評分→明日主題與複習。"
    } elseif ($line -like "*中文輸入→手語轉換*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "口語句輸入→斷詞查詢 TWTSL 詞項→教學版手語語序建議→顯示對應手語影片→教師/聾人專家校對後納入正式課程"
    } elseif ($line -like "*校園行政情境*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "MVP 建議改為主題式學習：從零基礎問候與自我指稱開始，依序進入時間疑問、飲食生活、人物關係、地點移動、感受與句型。"
    } elseif ($line -like "*前端: React*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "技術架構：前端可用 React/Vite/TypeScript 或目前 HTML/CSS/JS 原型；影片來源使用 TWTSL 官方影片 URL；動作辨識以匯入影片→MediaPipe landmarks→LSTM/GRU/BiGRU 或規則比對；後端可用 FastAPI；資料庫保存詞項、影片 URL、學習進度與評分紀錄。"
    } elseif ($line -like "*MediaPipe 可提供*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "MediaPipe Hand Landmarker 可提供每手 21 個 landmarks 與 x、y、z 座標；TWTSL 第五版提供大量臺灣手語詞彙與影片作為教學來源；LSTM/GRU 可處理序列。以上支持技術路線可行，但辨識準確率仍須由標註資料與實驗結果驗證。"
    } elseif ($line -like "*光線、遮擋*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "光線、遮擋、多手干擾、資料集不足、語序轉換錯誤、影片授權與使用者影像隱私都會影響系統可用性。"
    } elseif ($line -like "*MediaPipe Hands: On-device*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "1. TWTSL 台灣手語線上辭典 2. Tsay 2019 3. MediaPipe Hand Landmarker Documentation 4. FastAPI Official Documentation 5. ACTFL Can-Do Statements 6. Babbel Review 7. Memrise SRS 8. Busuu Study Plan"
    } elseif ($line -like "*期末專題範圍內具有可完成性*") {
      Set-ParagraphText -Document $doc -Paragraph $p -Text "此專題若採主題式 MVP、使用 TWTSL 官方影片、明確標示 AI 辨識限制，具備可操作展示價值；正式化時需補足授權、語序校對、標註資料與模型驗證。"
    }
  }

  Insert-PageBreak -Document $doc -Body $body -BeforeNode $sectPr
  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "主題式修訂版：手語學習系統、TWTSL 影片與使用體驗改善" -Kind "Title"
  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "修訂日期：2026-05-25。此版依新需求將系統從行政情境改為完整主題式台灣手語學習，並對齊可操作原型 index.html、styles.css、app.js。"
  Insert-Blank -Document $doc -Body $body -BeforeNode $sectPr

  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "一、系統定位修正" -Kind "Heading"
  $positioning = @(
    "1. 主題不再侷限行政手語，改為從零開始的主題式台灣手語學習。",
    "2. 課程順序由簡到難：入門問候→時間疑問→飲食生活→人物關係→地點移動→感受與句型。",
    "3. 影片來源以國立中正大學 TWTSL 台灣手語線上辭典為主。原型已查證並使用 TWTSL 詞項 clip 欄位組成影片 URL。",
    "4. 句子查詢功能可把口語句拆成詞彙，產生教學版手語語序建議並顯示所有對應影片；正式版需由臺灣手語教師或聾人專家校對語序。"
  )
  foreach ($item in $positioning) { Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text $item }
  Insert-Blank -Document $doc -Body $body -BeforeNode $sectPr

  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "二、主題式學習安排" -Kind "Heading"
  $plan = @(
    "第 1 天：入門與問候。詞彙：手語、我、你、好、謝謝、再見。",
    "第 2 天：時間與疑問。詞彙：今天、明天、昨天、嗎。",
    "第 3 天：飲食生活。詞彙：吃、喝、水、飯、飽。",
    "第 4 天：人物與關係。詞彙：名字、朋友、我、你。",
    "第 5 天：地點與移動。詞彙：家、學校、去、來。",
    "第 6 天：感受與句型。詞彙：喜歡、會、懂、嗎。",
    "每課流程：看 1x 完整影片→0.5x 觀察手型/位置/動作/方向/表情→暫停跟做→錄製每日練習→取得評分與修改建議→明日先複習再學新主題。"
  )
  foreach ($item in $plan) { Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text $item }
  Insert-Blank -Document $doc -Body $body -BeforeNode $sectPr

  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "三、可操作功能對照" -Kind "Heading"
  $features = @(
    "今日學習：顯示今日主題、明日主題、連續天數、詞彙清單、TWTSL 官方影片、1x/0.75x/0.5x/0.25x 倍速與暫停。",
    "學習路徑：今日課程可完整學習；下一日課程顯示為「明日預習」；下下日與之後顯示「鎖定」，完成今日上傳分析後才逐步解鎖。",
    "影片查詢：輸入口語句，例如「你好今天吃飽了嗎」，系統拆成你、好、今天、吃、飽、嗎，並顯示對應 TWTSL 影片。",
    "上傳辨識：匯入每日練習影片，原型提供可操作評分與修改建議；正式版改為 MediaPipe landmarks 與模型比對。",
    "進度頁：顯示今日完成度、明日要學主題、XP、複習排程與每個主題完成狀態。",
    "使用體驗：參考 Babbel 的複習排程、Memrise 的影片與間隔複習、Busuu 的學習計畫與回饋機制；原型採今日學習、明日預習、後續鎖定與完成後解鎖，降低初學者負荷。"
  )
  foreach ($item in $features) { Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text $item }
  Insert-Blank -Document $doc -Body $body -BeforeNode $sectPr

  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "四、正確性與限制" -Kind "Heading"
  $limits = @(
    "1. TWTSL 是詞典資料，不等於完整句法生成器；句子語序轉換只能作為學習輔助，正式版需專家校對。",
    "2. 「你好」在 TWTSL 查詢可能命中「給你好看」等包含詞，故系統應採斷詞、精確比對與人工審核，避免誤用影片。",
    "3. 上傳辨識目前是 MVP 模擬；不能宣稱真實 AI 準確率。正式版需以標註影片、訓練/測試切分、錯誤分析與使用者隱私設計補強。",
    "4. 影片來源涉及網站授權與引用規範，正式產品需確認 TWTSL 使用條款與必要授權。"
  )
  foreach ($item in $limits) { Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text $item }
  Insert-Blank -Document $doc -Body $body -BeforeNode $sectPr

  Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text "五、資料來源" -Kind "Heading"
  $sources = @(
    "TWTSL 台灣手語線上辭典：https://twtsl.ccu.edu.tw/",
    "TWTSL Tsay 2019 PDF：https://twtsl.ccu.edu.tw/files/Tsay_2019.pdf",
    "MediaPipe Hand Landmarker Web：https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker/web_js",
    "FastAPI：https://fastapi.tiangolo.com/",
    "PyTorch LSTM：https://docs.pytorch.org/docs/main/generated/torch.nn.LSTM.html",
    "PyTorch GRU：https://docs.pytorch.org/docs/main/generated/torch.nn.GRU.html",
    "NIDCD American Sign Language：https://www.nidcd.nih.gov/health/american-sign-language",
    "NAD What is American Sign Language：https://www.nad.org/resources/american-sign-language/what-is-american-sign-language/",
    "ACTFL Can-Do Statements：https://www.actfl.org/educator-resources/ncssfl-actfl-can-do-statements",
    "Cepeda et al. 2006：https://doi.org/10.1037/0033-2909.132.3.354",
    "Karpicke & Blunt 2011：https://pubmed.ncbi.nlm.nih.gov/21252317/",
    "Hattie & Timperley 2007：https://journals.sagepub.com/doi/10.3102/003465430298487",
    "Babbel Review Help：https://support.babbel.com/hc/en-gb/articles/205600228-Review",
    "Memrise SRS Help：https://memrise.zendesk.com/hc/en-us/articles/360015889057-How-does-the-spaced-repetition-system-work",
    "Memrise 官方網站：https://www.memrise.com/",
    "Busuu Study Plan：https://help.busuu.com/hc/en-us/articles/16097312171153-What-s-a-Study-Plan-How-do-I-make-one",
    "Busuu Methodology：https://www.busuu.com/en/it-works/busuu-methodology"
  )
  foreach ($item in $sources) { Insert-Paragraph -Document $doc -Body $body -BeforeNode $sectPr -Text $item }

  $entry.Delete()
  $newEntry = $zip.CreateEntry("word/document.xml")
  $writer = [System.IO.StreamWriter]::new($newEntry.Open(), [System.Text.UTF8Encoding]::new($false))
  $doc.Save($writer)
  $writer.Close()
}
finally {
  $zip.Dispose()
}

Write-Output $output
