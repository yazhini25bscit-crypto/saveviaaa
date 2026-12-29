import { BOOKMARK_STATUSES, CATEGORIES, SCHEMES } from './data/schemes.js';
import {
  addCustomScheme,
  createInitialState,
  deleteCustomScheme,
  exportState,
  filterSchemes,
  getAllSchemes,
  getPendingActions,
  getSchemeProgress,
  importState,
  isBookmarked,
  loadState,
  saveState,
  setBookmarkNote,
  setBookmarkStatus,
  toggleBookmark,
  toggleChecklistItem,
} from './state/store.js';

let appState = loadState(window.localStorage);
let activeView = 'directory';
let activeDialogSchemeId = null;
const filters = {
  query: '',
  category: 'all',
  collection: 'all',
};

// DOM References
const liveAnnouncer = document.getElementById('live-announcer');
const navButtons = [...document.querySelectorAll('.nav-btn')];
const views = {
  directory: document.getElementById('view-directory'),
  bookmarks: document.getElementById('view-bookmarks'),
  activity: document.getElementById('view-activity'),
  examples: document.getElementById('view-examples'),
};

const searchInput = document.getElementById('scheme-search');
const categorySelect = document.getElementById('category-filter');
const collectionSelect = document.getElementById('collection-filter');
const clearFiltersBtn = document.getElementById('clear-filters-btn');
const resultsCountText = document.getElementById('results-count-text');
const schemeGrid = document.getElementById('scheme-grid');
const bookmarksBoard = document.getElementById('bookmarks-board');
const pendingActionsList = document.getElementById('pending-actions-list');
const activityFeed = document.getElementById('activity-feed');
const examplesShowcase = document.getElementById('examples-showcase');

const navBookmarkCount = document.getElementById('nav-bookmark-count');
const statBookmarked = document.getElementById('stat-bookmarked');
const statChecklist = document.getElementById('stat-checklist');
const statReady = document.getElementById('stat-ready');

const schemeDialog = document.getElementById('scheme-dialog');
const dialogBadges = document.getElementById('dialog-badges');
const dialogSchemeTitle = document.getElementById('dialog-scheme-title');
const dialogSchemeMinistry = document.getElementById('dialog-scheme-ministry');
const dialogBody = document.getElementById('dialog-body');
const dialogCloseBtn = document.getElementById('dialog-close-btn');
const dialogPrintBtn = document.getElementById('dialog-print-btn');

const customDialog = document.getElementById('custom-dialog');
const openCustomBtn = document.getElementById('open-custom-btn');
const customCloseBtn = document.getElementById('custom-close-btn');
const customCancelBtn = document.getElementById('custom-cancel-btn');
const customForm = document.getElementById('custom-scheme-form');
const customCategorySelect = document.getElementById('custom-category');
const customStatusSelect = document.getElementById('custom-status');

const themeToggleBtn = document.getElementById('theme-toggle-btn');
const exportDataBtn = document.getElementById('export-data-btn');
const importDataBtn = document.getElementById('import-data-btn');
const importDataInput = document.getElementById('import-data-input');
const resetDemoBtn = document.getElementById('reset-demo-btn');

function announce(message) {
  liveAnnouncer.textContent = '';
  window.setTimeout(() => {
    liveAnnouncer.textContent = message;
  }, 40);
}

function getCategoryLabel(categoryId) {
  return CATEGORIES.find((c) => c.id === categoryId)?.label || categoryId;
}

function getStatusLabel(statusId) {
  return BOOKMARK_STATUSES.find((s) => s.id === statusId)?.label || statusId;
}

