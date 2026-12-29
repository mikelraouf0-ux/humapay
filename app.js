(() => {
  'use strict';

  const STORAGE_KEY = 'humapay_data_v1';

  const CURRENCIES = {
    DZD: { code: 'DZD', symbol: 'د.ج', name: 'الدينار الجزائري', chips: [100, 500, 1000, 2000], defaultBudget: 40000 },
    EUR: { code: 'EUR', symbol: '€', name: 'اليورو', chips: [5, 10, 20, 50], defaultBudget: 1000 },
    USD: { code: 'USD', symbol: '$', name: 'الدولار الأمريكي', chips: [5, 10, 20, 50], defaultBudget: 1000 },
    SAR: { code: 'SAR', symbol: 'ر.س', name: 'الريال السعودي', chips: [10, 50, 100, 200], defaultBudget: 3000 },
    MAD: { code: 'MAD', symbol: 'د.م', name: 'الدرهم المغربي', chips: [20, 50, 100, 200], defaultBudget: 4000 },
    TND: { code: 'TND', symbol: 'د.ت', name: 'الدينار التونسي', chips: [10, 20, 50, 100], defaultBudget: 1500 }
  };

  const CATEGORIES = [
    { id: 'food', name: 'طعام', icon: '🍽️', color: '#29B6F6', bg: '#E0F2FE' },
    { id: 'transport', name: 'نقل', icon: '🚗', color: '#0B1528', bg: '#E2E8F0' },
    { id: 'bills', name: 'فواتير', icon: '⚡', color: '#F59E0B', bg: '#FEF3C7' },
    { id: 'shopping', name: 'تسوق', icon: '🛍️', color: '#10B981', bg: '#D1FAE5' },
    { id: 'health', name: 'صحة', icon: '💊', color: '#EF4444', bg: '#FEE2E2' },
    { id: 'entertainment', name: 'ترفيه', icon: '🎮', color: '#0284C7', bg: '#DBEAFE' },
    { id: 'education', name: 'تعليم', icon: '📚', color: '#14B8A6', bg: '#CCFBF1' },
    { id: 'other', name: 'أخرى', icon: '📦', color: '#64748B', bg: '#F1F5F9' }
  ];

  const getTodayStr = () => {
    const now = new Date();
    const y = now.getFullYear();
    const m = String(now.getMonth() + 1).padStart(2, '0');
    const d = String(now.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  };

  const getOffsetDateStr = (daysAgo) => {
    const dt = new Date();
    dt.setDate(dt.getDate() - daysAgo);
    const y = dt.getFullYear();
    const m = String(dt.getMonth() + 1).padStart(2, '0');
    const d = String(dt.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  };

  const createDefaultState = () => ({
    currency: 'DZD',
    monthlyBudget: 40000,
    alertThreshold: 80,
    dismissedAlertKey: null,
    expenses: [
      { id: 'seed-1', amount: 850, category: 'food', note: 'غداء ومشروبات', date: getTodayStr(), createdAt: Date.now() - 3600000 },
      { id: 'seed-2', amount: 400, category: 'transport', note: 'مواصلات يومية', date: getTodayStr(), createdAt: Date.now() - 7200000 },
      { id: 'seed-3', amount: 3200, category: 'bills', note: 'فاتورة الإنترنت', date: getOffsetDateStr(1), createdAt: Date.now() - 86400000 },
      { id: 'seed-4', amount: 2500, category: 'shopping', note: 'مستلزمات منزلية', date: getOffsetDateStr(2), createdAt: Date.now() - 172800000 },
      { id: 'seed-5', amount: 1200, category: 'food', note: 'مشتريات السوبرماركت', date: getOffsetDateStr(4), createdAt: Date.now() - 345600000 }
    ]
  });

  let state = loadState();
  let selectedCategory = 'food';

  function loadState() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) {
        const initial = createDefaultState();
        localStorage.setItem(STORAGE_KEY, JSON.stringify(initial));
        return initial;
      }
      const parsed = JSON.parse(raw);
      return {
        currency: CURRENCIES[parsed.currency] ? parsed.currency : 'DZD',
        monthlyBudget: Number(parsed.monthlyBudget) > 0 ? Number(parsed.monthlyBudget) : 40000,
        alertThreshold: Number(parsed.alertThreshold) >= 50 ? Number(parsed.alertThreshold) : 80,
        dismissedAlertKey: parsed.dismissedAlertKey || null,
        expenses: Array.isArray(parsed.expenses) ? parsed.expenses : []
      };
    } catch {
      return createDefaultState();
    }
  }

  function saveState() {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  }

  function formatMoney(amount, includeSymbol = true) {
    const cur = CURRENCIES[state.currency] || CURRENCIES.DZD;
    const isWhole = Math.abs(amount - Math.round(amount)) < 0.005;
    const formatted = Number(amount).toLocaleString('en-US', {
      minimumFractionDigits: isWhole ? 0 : 2,
      maximumFractionDigits: 2
    });
    return includeSymbol ? `${formatted} ${cur.symbol}` : formatted;
  }

  function getCategory(id) {
    return CATEGORIES.find((c) => c.id === id) || CATEGORIES[CATEGORIES.length - 1];
  }

  function getCurrentMonthPrefix() {
    return getTodayStr().slice(0, 7); // YYYY-MM
  }

  function showToast(msg) {
    const el = document.getElementById('toastNotification');
    el.textContent = msg;
    el.classList.add('show');
    clearTimeout(showToast._timer);
    showToast._timer = setTimeout(() => el.classList.remove('show'), 2600);
  }

  // DOM References
  const quickAmountInput = document.getElementById('quickAmount');
  const quickNoteInput = document.getElementById('quickNote');
  const quickDateInput = document.getElementById('quickDate');
  const quickCategoryGrid = document.getElementById('quickCategoryGrid');
  const filterCategorySelect = document.getElementById('filterCategorySelect');
  const searchExpenseInput = document.getElementById('searchExpenseInput');
  const expenseListEl = document.getElementById('expenseList');
  const emptyExpenseState = document.getElementById('emptyExpenseState');

  function initCategoriesUI() {
    quickCategoryGrid.innerHTML = '';
    filterCategorySelect.innerHTML = '<option value="all">كل الفئات</option>';

    CATEGORIES.forEach((cat) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = `cat-btn${cat.id === selectedCategory ? ' selected' : ''}`;
      btn.dataset.cat = cat.id;
      btn.setAttribute('role', 'radio');
      btn.setAttribute('aria-checked', cat.id === selectedCategory ? 'true' : 'false');
      btn.innerHTML = `<span class="cat-icon">${cat.icon}</span><span>${cat.name}</span>`;
      btn.addEventListener('click', () => {
        selectedCategory = cat.id;
        document.querySelectorAll('.cat-btn').forEach((b) => {
          const active = b.dataset.cat === cat.id;
          b.classList.toggle('selected', active);
          b.setAttribute('aria-checked', active ? 'true' : 'false');
        });
      });
      quickCategoryGrid.appendChild(btn);

      const opt = document.createElement('option');
      opt.value = cat.id;
      opt.textContent = `${cat.icon} ${cat.name}`;
      filterCategorySelect.appendChild(opt);
    });
  }

  function updateCurrencyUI() {
    const cur = CURRENCIES[state.currency] || CURRENCIES.DZD;
    document.getElementById('headerCurrencyCode').textContent = cur.code;
    document.getElementById('quickCurrencySuffix').textContent = cur.symbol;
    document.getElementById('settingsCurrencyLabel').textContent = cur.symbol;
    document.getElementById('currencySelect').value = cur.code;

    const chipsWrap = document.getElementById('quickAmountChips');
    chipsWrap.innerHTML = '';
    cur.chips.forEach((val) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'chip-btn';
      btn.textContent = `+${val.toLocaleString('en-US')}`;
      btn.addEventListener('click', () => {
        const current = parseFloat(quickAmountInput.value) || 0;
        quickAmountInput.value = current + val;
        quickAmountInput.focus();
      });
      chipsWrap.appendChild(btn);
    });
  }

  function computeMetrics() {
    const today = getTodayStr();
    const monthPrefix = getCurrentMonthPrefix();

    let todayTotal = 0;
    let todayCount = 0;
    let monthTotal = 0;
    const categoryTotals = {};

    state.expenses.forEach((exp) => {
      const amt = Number(exp.amount) || 0;
      if (exp.date === today) {
        todayTotal += amt;
        todayCount += 1;
      }
      if (exp.date && exp.date.startsWith(monthPrefix)) {
        monthTotal += amt;
        categoryTotals[exp.category] = (categoryTotals[exp.category] || 0) + amt;
      }
    });

    const remaining = state.monthlyBudget - monthTotal;
    const percent = state.monthlyBudget > 0 ? Math.round((monthTotal / state.monthlyBudget) * 100) : 0;

    return { todayTotal, todayCount, monthTotal, remaining, percent, categoryTotals };
  }

  function renderSummaryAndAlerts() {
    const { todayTotal, todayCount, monthTotal, remaining, percent, categoryTotals } = computeMetrics();

    document.getElementById('todaySpentValue').textContent = formatMoney(todayTotal);
    document.getElementById('todayCountText').textContent =
      todayCount === 0 ? 'لا توجد مصاريف اليوم' : `${todayCount} ${todayCount === 1 ? 'عملية اليوم' : 'عمليات اليوم'}`;

    const remEl = document.getElementById('monthRemainingValue');
    remEl.textContent = formatMoney(remaining);
    remEl.classList.toggle('over-budget', remaining < 0);

    document.getElementById('monthBudgetLabel').textContent = `من ميزانية ${formatMoney(state.monthlyBudget)}`;
    document.getElementById('monthSpentValue').textContent = formatMoney(monthTotal);
    document.getElementById('budgetPercentText').textContent = `${percent}%`;

    const barEl = document.getElementById('budgetProgressBar');
    barEl.style.width = `${Math.min(percent, 100)}%`;
    barEl.classList.remove('warn', 'danger');
    if (percent >= 100) {
      barEl.classList.add('danger');
    } else if (percent >= state.alertThreshold) {
      barEl.classList.add('warn');
    }

    // Smart Alerts
    const alertBanner = document.getElementById('smartAlertBanner');
    const alertTitle = document.getElementById('smartAlertTitle');
    const alertMsg = document.getElementById('smartAlertMsg');
    const alertIcon = document.getElementById('smartAlertIcon');

    let alertKey = null;
    let level = 'info';
    let title = '';
    let message = '';

    if (percent >= 100) {
      alertKey = `over-${getCurrentMonthPrefix()}`;
      level = 'danger';
      alertIcon.textContent = '🚨';
      title = 'تجاوزت حد الميزانية الشهرية!';
      message = `لقد تجاوزت ميزانيتك بمقدار ${formatMoney(Math.abs(remaining))}. يُنصح بمراجعة المصاريف غير الضرورية.`;
    } else if (percent >= state.alertThreshold) {
      alertKey = `warn-${state.alertThreshold}-${getCurrentMonthPrefix()}`;
      level = 'warning';
      alertIcon.textContent = '⚠️';
      title = `تنبيه ذكي: استهلكت ${percent}% من الميزانية`;
      message = `تبقى لك ${formatMoney(remaining)} حتى نهاية الشهر. حاول تقليص المصاريف اليومية للحفاظ على هدفك.`;
    } else if (monthTotal > 0) {
      const topEntry = Object.entries(categoryTotals).sort((a, b) => b[1] - a[1])[0];
      if (topEntry && topEntry[1] / monthTotal >= 0.45) {
        const topCat = getCategory(topEntry[0]);
        const share = Math.round((topEntry[1] / monthTotal) * 100);
        alertKey = `top-${topCat.id}-${share}`;
        level = 'info';
        alertIcon.textContent = '💡';
        title = `ملاحظة ذكية: أعلى إنفاق في "${topCat.name}"`;
        message = `تستحوذ فئة ${topCat.name} على ${share}% من إجمالي مصاريفك هذا الشهر (${formatMoney(topEntry[1])}).`;
      }
    }

    if (alertKey && state.dismissedAlertKey !== alertKey) {
      alertBanner.className = `smart-alert level-${level}`;
      alertTitle.textContent = title;
      alertMsg.textContent = message;
      alertBanner.dataset.alertKey = alertKey;
      alertBanner.classList.remove('hidden');
    } else {
      alertBanner.classList.add('hidden');
    }
  }

  function renderExpenses() {
    const filterCat = filterCategorySelect.value;
    const query = searchExpenseInput.value.trim().toLowerCase();

    const filtered = state.expenses
      .filter((exp) => {
        if (filterCat !== 'all' && exp.category !== filterCat) return false;
        if (query) {
          const catName = getCategory(exp.category).name.toLowerCase();
          const note = (exp.note || '').toLowerCase();
          if (!catName.includes(query) && !note.includes(query) && !String(exp.amount).includes(query)) {
            return false;
          }
        }
        return true;
      })
      .sort((a, b) => (b.date.localeCompare(a.date) || (b.createdAt || 0) - (a.createdAt || 0)));

    expenseListEl.innerHTML = '';

    if (filtered.length === 0) {
      emptyExpenseState.classList.remove('hidden');
      return;
    }

    emptyExpenseState.classList.add('hidden');
    const today = getTodayStr();
    const yesterday = getOffsetDateStr(1);

    filtered.forEach((exp) => {
      const cat = getCategory(exp.category);
      const li = document.createElement('li');
      li.className = 'expense-item';

      let dateLabel = exp.date;
      if (exp.date === today) dateLabel = 'اليوم';
      else if (exp.date === yesterday) dateLabel = 'أمس';

      const titleText = exp.note ? exp.note : cat.name;

      li.innerHTML = `
        <div class="expense-left">
          <div class="expense-cat-badge" style="background:${cat.bg};">${cat.icon}</div>
          <div class="expense-info">
            <span class="expense-title"></span>
            <span class="expense-meta">${cat.name} • ${dateLabel}</span>
          </div>
        </div>
        <div class="expense-right">
          <span class="expense-amount">${formatMoney(exp.amount)}</span>
          <button type="button" class="delete-btn" aria-label="حذف المصروف" title="حذف">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
          </button>
        </div>
      `;

      li.querySelector('.expense-title').textContent = titleText;
      li.querySelector('.delete-btn').addEventListener('click', () => {
        state.expenses = state.expenses.filter((item) => item.id !== exp.id);
        saveState();
        refreshAll();
        showToast('تم حذف المصروف');
      });

      expenseListEl.appendChild(li);
    });
  }

  function renderAnalytics() {
    const { monthTotal, categoryTotals } = computeMetrics();
    document.getElementById('analyticsTotalBadge').textContent = formatMoney(monthTotal);

    const entries = Object.entries(categoryTotals).sort((a, b) => b[1] - a[1]);
    const donutContainer = document.getElementById('donutChartContainer');
    const legendList = document.getElementById('donutLegendList');
    const topInsight = document.getElementById('topCategoryInsight');

    if (entries.length === 0 || monthTotal === 0) {
      topInsight.textContent = 'لا توجد مصاريف هذا الشهر بعد';
      donutContainer.innerHTML = `<svg viewBox="0 0 160 160" width="180" height="180"><circle cx="80" cy="80" r="56" fill="none" stroke="#E2E8F0" stroke-width="22"/><text x="80" y="85" text-anchor="middle" fill="#64748B" font-size="13" font-family="Cairo, sans-serif">لا توجد بيانات</text></svg>`;
      legendList.innerHTML = '<li style="text-align:center;color:#64748B;font-size:0.85rem;">أضف مصروفاً لعرض التوزيع البياني</li>';
    } else {
      const topCat = getCategory(entries[0][0]);
      const topPct = Math.round((entries[0][1] / monthTotal) * 100);
      topInsight.textContent = `الأكثر إنفاقاً: ${topCat.icon} ${topCat.name} (${topPct}%)`;

      const radius = 56;
      const circumference = 2 * Math.PI * radius;
      let cumulativeOffset = 0;

      const segments = entries.map(([catId, val]) => {
        const cat = getCategory(catId);
        const fraction = val / monthTotal;
        const dashLength = fraction * circumference;
        const seg = `<circle cx="80" cy="80" r="${radius}" fill="none" stroke="${cat.color}" stroke-width="22" stroke-dasharray="${dashLength} ${circumference - dashLength}" stroke-dashoffset="${-cumulativeOffset}" transform="rotate(-90 80 80)" />`;
        cumulativeOffset += dashLength;
        return seg;
      });

      donutContainer.innerHTML = `
        <svg viewBox="0 0 160 160" width="185" height="185" aria-label="رسم بياني دائري لتوزيع المصاريف">
          ${segments.join('')}
          <text x="80" y="74" text-anchor="middle" fill="#64748B" font-size="11" font-family="Cairo, sans-serif">إجمالي الشهر</text>
          <text x="80" y="94" text-anchor="middle" fill="#0B1528" font-size="13" font-weight="800" font-family="Cairo, sans-serif">${formatMoney(monthTotal, false)}</text>
        </svg>
      `;

      legendList.innerHTML = '';
      entries.forEach(([catId, val]) => {
        const cat = getCategory(catId);
        const pct = Math.round((val / monthTotal) * 100);
        const li = document.createElement('li');
        li.className = 'legend-item';
        li.innerHTML = `
          <div class="legend-top">
            <span class="legend-label">
              <span class="legend-dot" style="background:${cat.color};"></span>
              <span>${cat.icon} ${cat.name}</span>
            </span>
            <span><strong>${formatMoney(val)}</strong> (${pct}%)</span>
          </div>
          <div class="legend-bar-track">
            <div class="legend-bar-fill" style="width:${pct}%;background:${cat.color};"></div>
          </div>
        `;
        legendList.appendChild(li);
      });
    }

    // 7-Day Bar Chart
    const days = [];
    const dayNames = ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    for (let i = 6; i >= 0; i -= 1) {
      const dateStr = getOffsetDateStr(i);
      const dt = new Date(`${dateStr}T00:00:00`);
      const label = i === 0 ? 'اليوم' : dayNames[dt.getDay()];
      const total = state.expenses
        .filter((e) => e.date === dateStr)
        .reduce((acc, e) => acc + (Number(e.amount) || 0), 0);
      days.push({ dateStr, label, total });
    }

    const maxVal = Math.max(...days.map((d) => d.total), 1);
    const avgVal = days.reduce((s, d) => s + d.total, 0) / 7;
    document.getElementById('dailyAvgBadge').textContent = `المتوسط: ${formatMoney(avgVal)}`;

    const svgW = 460;
    const svgH = 165;
    const barW = 34;
    const gap = 26;
    const startX = 28;
    const chartBottom = 132;
    const maxBarH = 92;

    const barsSvg = days
      .map((d, idx) => {
        const x = startX + idx * (barW + gap);
        const h = d.total > 0 ? Math.max((d.total / maxVal) * maxBarH, 8) : 4;
        const y = chartBottom - h;
        const fill = idx === 6 ? '#29B6F6' : '#0B1528';
        const valText = d.total > 0 ? formatMoney(d.total, false) : '';
        return `
          <g>
            <text x="${x + barW / 2}" y="${y - 6}" text-anchor="middle" fill="#475569" font-size="10" font-weight="700" font-family="Cairo, sans-serif">${valText}</text>
            <rect x="${x}" y="${y}" width="${barW}" height="${h}" rx="7" fill="${fill}" opacity="${d.total > 0 ? 1 : 0.18}" />
            <text x="${x + barW / 2}" y="152" text-anchor="middle" fill="#64748B" font-size="11" font-weight="600" font-family="Cairo, sans-serif">${d.label}</text>
          </g>
        `;
      })
      .join('');

    document.getElementById('weeklyBarChartContainer').innerHTML = `
      <svg viewBox="0 0 ${svgW} ${svgH}" width="100%" height="165" aria-label="رسم بياني للإنفاق اليومي">
        <line x1="12" y1="${chartBottom}" x2="${svgW - 12}" y2="${chartBottom}" stroke="#E2E8F0" stroke-width="1" />
        ${barsSvg}
      </svg>
    `;
  }

  function syncSettingsInputs() {
    document.getElementById('monthlyBudgetInput').value = state.monthlyBudget;
    document.getElementById('alertThresholdInput').value = state.alertThreshold;
    document.getElementById('alertThresholdValue').textContent = `${state.alertThreshold}%`;
    document.getElementById('currencySelect').value = state.currency;
  }

  function refreshAll() {
    updateCurrencyUI();
    renderSummaryAndAlerts();
    renderExpenses();
    renderAnalytics();
    syncSettingsInputs();
  }

  // Event Listeners
  document.getElementById('quickExpenseForm').addEventListener('submit', (e) => {
    e.preventDefault();
    const amount = parseFloat(quickAmountInput.value);
    if (!amount || amount <= 0) {
      showToast('الرجاء إدخال مبلغ صحيح');
      return;
    }

    const newExpense = {
      id: `exp-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
      amount,
      category: selectedCategory,
      note: quickNoteInput.value.trim(),
      date: quickDateInput.value || getTodayStr(),
      createdAt: Date.now()
    };

    state.expenses.unshift(newExpense);
    state.dismissedAlertKey = null;
    saveState();

    quickAmountInput.value = '';
    quickNoteInput.value = '';
    quickDateInput.value = getTodayStr();
    refreshAll();
    showToast(`تم تسجيل ${formatMoney(amount)} بنجاح`);
  });

  document.getElementById('dismissAlertBtn').addEventListener('click', () => {
    const banner = document.getElementById('smartAlertBanner');
    state.dismissedAlertKey = banner.dataset.alertKey || null;
    saveState();
    banner.classList.add('hidden');
  });

  filterCategorySelect.addEventListener('change', renderExpenses);
  searchExpenseInput.addEventListener('input', renderExpenses);

  // Navigation Tabs
  document.querySelectorAll('.nav-item').forEach((btn) => {
    btn.addEventListener('click', () => {
      const targetId = btn.dataset.view;
      document.querySelectorAll('.nav-item').forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');

      document.querySelectorAll('.view-section').forEach((sec) => {
        sec.classList.toggle('active', sec.id === targetId);
      });

      if (targetId === 'view-analytics') {
        renderAnalytics();
      }
    });
  });

  // Header Currency Quick Switch -> jump to settings currency
  document.getElementById('headerCurrencyBtn').addEventListener('click', () => {
    document.getElementById('tab-settings').click();
    document.getElementById('currencySelect').focus();
  });

  // Settings Form
  document.getElementById('alertThresholdInput').addEventListener('input', (e) => {
    document.getElementById('alertThresholdValue').textContent = `${e.target.value}%`;
  });

  document.getElementById('budgetSettingsForm').addEventListener('submit', (e) => {
    e.preventDefault();
    const budget = parseFloat(document.getElementById('monthlyBudgetInput').value);
    const threshold = parseInt(document.getElementById('alertThresholdInput').value, 10);
    const newCurrency = document.getElementById('currencySelect').value;

    if (!budget || budget <= 0) {
      showToast('الرجاء إدخال ميزانية شهرية صحيحة');
      return;
    }

    state.monthlyBudget = budget;
    state.alertThreshold = threshold;
    state.currency = CURRENCIES[newCurrency] ? newCurrency : 'DZD';
    state.dismissedAlertKey = null;
    saveState();
    refreshAll();
    showToast('تم حفظ إعدادات الميزانية والعملة');
  });

  // Export JSON
  document.getElementById('exportJsonBtn').addEventListener('click', () => {
    const blob = new Blob([JSON.stringify(state, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `humapay-backup-${getTodayStr()}.json`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('تم تصدير النسخة الاحتياطية');
  });

  // Export CSV
  document.getElementById('exportCsvBtn').addEventListener('click', () => {
    const header = ['التاريخ', 'الفئة', 'المبلغ', 'العملة', 'ملاحظة'];
    const rows = state.expenses.map((e) => [
      e.date,
      getCategory(e.category).name,
      e.amount,
      state.currency,
      `"${(e.note || '').replace(/"/g, '""')}"`
    ]);
    const csv = '\uFEFF' + [header.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `humapay-expenses-${getTodayStr()}.csv`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('تم تصدير ملف CSV');
  });

  // Import JSON
  document.getElementById('importJsonInput').addEventListener('change', (e) => {
    const file = e.target.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      try {
        const parsed = JSON.parse(reader.result);
        if (!Array.isArray(parsed.expenses)) throw new Error('Invalid');
        state = {
          currency: CURRENCIES[parsed.currency] ? parsed.currency : state.currency,
          monthlyBudget: Number(parsed.monthlyBudget) > 0 ? Number(parsed.monthlyBudget) : state.monthlyBudget,
          alertThreshold: Number(parsed.alertThreshold) >= 50 ? Number(parsed.alertThreshold) : 80,
          dismissedAlertKey: null,
          expenses: parsed.expenses
        };
        saveState();
        refreshAll();
        showToast('تم استيراد البيانات بنجاح');
      } catch {
        showToast('ملف النسخة الاحتياطية غير صالح');
      }
      e.target.value = '';
    };
    reader.readAsText(file);
  });

  // Clear All Data
  document.getElementById('clearAllDataBtn').addEventListener('click', () => {
    if (!confirm('هل أنت متأكد من مسح جميع المصاريف المسجلة؟ لا يمكن التراجع عن هذا الإجراء.')) {
      return;
    }
    state.expenses = [];
    state.dismissedAlertKey = null;
    saveState();
    refreshAll();
    showToast('تم مسح جميع المصاريف');
  });

  // Network / Offline indicator
  function updateOnlineStatus() {
    const badge = document.getElementById('offlineStatusBadge');
    const text = document.getElementById('offlineStatusText');
    if (navigator.onLine) {
      badge.classList.remove('is-offline');
      text.textContent = 'محفوظ محلياً • Offline جاهز';
    } else {
      badge.classList.add('is-offline');
      text.textContent = 'وضع بدون إنترنت (Offline)';
    }
  }

  window.addEventListener('online', updateOnlineStatus);
  window.addEventListener('offline', updateOnlineStatus);

  // Register Service Worker
  if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      navigator.serviceWorker.register('./sw.js').catch(() => {});
    });
  }

  // Initialize
  quickDateInput.value = getTodayStr();
  initCategoriesUI();
  updateOnlineStatus();
  refreshAll();
})();
