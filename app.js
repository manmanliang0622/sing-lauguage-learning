const TWTSL_BASE = "https://twtsl.ccu.edu.tw/";

const terms = {
  "手語": {
    id: 1930,
    name: "手語",
    clip: "video/s/sign_language",
    description: "雙手張開，在身前交互繞圈。",
    category: "intro",
  },
  "我": {
    id: 1050,
    name: "我_B",
    clip: "video/i/i_b",
    description: "一手食指指著胸口。",
    category: "pronoun",
  },
  "你": {
    id: 2499,
    name: "你",
    clip: "video/y/you",
    description: "一手食指指向對方。",
    category: "pronoun",
  },
  "好": {
    id: 901,
    name: "好_B",
    clip: "video/g/good_b",
    description: "一手伸出右拇指，點頭微笑。",
    category: "social",
  },
  "謝謝": {
    id: 2196,
    name: "感謝_A",
    clip: "video/t/thank_n",
    description: "一手拇指向上，在身前重複彎曲。",
    category: "social",
  },
  "再見": {
    id: 902,
    name: "再見",
    clip: "video/g/good_bye",
    description: "雙手食指伸直相對，拉開成食指彎曲。",
    category: "social",
  },
  "今天": {
    id: 1478,
    name: "今天",
    clip: "video/n/now",
    description: "雙手掌心向下，向下一放。",
    category: "time",
  },
  "明天": {
    id: 2254,
    name: "明天",
    clip: "video/t/tomorrow",
    description: "一手食指指太陽穴，彈出轉成掌心朝外。",
    category: "time",
  },
  "昨天": {
    id: 2497,
    name: "昨天",
    clip: "video/y/yesterday",
    description: "一手食指伸直，掌心向後，在肩膀處向後移動。",
    category: "time",
  },
  "吃": {
    id: 648,
    name: "吃",
    clip: "video/e/eat",
    description: "一手五指尖接觸，重複碰觸嘴巴。",
    category: "verb",
  },
  "喝": {
    id: 616,
    name: "喝",
    clip: "video/d/drink",
    description: "一手五指彎曲，四指併攏在口前做喝水狀。",
    category: "verb",
  },
  "水": {
    id: 2409,
    name: "水_N",
    clip: "video/w/water_n",
    description: "一手五指伸直向下甩。",
    category: "noun",
  },
  "飯": {
    id: 1795,
    name: "米",
    clip: "video/r/rice_a",
    description: "一手拇指與食指捏起成圈，另一手食指伸直重複敲於其上。",
    category: "noun",
  },
  "飽": {
    id: 853,
    name: "飽",
    clip: "video/f/full_b",
    description: "雙手掌心朝內，由腹部往移動。",
    category: "state",
    aliases: ["吃飽", "吃飽了"],
  },
  "嗎": {
    id: 1254,
    name: "嗎",
    clip: "video/m/ma",
    description: "一手五指張開，指間向前，掌心朝向側邊。",
    category: "question",
  },
  "朋友": {
    id: 849,
    name: "朋友",
    clip: "video/f/friend",
    description: "雙手相握輕搖。",
    category: "people",
  },
  "名字": {
    id: 1388,
    name: "名字_N",
    clip: "video/n/name_n",
    description: "一手拇指伸直碰另一手手掌心。",
    category: "people",
  },
  "家": {
    id: 1018,
    name: "屋子",
    clip: "video/h/house_a",
    description: "雙手五指伸直併攏，在身前指尖相碰。",
    category: "place",
  },
  "學校": {
    id: 1850,
    name: "學校",
    clip: "video/s/school",
    description: "一手傾斜，另一手由內向外繞一圈成房子狀。",
    category: "place",
  },
  "去": {
    id: 886,
    name: "去_A",
    clip: "video/g/go_a",
    description: "一手拇指伸直向前移出。",
    category: "verb",
  },
  "來": {
    id: 430,
    name: "來",
    clip: "video/c/come",
    description: "一手食指伸直朝內拉。",
    category: "verb",
  },
  "喜歡": {
    id: 1208,
    name: "喜歡_N",
    clip: "video/l/like_n",
    description: "一手食指和拇指指尖接觸成圈，其餘緊閉，在臉頰重複向下劃。",
    category: "feeling",
  },
  "會": {
    id: 9,
    name: "會_N",
    clip: "video/a/able_n",
    description: "一手由另一手手背上向外擦出。",
    category: "grammar",
  },
  "懂": {
    id: 1158,
    name: "知道_N",
    clip: "video/k/know_n",
    description: "一手在胸前向下輕擦數次。",
    category: "grammar",
  },
};

