<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# outislabs.com

The company website. Deliberately a static site: no build step, no framework, no
runtime. It uploads to GoDaddy shared hosting as files and works.

```
website/
├── public/          <- upload the CONTENTS of this to public_html
│   ├── index.html          company front page
│   ├── phryktoria.html     the product
│   ├── security.html       coordinated disclosure policy
│   ├── privacy.html        DRAFT — needs counsel
│   ├── imprint.html        DRAFT — complete on incorporation
│   ├── 404.html
│   ├── .htaccess           HTTPS redirect, security headers, no directory listing
│   ├── robots.txt, sitemap.xml
│   ├── .well-known/security.txt
│   └── assets/{css,js,img}
└── DEPLOY.md        step-by-step for GoDaddy cPanel
```

## Rules

- **No third-party requests. None.** No Google Fonts, no analytics, no CDN, no embedded
  video. Hotlinking Google Fonts has been held to breach the GDPR in Germany, and for a
  security company the argument matters more than the convenience. The CSP in `.htaccess`
  enforces this — if you add an external resource, the page breaks. That is intentional.
- If you ever want a webfont, self-host the files under `assets/fonts/` and add
  `font-src 'self'` — already permitted.
- Keep `security.txt` current. `Expires` is one year out; a lapsed security.txt reads as
  an abandoned project.
- The privacy and legal notice pages carry `[TODO]` markers. They must be completed and
  reviewed before the site is announced, not after.

## Editing

Plain HTML. The masthead and footer are duplicated across pages — with five pages that
is cheaper than introducing a build step. If it grows past ten pages, move to a static
generator and revisit this decision in an ADR.