function formatTimestamp(isoString) {
  try {
    return new Intl.DateTimeFormat(undefined, {
      dateStyle: 'medium',
      timeStyle: 'short',
    }).format(new Date(isoString));
  } catch {
    return isoString;
  }
}

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function commitState(nextState, announcement) {
  appState = nextState;
  saveState(window.localStorage, appState);
  renderAll();
  if (activeDialogSchemeId && schemeDialog.open) {
    const scheme = getAllSchemes(SCHEMES, appState).find((s) => s.id === activeDialogSchemeId);
    if (scheme) {
      renderSchemeDialogContent(scheme);
    } else {
      schemeDialog.close();
    }
  }
  if (announcement) announce(announcement);
}

function populateSelectOptions() {
  categorySelect.replaceChildren();
  customCategorySelect.replaceChildren();
  for (const cat of CATEGORIES) {
    const opt = el('option', '', cat.label);
    opt.value = cat.id;
    categorySelect.append(opt);
    if (cat.id !== 'all') {
      const customOpt = el('option', '', cat.label);
      customOpt.value = cat.id;
      customCategorySelect.append(customOpt);
    }
  }

  customStatusSelect.replaceChildren();
  for (const status of BOOKMARK_STATUSES) {
    const opt = el('option', '', status.label);
    opt.value = status.id;
    customStatusSelect.append(opt);
  }
}

function renderSummaryStats() {
  const allSchemes = getAllSchemes(SCHEMES, appState);
  const bookmarkedIds = Object.keys(appState.bookmarks || {});
  const bookmarkedSchemes = allSchemes.filter((s) => Boolean(appState.bookmarks?.[s.id]));

  let doneTotal = 0;
  let itemsTotal = 0;
  let readyCount = 0;

  for (const scheme of bookmarkedSchemes) {
    const progress = getSchemeProgress(appState, scheme);
    doneTotal += progress.doneCount;
    itemsTotal += progress.totalCount;
    const status = appState.bookmarks[scheme.id]?.status;
    if (status === 'ready' || status === 'submitted') {
      readyCount += 1;
    }
  }

  const avgPercent = itemsTotal > 0 ? Math.round((doneTotal / itemsTotal) * 100) : 0;
  navBookmarkCount.textContent = String(bookmarkedIds.length);
  statBookmarked.textContent = String(bookmarkedIds.length);
  statChecklist.textContent = `${avgPercent}%`;
  statReady.textContent = String(readyCount);
}

function createSchemeCard(scheme) {
  const bookmarked = isBookmarked(appState, scheme.id);
  const bookmark = appState.bookmarks?.[scheme.id];
  const progress = getSchemeProgress(appState, scheme);

  const card = el('article', `scheme-card${bookmarked ? ' is-bookmarked' : ''}`);

  const top = el('div', 'card-top');
  const titleWrap = el('div');
  const badges = el('div', 'badge-row');
  badges.append(el('span', 'badge badge-brand', getCategoryLabel(scheme.category)));
  if (scheme.isCustom) {
    badges.append(el('span', 'badge badge-amber', 'Custom'));
  } else {
    badges.append(el('span', 'badge', scheme.shortCode));
  }
  if (bookmark) {
    badges.append(el('span', 'badge badge-amber', getStatusLabel(bookmark.status)));
  }

  const title = el('h3', 'card-title', scheme.title);
  const ministry = el('p', 'card-ministry', `${scheme.ministry} • ${scheme.level}`);
  titleWrap.append(badges, title, ministry);

  const bmBtn = el('button', 'bookmark-btn', bookmarked ? 'Bookmarked' : 'Bookmark');
  bmBtn.type = 'button';
  bmBtn.setAttribute('aria-pressed', String(bookmarked));
  bmBtn.setAttribute(
    'aria-label',
    bookmarked ? `Remove ${scheme.title} from bookmarks` : `Bookmark ${scheme.title}`
  );
  bmBtn.addEventListener('click', () => {
    const next = toggleBookmark(appState, scheme);
    commitState(
      next,
      bookmarked ? `Removed ${scheme.title} from bookmarks.` : `Bookmarked ${scheme.title}.`
    );
  });

  top.append(titleWrap, bmBtn);

  const benefit = el('p', 'card-benefit', scheme.benefitHighlight);
  const body = el('div');
  const overview = el('p', 'card-overview', scheme.overview);
  const metaList = el('ul', 'card-meta-list');
  metaList.append(
    el('li', '', `Documents: ${scheme.documents.length} required items`),
    el('li', '', `Next steps: ${scheme.nextSteps.length} guided actions`),
    el('li', '', `Examples included: ${scheme.examples.length}`)
  );
  body.append(overview, metaList);

  const footerWrap = el('div');
  if (bookmarked || progress.doneCount > 0) {
    const progressWrap = el('div', 'card-progress');
    const row = el('div', 'progress-row');
    row.append(
      el('span', '', `Checklist: ${progress.doneCount}/${progress.totalCount}`),
      el('span', '', `${progress.percent}%`)
    );
    const bar = document.createElement('progress');
    bar.max = 100;
    bar.value = progress.percent;
    bar.setAttribute('aria-label', `${scheme.title} checklist completion ${progress.percent} percent`);
    progressWrap.append(row, bar);
    footerWrap.append(progressWrap);
  }

  const footer = el('div', 'card-footer');
  const modeHint = el('span', 'card-ministry', scheme.deadlineInfo);
  const openBtn = el('button', 'btn btn-secondary', 'Open Guide & Checklist');
  openBtn.type = 'button';
  openBtn.addEventListener('click', () => openSchemeDialog(scheme));
  footer.append(modeHint, openBtn);
  footerWrap.append(footer);

  card.append(top, benefit, body, footerWrap);
  return card;
}

