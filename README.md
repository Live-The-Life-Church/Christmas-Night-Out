# Christmas Night Out — Santa Photo Distribution

**Live The Life Church (LTL)** | Annual photo distribution system

## Annual folders

- [2025 CNO](2025%20CNO/) — archived family-name search scripts, original extraction script and both 2025 manifests.
- [2026 CNO](2026%20CNO/) — temporary Inside/Outside browse-and-download gallery, operating instructions, extractor, renaming and manifest merging scripts, and 2026 manifest.

For 2026 only, families choose Inside or Outside and browse independently numbered photos. The plan is to return to family-name search in 2027. Photos remain hosted on Squarespace; GitHub stores the manifest and code.

**2026 manifest:** `https://raw.githubusercontent.com/Live-The-Life-Church/Christmas-Night-Out/main/2026%20CNO/cno_2026_photos_manifest.json`

The root-level empty 2026 manifest is temporarily retained for compatibility with the already-deployed Squarespace search block. Remove it after deploying the updated gallery block; populate only the manifest in `2026 CNO/`.

## Original operating guide (historical)

The following guide describes the original search workflow; its old paths and 2026 search instructions are historical. Use the annual folder documentation for current deployment.

# Christmas Night Out --- Santa Photo Distribution

**Live The Life Church (LTL)** \| Annual photo distribution system

## Overview

Christmas Night Out (CNO) provides complimentary Santa photos to attending families. This repository supports the distribution of those photos through the church's Squarespace website without requiring an individual blog post or webpage for every family.

With approximately 600--800 families, the previous blog-based process required significant manual effort. The manifest-based system separates photo hosting, searchable metadata, and the public-facing search interface, making annual deployment and maintenance simpler.

## Architecture

``` mermaid
flowchart TD
    A[Final edited photo dump] --> B[Squarespace gallery]
    B --> C[Browser console extraction]
    C --> D[JSON manifest in GitHub]
    D --> E[Squarespace search page]
    E --> F[Matching family photo gallery]
    B --> G[Squarespace CDN]
    G --> F
    F --> H[Family photo downloads]
```

  -----------------------------------------------------------------------------------------
  Component                           Responsibility
  ----------------------------------- -----------------------------------------------------
  Squarespace gallery                 Upload and host finalized photos

  Squarespace CDN                     Serve photo files

  Browser console extraction          Collect photo URLs and family identifiers

  GitHub                              Store annual JSON manifests and search code backups

  Squarespace HTML Code Block         Render the search interface and matching photos

  Client-side JavaScript              Fetch the manifest, match names and render results
  -----------------------------------------------------------------------------------------

**GitHub does not host the actual photographs.** It hosts the index that references photos stored on Squarespace. No additional application server or database is required by the current design.

## Repository organization

