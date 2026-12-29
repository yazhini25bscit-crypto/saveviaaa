import { BOOKMARK_STATUSES } from '../data/schemes.js';

export const STORAGE_KEY = 'savevia.state.v1';
const VALID_STATUSES = new Set(BOOKMARK_STATUSES.map((s) => s.id));

export function createInitialState(nowIso = new Date().toISOString()) {
  return {
    version: 1,
    bookmarks: {
      'post-matric-scholarship': {
        schemeId: 'post-matric-scholarship',
        status: 'preparing',
        note: 'Need updated Tehsildar income certificate before November deadline.',
        bookmarkedAt: nowIso,
        updatedAt: nowIso,
      },
      'ayushman-health-cover': {
        schemeId: 'ayushman-health-cover',
        status: 'saved',
        note: 'Check parents eligibility under 70+ Vaya Vandana senior cover.',
        bookmarkedAt: nowIso,
        updatedAt: nowIso,
      },
    },
    checklist: {
      'post-matric-scholarship': {
        'doc:pms-doc-aadhaar': true,
        'doc:pms-doc-marksheet': true,
        'step:pms-step-1': true,
      },
    },
    customSchemes: [],
    activity: [
      {
        id: 'act-seed-3',
        type: 'checklist',
        schemeId: 'post-matric-scholarship',
        message: 'Completed step "Complete OTR & Bank DBT Check" for Post-Matric Scholarship.',
        timestamp: nowIso,
      },
      {
        id: 'act-seed-2',
        type: 'status',
        schemeId: 'post-matric-scholarship',
        message: 'Moved Post-Matric Scholarship to "Gathering Documents".',
        timestamp: nowIso,
      },
      {
        id: 'act-seed-1',
        type: 'bookmark',
        schemeId: 'ayushman-health-cover',
        message: 'Bookmarked Ayushman Bharat — PM-JAY Health Assurance to "Saved to Review".',
        timestamp: nowIso,
      },
    ],
  };
}

function cloneState(state) {
  return JSON.parse(JSON.stringify(state));
}

