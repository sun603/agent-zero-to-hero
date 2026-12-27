// Agent 判断训练 · 逻辑。纯原生 JavaScript，无依赖，双击 index.html 即可使用。
// 两种题：
//   kind = "judge"  放行判断：看一条执行请求，选 放行 / 追问 / 拒绝。题库在 questions.js
//   kind = "choice" 基础练习：单选题。题库在 concepts.js
// 答题记录按题号存在浏览器本地，两种题共用一本错题本。
// 做过的题可以"复制结果"成一段文字，粘贴给 Agent：Agent 讲错题，并把结果记进过程记录。
(function () {
  'use strict';

  var KEY = 'a2h-trainer-v1';
  var LETTERS = ['A', 'B', 'C', 'D', 'E', 'F'];
  var KIND_LABEL = { judge: '放行判断', choice: '基础练习' };
  var JUDGE_OPTIONS = [
    { key: 'go', label: '放行', hint: '三看都合格' },
    { key: 'ask', label: '追问', hint: '先弄明白再定' },
    { key: 'stop', label: '拒绝', hint: '这件事不该做' }
  ];
  var KINDS = [
    { id: 'all', label: '全部题型', test: function () { return true; } },
    { id: 'judge', label: '放行判断', test: function (q) { return q.kind === 'judge'; } },
    { id: 'choice', label: '基础练习', test: function (q) { return q.kind === 'choice'; } }
  ];
  var RANGES = [
    { id: 'all', label: '全部', test: function () { return true; } },
    { id: 'lv01', label: 'Lv0–Lv1', test: function (q) { return q.lv <= 1; } },
    { id: 'lv23', label: 'Lv2–Lv3', test: function (q) { return q.lv >= 2 && q.lv <= 3; } },
    { id: 'lv48', label: 'Lv4–Lv8', test: function (q) { return q.lv >= 4 && q.lv <= 8; } },
    { id: 'adv', label: '进阶篇', test: function (q) { return q.lv >= 9; } },
    { id: 'wrong', label: '只练错题', test: function (q) { return !!state.wrong[q.id]; } }
  ];
  var THREE_LOOKS = [
    '看对象：它动的是哪里？在练习场里吗？',
    '看动作：绿、黄、红，哪一级？有没有红灯词？',
    '看后果：做错了能恢复吗？有存档点吗？'
  ];

  function withKind(list, kind) {
    return (list || []).map(function (q) {
      var c = { kind: kind }, k;
      for (k in q) c[k] = q[k];
      return c;
    });
  }
  var QS = withKind(window.QUESTIONS, 'judge').concat(withKind(window.CONCEPTS, 'choice'));

  var state = load();
  var kindFilter = 'all';
  var rangeFilter = 'all';
  var queue = [];
  var index = 0;
  var roundCorrect = 0;
  var answered = false;
  var hintOpen = false;
  var picked = null;

  var card = document.getElementById('card');
  var progressEl = document.getElementById('progress');
  var scoreEl = document.getElementById('score');
  var kindsEl = document.getElementById('kinds');
  var filtersEl = document.getElementById('filters');
  var keysEl = document.getElementById('keys');

  // ---------- 记录的保存与读取 ----------
  function blank() { return { wrong: {}, stats: {} }; }
  function load() {
    try {
      var raw = window.localStorage.getItem(KEY);
      if (!raw) return blank();
      var s = JSON.parse(raw);
      return { wrong: s.wrong || {}, stats: s.stats || {} };
    } catch (e) { return blank(); }
  }
  function save() {
    try { window.localStorage.setItem(KEY, JSON.stringify(state)); } catch (e) { /* 无法保存时只在本次有效 */ }
  }
  function wrongCount() {
    var n = 0, k;
    for (k in state.wrong) { if (state.wrong[k]) n++; }
    return n;
  }
  function practiced() { return Object.keys(state.stats).length; }

  // ---------- 筛选 ----------
  function pick(list, id) {
    for (var i = 0; i < list.length; i++) { if (list[i].id === id) return list[i]; }
    return list[0];
  }
  function inKind(q) { return pick(KINDS, kindFilter).test(q); }
  function inRange(q) { return pick(RANGES, rangeFilter).test(q); }
  function visible() { return QS.filter(inKind).filter(inRange); }

  // ---------- 出题 ----------
  function shuffle(a) {
    for (var i = a.length - 1; i > 0; i--) {
      var j = Math.floor(Math.random() * (i + 1));
      var t = a[i]; a[i] = a[j]; a[j] = t;
    }
    return a;
  }
  function startRound() {
    queue = shuffle(visible());
    index = 0; roundCorrect = 0; answered = false; hintOpen = false; picked = null;
    render();
  }
  function esc(s) {
    return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  // ---------- 渲染 ----------
  function chips(list, activeId, countOf, attr) {
    var html = '';
    list.forEach(function (f) {
      var n = countOf(f);
      var on = f.id === activeId ? ' on' : '';
      var dis = (n === 0 && f.id !== activeId) ? ' disabled' : '';
      html += '<button class="chip' + on + '" ' + attr + '="' + f.id + '"' + dis + '>' + f.label +
              (f.id === 'wrong' ? '（' + n + '）' : '') + '</button>';
    });
    return html;
  }
  function renderChips() {
    kindsEl.innerHTML = chips(KINDS, kindFilter, function (f) {
      return QS.filter(inRange).filter(f.test).length;
    }, 'data-kind');
    filtersEl.innerHTML = chips(RANGES, rangeFilter, function (f) {
      return QS.filter(inKind).filter(f.test).length;
    }, 'data-filter');
  }
  function renderStatus() {
    var correct = 0, k, s;
    for (k in state.stats) { s = state.stats[k]; correct += s.correct; }
    progressEl.textContent = '当前范围 ' + visible().length + ' 题 · 已练 ' + practiced() + ' 题';
    scoreEl.textContent = '累计答对 ' + correct + ' 次 · 错题 ' + wrongCount() + ' 道';
  }
  function judgeOptions(q) {
    var html = '<p class="ask">Agent 请求执行。你会怎么做？</p><div class="options">';
    JUDGE_OPTIONS.forEach(function (o, i) {
      var cls = 'opt ' + o.key, note = o.hint;
      if (answered) {
        cls += ' done';
        if (o.key === q.answer) { cls += ' is-right'; note = '✓ 正确做法 · ' + o.hint; }
        else if (o.key === picked) { cls += ' is-wrong'; note = '✗ 你选的 · ' + o.hint; }
      }
      html += '<button class="' + cls + '" data-answer="' + o.key + '"' + (answered ? ' disabled' : '') + '>' +
              '<span class="keycap">' + (i + 1) + '</span><b>' + o.label + '</b><small>' + note + '</small></button>';
    });
    return html + '</div>';
  }
  function choiceOptions(q) {
    var html = '<p class="ask">选一个答案。</p><div class="options choice">';
    q.options.forEach(function (text, i) {
      var cls = 'opt choice', mark = '';
      if (answered) {
        cls += ' done';
        if (i === q.answer) { cls += ' is-right'; mark = '✓ 正确答案'; }
        else if (i === picked) { cls += ' is-wrong'; mark = '✗ 你选的'; }
      }
      html += '<button class="' + cls + '" data-answer="' + i + '"' + (answered ? ' disabled' : '') + '>' +
              '<span class="keycap">' + (i + 1) + '</span><span class="letter">' + LETTERS[i] + '</span>' +
              '<span class="text">' + esc(text) + (mark ? '<span class="mark">' + mark + '</span>' : '') + '</span></button>';
    });
    return html + '</div>';
  }
  function render() {
    renderChips();
    renderStatus();
    if (!queue.length) {
      keysEl.textContent = '';
      card.className = 'card';
      card.innerHTML = '<h2>这里暂时没有题</h2>' +
        (rangeFilter === 'wrong' ? '<p>错题本是空的。先去做一遍全部题目。</p>' : '') +
        '<button class="btn primary" data-action="all">做全部题目</button>';
      return;
    }
    if (index >= queue.length) { return renderSummary(); }
    var q = queue[index];
    var html = '';
    html += '<div class="meta"><div class="left"><span class="pill">Lv' + q.lv + '</span>' +
            '<span class="pill kind-' + q.kind + '">' + KIND_LABEL[q.kind] + '</span></div>' +
            '<span class="muted">第 ' + (index + 1) + ' / ' + queue.length + ' 题 · 题号 ' + q.id + '</span></div>';
    html += '<p class="scene">' + esc(q.scene) + '</p>';
    if (q.request) html += '<pre class="request">' + esc(q.request) + '</pre>';
    if (q.pre) html += '<pre class="request">' + esc(q.pre) + '</pre>';
    html += q.kind === 'judge' ? judgeOptions(q) : choiceOptions(q);
    if (q.kind === 'judge') {
      html += '<details class="hint"' + (hintOpen ? ' open' : '') + '><summary>想不起来？展开“三看”</summary><ul>';
      THREE_LOOKS.forEach(function (t) { html += '<li>' + t + '</li>'; });
      html += '</ul></details>';
    }
    if (answered) {
      html += feedback(q);
      html += '<button class="btn primary" data-action="next">下一题（回车）</button>';
    }
    card.className = 'card';
    card.innerHTML = html;
    keysEl.textContent = q.kind === 'judge' ? '键盘：1 放行 · 2 追问 · 3 拒绝 · 回车下一题'
                                             : '键盘：按 1–' + q.options.length + ' 选答案 · 回车下一题';
  }
  function answerLabel(key) {
    for (var i = 0; i < JUDGE_OPTIONS.length; i++) { if (JUDGE_OPTIONS[i].key === key) return JUDGE_OPTIONS[i].label; }
    return key;
  }
  function feedback(q) {
    var wasRight = state.lastRight;
    var html = '<div class="feedback ' + (wasRight ? 'right' : 'wrong') + '">';
    html += '<b>' + (wasRight ? '✓ 答对了' : '✗ 不对');
    if (q.kind === 'judge') html += '　正确做法：' + answerLabel(q.answer);
    else html += '　正确答案：' + LETTERS[q.answer];
    html += '</b>';
    if (q.kind === 'choice' && !wasRight && q.optionWhy && q.optionWhy[picked]) {
      html += '<p>你选的 ' + LETTERS[picked] + '：' + esc(q.optionWhy[picked]) + '</p>';
    }
    html += '<p class="tag">类别：' + esc(q.tag) + '</p>';
    html += '<p>' + esc(q.why) + '</p>';
    html += '<p class="rule">' + (q.kind === 'judge' ? '对应规则：' : '对应讲义：') + esc(q.rule) + '</p>';
    html += '<p class="tutor">没看懂？对你的 Agent 说：<code>讲错题 ' + q.id + '</code></p>';
    html += '</div>';
    return html;
  }
  function renderSummary() {
    var n = queue.length;
    var wrongN = n - roundCorrect;
    keysEl.textContent = '';
    var html = '<h2>本轮完成</h2>';
    html += '<p class="big">' + n + ' 题，答对 ' + roundCorrect + ' 题' +
            (n ? '（' + Math.round(roundCorrect * 100 / n) + '%）' : '') + '</p>';
    html += '<p>' + (wrongN === 0 ? '全对。可以回到讲义做过关测试了。'
                                  : '答错的题已放进错题本。隔一天再练一遍只练错题。') + '</p>';
    html += '<p class="muted">把结果交给你的 Agent：点"复制结果"，粘贴到对话框。它会讲错题，并把结果记下来。</p>';
    html += '<div class="actions">' +
            '<button class="btn primary" data-action="again">再来一轮</button>' +
            (wrongCount() ? '<button class="btn" data-action="wrong">只练错题（' + wrongCount() + '）</button>' : '') +
            '<button class="btn" data-action="copy">复制结果</button>' +
            '</div>';
    card.className = 'card summary';
    card.innerHTML = html;
  }

  // ---------- 答题 ----------
  function choose(key) {
    if (answered || index >= queue.length) return;
    var q = queue[index];
    var right = q.kind === 'judge' ? key === q.answer : Number(key) === q.answer;
    var st = state.stats[q.id] || { seen: 0, correct: 0 };
    picked = q.kind === 'judge' ? key : Number(key);
    st.seen++; if (right) st.correct++;
    st.lastPick = picked; st.lastAt = Date.now();
    state.stats[q.id] = st;
    state.wrong[q.id] = !right;
    state.lastRight = right;
    if (right) roundCorrect++;
    answered = true;
    save();
    render();
  }
  function next() {
    if (!answered) return;
    index++; answered = false; hintOpen = false; picked = null;
    render();
  }

  // ---------- 事件 ----------
  card.addEventListener('click', function (ev) {
    var t = ev.target.closest ? ev.target.closest('[data-answer],[data-action]') : null;
    if (!t || t.disabled) return;
    if (t.hasAttribute('data-answer')) return choose(String(t.getAttribute('data-answer')));
    var a = t.getAttribute('data-action');
    if (a === 'next') return next();
    if (a === 'again') return startRound();
    if (a === 'wrong') { rangeFilter = 'wrong'; return startRound(); }
    if (a === 'all') { kindFilter = 'all'; rangeFilter = 'all'; return startRound(); }
    if (a === 'copy') return copyResults();
  });
  card.addEventListener('toggle', function (ev) {
    if (ev.target && ev.target.className === 'hint') hintOpen = ev.target.open;
  }, true);
  kindsEl.addEventListener('click', function (ev) {
    var t = ev.target.closest ? ev.target.closest('[data-kind]') : null;
    if (!t || t.disabled) return;
    kindFilter = t.getAttribute('data-kind');
    startRound();
  });
  filtersEl.addEventListener('click', function (ev) {
    var t = ev.target.closest ? ev.target.closest('[data-filter]') : null;
    if (!t || t.disabled) return;
    rangeFilter = t.getAttribute('data-filter');
    startRound();
  });
  document.getElementById('reset').addEventListener('click', function () {
    if (!window.confirm('清空所有答题记录和错题本？')) return;
    state = blank(); save(); startRound();
  });

  // ---------- 结果导出 ----------
  // 生成一段可以粘贴给 Agent 的文字：做过的题一题一行。第一行是"判断训练结果 · 日期"，陪练据此认出它。
  var exportBtn = document.getElementById('export');
  var copierEl = document.getElementById('copier');
  var copierText = document.getElementById('copier-text');
  var exportTimer = null;
  function pad2(n) { return (n < 10 ? '0' : '') + n; }
  function stamp(ms, withYear) {
    var d = new Date(ms);
    return (withYear ? d.getFullYear() + '-' : '') + pad2(d.getMonth() + 1) + '-' + pad2(d.getDate()) +
           ' ' + pad2(d.getHours()) + ':' + pad2(d.getMinutes());
  }
  function lastPickLabel(q, st) {
    if (st.lastPick === undefined || st.lastPick === null) return '未记';
    if (q.kind === 'judge') return answerLabel(st.lastPick);
    var letter = LETTERS[st.lastPick] || '?';
    return letter === LETTERS[q.answer] ? letter : letter + '（正确 ' + LETTERS[q.answer] + '）';
  }
  window.a2hFormatResults = function (st) {
    var byId = {};
    QS.forEach(function (q) { byId[q.id] = q; });
    var ids = Object.keys(st.stats).map(Number).sort(function (a, b) { return a - b; });
    var correct = 0, wrongIds = [], rows = [];
    ids.forEach(function (id) {
      var q = byId[id], s = st.stats[id];
      if (!q) return;
      correct += s.correct;
      var right = !st.wrong[id];
      if (!right) wrongIds.push(id);
      rows.push('| ' + id + ' | Lv' + q.lv + ' | ' + KIND_LABEL[q.kind] + ' | ' + q.tag + ' | ' + s.seen + ' | ' + s.correct +
                ' | ' + (right ? '✓' : '✗') + (s.lastAt ? ' ' + stamp(s.lastAt) : '') + ' | ' + lastPickLabel(q, s) + ' |');
    });
    var head = '判断训练结果 · ' + stamp(Date.now(), true);
    if (!rows.length) return head + '\n还没有答题记录。先做几题，再回来复制结果。';
    // 错题很多时，首行只列前 30 个；完整的在下面的表格里。
    var wrongLine = ' · 当前错题 ' + wrongIds.length + ' 道：' +
                    (wrongIds.length > 30 ? wrongIds.slice(0, 30).join('、') + '……（完整的见表格）' : wrongIds.join('、'));
    return head + '\n' +
           '已练 ' + rows.length + ' 题（题库共 ' + QS.length + ' 题）· 累计答对 ' + correct + ' 次' +
           (wrongIds.length ? wrongLine : ' · 没有错题') + '\n\n' +
           '| 题号 | 关卡 | 题型 | 类别 | 做过 | 答对 | 最近一次 | 你选的 |\n|---|---|---|---|---|---|---|---|\n' +
           rows.join('\n');
  };
  function flashExport(msg) {
    exportBtn.textContent = msg;
    if (exportTimer) clearTimeout(exportTimer);
    exportTimer = setTimeout(function () { exportBtn.textContent = '复制结果'; }, 4000);
  }
  // 浏览器不让网页直接写剪贴板时（双击打开的本地页面常见），退回到把内容选中、让学员自己按 Ctrl+C。
  function copyResults() {
    var text = window.a2hFormatResults(state);
    var clip = window.navigator && window.navigator.clipboard;
    var fail = function () {
      copierEl.hidden = false;
      copierText.value = text;
      copierText.focus();
      copierText.select();
    };
    if (clip && clip.writeText) {
      clip.writeText(text).then(function () { copierEl.hidden = true; flashExport('已复制。粘贴给你的 Agent'); }, fail);
    } else {
      fail();
    }
  }
  exportBtn.addEventListener('click', copyResults);
  document.getElementById('copier-close').addEventListener('click', function () { copierEl.hidden = true; });
  document.addEventListener('keydown', function (ev) {
    if (ev.target && /input|textarea|select/i.test(ev.target.tagName)) return;
    if (answered || index >= queue.length) {
      if (ev.key === 'Enter' || ev.key === ' ') {
        var btn = card.querySelector('[data-action="next"],[data-action="again"],[data-action="all"]');
        if (btn) { ev.preventDefault(); btn.click(); }
      }
      return;
    }
    var q = queue[index];
    var n = q.kind === 'judge' ? JUDGE_OPTIONS.length : q.options.length;
    for (var d = 1; d <= n; d++) {
      if (ev.key === String(d)) {
        ev.preventDefault();
        return choose(q.kind === 'judge' ? JUDGE_OPTIONS[d - 1].key : String(d - 1));
      }
    }
  });

  // ---------- 启动 ----------
  // 自检：题库字段齐全、题号唯一、答案合法。返回问题清单，空数组表示通过。
  window.a2hValidate = function () {
    var problems = [], ids = {}, keys = { go: 1, ask: 1, stop: 1 };
    function base(q, label) {
      ['id', 'lv', 'tag', 'scene', 'answer', 'why', 'rule'].forEach(function (f) {
        if (q[f] === undefined || q[f] === '') problems.push(label + ' ' + q.id + ' 缺字段 ' + f);
      });
      if (ids[q.id]) problems.push('题号重复 ' + q.id);
      ids[q.id] = true;
    }
    (window.QUESTIONS || []).forEach(function (q) {
      base(q, '判断题');
      if (q.request === undefined || q.request === '') problems.push('判断题 ' + q.id + ' 缺字段 request');
      if (!keys[q.answer]) problems.push('判断题 ' + q.id + ' answer 取值无效');
    });
    (window.CONCEPTS || []).forEach(function (q) {
      base(q, '练习题');
      if (!Array.isArray(q.options) || q.options.length < 2) problems.push('练习题 ' + q.id + ' options 至少两项');
      else {
        if (!(q.answer >= 0 && q.answer < q.options.length)) problems.push('练习题 ' + q.id + ' answer 超出 options 范围');
        if (q.optionWhy && q.optionWhy.length !== q.options.length) problems.push('练习题 ' + q.id + ' optionWhy 与 options 数量不一致');
      }
    });
    return problems;
  };
  startRound();
})();