Repository: [Live-The-Life-Church/Christmas-Night-Out](https://github.com/Live-The-Life-Church/Christmas-Night-Out)

``` text
Christmas-Night-Out/
├── README.md
├── cno_2025_photos_manifest.json
├── cno_2026_photos_manifest.json
└── cno_2026_search_block.html
```

The tree illustrates the intended organization. The search block is backed up in GitHub; confirm its actual filename before relying on the example above. Additional historical files may exist. The extraction script should also be backed up once recovered or finalized.

## Manifest format

Each entry represents one photograph, not one family. Multiple entries may share the same family identifier.

``` json
[
  {
    "url": "https://images.squarespace-cdn.com/example/photo-01.jpg",
    "caption": "DOE JOHN",
    "lastName": "DOE",
    "firstName": "JOHN",
    "familyId": "DOE_JOHN"
  },
  {
    "url": "https://images.squarespace-cdn.com/example/photo-02.jpg",
    "caption": "DOE JOHN",
    "lastName": "DOE",
    "firstName": "JOHN",
    "familyId": "DOE_JOHN"
  }
]
```

The names and URLs above are illustrative placeholders, not actual family records.

  Field         Purpose
  ------------- ---------------------------------------------------
  `url`         Direct photo URL; required for rendering
  `caption`     Searchable family description
  `lastName`    Family last name
  `firstName`   Registered first name
  `familyId`    Consistent identifier for grouping and validation

The previous search implementation also accepts `image` or `src` as URL aliases and `family` as a family ID alias. Prefer the canonical fields above for new manifests. Family IDs are metadata; the existing search matches caption, first name and last name, not the ID itself.

### Empty manifest

Before photographs are ready, publish a valid empty JSON array:

``` json
[]
```

Do not leave the file blank or delete it. The 2026 interface displays a coming-soon message and disables search when no valid photo entries are available. Once populated, the manifest enables search on a subsequent page load without requiring another Squarespace code deployment.

### 2026 manifest endpoint

``` text
https://raw.githubusercontent.com/Live-The-Life-Church/Christmas-Night-Out/main/2026%20CNO/cno_2026_photos_manifest.json
```

The Squarespace script uses this raw URL, not the GitHub repository's normal file-view page.

## Public search experience

Families visit the Santa Photos page on the church website, enter a last name or full name, and select **Search** or press Enter. Matching photographs are rendered in an inline responsive gallery with individual download controls.

The existing search implementation normalizes case, accents and whitespace and requires every whitespace-separated search token to match somewhere in the combined name and caption metadata. For example, `Doe`, `Doe John`, and `John Doe` can match the example records above. Partial name matching is supported; a comma-separated query is not guaranteed to match because punctuation is not removed by the original normalization routine.

No-match searches display an explanatory message. Clearing the query and submitting collapses the results. The download routine attempts a browser download and uses a fetch-based download with a new-tab fallback where necessary. Actual download behavior depends on browser and CDN policies.

## Annual operating procedure

### Phase 1 --- Prepare the website

1.  Preserve the previous year's manifest and search code.
2.  Create `cno_YYYY_photos_manifest.json` containing `[]`.
3.  Commit the new manifest to the repository's `main` branch.
4.  Open the raw manifest URL and confirm that it returns the empty array.
5.  Update the annual search block's `MANIFEST_URL` and coming-soon year.
6.  Back up the updated search block in GitHub.
7.  Replace the existing Squarespace search Code Block with the complete HTML, CSS and JavaScript. Select HTML mode and disable Display Source.
8.  Save and verify the published page outside the Squarespace editor, preferably in a private browser window.

### Phase 2 --- Process the photographs

1.  Obtain the final edited photo dump from the photography team.
2.  Preserve an original copy and confirm how family names are associated with the images.
3.  Upload the photographs to the designated Squarespace gallery or galleries.
4.  Ensure each photograph can be associated with the correct family through its available metadata or a verified mapping. Do not assume the original filename is always exposed in the rendered gallery.
5.  Open the published gallery and run the approved browser console extraction script to collect CDN URLs and family metadata.
6.  Generate the annual JSON manifest locally.
7.  Review missing identifiers, duplicate URLs, incorrect family associations and broken links before publishing.
8.  Verify that extracted URLs deliver the intended download resolution; do not assume a thumbnail URL is the original image.

**Extraction status:** The original extraction script has not yet been recovered or verified for 2026. Inspect the current gallery markup and metadata before recreating it. If the gallery uses pagination or lazy loading, verify that extraction covers every uploaded photo, not just currently visible items.

### Phase 3 --- Publish and validate

1.  Replace the empty annual manifest with the validated JSON array and commit it to GitHub.
2.  Confirm that the raw URL returns the updated JSON.
3.  Reload the public Squarespace search page and verify that the coming-soon message disappears and search becomes available.
4.  Test known families, families with multiple photos, shared surnames, mixed-case searches, and nonexistent names.
5.  Test photo downloads on desktop and mobile devices.
6.  Compare the manifest photo count against the expected upload count and investigate discrepancies.
7.  Announce availability only after validation is complete.

## Troubleshooting

  -------------------------------------------------------------------------------------------------------------------------------------------------------------------------
  Symptom                             Checks
  ----------------------------------- -------------------------------------------------------------------------------------------------------------------------------------
  Coming-soon message remains         Confirm manifest is populated, correct year URL is deployed, entries contain valid URLs, and cached responses are not stale.

  Manifest fails to load              Check raw URL, repository accessibility, JSON syntax, network errors and browser console.

  Known family has no results         Inspect caption/name fields, spelling, punctuation and manifest completeness.

  Missing photos                      Compare source inventory, gallery uploads and extracted manifest counts; check pagination and lazy loading.

  Broken image                        Open the CDN URL directly and verify the source image remains available.

  Download opens a new tab            Browser or CDN restrictions may prevent a direct download; verify the fallback and image quality.

  Script does not run                 Check HTML mode, Display Source setting, Squarespace plan support for embedded scripts and the published page outside editing mode.

  Results appear clipped              Review the existing expanded results container's maximum height and overflow styles, especially for large result sets.
  -------------------------------------------------------------------------------------------------------------------------------------------------------------------------

### Browser console diagnostic

On the published search page, open Developer Tools and run:

``` javascript
window.__familyPhotoSearch
```

The original search block exposes this debugging object with `manifestLength` and `doSearchRaw`. If available in the deployed version, inspect the loaded count:

``` javascript
window.__familyPhotoSearch?.manifestLength
```

An undefined result is not proof of a missing manifest: the script may not have initialized or the deployed version may not expose the helper. Inspect console errors and the Network tab. This diagnostic is for the search page, not the gallery extraction script.

## Privacy and maintenance

Family names and photographs, including photographs of children, require appropriate handling. A public JSON manifest exposes the indexed names and photo URLs to anyone who retrieves it. Client-side search is a convenience feature, not authentication or authorization. Hiding a gallery from navigation or password-protecting the search page does not independently protect a publicly accessible manifest or CDN URLs.

-   Confirm church-approved consent, publication and retention policies before releasing photos.
-   Include only metadata needed for distribution; never add contact details, credentials or private registration records.
-   Avoid exposing real family records in documentation, screenshots or debugging examples.
-   Establish an annual availability and removal process. Removing a manifest entry does not necessarily remove the underlying photo, cached copies or Git history.
-   If family-specific privacy is required, use an authenticated or individually authorized delivery design rather than relying on this public search architecture.

## 2026 deployment status

Status as of December 13, 2026, based on administrator confirmation and the deployed page screenshot.

-   [x] Create the empty 2026 manifest in GitHub.
-   [x] Update the Squarespace search block for 2026.
-   [x] Back up the search block in GitHub.
-   [x] Deploy the updated search block to Squarespace.
-   [x] Confirm the coming-soon message is displayed.
-   [ ] Receive the finalized photo dump.
-   [ ] Recover or recreate and test the extraction script.
-   [ ] Upload photos and generate the populated manifest.
-   [ ] Publish and validate search activation and downloads.
-   [ ] Announce photo availability.

## Support and handoff

Website support: **online@ltl.church** (as displayed on the Santa Photos page).

Future maintainers should retain the annual search block, manifest, extraction script and operating instructions together in this repository. Record any changes to the Squarespace gallery structure or manifest schema before the next event. The public-facing search page should ordinarily require only an annual manifest URL and year update, unless the hosting platform or requirements change.