function renderDirectory() {
  const allSchemes = getAllSchemes(SCHEMES, appState);
  const matched = filterSchemes(allSchemes, appState, filters);

  resultsCountText.textContent = `Showing ${matched.length} of ${allSchemes.length} schemes`;
  schemeGrid.replaceChildren();

  if (matched.length === 0) {
    const empty = el('div', 'empty-state');
    empty.append(
      el('p', '', 'No schemes match your current search or filter.'),
      el('p', '', 'Try clearing filters or adding a custom scheme bookmark.')
    );
    schemeGrid.append(empty);
    return;
  }

  for (const scheme of matched) {
    schemeGrid.append(createSchemeCard(scheme));
  }
}

function renderBookmarksBoard() {
  const allSchemes = getAllSchemes(SCHEMES, appState);
  bookmarksBoard.replaceChildren();

  for (const stage of BOOKMARK_STATUSES) {
    const col = el('section', 'stage-column');
    col.setAttribute('aria-label', stage.label);

    const items = allSchemes.filter((s) => appState.bookmarks?.[s.id]?.status === stage.id);

    const header = el('div', 'stage-header');
    header.append(
      el('h3', '', stage.label),
      el('span', 'count-pill', String(items.length))
    );
    col.append(header);

    if (items.length === 0) {
      col.append(el('p', 'panel-subtitle', 'No schemes in this stage yet.'));
    } else {
      for (const scheme of items) {
        const bookmark = appState.bookmarks[scheme.id];
        const progress = getSchemeProgress(appState, scheme);
        const card = el('article', 'bookmark-mini-card');
        card.append(el('h4', '', scheme.title));
        card.append(el('p', 'card-ministry', `${progress.doneCount}/${progress.totalCount} checklist items (${progress.percent}%)`));

        if (bookmark.note) {
          card.append(el('p', 'mini-note', bookmark.note));
        }

        const actions = el('div', 'card-footer');
        const stageSelect = el('select', 'status-select');
        stageSelect.setAttribute('aria-label', `Move ${scheme.title} stage`);
        for (const optStage of BOOKMARK_STATUSES) {
          const opt = el('option', '', optStage.label);
          opt.value = optStage.id;
          opt.selected = optStage.id === bookmark.status;
          stageSelect.append(opt);
        }
        stageSelect.addEventListener('change', (e) => {
          commitState(
            setBookmarkStatus(appState, scheme, e.target.value),
            `Moved ${scheme.title} to ${getStatusLabel(e.target.value)}.`
          );
        });

        const openBtn = el('button', 'btn btn-secondary', 'Checklist');
        openBtn.type = 'button';
        openBtn.addEventListener('click', () => openSchemeDialog(scheme));

        actions.append(stageSelect, openBtn);
        card.append(actions);
        col.append(card);
      }
    }

    bookmarksBoard.append(col);
  }
}