const learningPath = [
  {
    id: "zero",
    title: "第 1 天：入門與問候",
    level: "零基礎",
    goal: "認識手語是視覺語言，先學最常用的自我指稱、對方指稱、問候與禮貌用語。",
    terms: ["手語", "我", "你", "好", "謝謝", "再見"],
  },
  {
    id: "time",
    title: "第 2 天：時間與疑問",
    level: "初級",
    goal: "能表達今天、明天、昨天，並用疑問詞完成簡短問題。",
    terms: ["今天", "明天", "昨天", "嗎"],
  },
  {
    id: "food",
    title: "第 3 天：飲食生活",
    level: "初級",
    goal: "能描述吃、喝、水、飯、飽等日常需求，開始組成短句。",
    terms: ["吃", "喝", "水", "飯", "飽"],
  },
  {
    id: "people",
    title: "第 4 天：人物與關係",
    level: "初級",
    goal: "能介紹名字、朋友與基本關係，練習面向對方的空間指涉。",
    terms: ["名字", "朋友", "我", "你"],
  },
  {
    id: "places",
    title: "第 5 天：地點與移動",
    level: "中級",
    goal: "能說家、學校、去、來，並把地點放進句子。",
    terms: ["家", "學校", "去", "來"],
  },
  {
    id: "sentence",
    title: "第 6 天：感受與句型",
    level: "中級",
    goal: "能表達喜歡、會、懂，開始練習主題先行與問答。",
    terms: ["喜歡", "會", "懂", "嗎"],
  },
];

const state = {
  view: "learn",
  pathIndex: 0,
  selectedTerm: "手語",
  progress: loadProgress(),
  uploadedVideoUrl: null,
};

const refs = {};

document.addEventListener("DOMContentLoaded", () => {
  state.pathIndex = getTodayIndex();
  state.selectedTerm = learningPath[state.pathIndex].terms[0];
  bindRefs();
  bindEvents();
  renderAll();
  runLookup();
});

function bindRefs() {
  refs.modeButtons = document.querySelectorAll(".mode-button");
  refs.views = {
    learn: document.querySelector("#learnView"),
    lookup: document.querySelector("#lookupView"),
    practice: document.querySelector("#practiceView"),
    progress: document.querySelector("#progressView"),
  };
  refs.todayTopic = document.querySelector("#todayTopic");
  refs.todayProgress = document.querySelector("#todayProgress");
  refs.tomorrowTopic = document.querySelector("#tomorrowTopic");
  refs.streakValue = document.querySelector("#streakValue");
  refs.pathStep = document.querySelector("#pathStep");
  refs.pathList = document.querySelector("#pathList");
  refs.lessonTitle = document.querySelector("#lessonTitle");
  refs.lessonGoal = document.querySelector("#lessonGoal");
  refs.lessonLevel = document.querySelector("#lessonLevel");
  refs.lessonVideo = document.querySelector("#lessonVideo");
  refs.termList = document.querySelector("#termList");
  refs.termDetail = document.querySelector("#termDetail");
  refs.markWatched = document.querySelector("#markWatched");
  refs.markShadowed = document.querySelector("#markShadowed");
  refs.goPractice = document.querySelector("#goPractice");
  refs.pauseVideo = document.querySelector("#pauseVideo");
  refs.sentenceInput = document.querySelector("#sentenceInput");
  refs.runLookup = document.querySelector("#runLookup");
  refs.spokenTokens = document.querySelector("#spokenTokens");
  refs.signOrder = document.querySelector("#signOrder");
  refs.lookupResults = document.querySelector("#lookupResults");
  refs.practiceFile = document.querySelector("#practiceFile");
  refs.practicePreview = document.querySelector("#practicePreview");
  refs.analyzeUpload = document.querySelector("#analyzeUpload");
  refs.practiceScore = document.querySelector("#practiceScore");
  refs.practiceFeedback = document.querySelector("#practiceFeedback");
  refs.largeProgress = document.querySelector("#largeProgress");
  refs.todayBar = document.querySelector("#todayBar");
  refs.todayStatus = document.querySelector("#todayStatus");
  refs.tomorrowTitle = document.querySelector("#tomorrowTitle");
  refs.tomorrowGoal = document.querySelector("#tomorrowGoal");
  refs.tomorrowTerms = document.querySelector("#tomorrowTerms");
  refs.reviewList = document.querySelector("#reviewList");
  refs.xpChip = document.querySelector("#xpChip");
}