function pushActivity(state, entry, nowIso = new Date().toISOString()) {
  const nextEntry = {
    id: `act-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
    timestamp: nowIso,
    ...entry,
  };
  state.activity = [nextEntry, ...(state.activity || [])].slice(0, 60);
}

export function getAllSchemes(baseSchemes, state) {
  return [...baseSchemes, ...(state.customSchemes || [])];
}

export function isBookmarked(state, schemeId) {
  return Boolean(state.bookmarks?.[schemeId]);
}

export function toggleBookmark(state, scheme, status = 'saved', nowIso = new Date().toISOString()) {
  const next = cloneState(state);
  const safeStatus = VALID_STATUSES.has(status) ? status : 'saved';

  if (next.bookmarks[scheme.id]) {
    delete next.bookmarks[scheme.id];
    pushActivity(
      next,
      {
        type: 'unbookmark',
        schemeId: scheme.id,
        message: `Removed ${scheme.title} from bookmarks.`,
      },
      nowIso
    );
  } else {
    next.bookmarks[scheme.id] = {
      schemeId: scheme.id,
      status: safeStatus,
      note: '',
      bookmarkedAt: nowIso,
      updatedAt: nowIso,
    };
    const statusLabel = BOOKMARK_STATUSES.find((s) => s.id === safeStatus)?.label || safeStatus;
    pushActivity(
      next,
      {
        type: 'bookmark',
        schemeId: scheme.id,
        message: `Bookmarked ${scheme.title} to "${statusLabel}".`,
      },
      nowIso
    );
  }
  return next;
}

export function setBookmarkStatus(state, scheme, status, nowIso = new Date().toISOString()) {
  if (!VALID_STATUSES.has(status)) return state;
  const next = cloneState(state);
  const existing = next.bookmarks[scheme.id];
  const statusLabel = BOOKMARK_STATUSES.find((s) => s.id === status)?.label || status;

  if (!existing) {
    next.bookmarks[scheme.id] = {
      schemeId: scheme.id,
      status,
      note: '',
      bookmarkedAt: nowIso,
      updatedAt: nowIso,
    };
    pushActivity(
      next,
      {
        type: 'bookmark',
        schemeId: scheme.id,
        message: `Bookmarked ${scheme.title} to "${statusLabel}".`,
      },
      nowIso
    );
    return next;
  }

  if (existing.status === status) return state;

  existing.status = status;
  existing.updatedAt = nowIso;
  pushActivity(
    next,
    {
      type: 'status',
      schemeId: scheme.id,
      message: `Moved ${scheme.title} to "${statusLabel}".`,
    },
    nowIso
  );
  return next;
}

export function setBookmarkNote(state, scheme, note, nowIso = new Date().toISOString()) {
  const next = cloneState(state);
  const cleanNote = String(note || '').trim();
  if (!next.bookmarks[scheme.id]) {
    next.bookmarks[scheme.id] = {
      schemeId: scheme.id,
      status: 'saved',
      note: cleanNote,
      bookmarkedAt: nowIso,
      updatedAt: nowIso,
    };
  } else {
    if (next.bookmarks[scheme.id].note === cleanNote) return state;
    next.bookmarks[scheme.id].note = cleanNote;
    next.bookmarks[scheme.id].updatedAt = nowIso;
  }
  pushActivity(
    next,
    {
      type: 'note',
      schemeId: scheme.id,
      message: cleanNote
        ? `Updated personal reminder note on ${scheme.title}.`
        : `Cleared note on ${scheme.title}.`,
    },
    nowIso
  );
  return next;
}

export function toggleChecklistItem(
  state,
  scheme,
  itemId,
  kind,
  itemLabel,
  nowIso = new Date().toISOString()
) {
  const next = cloneState(state);
  const key = `${kind}:${itemId}`;
  if (!next.checklist[scheme.id]) {
    next.checklist[scheme.id] = {};
  }
  const current = Boolean(next.checklist[scheme.id][key]);
  next.checklist[scheme.id][key] = !current;

  // Auto-bookmark when user starts checking off items
  if (!current && !next.bookmarks[scheme.id]) {
    next.bookmarks[scheme.id] = {
      schemeId: scheme.id,
      status: 'preparing',
      note: '',
      bookmarkedAt: nowIso,
      updatedAt: nowIso,
    };
  } else if (next.bookmarks[scheme.id]) {
    next.bookmarks[scheme.id].updatedAt = nowIso;
  }

  const actionVerb = !current ? 'Completed' : 'Unchecked';
  const kindLabel = kind === 'doc' ? 'document' : 'step';
  pushActivity(
    next,
    {
      type: 'checklist',
      schemeId: scheme.id,
      message: `${actionVerb} ${kindLabel} "${itemLabel}" for ${scheme.title}.`,
    },
    nowIso
  );
  return next;
}

export function getSchemeProgress(state, scheme) {
  const map = state.checklist?.[scheme.id] || {};
  const docs = scheme.documents || [];
  const steps = scheme.nextSteps || [];

  const docsDone = docs.filter((d) => Boolean(map[`doc:${d.id}`])).length;
  const stepsDone = steps.filter((s) => Boolean(map[`step:${s.id}`])).length;
  const doneCount = docsDone + stepsDone;
  const totalCount = docs.length + steps.length;
  const percent = totalCount > 0 ? Math.round((doneCount / totalCount) * 100) : 0;
  const nextPendingStep = steps.find((s) => !map[`step:${s.id}`]) || null;
  const nextPendingDoc = docs.find((d) => !map[`doc:${d.id}`]) || null;

  return {
    docsDone,
    docsTotal: docs.length,
    stepsDone,
    stepsTotal: steps.length,
    doneCount,
    totalCount,
    percent,
    nextPendingStep,
    nextPendingDoc,
  };
}

export function getPendingActions(schemes, state) {
  const actions = [];
  for (const scheme of schemes) {
    const bookmark = state.bookmarks?.[scheme.id];
    if (!bookmark) continue;
    const progress = getSchemeProgress(state, scheme);
    if (bookmark.status === 'submitted' && progress.percent === 100) continue;

    actions.push({
      schemeId: scheme.id,
      schemeTitle: scheme.title,
      shortCode: scheme.shortCode,
      status: bookmark.status,
      percent: progress.percent,
      nextAction: progress.nextPendingDoc
        ? `Gather document: ${progress.nextPendingDoc.label}`
        : progress.nextPendingStep
          ? `Next step: ${progress.nextPendingStep.title}`
          : 'All checklist items complete — mark as Ready or Submitted',
      channel: progress.nextPendingStep?.channel || scheme.applicationMode,
      updatedAt: bookmark.updatedAt,
    });
  }
  return actions.sort((a, b) => a.percent - b.percent);
}

export function filterSchemes(schemes, state, filters = {}) {
  const query = String(filters.query || '').trim().toLowerCase();
  const category = filters.category || 'all';
  const collection = filters.collection || 'all';

  return schemes.filter((scheme) => {
    if (category !== 'all' && scheme.category !== category) {
      return false;
    }

    const bookmark = state.bookmarks?.[scheme.id];
    if (collection === 'bookmarked' && !bookmark) return false;
    if (VALID_STATUSES.has(collection) && bookmark?.status !== collection) return false;

    if (!query) return true;

    const searchableBlob = [
      scheme.title,
      scheme.shortCode,
      scheme.ministry,
      scheme.benefitHighlight,
      scheme.benefitSummary,
      scheme.overview,
      ...(scheme.eligibility || []),
      ...(scheme.documents || []).map((d) => `${d.label} ${d.hint} ${d.example}`),
      ...(scheme.examples || []).map((e) => `${e.title} ${e.profile} ${e.outcome} ${e.takeaway}`),
      ...(scheme.nextSteps || []).map((s) => `${s.title} ${s.detail} ${s.channel}`),
      ...(scheme.tags || []),
    ]
      .join(' ')
      .toLowerCase();

    return query.split(/\s+/).every((term) => searchableBlob.includes(term));
  });
}

export function addCustomScheme(state, input, nowIso = new Date().toISOString()) {
  const title = String(input.title || '').trim();
  if (!title) {
    throw new Error('Scheme title is required.');
  }

  const id = `custom-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 6)}`;
  const docs = (input.documents || [])
    .map((line) => String(line).trim())
    .filter(Boolean)
    .map((label, idx) => ({
      id: `${id}-doc-${idx + 1}`,
      label,
      required: true,
      hint: 'User-added requirement item.',
      example: 'Verify original + legible PDF scan before upload.',
    }));

  const steps = (input.nextSteps || [])
    .map((line) => String(line).trim())
    .filter(Boolean)
    .map((stepTitle, idx) => ({
      id: `${id}-step-${idx + 1}`,
      title: stepTitle,
      channel: input.applicationMode || 'Official Portal / Local Office',
      timeline: `Step ${idx + 1}`,
      detail: stepTitle,
    }));

  const customScheme = {
    id,
    isCustom: true,
    title,
    shortCode: 'CUSTOM',
    category: input.category || 'welfare',
    ministry: String(input.ministry || 'State / Local Department').trim(),
    level: 'Custom Bookmark',
    benefitHighlight: String(input.benefitHighlight || 'Citizen-saved benefit').trim(),
    benefitSummary: String(input.overview || 'Custom bookmarked scheme guide.').trim(),
    applicationMode: String(input.applicationMode || 'Official Portal / Local Office').trim(),
    deadlineInfo: String(input.deadlineInfo || 'Check official circular').trim(),
    helpline: String(input.helpline || 'See portal contact').trim(),
    officialPortal: String(input.officialPortal || '').trim(),
    overview: String(input.overview || 'Custom citizen-saved scheme entry.').trim(),
    eligibility: (input.eligibility || [])
      .map((line) => String(line).trim())
      .filter(Boolean),
    documents:
      docs.length > 0
        ? docs
        : [
            {
              id: `${id}-doc-1`,
              label: 'Identity & Residency Proof',
              required: true,
              hint: 'Default starter requirement for your custom bookmark.',
              example: 'Example: Aadhaar Card + local address proof.',
            },
          ],
    examples: input.exampleText
      ? [
          {
            title: 'Saved Citizen Example',
            profile: String(input.exampleText).trim(),
            outcome: 'Use this scenario as a reference when verifying eligibility.',
            takeaway: 'Double-check official portal circulars before submission.',
          },
        ]
      : [],
    nextSteps:
      steps.length > 0
        ? steps
        : [
            {
              id: `${id}-step-1`,
              title: 'Verify Official Guidelines & Apply',
              channel: String(input.applicationMode || 'Official Portal').trim(),
              timeline: 'Day 1',
              detail: 'Confirm latest dates and upload required documents.',
            },
          ],
    tags: ['custom', 'bookmark', input.category || 'welfare'],
  };

  const next = cloneState(state);
  next.customSchemes = [customScheme, ...(next.customSchemes || [])];
  next.bookmarks[id] = {
    schemeId: id,
    status: VALID_STATUSES.has(input.status) ? input.status : 'saved',
    note: String(input.note || '').trim(),
    bookmarkedAt: nowIso,
    updatedAt: nowIso,
  };
  pushActivity(
    next,
    {
      type: 'custom',
      schemeId: id,
      message: `Added custom scheme bookmark "${customScheme.title}".`,
    },
    nowIso
  );

  return { state: next, scheme: customScheme };
}

export function deleteCustomScheme(state, schemeId, nowIso = new Date().toISOString()) {
  const next = cloneState(state);
  const target = (next.customSchemes || []).find((s) => s.id === schemeId);
  if (!target) return state;

  next.customSchemes = next.customSchemes.filter((s) => s.id !== schemeId);
  delete next.bookmarks[schemeId];
  delete next.checklist[schemeId];
  pushActivity(
    next,
    {
      type: 'custom',
      schemeId,
      message: `Removed custom scheme bookmark "${target.title}".`,
    },
    nowIso
  );
  return next;
}

export function exportState(state) {
  return JSON.stringify(state, null, 2);
}

export function importState(rawJson) {
  const parsed = JSON.parse(rawJson);
  if (!parsed || typeof parsed !== 'object' || typeof parsed.bookmarks !== 'object') {
    throw new Error('Invalid Savevia backup file.');
  }
  return {
    version: 1,
    bookmarks: parsed.bookmarks || {},
    checklist: parsed.checklist || {},
    customSchemes: Array.isArray(parsed.customSchemes) ? parsed.customSchemes : [],
    activity: Array.isArray(parsed.activity) ? parsed.activity.slice(0, 60) : [],
  };
}

export function loadState(storage) {
  try {
    const raw = storage?.getItem(STORAGE_KEY);
    if (!raw) return createInitialState();
    return importState(raw);
  } catch {
    return createInitialState();
  }
}

export function saveState(storage, state) {
  try {
    storage?.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Storage quota or private browsing restriction — fail gracefully without breaking UI
  }
}