function renderActivityView() {
  const allSchemes = getAllSchemes(SCHEMES, appState);
  const pending = getPendingActions(allSchemes, appState);

  pendingActionsList.replaceChildren();
  if (pending.length === 0) {
    pendingActionsList.append(
      el('div', 'empty-state', 'No pending actions! Bookmark a scheme to start tracking requirements and next steps.')
    );
  } else {
    for (const item of pending) {
      const row = el('article', 'action-row');
      const info = el('div');
      info.append(
        el('h3', '', `${item.schemeTitle} (${item.percent}% ready)`),
        el('p', '', item.nextAction),
        el('p', 'card-ministry', `Stage: ${getStatusLabel(item.status)} • Channel: ${item.channel}`)
      );

      const btn = el('button', 'btn btn-primary', 'Open Checklist');
      btn.type = 'button';
      btn.addEventListener('click', () => {
        const scheme = allSchemes.find((s) => s.id === item.schemeId);
        if (scheme) openSchemeDialog(scheme);
      });

      row.append(info, btn);
      pendingActionsList.append(row);
    }
  }

  activityFeed.replaceChildren();
  const activities = appState.activity || [];
  if (activities.length === 0) {
    const li = el('li', 'activity-item', 'No activity recorded yet.');
    activityFeed.append(li);
  } else {
    for (const entry of activities) {
      const li = el('li', 'activity-item');
      li.append(
        el('p', '', entry.message),
        el('time', 'activity-time', formatTimestamp(entry.timestamp))
      );
      activityFeed.append(li);
    }
  }
}

function renderExamplesView() {
  const allSchemes = getAllSchemes(SCHEMES, appState);
  const featuredIds = ['post-matric-scholarship', 'ayushman-health-cover', 'mudra-kishore-msme'];
  const featured = allSchemes.filter((s) => featuredIds.includes(s.id));

  examplesShowcase.replaceChildren();
  for (const scheme of featured) {
    const card = el('article', 'example-guide-card');
    card.append(
      el('span', 'badge badge-brand', getCategoryLabel(scheme.category)),
      el('h3', '', scheme.title),
      el('p', 'card-overview', scheme.overview)
    );

    for (const example of scheme.examples) {
      const box = el('div', 'example-box');
      box.append(
        el('strong', '', example.title),
        el('p', '', `Scenario: ${example.profile}`),
        el('p', '', `Outcome: ${example.outcome}`),
        el('p', '', `Practical takeaway: ${example.takeaway}`)
      );
      card.append(box);
    }

    const firstDoc = scheme.documents[0];
    if (firstDoc) {
      card.append(
        el('p', 'checklist-example', `Document sample: ${firstDoc.example}`)
      );
    }

    const footer = el('div', 'card-footer');
    const openBtn = el('button', 'btn btn-primary', 'Inspect Full Guide & Checklist');
    openBtn.type = 'button';
    openBtn.addEventListener('click', () => openSchemeDialog(scheme));
    footer.append(openBtn);
    card.append(footer);

    examplesShowcase.append(card);
  }
}

