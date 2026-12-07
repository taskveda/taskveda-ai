"use strict";

/* ---------- Storage ---------- */
const STORAGE_KEY = "studyNotesApp.v1";
const KNOWN_KEY = "studyNotesApp.known.v1";
const THEME_KEY = "studyNotesApp.theme.v1";

function uid() {
  return Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
}
function nowISO() { return new Date().toISOString(); }

function seedNotes() {
  const t = Date.now();
  const mk = (title, subject, color, tags, content, pinned, daysAgo) => ({
    id: uid() + title.length + daysAgo,
    title, subject, color, tags, content, pinned: !!pinned,
    createdAt: new Date(t - daysAgo * 864e5).toISOString(),
    updatedAt: new Date(t - Math.max(0, daysAgo - 1) * 864e5).toISOString(),
  });
  return [
    mk("Photosynthesis — key points", "Biology", "#2f7d4f", ["exam", "chapter-3"], `# Photosynthesis

Photosynthesis is how green plants make their own food.

## The equation
==6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂==

## Two stages
- **Light-dependent reactions** — happen in the thylakoids, split water and release oxygen
- **Light-independent (Calvin cycle)** — happens in the stroma, fixes carbon into glucose

## Flashcards
Q: Where does photosynthesis happen in a cell?
A: In the chloroplasts — light reactions in the thylakoids, the Calvin cycle in the stroma.

Q: What are the raw materials and products?
A: Raw materials: carbon dioxide and water. Products: glucose and oxygen.`, true, 6),
    mk("World War II — causes & timeline", "History", "#b5452f", ["essay", "timeline"], `# Causes of WWII

- Treaty of Versailles created resentment in Germany
- Rise of Hitler and the Nazi Party (1933)
- Failure of the League of Nations / appeasement at Munich (1938)
- Invasion of Poland, 1 Sept 1939 — war declared

## Key dates
1. 1939 — invasion of Poland
2. 1940 — Battle of Britain
3. 1941 — Germany invades the USSR; Pearl Harbor
4. 1945 — Germany surrenders (May), Japan surrenders (Sept)

Q: What event started WWII?
A: Germany's invasion of Poland on 1 September 1939.`, false, 4),
    mk("Algebra — quadratic formulas", "Maths", "#2f5d8a", ["formulas", "exam"], `# Quadratics

## Formula
For ax² + bx + c = 0:

x = (-b ± √(b² − 4ac)) / 2a

## Discriminant
b² − 4ac tells you the roots:
- **> 0** → two distinct real roots
- **= 0** → one repeated root
- **< 0** → no real roots (complex)

Q: What does a positive discriminant mean?
A: The quadratic has two distinct real roots.

Q: How do you find the vertex of a parabola?
A: At x = -b / 2a. Substitute back in to get the y-value.`, true, 2),
    mk("Spanish — present tense verbs", "Spanish", "#8a6d1b", ["vocab", "verbs"], `# Regular present tense (-AR verbs)

- hablar → hablo, hablas, habla, hablamos, habláis, hablan
- estudiar (to study) → estudio, estudias, estudia…

## Useful verbs
- ser — to be (identity)
- estar — to be (state/location)
- tener — to have
- ir — to go

Q: How do you say "I study" in Spanish?
A: Estudio.`, false, 1),
    mk("Essay writing — structure", "English", "#6d3b8a", ["writing"], `# Essay structure

1. **Introduction** — hook, context, thesis
2. **Body paragraphs** — one idea each: claim → evidence → analysis
3. **Counter-argument** — acknowledge and rebut
4. **Conclusion** — restate thesis, look outward

> A paragraph without analysis is just a quote with a costume on.

Q: What is the PEEL structure?
A: Point, Evidence, Explain, Link — a way to structure a body paragraph.`, false, 0),
  ];
}

function loadNotes() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) {
      const seeds = seedNotes();
      localStorage.setItem(STORAGE_KEY, JSON.stringify(seeds));
      return seeds;
    }
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}
function saveNotes() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(state.notes));
}
function loadKnown() {
  try { return new Set(JSON.parse(localStorage.getItem(KNOWN_KEY) || "[]")); }
  catch { return new Set(); }
}

/* ---------- State ---------- */
const state = {
  notes: loadNotes(),
  known: loadKnown(),
  subject: "All",      // active subject filter
  tag: "",             // active tag filter
  search: "",
  sort: "updated",
  view: "grid",
  editingTab: "write",
};