function bindEvents() {
  refs.modeButtons.forEach((button) => {
    button.addEventListener("click", () => setView(button.dataset.view));
  });

  document.querySelectorAll("[data-speed]").forEach((button) => {
    button.addEventListener("click", () => setVideoSpeed(Number(button.dataset.speed), button));
  });

  refs.pauseVideo.addEventListener("click", () => refs.lessonVideo.pause());
  refs.markWatched.addEventListener("click", () => completeStep("watched", 35));
  refs.markShadowed.addEventListener("click", () => completeStep("shadowed", 35));
  refs.goPractice.addEventListener("click", () => setView("practice"));
  refs.runLookup.addEventListener("click", runLookup);
  refs.sentenceInput.addEventListener("keydown", (event) => {
    if (event.key === "Enter") {
      runLookup();
    }
  });
  refs.practiceFile.addEventListener("change", handlePracticeFile);
  refs.analyzeUpload.addEventListener("click", analyzeUpload);
}

function loadProgress() {
  const fallback = {
    completed: {},
    xp: 0,
    streak: 0,
    lastScore: null,
    currentDayIndex: 0,
  };

  try {
    return { ...fallback, ...(JSON.parse(localStorage.getItem("twtslLearningProgress")) || {}) };
  } catch {
    return fallback;
  }
}

function saveProgress() {
  localStorage.setItem("twtslLearningProgress", JSON.stringify(state.progress));
}

function renderAll() {
  renderSummary();
  renderPath();
  renderLesson();
  renderProgress();
}

function setView(view) {
  state.view = view;
  refs.modeButtons.forEach((button) => {
    button.classList.toggle("is-active", button.dataset.view === view);
  });
  Object.entries(refs.views).forEach(([key, element]) => {
    element.classList.toggle("is-hidden", key !== view);
  });
  if (view === "progress") {
    renderProgress();
  }
}

function renderSummary() {
  const today = getTodayLesson();
  const tomorrow = getTomorrowLesson();
  const progress = getTodayProgress();
  refs.todayTopic.textContent = today.title.replace(/^第 \d+ 天：/, "");
  refs.todayProgress.textContent = `${progress}%`;
  refs.tomorrowTopic.textContent = tomorrow ? tomorrow.title.replace(/^第 \d+ 天：/, "") : "全部完成";
  refs.streakValue.textContent = `${state.progress.streak || 0} 天`;
}

function renderPath() {
  refs.pathStep.textContent = `${state.pathIndex + 1}/${learningPath.length}`;
  refs.pathList.innerHTML = "";
  learningPath.forEach((lesson, index) => {
    const status = getLessonStatus(index);
    const button = document.createElement("button");
    button.type = "button";
    button.disabled = status === "locked";
    button.className = [
      "path-item",
      index === state.pathIndex ? "is-active" : "",
      status === "preview" ? "is-preview" : "",
      status === "locked" ? "is-locked" : "",
      status === "review" ? "is-review" : "",
    ].filter(Boolean).join(" ");
    button.innerHTML = `<strong>${lesson.title}</strong><span>${getLessonStatusLabel(status)} · ${lesson.level} · ${lesson.terms.length} 個詞彙</span>`;
    button.addEventListener("click", () => {
      if (status === "locked") return;
      state.pathIndex = index;
      state.selectedTerm = lesson.terms[0];
      renderAll();
    });
    refs.pathList.append(button);
  });
}

function renderLesson() {
  const lesson = getCurrentLesson();
  const status = getLessonStatus(state.pathIndex);
  refs.lessonTitle.textContent = lesson.title;
  refs.lessonGoal.textContent = status === "preview"
    ? `預習模式：${lesson.goal} 你可以先看影片與詞彙，但不計入今日進度。`
    : lesson.goal;
  refs.lessonLevel.textContent = `${getLessonStatusLabel(status)} · ${lesson.level}`;
  const disabled = status !== "today";
  refs.markWatched.disabled = disabled;
  refs.markShadowed.disabled = disabled;
  refs.goPractice.disabled = disabled;
  refs.markWatched.textContent = status === "preview" ? "預習不計分" : "看完影片";
  refs.markShadowed.textContent = status === "preview" ? "明日解鎖" : "跟做一次";
  refs.goPractice.textContent = status === "preview" ? "明日再上傳" : "上傳今日練習";
  renderTerms();
  setLessonVideo(state.selectedTerm);
}