function renderSchemeDialogContent(scheme) {
  const bookmarked = isBookmarked(appState, scheme.id);
  const bookmark = appState.bookmarks?.[scheme.id];
  const progress = getSchemeProgress(appState, scheme);
  const checklistMap = appState.checklist?.[scheme.id] || {};

  dialogBadges.replaceChildren(
    el('span', 'badge badge-brand', getCategoryLabel(scheme.category)),
    el('span', 'badge', scheme.level)
  );
  if (scheme.isCustom) {
    dialogBadges.append(el('span', 'badge badge-amber', 'Custom Bookmark'));
  }

  dialogSchemeTitle.textContent = scheme.title;
  dialogSchemeMinistry.textContent = `${scheme.ministry} • ${scheme.applicationMode}`;

  dialogBody.replaceChildren();

  // Top Controls Bar: Bookmark toggle, Stage selector, Progress, and Note
  const controls = el('section', 'guide-controls-bar');
  const stageBlock = el('div', 'form-field');
  const stageLabel = el('label', '', 'Bookmark & Preparation Stage');
  stageLabel.htmlFor = 'dialog-stage-select';
  const stageSelect = el('select', 'status-select');
  stageSelect.id = 'dialog-stage-select';
  const noneOpt = el('option', '', 'Not bookmarked');
  noneOpt.value = 'none';
  noneOpt.selected = !bookmarked;
  stageSelect.append(noneOpt);
  for (const st of BOOKMARK_STATUSES) {
    const opt = el('option', '', st.label);
    opt.value = st.id;
    opt.selected = bookmark?.status === st.id;
    stageSelect.append(opt);
  }
  stageSelect.addEventListener('change', (e) => {
    const val = e.target.value;
    if (val === 'none') {
      if (bookmarked) {
        commitState(toggleBookmark(appState, scheme), `Removed ${scheme.title} from bookmarks.`);
      }
    } else {
      commitState(
        setBookmarkStatus(appState, scheme, val),
        `Updated ${scheme.title} stage to ${getStatusLabel(val)}.`
      );
    }
  });

  const progWrap = el('div', 'card-progress');
  const progRow = el('div', 'progress-row');
  progRow.append(
    el('span', '', `Readiness: ${progress.doneCount}/${progress.totalCount} completed`),
    el('span', '', `${progress.percent}%`)
  );
  const progBar = document.createElement('progress');
  progBar.max = 100;
  progBar.value = progress.percent;
  progWrap.append(progRow, progBar);
  stageBlock.append(stageLabel, stageSelect, progWrap);

  const noteBlock = el('div', 'form-field');
  const noteLabel = el('label', '', 'Personal Reminder Note');
  noteLabel.htmlFor = 'dialog-note-input';
  const noteInput = el('textarea', 'note-textarea');
  noteInput.id = 'dialog-note-input';
  noteInput.rows = 2;
  noteInput.value = bookmark?.note || '';
  noteInput.placeholder = 'Add dates, office address, or missing document reminders...';
  const saveNoteBtn = el('button', 'btn btn-secondary', 'Save Note');
  saveNoteBtn.type = 'button';
  saveNoteBtn.addEventListener('click', () => {
    commitState(
      setBookmarkNote(appState, scheme, noteInput.value),
      `Saved personal note for ${scheme.title}.`
    );
  });
  noteBlock.append(noteLabel, noteInput, saveNoteBtn);
  controls.append(stageBlock, noteBlock);
  dialogBody.append(controls);

  // Section 1: Organized Overview & Eligibility
  const overviewSec = el('section', 'guide-section');
  overviewSec.append(
    el('h2', '', '1. Organized Scheme Overview & Eligibility'),
    el('p', 'card-overview', scheme.benefitSummary)
  );

  const facts = el('dl', 'facts-grid');
  const factItems = [
    ['Key Benefit', scheme.benefitHighlight],
    ['How to Apply', scheme.applicationMode],
    ['Timing / Deadline', scheme.deadlineInfo],
    ['Helpline', scheme.helpline],
  ];
  for (const [k, v] of factItems) {
    const item = el('div');
    item.append(el('dt', '', k), el('dd', '', v));
    facts.append(item);
  }
  overviewSec.append(facts);

  if (scheme.officialPortal) {
    const linkP = el('p', 'card-ministry');
    const link = el('a', '', `Official Portal: ${scheme.officialPortal}`);
    link.href = scheme.officialPortal;
    link.target = '_blank';
    link.rel = 'noopener noreferrer';
    linkP.append(link);
    overviewSec.append(linkP);
  }

  if (scheme.eligibility?.length) {
    overviewSec.append(el('h3', '', 'Eligibility Rules'));
    const eligList = el('ul');
    for (const rule of scheme.eligibility) {
      eligList.append(el('li', '', rule));
    }
    overviewSec.append(eligList);
  }
  dialogBody.append(overviewSec);

  // Section 2: Requirements & Document Checklist
  const docsSec = el('section', 'guide-section');
  docsSec.append(
    el('h2', '', `2. Required Documents Checklist (${progress.docsDone}/${progress.docsTotal})`)
  );
  for (const doc of scheme.documents) {
    const checked = Boolean(checklistMap[`doc:${doc.id}`]);
    const label = el('label', `checklist-item${checked ? ' is-done' : ''}`);
    const cb = document.createElement('input');
    cb.type = 'checkbox';
    cb.checked = checked;
    cb.addEventListener('change', () => {
      commitState(
        toggleChecklistItem(appState, scheme, doc.id, 'doc', doc.label),
        `${!checked ? 'Checked' : 'Unchecked'} document ${doc.label}.`
      );
    });
    const textWrap = el('span', 'checklist-text');
    textWrap.append(
      el('span', 'checklist-title', `${doc.label}${doc.required ? ' (Required)' : ' (Optional/Recommended)'}`),
      el('span', 'checklist-hint', doc.hint),
      el('span', 'checklist-example', doc.example)
    );
    label.append(cb, textWrap);
    docsSec.append(label);
  }
  dialogBody.append(docsSec);

  // Section 3: Next-Step Guidance Checklist
  const stepsSec = el('section', 'guide-section');
  stepsSec.append(
    el('h2', '', `3. Actionable Next-Step Guidance (${progress.stepsDone}/${progress.stepsTotal})`)
  );
  for (const [idx, step] of scheme.nextSteps.entries()) {
    const checked = Boolean(checklistMap[`step:${step.id}`]);
    const label = el('label', `checklist-item${checked ? ' is-done' : ''}`);
    const cb = document.createElement('input');
    cb.type = 'checkbox';
    cb.checked = checked;
    cb.addEventListener('change', () => {
      commitState(
        toggleChecklistItem(appState, scheme, step.id, 'step', step.title),
        `${!checked ? 'Completed' : 'Unchecked'} step ${step.title}.`
      );
    });
    const textWrap = el('span', 'checklist-text');
    textWrap.append(
      el('span', 'checklist-title', `Step ${idx + 1}: ${step.title}`),
      el('span', 'checklist-hint', step.detail),
      el('span', 'checklist-example', `Channel: ${step.channel} • Timeline: ${step.timeline}`)
    );
    label.append(cb, textWrap);
    stepsSec.append(label);
  }
  dialogBody.append(stepsSec);

  // Section 4: Clear Citizen Examples
  if (scheme.examples?.length) {
    const exSec = el('section', 'guide-section');
    exSec.append(el('h2', '', '4. Clear Citizen Examples'));
    for (const ex of scheme.examples) {
      const det = el('details', 'guide-disclosure');
      det.open = true;
      det.append(el('summary', '', ex.title));
      det.append(
        el('p', '', `Citizen profile: ${ex.profile}`),
        el('p', '', `Expected outcome: ${ex.outcome}`),
        el('p', 'checklist-example', `Tip: ${ex.takeaway}`)
      );
      exSec.append(det);
    }
    dialogBody.append(exSec);
  }

  if (scheme.isCustom) {
    const delBtn = el('button', 'btn btn-danger-outline', 'Delete Custom Scheme Bookmark');
    delBtn.type = 'button';
    delBtn.addEventListener('click', () => {
      commitState(
        deleteCustomScheme(appState, scheme.id),
        `Deleted custom scheme ${scheme.title}.`
      );
      schemeDialog.close();
    });
    dialogBody.append(delBtn);
  }
}

