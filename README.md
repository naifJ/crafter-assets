# Crafter AI — public assets

Images for the Crafter AI browser extension, served over the jsDelivr CDN.

```
https://cdn.jsdelivr.net/gh/naifJ/crafter-assets@main/<path>
```

| Folder | Holds |
|---|---|
| `templates/` | preview images for the official prompt library |
| `brand/` | logo and store artwork |

Everything here is public by design: the extension loads these images in
every user's browser. Never put anything private in this repository.

## Why not the app's own storage

Image downloads are the one cost that grows with every new user. jsDelivr
serves them from a global CDN with no bandwidth limit and no bill, which
keeps the application's own quota free for data.

## Adding images

Compress first — a 1 MB photo becomes ~32 KB with no visible loss:

```bash
tools/compress-images.sh <source-folder> <destination-folder>
```

Then commit and push. jsDelivr picks up the change within minutes.