function renderTerms() {
  const lesson = getCurrentLesson();
  refs.termList.innerHTML = "";
  lesson.terms.forEach((key) => {
    const term = terms[key];
    const button = document.createElement("button");
    button.type = "button";
    button.className = `term-button${key === state.selectedTerm ? " is-active" : ""}`;
    button.textContent = key;
    button.addEventListener("click", () => {
      state.selectedTerm = key;
      renderTerms();
      setLessonVideo(key);
    });
    refs.termList.append(button);
  });
}

function setLessonVideo(key) {
  const term = terms[key];
  refs.lessonVideo.src = videoUrl(term);
  refs.lessonVideo.playbackRate = 1;
  document.querySelectorAll("[data-speed]").forEach((button) => {
    button.classList.toggle("is-active", button.dataset.speed === "1");
  });
  refs.termDetail.innerHTML = `
    <strong>${key}</strong>：${term.description}<br>
    TWTSL 詞項：<em>${term.name}</em>，ID ${term.id}<br>
    <a href="${sourceUrl(term)}" target="_blank" rel="noreferrer" style="font-size:.78rem">在 TWTSL 開啟 ↗</a>
  `;
}

function setVideoSpeed(speed, activeButton) {
  refs.lessonVideo.playbackRate = speed;
  document.querySelectorAll("[data-speed]").forEach((button) => {
    button.classList.toggle("is-active", button === activeButton);
  });
}

function completeStep(name, value) {
  if (getLessonStatus(state.pathIndex) !== "today") return;
  const lesson = getCurrentLesson();
  const record = state.progress.completed[lesson.id] || {};
  record[name] = true;
  record.percent = Math.min(100, (record.percent || 0) + value);
  if (record.watched && record.shadowed) {
    record.percent = Math.max(record.percent, 70);
  }
  state.progress.completed[lesson.id] = record;
  state.progress.xp = (state.progress.xp || 0) + 10;
  state.progress.streak = Math.max(1, state.progress.streak || 0);
  saveProgress();
  renderSummary();
  renderProgress();
}

function getCurrentLesson() {
  return learningPath[state.pathIndex];
}

function getTodayIndex() {
  return clamp(state.progress.currentDayIndex || 0, 0, learningPath.length - 1);
}

function getTodayLesson() {
  return learningPath[getTodayIndex()];
}

function getTomorrowLesson() {
  return learningPath[getTodayIndex() + 1] || null;
}

function getLessonStatus(index) {
  const todayIndex = getTodayIndex();
  if (index < todayIndex) return "review";
  if (index === todayIndex) return "today";
  if (index === todayIndex + 1) return "preview";
  return "locked";
}

function getLessonStatusLabel(status) {
  const labels = {
    today: "今日學習",
    preview: "明日預習",
    locked: "鎖定",
    review: "已解鎖複習",
  };
  return labels[status] || "鎖定";
}

function getTodayProgress() {
  const lesson = getTodayLesson();
  return state.progress.completed[lesson.id]?.percent || 0;
}

function videoUrl(term) {
  return `${TWTSL_BASE}${term.clip}.mp4`;
}

function sourceUrl(term) {
  return `${TWTSL_BASE}?query=${encodeURIComponent(term.name)}`;
}

function normalizeSentence(input) {
  return input
    .replace(/[，。！？!?、,.]/g, "")
    .replace(/\s+/g, "")
    .trim();
}