function openSchemeDialog(scheme) {
  activeDialogSchemeId = scheme.id;
  renderSchemeDialogContent(scheme);
  schemeDialog.showModal();
}

function switchView(viewName) {
  activeView = viewName;
  for (const btn of navButtons) {
    btn.setAttribute('aria-pressed', String(btn.dataset.view === viewName));
  }
  for (const [name, section] of Object.entries(views)) {
    section.hidden = name !== viewName;
  }
  renderAll();
}

function renderAll() {
  renderSummaryStats();
  if (activeView === 'directory') renderDirectory();
  if (activeView === 'bookmarks') renderBookmarksBoard();
  if (activeView === 'activity') renderActivityView();
  if (activeView === 'examples') renderExamplesView();
}

// Fallback light-dismiss for browsers without native closedby support
function setupDialogLightDismiss(dialog) {
  if (!('closedBy' in HTMLDialogElement.prototype)) {
    dialog.addEventListener('click', (event) => {
      if (event.target !== dialog) return;
      const rect = dialog.getBoundingClientRect();
      const inside =
        rect.top <= event.clientY &&
        event.clientY <= rect.top + rect.height &&
        rect.left <= event.clientX &&
        event.clientX <= rect.left + rect.width;
      if (!inside) dialog.close();
    });
  }
  dialog.addEventListener('close', () => {
    dialog.returnValue = '';
  });
}

