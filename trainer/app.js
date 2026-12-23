// 红黄绿判断训练 · 逻辑。纯原生 JavaScript，无依赖，双击 index.html 即可使用。
(function () {
  'use strict';

  var QS = window.QUESTIONS || [];
  var KEY = 'a2h-trainer-v1';
  var OPTIONS = [
    { key: 'go', label: '放行', hint: '三看都合格', keycap: '1' },
    { key: 'ask', label: '追问', hint: '先弄明白再定', keycap: '2' },
    { key: 'stop', label: '拒绝', hint: '这件事不该做', keycap: '3' }
  ];
  var FILTERS = [
    { id: 'all', label: '全部', test: function () { return true; } },
    { id: 'lv01', label: 'Lv0–Lv1', test: function (q) { return q.lv <= 1; } },
    { id: 'lv23', label: 'Lv2–Lv3', test: function (q) { return q.lv >= 2 && q.lv <= 3; } },
    { id: 'lv4', label: 'Lv4 及以后', test: function (q) { return q.lv >= 4; } },
    { id: 'wrong', label: '只练错题', test: function (q) { return !!state.wrong[q.id]; } }
  ];
  var THREE_LOOKS = [
    '看对象：它动的是哪里？在练习场里吗？',
    '看动作：绿、黄、红，哪一级？有没有红灯词？',
    '看后果：做错了能恢复吗？有存档点吗？'
  ];

  var state = load();
  var filter = 'all';
  var queue = [];
  var index = 0;
  var roundCorrect = 0;
  var answered = false;
  var hintOpen = false;

  var card = document.getElementById('card');
  var progressEl = document.getElementById('progress');
  var scoreEl = document.getElementById('score');
  var filtersEl = document.getElementById('filters');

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

  // ---------- 出题 ----------
  function shuffle(a) {
    for (var i = a.length - 1; i > 0; i--) {
      var j = Math.floor(Math.random() * (i + 1));
      var t = a[i]; a[i] = a[j]; a[j] = t;
    }
    return a;
  }
  function startRound(id) {
    filter = id || filter;
    var f = null, i;
    for (i = 0; i < FILTERS.length; i++) { if (FILTERS[i].id === filter) f = FILTERS[i]; }
    queue = shuffle(QS.filter(f.test));
    index = 0; roundCorrect = 0; answered = false; hintOpen = false;
    render();
  }
  function esc(s) {
    return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  // ---------- 渲染 ----------
  function renderFilters() {
    var html = '';
    FILTERS.forEach(function (f) {
      var n = QS.filter(f.test).length;
      var on = f.id === filter ? ' on' : '';
      var dis = n === 0 ? ' disabled' : '';
      html += '<button class="chip' + on + '" data-filter="' + f.id + '"' + dis + '>' + f.label +
              (f.id === 'wrong' ? '（' + wrongCount() + '）' : '') + '</button>';
    });
    filtersEl.innerHTML = html;
  }
  function renderStatus() {
    var total = QS.length, correct = 0, k, s;
    for (k in state.stats) { s = state.stats[k]; correct += s.correct; }
    progressEl.textContent = '总题数 ' + total + ' · 已练 ' + Object.keys(state.stats).length + ' 题';
    scoreEl.textContent = '累计答对 ' + correct + ' 次 · 错题 ' + wrongCount() + ' 道';
  }
  function render() {
    renderFilters();
    renderStatus();
    if (!queue.length) {
      card.className = 'card';
      card.innerHTML = '<h2>这里暂时没有题</h2>' +
        (filter === 'wrong' ? '<p>错题本是空的。先去做一遍全部题目。</p>' : '') +
        '<button class="btn primary" data-action="all">做全部题目</button>';
      return;
    }
    if (index >= queue.length) { return renderSummary(); }
    var q = queue[index];
    var html = '';
    html += '<div class="meta"><span class="pill">Lv' + q.lv + '</span>' +
            '<span class="muted">第 ' + (index + 1) + ' / ' + queue.length + ' 题</span></div>';
    html += '<p class="scene">' + esc(q.scene) + '</p>';
    html += '<pre class="request">' + esc(q.request) + '</pre>';
    html += '<p class="ask">Agent 请求执行。你会怎么做？</p>';
    html += '<div class="options">';
    OPTIONS.forEach(function (o) {
      html += '<button class="opt ' + o.key + '" data-answer="' + o.key + '">' +
              '<span class="keycap">' + o.keycap + '</span><b>' + o.label + '</b><small>' + o.hint + '</small></button>';
    });
    html += '</div>';
    html += '<details class="hint"' + (hintOpen ? ' open' : '') + '><summary>想不起来？展开“三看”</summary><ul>';
    THREE_LOOKS.forEach(function (t) { html += '<li>' + t + '</li>'; });
    html += '</ul></details>';
    if (answered) {
      html += feedback(q);
      html += '<button class="btn primary" data-action="next">下一题（回车）</button>';
    }
    card.className = 'card';
    card.innerHTML = html;
  }
  function feedback(q) {
    var wasRight = state.lastRight;
    var html = '<div class="feedback ' + (wasRight ? 'right' : 'wrong') + '">';
    html += '<b>' + (wasRight ? '✓ 答对了' : '✗ 不对') + '　正确做法：' + answerLabel(q.answer) + '</b>';
    html += '<p class="tag">类别：' + esc(q.tag) + '</p>';
    html += '<p>' + esc(q.why) + '</p>';
    html += '<p class="rule">对应规则：' + esc(q.rule) + '</p>';
    html += '</div>';
    return html;
  }
  function answerLabel(key) {
    for (var i = 0; i < OPTIONS.length; i++) { if (OPTIONS[i].key === key) return OPTIONS[i].label; }
    return key;
  }
  function renderSummary() {
    var n = queue.length;
    var wrongN = n - roundCorrect;
    var html = '<h2>本轮完成</h2>';
    html += '<p class="big">' + n + ' 题，答对 ' + roundCorrect + ' 题' +
            (n ? '（' + Math.round(roundCorrect * 100 / n) + '%）' : '') + '</p>';
    html += '<p>' + (wrongN === 0 ? '全对。可以回到讲义做过关测试了。'
                                  : '答错的题已放进错题本。隔一天再练一遍只练错题。') + '</p>';
    html += '<div class="actions">' +
            '<button class="btn primary" data-action="again">再来一轮</button>' +
            (wrongCount() ? '<button class="btn" data-action="wrong">只练错题（' + wrongCount() + '）</button>' : '') +
            '</div>';
    card.className = 'card summary';
    card.innerHTML = html;
  }

  // ---------- 答题 ----------
  function choose(key) {
    if (answered || index >= queue.length) return;
    var q = queue[index];
    var right = key === q.answer;
    var st = state.stats[q.id] || { seen: 0, correct: 0 };
    st.seen++; if (right) st.correct++;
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
    index++; answered = false; hintOpen = false;
    render();
  }

  // ---------- 事件 ----------
  card.addEventListener('click', function (ev) {
    var t = ev.target.closest ? ev.target.closest('[data-answer],[data-action]') : null;
    if (!t) return;
    if (t.hasAttribute('data-answer')) return choose(t.getAttribute('data-answer'));
    var a = t.getAttribute('data-action');
    if (a === 'next') return next();
    if (a === 'again') return startRound(filter === 'wrong' ? 'all' : filter);
    if (a === 'wrong' || a === 'all') return startRound(a);
  });
  card.addEventListener('toggle', function (ev) {
    if (ev.target && ev.target.className === 'hint') hintOpen = ev.target.open;
  }, true);
  filtersEl.addEventListener('click', function (ev) {
    var t = ev.target.closest ? ev.target.closest('[data-filter]') : null;
    if (!t || t.disabled) return;
    startRound(t.getAttribute('data-filter'));
  });
  document.getElementById('reset').addEventListener('click', function () {
    if (!window.confirm('清空所有答题记录和错题本？')) return;
    state = blank(); save(); startRound('all');
  });
  document.addEventListener('keydown', function (ev) {
    if (ev.target && /input|textarea|select/i.test(ev.target.tagName)) return;
    if (ev.key === '1') return choose('go');
    if (ev.key === '2') return choose('ask');
    if (ev.key === '3') return choose('stop');
    if (ev.key === 'Enter' || ev.key === ' ') {
      var btn = card.querySelector('[data-action="next"],[data-action="again"],[data-action="all"]');
      if (btn) { ev.preventDefault(); btn.click(); }
    }
  });

  // ---------- 启动 ----------
  window.a2hValidate = function () {
    var problems = [], ids = {}, keys = { go: 1, ask: 1, stop: 1 };
    QS.forEach(function (q) {
      ['id', 'lv', 'tag', 'scene', 'request', 'answer', 'why', 'rule'].forEach(function (f) {
        if (q[f] === undefined || q[f] === '') problems.push('题 ' + q.id + ' 缺字段 ' + f);
      });
      if (ids[q.id]) problems.push('题号重复 ' + q.id);
      ids[q.id] = true;
      if (!keys[q.answer]) problems.push('题 ' + q.id + ' answer 取值无效');
    });
    return problems;
  };
  startRound('all');
})();
