# kora_crafting agent guide

kora_crafting adds in-game crafting stations and recipes managed through a Kora NUI creator and stored in MySQL. Shared config and constants live in `shared/`, client targets/menu/creator in `client/`, and schema/data/callbacks/crafting/logs in `server/`; `client/fft_hooks.lua` is an optional dev-only client hook.

## Documentation

User-facing documentation lives in `.workspace/docs/` (Markdown, published via the Kora Docusaurus site, kora_docs_next). Read `.workspace/docs/index.md` first for an overview and the documentation map. Layout: `index.md` (hub), `installation.md`, `how-to-use.md`, `commands.md` (`/craftCreator`, `craftLogs`), `api/` (`index.md` plus `skills-integration.md` for `Config.Skills`), and topic pages (`configuration`, `creator`, `crafting`, `items`, `exports`, `events`, `database`, `troubleshooting`). Update the page that matches the change.

When you add, change, or remove a feature, config option, command, export, event, item, permission, or database table/column, update the matching page in `.workspace/docs/` in the same change. Keep docs accurate to the code; do not document behaviour that does not exist.

Docs rules: plain Markdown with `title`/`sidebar_position` front matter (no `id`/`slug`), relative links only between docs pages, assets inside `.workspace/docs/`, fenced code blocks with a language, and no raw `<`, `>`, `{`, `}` outside code (pages are parsed as MDX). The release version comes from `fxmanifest.lua`'s `version` field.

Docs live in `.workspace/docs/`, kora_qa scenarios in `.workspace/qa/` (`qa_feature '.workspace/qa/*.feature'`), internal notes in `.workspace/notes/`. Release notes live in `.workspace/patchnotes.md` and `.workspace/CHANGELOG.md`; the server version check is `server/kora_versioncheck.lua`, and the optional FFT hooks are `client/fft_hooks.lua` and `server/fft_hooks_server.lua` where present.

## Shared contribution standards

Read [CONTRIBUTING.md](.github/CONTRIBUTING.md) before editing. Humans and agents follow
the same Kora standards and self-contained local Lua checks. Preserve the domain
constraints above and in module guides; record policy conflicts explicitly.

Copyright © 2026 Kora Framework (new contribution guidance).
