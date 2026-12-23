# Christmas Night Out — 2026 Gallery (temporary exception)

For **2026 only**, Live The Life Church uses a browse-and-download gallery instead of the previous family-name search. Preserve `../2025 CNO/new_search.html`, `../2025 CNO/old_search.html`, the 2025 manifests, and the original extraction workflow for the planned return to search in 2027.

## Workflow

1. Keep an untouched backup of the finalized photo dump.
2. Optionally bulk rename a **copy** of the photos using `rename_photos.ps1` (dry-run first).
3. Upload photos to one or more Squarespace galleries; photos stay hosted on Squarespace CDN, not GitHub.
4. On each **live gallery page**, scroll through every photo and run `extract_gallery.js` in browser DevTools Console to download a JSON candidate list.
5. Verify the extracted photo count, URL quality, and order. If multiple galleries, merge their JSON arrays in desired display order, deduplicate actual duplicate URLs, and renumber IDs sequentially.
6. Replace the existing **2026 CNO folder's** `cno_2026_photos_manifest.json` with the validated array. Until then leave its current `[]` unchanged.
7. Replace the deployed Squarespace search Code Block with the complete HTML from `gallery_block.html`. While the manifest is empty it will show the coming-soon message. Test desktop, mobile, downloads and lightbox.
8. In 2027 restore the original family-name search system rather than reusing this year's special-case gallery.

## Files

- `gallery_block.html`: single Squarespace HTML Code Block, includes CSS and JavaScript. Loads the manifest in this folder.
- `extract_gallery.js`: candidate CDN URL extractor for Squarespace gallery pages; review output before upload.
- `rename_photos.ps1`: Windows PowerShell optional bulk rename, dry-run by default, names `CNO_2026_0001.jpg` etc.
- `example_manifest.json`: illustrative entries, **not live photos**.

## Gallery

48 photos per page; responsive grid (4 desktop, 2 mobile), uncropped previews, lightbox, numbered pagination, and Jump to Family #. Numbering refers to **each photo**, not necessarily a unique family. Cards show `Family 1`, `Download Family 1`. On successful cross-origin browser download the suggested filename is `Family_1.jpg`; if the CDN disallows cross-origin fetch, the browser opens the original for manual saving.

## Manifest

The live file remains at `cno_2026_photos_manifest.json` in `2026 CNO/`. Valid example:

```json
[
  {"id":1,"filename":"CNO_2026_0001.jpg","url":"https://images.squarespace-cdn.com/example/CNO_2026_0001.jpg"},
  {"id":2,"filename":"CNO_2026_0002.jpg","url":"https://images.squarespace-cdn.com/example/CNO_2026_0002.jpg"}
]
```

Validate unique sequential IDs and working full-image CDN URLs. Avoid using Squarespace thumbnail URLs or unrelated site assets. Gallery markup can differ between Squarespace layouts; test extractor results against the live gallery before publishing.

## Privacy

Publicly browsable images and the public GitHub manifest are **not private**, even if a Squarespace page is hidden from navigation. Obtain leadership approval and follow photo consent/child safety policies before publishing; use an access-controlled delivery system if public browsing is not authorized.

The root-level 2026 empty manifest is temporarily retained for the already-deployed search block. After deploying the new gallery block, remove that compatibility copy; publish photos only to the manifest in this folder.