/* ---------- Helpers ---------- */
const $ = (id) => document.getElementById(id);
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({
  "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
}[c]));
const words = (text) => (String(text || "").match(/\S+/g) || []).length;
const readMins = (text) => Math.max(0, Math.ceil(words(text) / 200));
function fmtDate(iso) {
  const d = new Date(iso);
  return d.toLocaleDateString(undefined, { day: "numeric", month: "short", year: "numeric" });
}
let toastTimer;
function toast(msg) {
  const el = $("toast");
  el.textContent = msg;
  el.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { el.hidden = true; }, 2600);
}

/* Simple, safe Markdown → HTML (input is escaped first) */
function renderMarkdown(src) {
  const lines = String(src || "").split("\n");
  let html = "";
  let inList = null; // "ul" | "ol"
  let inCode = false;
  let codeBuf = [];

  const closeList = () => { if (inList) { html += `</${inList}>`; inList = null; } };
  const inline = (s) => esc(s)
    .replace(/`([^`]+)`/g, "<code>$1</code>")
    .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
    .replace(/(^|[^*])\*([^*\n]+)\*/g, "$1<em>$2</em>")
    .replace(/==([^=]+)==/g, "<mark>$1</mark>");

  for (const raw of lines) {
    const line = raw.trimEnd();
    if (/^```/.test(line.trim())) {
      if (inCode) { html += `<pre><code>${esc(codeBuf.join("\n"))}</code></pre>`; codeBuf = []; inCode = false; }
      else { closeList(); inCode = true; }
      continue;
    }
    if (inCode) { codeBuf.push(raw); continue; }

    if (!line.trim()) { closeList(); continue; }

    const h = line.match(/^(#{1,3})\s+(.*)$/);
    if (h) { closeList(); const lvl = h[1].length; html += `<h${lvl}>${inline(h[2])}</h${lvl}>`; continue; }

    if (/^>\s?/.test(line)) { closeList(); html += `<blockquote>${inline(line.replace(/^>\s?/, ""))}</blockquote>`; continue; }

    const ul = line.match(/^\s*[-*]\s+(.*)$/);
    if (ul) {
      if (inList !== "ul") { closeList(); html += "<ul>"; inList = "ul"; }
      html += `<li>${inline(ul[1])}</li>`; continue;
    }
    const ol = line.match(/^\s*\d+[.)]\s+(.*)$/);
    if (ol) {
      if (inList !== "ol") { closeList(); html += "<ol>"; inList = "ol"; }
      html += `<li>${inline(ol[1])}</li>`; continue;
    }
    closeList();
    html += `<p>${inline(line)}</p>`;
  }
  if (inCode) html += `<pre><code>${esc(codeBuf.join("\n"))}</code></pre>`;
  closeList();
  return html || '<p class="muted">Nothing to preview yet.</p>';
}