function runLookup() {
  const sentence = normalizeSentence(refs.sentenceInput.value || "");
  const tokenResult = tokenizeSentence(sentence);
  const ordered = orderForSignLearning(tokenResult.tokens, sentence);

  refs.spokenTokens.innerHTML = tokenResult.tokens.map((token) => chip(token)).join("");
  refs.signOrder.innerHTML = ordered.map((token) => chip(token, terms[token] ? "" : "is-warning")).join("");
  refs.lookupResults.innerHTML = "";

  ordered.filter((token) => terms[token]).forEach((token, index) => {
    refs.lookupResults.append(createVideoCard(token, index + 1));
  });

  if (tokenResult.unmatched.length > 0) {
    const note = document.createElement("article");
    note.className = "video-card";
    note.innerHTML = `
      <div>
        <h4>未命中詞彙</h4>
        <p>${tokenResult.unmatched.join("、")} 尚未放入原型字庫。正式版應呼叫 TWTSL API 查詢更多結果，再交由教師校對。</p>
      </div>
    `;
    refs.lookupResults.append(note);
  }
}

function tokenizeSentence(sentence) {
  const aliases = {};
  Object.entries(terms).forEach(([key, term]) => {
    aliases[key] = key;
    (term.aliases || []).forEach((alias) => {
      aliases[alias] = key;
    });
  });
  aliases["你好"] = ["你", "好"];
  aliases["吃飽"] = ["吃", "飽"];
  aliases["吃飽了"] = ["吃", "飽"];

  const keys = Object.keys(aliases).sort((a, b) => b.length - a.length);
  const tokens = [];
  const unmatched = [];
  let index = 0;

  while (index < sentence.length) {
    const hit = keys.find((key) => sentence.startsWith(key, index));
    if (hit) {
      const mapped = aliases[hit];
      if (Array.isArray(mapped)) {
        tokens.push(...mapped);
      } else {
        tokens.push(mapped);
      }
      index += hit.length;
    } else {
      unmatched.push(sentence[index]);
      index += 1;
    }
  }

  return { tokens: dedupeAdjacent(tokens), unmatched };
}

function orderForSignLearning(tokens, sentence) {
  const firstGreeting = sentence.startsWith("你好") ? ["你", "好"] : [];
  const withoutGreeting = firstGreeting.length ? tokens.filter((token, index) => !(index < 2 && ["你", "好"].includes(token))) : tokens;
  const buckets = {
    time: [],
    pronoun: [],
    verb: [],
    object: [],
    question: [],
    other: [],
  };

  withoutGreeting.forEach((token) => {
    const category = terms[token]?.category;
    if (category === "time") buckets.time.push(token);
    else if (category === "pronoun") buckets.pronoun.push(token);
    else if (category === "verb") buckets.verb.push(token);
    else if (["noun", "state", "place", "people", "feeling", "grammar", "intro", "social"].includes(category)) buckets.object.push(token);
    else if (category === "question") buckets.question.push(token);
    else buckets.other.push(token);
  });

  return dedupeAdjacent([
    ...firstGreeting,
    ...buckets.time,
    ...buckets.pronoun,
    ...buckets.verb,
    ...buckets.object,
    ...buckets.question,
    ...buckets.other,
  ]);
}

function dedupeAdjacent(list) {
  return list.filter((item, index) => item && item !== list[index - 1]);
}

function chip(text, extraClass = "") {
  return `<span class="chip ${extraClass}">${text}</span>`;
}

function createVideoCard(token, order) {
  const term = terms[token];
  const article = document.createElement("article");
  article.className = "video-card";
  article.innerHTML = `
    <video controls playsinline preload="metadata" src="${videoUrl(term)}"></video>
    <div>
      <h4>${order}. ${token}</h4>
      <p>${term.description}</p>
      <a href="${sourceUrl(term)}" target="_blank" rel="noreferrer">開啟 TWTSL 查詢</a>
    </div>
  `;
  return article;
}

function handlePracticeFile() {
  const file = refs.practiceFile.files?.[0];
  if (!file) return;
  if (state.uploadedVideoUrl) {
    URL.revokeObjectURL(state.uploadedVideoUrl);
  }
  state.uploadedVideoUrl = URL.createObjectURL(file);
  refs.practicePreview.src = state.uploadedVideoUrl;
  refs.practiceFeedback.innerHTML = `<li>${file.name} 已匯入，可以開始分析。</li>`;
}

