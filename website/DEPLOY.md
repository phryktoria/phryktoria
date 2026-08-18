<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Deploying to GoDaddy

## 1. TLS first
cPanel → **SSL/TLS Status** → enable AutoSSL for `outislabs.com` and `www`. Wait for
the certificate to issue before enabling the HTTPS redirect in `.htaccess`, otherwise
you will lock yourself out of the site.

## 2. Upload
Either route works:

**cPanel File Manager** — Settings → tick *Show Hidden Files* (otherwise `.htaccess`
and `.well-known/` are invisible and will not upload). Upload the contents of
`website/public/` into `public_html/`.

**SFTP** — create an FTP user in cPanel, then:

```bash
cd website/public
lftp -u USER,PASS sftp://outislabs.com -e "mirror -R --delete . /public_html; quit"
```

Do not upload the `website/` folder itself — the contents of `public/` go at the root
of `public_html`.

## 3. Verify
- `https://outislabs.com` loads and `http://` redirects to it
- `https://outislabs.com/.well-known/security.txt` returns plain text
- A nonsense URL returns the styled 404, not GoDaddy's
- Directory listing is off: `https://outislabs.com/assets/` returns 403 or 404
- Headers: `curl -sI https://outislabs.com | grep -i -E 'strict|content-security'`

## 4. Email
Set up `security@`, `conduct@` and `hello@outislabs.com` — either GoDaddy mailboxes or
forwarding to an existing inbox. `security@` is referenced from `security.txt`,
`SECURITY.md` and CRA documentation, so it must not bounce.

## 5. DNS notes
The domain is already at GoDaddy, so nothing to delegate. If you later move hosting,
keep the domain registration and the mail records separate from the web host to avoid a
migration taking `security@` offline.

## What not to do
- No WordPress. A CMS on shared hosting is an attack surface with no upside for five
  static pages, and a security company running a compromised WordPress is a bad day.
- No plugins, no page builders, no third-party embeds.