/* ---------- Filtering / sorting ---------- */
function subjectsOf(notes) {
  const map = new Map();
  for (const n of notes) {
    const s = (n.subject || "General").trim() || "General";
    if (!map.has(s)) map.set(s, { name: s, color: n.color || "#444444", count: 0 });
    map.get(s).count++;
  }
  return [...map.values()].sort((a, b) => a.name.localeCompare(b.name));
}
function filteredNotes() {
  const q = state.search.trim().toLowerCase();
  let list = state.notes.filter((n) => {
    if (state.subject !== "All" && (n.subject || "General") !== state.subject) return false;
    if (state.tag && !(n.tags || []).includes(state.tag)) return false;
    if (q) {
      const hay = [n.title, n.subject, n.content, (n.tags || []).join(" ")].join("\n").toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
  const by = {
    updated: (a, b) => new Date(b.updatedAt) - new Date(a.updatedAt),
    created: (a, b) => new Date(b.createdAt) - new Date(a.createdAt),
    title: (a, b) => a.title.localeCompare(b.title),
    pinned: (a, b) => (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0) || new Date(b.updatedAt) - new Date(a.updatedAt),
  }[state.sort] || (() => 0);
  return list.sort(by);
}

/* ---------- Rendering ---------- */
function render() {
  renderSubjects();
  renderStats();
  renderNotes();
  renderTagChip();
  // subject suggestions for the editor datalist
  $("subjectSuggestions").innerHTML = subjectsOf(state.notes)
    .map((s) => `<option value="${esc(s.name)}">`).join("");
}

function renderStats() {
  $("statNotes").textContent = state.notes.length;
  $("statWords").textContent = state.notes.reduce((n, x) => n + words(x.content) + words(x.title), 0);
  $("statSubjects").textContent = subjectsOf(state.notes).length;
  $("statKnown").textContent = state.known.size;
}

function renderSubjects() {
  const subs = subjectsOf(state.notes);
  const total = state.notes.length;
  const item = (name, color, count) => {
    const active = state.subject === name ? " active" : "";
    return `<li><button class="${active}" data-subject="${esc(name)}">
      <span class="dot" style="background:${esc(color)}"></span>${esc(name)}
      <span class="count">${count}</span></button></li>`;
  };
  $("subjectList").innerHTML =
    item("All", "#2f7d4f", total) + subs.map((s) => item(s.name, s.color, s.count)).join("");
  document.querySelectorAll("[data-subject]").forEach((btn) =>
    btn.addEventListener("click", () => { state.subject = btn.dataset.subject; render(); }));
  $("activeFilterLabel").textContent =
    state.subject === "All" ? "All notes" : `${state.subject} notes`;
}

function renderTagChip() {
  const row = $("activeTagChip");
  if (!state.tag) { row.innerHTML = ""; return; }
  row.innerHTML = `<span class="tag-chip">🏷 #${esc(state.tag)}
    <button id="clearTagBtn" aria-label="Clear tag filter">✕</button></span>`;
  $("clearTagBtn").addEventListener("click", () => { state.tag = ""; render(); });
}

function renderNotes() {
  const list = filteredNotes();
  const grid = $("notesGrid");
  grid.className = state.view === "list" ? "notes-grid list-view" : "notes-grid";
  $("resultCount").textContent =
    `${list.length} note${list.length === 1 ? "" : "s"}` +
    (state.search ? ` matching “${state.search.trim()}”` : "");

  $("emptyState").hidden = list.length > 0;
  if (list.length > 0) {
    $("emptyText").textContent = state.notes.length === 0
      ? "Create your first note to get started."
      : "Try a different search, or create a new note.";
  }

  grid.innerHTML = list.map((n) => {
    const subject = (n.subject || "General").trim() || "General";
    const preview = String(n.content || "").replace(/[#>*`]/g, "").trim();
    return `<article class="note-card" style="border-top-color:${esc(n.color || "#2f7d4f")}"
      data-open="${n.id}" tabindex="0" role="button" aria-label="Open note ${esc(n.title)}">
      <div class="note-card-top">
        <h3>${esc(n.title)}</h3>
        <button class="pin-btn ${n.pinned ? "pinned" : ""}" data-pin="${n.id}"
          title="${n.pinned ? "Unpin" : "Pin"}" aria-label="${n.pinned ? "Unpin" : "Pin"} note">${n.pinned ? "📌" : "📍"}</button>
      </div>
      <div class="note-meta">
        <span class="subject-pill" style="background:${esc(n.color || "#2f7d4f")}">${esc(subject)}</span>
        <span>${words(n.content)} words · ${readMins(n.content)} min read</span>
      </div>
      <p class="note-preview">${esc(preview || "No content yet — click to edit.")}</p>
      ${(n.tags && n.tags.length)
        ? `<div class="tag-row">${n.tags.map((t) => `<button class="tag" data-tag="${esc(t)}">#${esc(t)}</button>`).join("")}</div>` : ""}
      <div class="note-foot">
        <span>Edited ${fmtDate(n.updatedAt)}</span>
        <span class="card-actions">
          <button class="mini-btn" data-duplicate="${n.id}" title="Duplicate">⧉ Copy</button>
          <button class="mini-btn danger" data-delete="${n.id}" title="Delete">🗑 Delete</button>
        </span>
      </div>
    </article>`;
  }).join("");

  // Card interactions (stopPropagation on inner buttons)
  grid.querySelectorAll("[data-open]").forEach((card) => {
    card.addEventListener("click", () => openEditor(card.dataset.open));
    card.addEventListener("keydown", (e) => { if (e.key === "Enter") openEditor(card.dataset.open); });
  });
  grid.querySelectorAll("[data-pin]").forEach((btn) => btn.addEventListener("click", (e) => {
    e.stopPropagation();
    const n = state.notes.find((x) => x.id === btn.dataset.pin);
    if (n) { n.pinned = !n.pinned; n.updatedAt = nowISO(); saveNotes(); render(); }
  }));
  grid.querySelectorAll("[data-delete]").forEach((btn) => btn.addEventListener("click", (e) => {
    e.stopPropagation();
    const n = state.notes.find((x) => x.id === btn.dataset.delete);
    if (n && confirm(`Delete “${n.title}”? This cannot be undone.`)) {
      state.notes = state.notes.filter((x) => x.id !== n.id);
      saveNotes(); render(); toast("Note deleted");
    }
  }));
  grid.querySelectorAll("[data-duplicate]").forEach((btn) => btn.addEventListener("click", (e) => {
    e.stopPropagation();
    const n = state.notes.find((x) => x.id === btn.dataset.duplicate);
    if (n) {
      const copy = { ...n, id: uid(), title: n.title + " (copy)", tags: [...(n.tags || [])],
        createdAt: nowISO(), updatedAt: nowISO() };
      state.notes.unshift(copy); saveNotes(); render(); toast("Note duplicated");
    }
  }));
  grid.querySelectorAll("[data-tag]").forEach((btn) => btn.addEventListener("click", (e) => {
    e.stopPropagation();
    state.tag = btn.dataset.tag; render();
  }));
}

/* ---------- Editor ---------- */
function switchTab(tab) {
  state.editingTab = tab;
  document.querySelectorAll(".tab").forEach((t) => t.classList.toggle("active", t.dataset.tab === tab));
  const writing = tab === "write";
  $("noteContent").hidden = !writing;
  $("toolbar").style.visibility = writing ? "visible" : "hidden";
  $("previewPane").hidden = writing;
  if (!writing) $("previewPane").innerHTML = renderMarkdown($("noteContent").value);
}
function updateWordCount() {
  const text = $("noteContent").value;
  $("wordCount").textContent = `${words(text)} words · ${readMins(text)} min read`;
}
function openEditor(id) {
  const note = id ? state.notes.find((n) => n.id === id) : null;
  $("editorTitle").textContent = note ? "Edit note" : "New note";
  $("noteId").value = note ? note.id : "";
  $("noteTitle").value = note ? note.title : "";
  $("noteSubject").value = note ? (note.subject || "") :
    (state.subject !== "All" ? state.subject : "");
  $("noteColor").value = note ? (note.color || "#2f7d4f") : "#2f7d4f";
  $("noteTags").value = note ? (note.tags || []).join(", ") : "";
  $("noteContent").value = note ? (note.content || "") : "";
  $("notePinned").checked = note ? !!note.pinned : false;
  switchTab("write");
  updateWordCount();
  $("editorModal").hidden = false;
  setTimeout(() => $("noteTitle").focus(), 30);
}
function closeEditor() { $("editorModal").hidden = true; }

function parseTags(raw) {
  return [...new Set(String(raw || "").split(",").map((t) => t.trim().replace(/^#/, "")).filter(Boolean))];
}

$("noteForm").addEventListener("submit", (e) => {
  e.preventDefault();
  const id = $("noteId").value;
  const data = {
    title: $("noteTitle").value.trim(),
    subject: $("noteSubject").value.trim() || "General",
    color: $("noteColor").value,
    tags: parseTags($("noteTags").value),
    content: $("noteContent").value,
    pinned: $("notePinned").checked,
    updatedAt: nowISO(),
  };
  if (!data.title) return;
  if (id) {
    const note = state.notes.find((n) => n.id === id);
    if (note) Object.assign(note, data);
    toast("Note saved");
  } else {
    state.notes.unshift({ id: uid(), createdAt: nowISO(), ...data });
    toast("Note created 🎉");
  }
  saveNotes();
  closeEditor();
  render();
});

/* Toolbar formatting: wrap selection or insert at cursor */
document.querySelectorAll("[data-format]").forEach((btn) => {
  btn.addEventListener("click", () => applyFormat(btn.dataset.format));
});
function applyFormat(kind) {
  const ta = $("noteContent");
  const start = ta.selectionStart, end = ta.selectionEnd;
  const sel = ta.value.slice(start, end);
  let insert = "", cursorOffset = 0;
  switch (kind) {
    case "bold": insert = `**${sel || "bold text"}**`; cursorOffset = (sel || "bold text").length + 2; break;
    case "italic": insert = `*${sel || "italic text"}*`; break;
    case "highlight": insert = `==${sel || "highlighted"}==`; break;
    case "code": insert = `\`${sel || "code"}\``; break;
    case "heading": insert = `\n## ${sel || "Heading"}\n`; break;
    case "list": insert = `\n- ${sel || "list item"}\n- \n`; break;
    case "numbered": insert = `\n1. ${sel || "first item"}\n2. \n`; break;
    case "qa": insert = `\nQ: ${sel || "question?"}\nA: `; cursorOffset = insert.length; break;
    default: return;
  }
  ta.value = ta.value.slice(0, start) + insert + ta.value.slice(end);
  const pos = kind === "qa" ? start + insert.length : start + insert.length;
  ta.focus();
  ta.setSelectionRange(pos, pos);
  updateWordCount();
}
$("noteContent").addEventListener("input", updateWordCount);
document.querySelectorAll(".tab").forEach((t) =>
  t.addEventListener("click", () => switchTab(t.dataset.tab)));
document.querySelectorAll("[data-close-editor]").forEach((b) =>
  b.addEventListener("click", closeEditor));

/* ---------- Study mode / flashcards ---------- */
const study = { cards: [], index: 0, flipped: false };

function buildCards(notes) {
  const cards = [];
  for (const n of notes) {
    const qa = [...String(n.content || "").matchAll(/Q:\s*(.+)\nA:\s*([\s\S]*?)(?=\nQ:|$)/g)];
    if (qa.length) {
      for (const m of qa) {
        cards.push({
          key: `${n.id}:${m[1].trim().slice(0, 60)}`,
          subject: n.subject || "General", color: n.color || "#2f7d4f",
          question: m[1].trim(), answer: m[2].trim(),
        });
      }
    } else if ((n.content || "").trim()) {
      cards.push({
        key: `${n.id}:note`,
        subject: n.subject || "General", color: n.color || "#2f7d4f",
        question: n.title, answer: n.content.trim(),
      });
    }
  }
  return cards;
}

function openStudy() {
  const pool = filteredNotes().length ? filteredNotes() : state.notes;
  study.cards = buildCards(pool);
  study.index = 0;
  if (!study.cards.length) { toast("No notes to study yet — create a note first."); return; }
  $("studySource").textContent =
    `Cards from ${pool.length} note${pool.length === 1 ? "" : "s"} currently shown. ` +
    "Click a card (or press Space) to flip it.";
  $("studyModal").hidden = false;
  showCard();
}
function showCard() {
  const card = study.cards[study.index];
  if (!card) return;
  study.flipped = false;
  $("flashcard").classList.remove("flipped");
  $("cardLabel").textContent = `${card.subject} — Question`;
  $("cardAnswerLabel").textContent = `${card.subject} — Answer`;
  $("cardQuestion").textContent = card.question;
  $("cardAnswer").innerHTML = renderMarkdown(card.answer);
  $("cardCounter").textContent = `Card ${study.index + 1} of ${study.cards.length}` +
    (state.known.has(card.key) ? " · ✓ known" : "");
  $("progressBar").style.width = `${((study.index + 1) / study.cards.length) * 100}%`;
  $("knownBtn").textContent = state.known.has(card.key) ? "✓ Known — undo" : "✓ I know this";
}
function flipCard() {
  study.flipped = !study.flipped;
  $("flashcard").classList.toggle("flipped", study.flipped);
}
function stepCard(dir) {
  study.index = (study.index + dir + study.cards.length) % study.cards.length;
  showCard();
}
$("flashcard").addEventListener("click", flipCard);
$("nextCardBtn").addEventListener("click", () => stepCard(1));
$("prevCardBtn").addEventListener("click", () => stepCard(-1));
$("shuffleBtn").addEventListener("click", () => {
  study.cards.sort(() => Math.random() - 0.5);
  study.index = 0; showCard(); toast("Cards shuffled 🔀");
});
$("knownBtn").addEventListener("click", () => {
  const card = study.cards[study.index];
  if (!card) return;
  if (state.known.has(card.key)) state.known.delete(card.key);
  else { state.known.add(card.key); toast("Marked as known ✓"); }
  localStorage.setItem(KNOWN_KEY, JSON.stringify([...state.known]));
  renderStats(); showCard();
});
document.querySelectorAll("[data-close-study]").forEach((b) =>
  b.addEventListener("click", () => { $("studyModal").hidden = true; }));
$("studyBtn").addEventListener("click", openStudy);

/* ---------- Export / import ---------- */
function download(filename, text, type) {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([text], { type }));
  a.download = filename;
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 1000);
}
$("exportJsonBtn").addEventListener("click", () => {
  download("study-notes.json", JSON.stringify(state.notes, null, 2), "application/json");
  toast("Exported as JSON");
});
$("exportMdBtn").addEventListener("click", () => {
  const md = state.notes.map((n) =>
    `# ${n.title}\n\nSubject: ${n.subject || "General"} · Tags: ${(n.tags || []).map((t) => "#" + t).join(" ")}\n\n${n.content || ""}\n`
  ).join("\n---\n\n");
  download("study-notes.md", md, "text/markdown");
  toast("Exported as Markdown");
});
$("importInput").addEventListener("change", async (e) => {
  const file = e.target.files[0];
  if (!file) return;
  try {
    const data = JSON.parse(await file.text());
    const incoming = Array.isArray(data) ? data : data.notes;
    if (!Array.isArray(incoming)) throw new Error("bad format");
    const clean = incoming.filter((n) => n && typeof n.title === "string").map((n) => ({
      id: typeof n.id === "string" && n.id ? n.id + "-" + uid() : uid(),
      title: n.title,
      subject: String(n.subject || "General"),
      color: String(n.color || "#2f7d4f"),
      tags: Array.isArray(n.tags) ? n.tags.map(String) : [],
      content: String(n.content || ""),
      pinned: !!n.pinned,
      createdAt: n.createdAt || nowISO(),
      updatedAt: n.updatedAt || nowISO(),
    }));
    state.notes = [...clean, ...state.notes];
    saveNotes(); render();
    toast(`Imported ${clean.length} note${clean.length === 1 ? "" : "s"}`);
  } catch {
    toast("⚠️ Could not import that file — expected a study-notes JSON export.");
  }
  e.target.value = "";
});
$("seedBtn").addEventListener("click", () => {
  if (state.notes.length && !confirm("Replace all current notes with the sample notes?")) return;
  state.notes = seedNotes();
  state.subject = "All"; state.tag = ""; state.search = ""; $("searchInput").value = "";
  saveNotes(); render(); toast("Sample notes restored");
});

/* ---------- Header controls / theme / shortcuts ---------- */
$("newNoteBtn").addEventListener("click", () => openEditor());
$("searchInput").addEventListener("input", (e) => { state.search = e.target.value; renderNotes(); });
$("sortSelect").addEventListener("change", (e) => { state.sort = e.target.value; renderNotes(); });
$("viewSelect").addEventListener("change", (e) => { state.view = e.target.value; renderNotes(); });

function applyTheme(theme) {
  document.documentElement.dataset.theme = theme;
  $("themeBtn").textContent = theme === "dark" ? "☀️" : "🌙";
  localStorage.setItem(THEME_KEY, theme);
}
$("themeBtn").addEventListener("click", () =>
  applyTheme(document.documentElement.dataset.theme === "dark" ? "light" : "dark"));
applyTheme(localStorage.getItem(THEME_KEY) === "dark" ? "dark" : "light");

document.addEventListener("keydown", (e) => {
  const tag = document.activeElement?.tagName;
  const typing = ["INPUT", "TEXTAREA", "SELECT"].includes(tag);
  if (e.key === "Escape") {
    closeEditor();
    $("studyModal").hidden = true;
    return;
  }
  if (!$("studyModal").hidden) {
    if (e.code === "Space") { e.preventDefault(); flipCard(); }
    if (e.key === "ArrowRight") stepCard(1);
    if (e.key === "ArrowLeft") stepCard(-1);
    return;
  }
  if (typing || e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.key === "/") { e.preventDefault(); $("searchInput").focus(); }
  if (e.key.toLowerCase() === "n" && $("editorModal").hidden) { e.preventDefault(); openEditor(); }
});

/* ---------- Init ---------- */
render();
