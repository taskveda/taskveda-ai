# 📚 Study Notes App

A simple, private study-notes web app. Create and organise notes by subject and
tag, search them instantly, preview them with Markdown, and revise them as
flashcards. Everything is stored in your browser (`localStorage`) — no account,
no server, no dependencies.

## Run it

Just open `index.html` in any modern browser, **or** serve the folder locally:

```bash
# from this directory
python3 -m http.server 8000
# then visit http://localhost:8000
```

No build step, no `npm install` — it's plain HTML/CSS/JavaScript.

## Features

- **Notes** — create, edit, duplicate, pin, and delete notes
- **Subjects & tags** — colour-coded subjects in the sidebar with counts;
  click a tag on any card to filter by it
- **Search & sort** — instant search across titles, bodies, subjects and tags;
  sort by recently updated/created, title, or pinned-first; grid or list view
- **Markdown editor** — formatting toolbar (bold, italic, highlight, headings,
  lists, code, Q/A pairs), live word count / reading time, and a Preview tab
- **🃏 Study mode (flashcards)** — flip cards with click or `Space`, navigate
  with arrow keys, shuffle, and mark cards you know (remembered between visits).
  Write `Q: …` / `A: …` pairs in a note to turn each pair into a card; notes
  without pairs become one card each (title = question, body = answer)
- **Dark mode** — toggle in the header, remembered between visits
- **Export / import** — download all notes as JSON or Markdown, and import a
  JSON backup back in
- **Keyboard shortcuts** — `/` to search, `N` for a new note, `Esc` to close

## Files

| File | Purpose |
| --- | --- |
| `index.html` | Page structure, editor & study-mode dialogs |
| `style.css` | All styling (light/dark themes, responsive layout) |
| `app.js` | App logic: storage, rendering, Markdown, flashcards, import/export |

On first load the app seeds five sample notes (Biology, History, Maths, Spanish,
English). Use **↺ Restore sample notes** in the sidebar to bring them back.

> Privacy note: notes never leave your browser unless you export them.
