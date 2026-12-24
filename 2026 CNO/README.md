# Christmas Night Out — 2026 Inside / Outside galleries

**2026 only:** Browse-and-download instead of family-name search. The 2025 archive is unchanged; the plan is to return to family-name search in 2027. Photos live on Squarespace; GitHub stores their URL index.

## 1. Prepare and rename

Keep an untouched backup. Work on a copy with the following structure:

```text
SantaPhotos/
  Inside/IMG_123.jpg
  Inside/IMG_124.jpg
  Out/IMG_456.jpg
```

`Outside` is also accepted instead of `Out`. JPEGs are sorted numerically by original IMG number (not capture time); numbering restarts at 1 for each location. Other filename patterns cause the script to stop rather than guess. The script does not modify image contents.

```powershell
.\rename_photos.ps1 -Folder "C:\SantaPhotos"
.\rename_photos.ps1 -Folder "C:\SantaPhotos" -Apply
```

Review the dry run first. The source filenames become `CNO_2026_IN_0001.jpg` and `CNO_2026_OUT_0001.jpg`. Already fully renamed folders are skipped; mixed names are rejected. Keep the folders separate and note each count.

## 2. Upload and extract

1. Upload inside and outside photos to separate Squarespace source galleries. If gallery limits require multiple pages, keep the existing numbering across batches. Do not re-run the renamer on batches.
2. Open each published gallery, scroll through all images, and paste `extract_gallery.js` into the browser DevTools Console.
3. The extractor reads the location and ID from the renamed CDN filename and removes the `format` size parameter. It stops on unrecognized images or conflicting IDs; if Squarespace does not preserve filenames, inspect the markup before proceeding. Do not assign IDs by page order.
4. Save all uniquely named extraction JSON files into one dedicated folder. Verify URL quality, counts, and that no unrelated images were included. Multiple source pages are supported.

## 3. Merge and validate

Run the following with **actual** inside and outside photo counts (numbers below are examples):

```powershell
.\merge_manifest.ps1 -Folder "C:\CNO\Extracted" -InsideCount 350 -OutsideCount 250
```

The merger validates location, numeric ID, filename, URL, unique IDs per location, duplicate URLs, expected counts and sequential numbering. Identical repeated records are deduplicated. It writes `cno_2026_photos_manifest.json` locally and refuses to overwrite an existing output.

Example schema (placeholder URLs only):

```json
[
  {
    "id": 1,
    "location": "inside",
    "filename": "CNO_2026_IN_0001.jpg",
    "url": "https://images.squarespace-cdn.com/example/CNO_2026_IN_0001.jpg"
  },
  {
    "id": 1,
    "location": "outside",
    "filename": "CNO_2026_OUT_0001.jpg",
    "url": "https://images.squarespace-cdn.com/example/CNO_2026_OUT_0001.jpg"
  }
]
```

## 4. Deploy and publish

- Keep `2026 CNO/cno_2026_photos_manifest.json` as `[]` until the photos are ready.
- Copy the entire `gallery_block.html` into a Squarespace HTML Code Block to replace the current search UI. With an empty manifest the page shows a coming-soon message.
- After approval, replace the **2026 CNO folder's** manifest with the validated merged file and commit to main. Do not populate the temporary root-level manifest; it exists only for the previously deployed search block. It can be removed after the new gallery is deployed and verified.
- Verify the public page displays Inside/Outside buttons with photo counts, separate pagination (48 per page), jump-to-family number in the selected location, uncropped previews and individual downloads. IDs have no leading zeroes in labels. Downloads request filenames such as `Inside_Family_1.jpg` and `Outside_Family_1.jpg`. If CORS prevents downloading, a manual save link appears; browser filenames may differ.
- Test both locations on desktop/mobile and check full-image resolution via the CDN. The extractor has not yet been validated on the actual 2026 galleries.

## Privacy

Public browsing and a public manifest are not access control. Confirm church approval and photo consent before publication. Do not publish names, private registration data, or unrelated photos.