function analyzeUpload() {
  const file = refs.practiceFile.files?.[0];
  if (!file) {
    refs.practiceFeedback.innerHTML = "<li>請先選擇一支練習影片。</li>";
    return;
  }

  const duration = Number.isFinite(refs.practicePreview.duration) ? refs.practicePreview.duration : 8;
  const sizeMb = file.size / 1024 / 1024;
  const durationScore = clamp(100 - Math.abs(duration - 8) * 5, 58, 96);
  const clarity = clamp(Math.round(72 + Math.min(sizeMb, 25) * 0.7), 62, 94);
  const rhythm = clamp(Math.round(durationScore), 58, 95);
  const todayLesson = getTodayLesson();
  const completion = clamp(78 + todayLesson.terms.length * 2, 70, 96);
  const expression = clamp(Math.round(70 + Math.random() * 18), 70, 88);
  const total = Math.round((clarity + rhythm + completion + expression) / 4);

  setMetric("clarity", clarity);
  setMetric("rhythm", rhythm);
  setMetric("completion", completion);
  setMetric("expression", expression);
  refs.practiceScore.textContent = total;
  state.progress.lastScore = total;
  state.progress.xp = (state.progress.xp || 0) + 20;
  const lesson = todayLesson;
  const record = state.progress.completed[lesson.id] || {};
  record.uploaded = true;
  record.percent = Math.max(record.percent || 0, 100);
  state.progress.completed[lesson.id] = record;
  state.progress.streak = Math.max(1, state.progress.streak || 0);
  if (state.progress.currentDayIndex < learningPath.length - 1) {
    state.progress.currentDayIndex += 1;
    state.pathIndex = state.progress.currentDayIndex;
    state.selectedTerm = learningPath[state.pathIndex].terms[0];
  }
  saveProgress();

  refs.practiceFeedback.innerHTML = buildFeedback({ clarity, rhythm, completion, expression, duration }).map((item) => `<li>${item}</li>`).join("");
  renderPath();
  renderLesson();
  renderSummary();
  renderProgress();
}

function setMetric(name, value) {
  document.querySelector(`#${name}Meter`).value = value;
  document.querySelector(`#${name}Score`).textContent = value;
}

function buildFeedback(scores) {
  const feedback = [];
  feedback.push(scores.clarity >= 82 ? "畫面清晰度足夠，下一次可更靠近官方影片節奏。" : "畫面可能偏遠或模糊，建議固定手機並讓手部、臉部與上半身完整入鏡。");
  feedback.push(scores.rhythm >= 82 ? "影片長度接近每日任務，節奏穩定。" : "練習影片長度與任務差距較大，建議先用 0.5x 跟做，再錄 6 到 10 秒版本。");
  feedback.push(scores.completion >= 85 ? "今日詞彙完成度良好，可以進入明日主題。" : "請確認今日每個詞彙都至少出現一次。");
  feedback.push(scores.expression >= 82 ? "非手部訊號表現不錯，臉部表情有協助語意。" : "請加強臉部表情與視線方向，尤其是疑問句與禮貌用語。");
  feedback.push("提醒：這是原型評分。正式版需抽取 MediaPipe landmarks、比對 TWTSL 示範序列，並以真實標註資料驗證準確率。");
  return feedback;
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(max, value));
}

function renderProgress() {
  const progress = getTodayProgress();
  const today = getTodayLesson();
  const next = getTomorrowLesson();
  refs.largeProgress.textContent = `${progress}%`;
  refs.todayBar.style.width = `${progress}%`;
  refs.todayStatus.textContent = progress >= 100 ? "今日主題已完成，下一個主題已解鎖；後續主題仍會保持鎖定。" : `目前今日主題是「${today.title.replace(/^第 \d+ 天：/, "")}」。完成觀看、跟做與上傳練習後會解鎖下一課。`;
  refs.tomorrowTitle.textContent = next ? next.title : "所有主題已完成";
  refs.tomorrowGoal.textContent = next ? `預習：${next.goal}` : "可以回到前面主題複習，或擴充更多 TWTSL 詞彙。";
  refs.tomorrowTerms.innerHTML = next ? next.terms.map((term) => chip(term)).join("") : chip("複習");
  refs.xpChip.textContent = `${state.progress.xp || 0} XP`;
  renderSummary();
  refs.reviewList.innerHTML = learningPath
    .map((lesson, index) => {
      const record = state.progress.completed[lesson.id];
      const percent = record?.percent || 0;
      const due = getLessonStatusLabel(getLessonStatus(index));
      return `<div class="review-item"><strong>${lesson.title}</strong><span>${due} · ${percent}%</span></div>`;
    })
    .join("");
}
