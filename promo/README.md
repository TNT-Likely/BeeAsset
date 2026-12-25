# Promo assets · [中文](./README.zh-CN.md)

![BeeAssets launch banner](images/hero-launch-en.png)

Artwork for BeeAssets community launches: posters, store graphics, social cards, short trailers and animated previews. Every screen in this artwork is rendered from the single-file interactive prototype at [`design/index.html`](../design/README.md), so it follows the same design tokens as the app.

## Videos (`videos/`)

| File | Format | Length | Intended for |
|---|---|---|---|
| `beeassets-launch-16x9-en.mp4` | 1920 × 1080 · 30 fps · H.264 + AAC | 16 s | Product Hunt, YouTube, X, Reddit |
| `beeassets-launch-16x9-zh.mp4` | 1920 × 1080 · 30 fps · H.264 + AAC | 16 s | Bilibili, WeChat, X (Chinese) |
| `beeassets-launch-9x16-zh.mp4` | 1080 × 1920 · 30 fps · H.264 + AAC | 15 s | Xiaohongshu, WeChat Channels, Douyin |
| `beeassets-github-preview-en.gif` | 800 × 450 · 12 fps · GIF | 16 s | Forums and threads that embed GIFs but not video |
| `beeassets-github-preview-zh.gif` | 800 × 450 · 12 fps · GIF | 16 s | Same, in Chinese |

## Images (`images/`)

| Path | Pixels | Contents |
|---|---|---|
| `hero-launch-en.png`, `hero-launch-zh.png` | 2400 × 1350 | Launch hero banner |
| `bento-overview-en.png`, `bento-overview-zh.png` | 1600 × 2000 | The whole project in one image |
| `github-social-preview-en.png`, `github-social-preview-zh.png` | 1280 × 640 | GitHub social preview / link-unfurl card |
| `store/google-play-feature-graphic-en.png`, `store/google-play-feature-graphic-zh.png` | 1024 × 500 | Google Play feature graphic |
| `xiaohongshu-3x4/` (4 files) | 1200 × 1600 | Card set for 3:4 feeds (Xiaohongshu, Jike, WeChat Moments) |
| `gallery-16x9/` (4 files) | 1920 × 1080 | Gallery set for Product Hunt and X |
| `editorial-cover-art.png` | 1344 × 756 | Text-free illustration for article headers |
| `renders/` (19 files) | 1275 × 2652 | Single phone screens on a transparent background (English / Chinese, light / dark, several accent colors), for composing new artwork |

## Embedding a file

Any file in this folder can be embedded by its raw URL on GitHub, or through jsDelivr's CDN:

```text
https://raw.githubusercontent.com/TNT-Likely/BeeAsset/main/promo/<path>
https://cdn.jsdelivr.net/gh/TNT-Likely/BeeAsset@main/promo/<path>
```

For example:

```markdown
![BeeAssets](https://raw.githubusercontent.com/TNT-Likely/BeeAsset/main/promo/images/hero-launch-en.png)
```