// Validation helpers: show feedback only after interaction or submission
function validateCustomField(input, errorNode, message) {
  if (!input.validity.valid) {
    input.setAttribute('aria-invalid', 'true');
    errorNode.textContent = message;
    return false;
  }
  input.removeAttribute('aria-invalid');
  errorNode.textContent = '';
  return true;
}

function initEvents() {
  for (const btn of navButtons) {
    btn.addEventListener('click', () => switchView(btn.dataset.view));
  }

  searchInput.addEventListener('input', (e) => {
    filters.query = e.target.value;
    renderDirectory();
  });

  categorySelect.addEventListener('change', (e) => {
    filters.category = e.target.value;
    renderDirectory();
  });

  collectionSelect.addEventListener('change', (e) => {
    filters.collection = e.target.value;
    renderDirectory();
  });

  clearFiltersBtn.addEventListener('click', () => {
    filters.query = '';
    filters.category = 'all';
    filters.collection = 'all';
    searchInput.value = '';
    categorySelect.value = 'all';
    collectionSelect.value = 'all';
    renderDirectory();
    announce('Cleared all search and category filters.');
  });

  for (const chip of document.querySelectorAll('[data-quick-query]')) {
    chip.addEventListener('click', () => {
      const q = chip.dataset.quickQuery || '';
      filters.query = q;
      searchInput.value = q;
      switchView('directory');
      announce(`Filtered schemes by ${q}.`);
    });
  }

  document.addEventListener('keydown', (e) => {
    if (
      e.key === '/' &&
      !e.metaKey &&
      !e.ctrlKey &&
      !['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement?.tagName)
    ) {
      e.preventDefault();
      if (activeView !== 'directory') switchView('directory');
      searchInput.focus();
    }
  });

  setupDialogLightDismiss(schemeDialog);
  setupDialogLightDismiss(customDialog);

  dialogCloseBtn.addEventListener('click', () => schemeDialog.close('close'));
  dialogPrintBtn.addEventListener('click', () => window.print());

  openCustomBtn.addEventListener('click', () => {
    customForm.reset();
    for (const err of customForm.querySelectorAll('.field-error')) err.textContent = '';
    for (const inv of customForm.querySelectorAll('[aria-invalid]')) inv.removeAttribute('aria-invalid');
    customDialog.showModal();
  });
  customCloseBtn.addEventListener('click', () => customDialog.close('cancel'));
  customCancelBtn.addEventListener('click', () => customDialog.close('cancel'));

  const titleInput = document.getElementById('custom-title');
  const titleErr = document.getElementById('custom-title-error');
  const portalInput = document.getElementById('custom-portal');
  const portalErr = document.getElementById('custom-portal-error');

  titleInput.addEventListener('blur', () =>
    validateCustomField(titleInput, titleErr, 'Please enter a scheme name.')
  );
  portalInput.addEventListener('blur', () =>
    validateCustomField(portalInput, portalErr, 'Please enter a valid URL starting with https:// or http://.')
  );

  customForm.addEventListener('submit', (e) => {
    e.preventDefault();
    const okTitle = validateCustomField(titleInput, titleErr, 'Please enter a scheme name.');
    const okPortal = validateCustomField(
      portalInput,
      portalErr,
      'Please enter a valid URL starting with https:// or http://.'
    );
    if (!okTitle || !okPortal) return;

    const formData = new FormData(customForm);
    const { state: next, scheme } = addCustomScheme(appState, {
      title: formData.get('title'),
      category: formData.get('category'),
      status: formData.get('status'),
      ministry: formData.get('ministry'),
      benefitHighlight: formData.get('benefitHighlight'),
      officialPortal: formData.get('officialPortal'),
      overview: formData.get('overview'),
      documents: String(formData.get('documents') || '').split('\n'),
      nextSteps: String(formData.get('nextSteps') || '').split('\n'),
      exampleText: formData.get('exampleText'),
      note: formData.get('note'),
    });

    customDialog.close('saved');
    commitState(next, `Added custom scheme bookmark ${scheme.title}.`);
  });

  // Two-state color-scheme toggle honoring system default
  themeToggleBtn.addEventListener('click', () => {
    const meta = document.querySelector('meta[name="color-scheme"]');
    const systemDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
    const currentStored = meta.content === 'dark' || meta.content === 'light' ? meta.content : null;
    const currentlyDark = currentStored ? currentStored === 'dark' : systemDark;
    const target = currentlyDark ? 'light' : 'dark';
    const systemPref = systemDark ? 'dark' : 'light';

    try {
      if (target === systemPref) {
        localStorage.removeItem('color-scheme');
        meta.content = 'light dark';
      } else {
        localStorage.setItem('color-scheme', target);
        meta.content = target;
      }
    } catch {
      meta.content = target;
    }
    announce(`Switched appearance to ${target} theme.`);
  });

  window.addEventListener('storage', (e) => {
    if (e.key === 'color-scheme') {
      const meta = document.querySelector('meta[name="color-scheme"]');
      meta.content = e.newValue === 'light' || e.newValue === 'dark' ? e.newValue : 'light dark';
    }
  });

  exportDataBtn.addEventListener('click', () => {
    const blob = new Blob([exportState(appState)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = 'savevia-bookmarks-backup.json';
    link.click();
    URL.revokeObjectURL(url);
    announce('Exported Savevia bookmarks and checklists.');
  });

  importDataBtn.addEventListener('click', () => {
    importDataInput.click();
  });

  importDataInput.addEventListener('change', async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    try {
      const text = await file.text();
      const imported = importState(text);
      commitState(imported, 'Imported Savevia backup successfully.');
    } catch {
      announce('Could not import file. Please select a valid Savevia JSON backup.');
    } finally {
      e.target.value = '';
    }
  });

  resetDemoBtn.addEventListener('click', () => {
    commitState(createInitialState(), 'Restored starter Savevia scheme bookmark examples.');
  });
}

populateSelectOptions();
initEvents();
renderAll();
