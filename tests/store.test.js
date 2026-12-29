import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { SCHEMES } from '../public/src/data/schemes.js';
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
  setBookmarkNote,
  setBookmarkStatus,
  toggleBookmark,
  toggleChecklistItem,
} from '../public/src/state/store.js';
import { createServer } from '../server.mjs';

test('seeded state includes starter bookmarks, checklist progress, and activity', () => {
  const state = createInitialState('2026-12-29T05:00:00.000Z');
  assert.ok(state.bookmarks['post-matric-scholarship']);
  assert.ok(state.bookmarks['ayushman-health-cover']);
  assert.ok(state.activity.length >= 3);

  const scholarship = SCHEMES.find((s) => s.id === 'post-matric-scholarship');
  const progress = getSchemeProgress(state, scholarship);
  assert.equal(progress.docsDone, 2);
  assert.equal(progress.stepsDone, 1);
  assert.equal(progress.totalCount, scholarship.documents.length + scholarship.nextSteps.length);
  assert.ok(progress.percent > 0 && progress.percent < 100);
});

test('filterSchemes searches across requirements, examples, tags, and bookmark folders', () => {
  const state = createInitialState('2026-12-29T05:00:00.000Z');
  const byDoc = filterSchemes(SCHEMES, state, { query: 'Tehsildar' });
  assert.ok(byDoc.some((s) => s.id === 'post-matric-scholarship'));

  const byExample = filterSchemes(SCHEMES, state, { query: 'polytechnic' });
  assert.ok(byExample.some((s) => s.id === 'post-matric-scholarship'));

  const byCategory = filterSchemes(SCHEMES, state, { category: 'healthcare' });
  assert.equal(byCategory.length, 1);
  assert.equal(byCategory[0].id, 'ayushman-health-cover');

  const byPreparing = filterSchemes(SCHEMES, state, { collection: 'preparing' });
  assert.equal(byPreparing.length, 1);
  assert.equal(byPreparing[0].id, 'post-matric-scholarship');
});

test('toggleBookmark, setBookmarkStatus, and setBookmarkNote update state and activity log', () => {
  let state = createInitialState('2026-12-29T05:00:00.000Z');
  const kisan = SCHEMES.find((s) => s.id === 'pm-kisan-income-support');

  state = toggleBookmark(state, kisan, 'saved', '2026-12-29T05:01:00.000Z');
  assert.equal(state.bookmarks[kisan.id].status, 'saved');
  assert.match(state.activity[0].message, /Bookmarked/);

  state = setBookmarkStatus(state, kisan, 'ready', '2026-12-29T05:02:00.000Z');
  assert.equal(state.bookmarks[kisan.id].status, 'ready');
  assert.match(state.activity[0].message, /Ready to Apply/);

  state = setBookmarkNote(state, kisan, 'Confirm Khatauni copy at CSC', '2026-12-29T05:03:00.000Z');
  assert.equal(state.bookmarks[kisan.id].note, 'Confirm Khatauni copy at CSC');

  state = toggleBookmark(state, kisan, 'saved', '2026-12-29T05:04:00.000Z');
  assert.equal(state.bookmarks[kisan.id], undefined);
});

test('toggleChecklistItem auto-bookmarks scheme and updates pending actions', () => {
  let state = createInitialState('2026-12-29T05:00:00.000Z');
  const mudra = SCHEMES.find((s) => s.id === 'mudra-kishore-msme');
  const firstDoc = mudra.documents[0];

  state = toggleChecklistItem(state, mudra, firstDoc.id, 'doc', firstDoc.label, '2026-12-29T05:05:00.000Z');
  assert.equal(state.bookmarks[mudra.id].status, 'preparing');
  assert.equal(state.checklist[mudra.id][`doc:${firstDoc.id}`], true);

  const pending = getPendingActions(SCHEMES, state);
  const mudraAction = pending.find((p) => p.schemeId === mudra.id);
  assert.ok(mudraAction);
  assert.match(mudraAction.nextAction, /Gather document:/);
});

test('custom scheme bookmarks can be added, exported, imported, and deleted', () => {
  const base = createInitialState('2026-12-29T05:00:00.000Z');
  const { state: withCustom, scheme } = addCustomScheme(base, {
    title: 'State Student Bus Pass Concession',
    category: 'education',
    status: 'preparing',
    documents: ['College ID Card', 'Address Proof'],
    nextSteps: ['Submit counter form', 'Collect smart pass'],
    exampleText: 'Daily commuter traveling 12 km to government college',
    note: 'Bring 2 passport photos',
  });

  const all = getAllSchemes(SCHEMES, withCustom);
  assert.equal(all.length, SCHEMES.length + 1);
  assert.equal(scheme.documents.length, 2);
  assert.equal(scheme.nextSteps.length, 2);

  const roundTrip = importState(exportState(withCustom));
  assert.equal(roundTrip.customSchemes.length, 1);
  assert.equal(roundTrip.bookmarks[scheme.id].note, 'Bring 2 passport photos');

  const afterDelete = deleteCustomScheme(roundTrip, scheme.id);
  assert.equal(afterDelete.customSchemes.length, 0);
  assert.equal(afterDelete.bookmarks[scheme.id], undefined);
});

test('HTTP static server serves Savevia HTML, JS modules, and CSS', async () => {
  const server = createServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const addr = server.address();
  const baseUrl = `http://127.0.0.1:${addr.port}`;

  try {
    const htmlRes = await fetch(`${baseUrl}/`);
    assert.equal(htmlRes.status, 200);
    const html = await htmlRes.text();
    assert.match(html, /Savevia/);

    const jsRes = await fetch(`${baseUrl}/src/app.js`);
    assert.equal(jsRes.status, 200);
    assert.match(jsRes.headers.get('content-type') || '', /javascript/);

    const cssRes = await fetch(`${baseUrl}/styles.css`);
    assert.equal(cssRes.status, 200);
    assert.match(cssRes.headers.get('content-type') || '', /text\/css/);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});
