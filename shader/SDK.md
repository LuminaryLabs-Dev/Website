# Shader gallery host

/shaders/ embeds the Luminary shader-viewer Web Component. The implementation, styles, catalog, shader code, export logic and release channel are owned by LuminaryLabs-Dev/Shaders under viewer/. Publish routine updates there only. The page retains its existing title, favicon, home link, keyboard shortcuts and shader-id deep links.

The small same-origin shader-viewer.js is the v1 bootstrap copied from Shaders. It resolves viewer/release.json on each new session and imports an immutable viewer bundle. Do not pin new Shaders revisions in Website. The backup-hash on the HTML element identifies only the frozen recovery snapshot, not the live catalog.

The same-origin viewer-backup.js, catalog/ and library/ form the emergency snapshot with 810 entries from Shaders ef771f279b03cab1757040745e3c77369752de01. The old gallery.js, gallery.css, studio.js and sdk/ are retained for cached clients and rollback. The new page does not load those legacy gallery modules. Do not make UI changes in these copies.

If the bootstrap protocol changes, refresh the local loader in a reviewed migration. To intentionally refresh recovery, replace the bundle and matching catalog and assets together and update backup-hash. Check both normal and outage loading. Roll back the host migration by reverting its single commit.
