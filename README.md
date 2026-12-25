# Rohit Kumar / fossism — portfolio maintenance guide

Hugo generates five static HTML pages. Visitors download HTML, CSS, a portrait
and local fonts. The site runs without a database, server process, API keys,
client-side JavaScript or npm. Hugo's local preview injects a live-reload script.

```text
content/*.md ──────┐
data/projects.yaml ├─ Hugo + hugo.toml ──> public/ ──> static host ──> browser
layouts/**/*.html ─┘                         ↑
static/ ────────────── copied as-is ─────────┘
```

## Where to edit

| URL or feature | Source | Notes |
| --- | --- | --- |
| `/` | `content/_index.md` | Biography, email, LinkedIn and community links |
| Homepage layout | `layouts/index.html` | Slogan, portrait markup and blog list |
| `/work/` | `content/work.md` + `data/projects.yaml` | Introduction and ordered list of projects |
| `/resume/` | `content/resume.md` + `layouts/partials/resume.html` | One-page resume, styled by `static/resume.css` to match Prit's Typst resume. The header's Resume button links directly to `/resume.pdf` and opens it in a new tab. |
| `/blog/` | `content/blog.md` + `layouts/partials/posts.html` | Markdown defines the page title. The shared HTML list supplies the links on both Home and Blog. Articles live on Bear Blog. |
| `/releases/` | `content/releases.md` | Add release dates, versions and links manually |
| Shared frame | `layouts/_default/baseof.html` | Name, title format, description, navigation, stylesheet and footer |
| Interior pages | `layouts/_default/single.html` | Renders Markdown and special Blog and Projects layouts |
| Design | `static/style.css` | Warm orange link color `#d9480f`, `.wrap`, `.container`, `.header`, `.photo`, `.slogan`, responsive media queries |
| Logo | `static/logo.png` | Black wordmark image, 234×30 px |
| Resume PDF | `static/resume.pdf` | Built from `resume/resume.typ` using Typst + the same template/fonts as Prit's resume; see below |
| Resume source | `resume/` | `resume.typ`, `modern-cv/` template and EB Garamond/Font Awesome fonts used to compile the PDF |
| Portrait | `static/rohit.png` | Replace with a square PNG of the same name. For a different filename update `layouts/index.html`. |
| Fonts | `static/fonts/` | EB Garamond WOFF files referenced by CSS and EB Garamond TTF files used by the resume page. Retain `static/OFL.txt`. The two WOFF2 files directly in `static/` are unused. |
| Settings | `hugo.toml` | Language, relative URLs, site title and disabled RSS, sitemap and taxonomy output |

`public/` is generated. Edits there disappear on rebuild. The name in the
header and footer is hardcoded independently of `hugo.toml`. Blog and Projects
layouts depend on the exact `linkTitle` values `Blog` and `Projects`. When
renaming either, also update the conditions in `single.html`. No GitHub or
Bear Blog data sync runs during builds.

### Add a project

Insert a record in `data/projects.yaml` where you want it displayed:

```yaml
- date: "Dec 2026"
  name: "your-repository"
  desc: "One sentence describing the project."
```

`name` is the repository slug under `https://github.com/fossism/`. For a
different owner, change the link construction in `single.html`.

### Update the resume PDF

`static/resume.pdf` is compiled directly from Typst, using the same
`modern-cv` template, EB Garamond font, sizes and accent color (`#1e40af`) as
Prit's resume. Edit `resume/resume.typ`, then rebuild the PDF with Typst 0.15.1:

```sh
typst compile --font-path resume/fonts resume/resume.typ static/resume.pdf
pdfinfo static/resume.pdf | grep Pages
```

Keep it to one page, then run the Hugo build and commit the updated PDF. The
web version at `/resume/` uses `layouts/partials/resume.html` and
`static/resume.css`; if you edit content there too, keep both versions in sync.

### Link a new article

Publish the article on Bear Blog, then add an item inside the existing `<ul>`
in `layouts/partials/posts.html`, newest first:

```html
<li><span class="date">24 Dec 2026</span>
  <a href="https://imrohit.bearblog.dev/your-post/">Article title</a></li>
```

### Add a page

Create `content/about.md` with the following contents, then add `"/about/"`
to the navigation `slice` in `layouts/_default/baseof.html`. The filename
determines the route. Set `linkTitle` for a shorter menu label.

```markdown
---
title: About me
linkTitle: About
---
Write the page here.
```

## Local editing

From the project root, use [Hugo](https://gohugo.io/installation/). The
version tested for this project is 0.143.0. The original session used
`/tmp/opencode/hugo` (temporary); install Hugo on your PATH for ongoing use.

```sh
hugo version
hugo server --disableFastRender
```

Open http://localhost:1313/ and save changes to refresh. Stop with Ctrl+C.
To produce a fresh production build in the generated `public/` directory:

```sh
hugo --minify --cleanDestinationDir
```

Check all five routes, mobile navigation, portrait, project links and email.
Test Hugo upgrades locally and in a preview before changing production.

## Recommended hosting: GitHub + Cloudflare Pages

1. Create an empty GitHub repository, for example `fossism/portfolio`.
   A private repo is fine. The deployed website remains public. Before your
   first commit ignore `/public/`, `/resources/_gen/`, `.hugo_build.lock`,
   `.env` and `.env.*` in `.gitignore`. Review files before pushing.
2. For a new local repository, with GitHub SSH access configured:

   ```sh
   git init -b main
   git add .gitignore README.md hugo.toml content data layouts static
   git diff --cached --stat
   git commit -m "Add Hugo portfolio"
   git remote add origin git@github.com:fossism/portfolio.git
   git push -u origin main
   ```

3. In Cloudflare, select Workers & Pages → Create application → Pages →
   Import an existing Git repository. Grant access only to the portfolio.
4. Set the root to the repository root, production branch `main`, build command
   `hugo --minify`, output `public`, and environment variable
   `HUGO_VERSION=0.143.0` for production and previews. Deploy and test the
   assigned `*.pages.dev` URL. A custom domain is optional.
5. Add a custom hostname through the project's Custom domains screen before
   editing DNS. Follow its DNS instructions, wait for certificate activation,
   and verify HTTPS. Keep existing email DNS records. If enabling RSS or
   sitemaps later, set `baseURL` in `hugo.toml` to the canonical HTTPS URL
   including the trailing slash and remove the relevant `disableKinds` entries.
6. For changes, push a branch and review the preview before merging to `main`.
   Preview URLs may be public; protect them with Cloudflare Access if needed.
   To recover from a bad deployment, roll back to a known good Pages deployment
   and revert the bad commit on GitHub so the next build keeps the fix.

### Before publishing

- Enable passkeys or two-factor authentication on GitHub, Cloudflare and the
  domain registrar. Save recovery codes offline and enable domain renewal.
- Review the public email address, portrait and biography.
- Everything under `static/` can become public, even files with no links.
  Keep credentials, drafts and private photos outside that directory.
- Recommended Cloudflare Pages headers: create `static/_headers` with the
  following text. This policy assumes the current script-free design and
  self-hosted assets. Revisit it before adding embeds, scripts or forms.

  ```text
  /*
    Content-Security-Policy: default-src 'none'; style-src 'self'; img-src 'self'; font-src 'self'; base-uri 'none'; frame-ancestors 'none'; form-action 'none'
    X-Content-Type-Options: nosniff
    X-Frame-Options: DENY
    Referrer-Policy: strict-origin-when-cross-origin
    Permissions-Policy: camera=(), microphone=(), geolocation=()
  ```

  Verify `public/_headers` exists after building and check `curl -I https://your-domain/`
  after deployment. Hugo's local server does not apply Cloudflare headers.
  Review the browser console for blocked assets and test an unknown URL.
  Add `layouts/404.html` for a custom missing-page response; without a top-level
  `404.html`, Pages can serve the homepage on unknown paths.

References: [Pages Hugo guide](https://developers.cloudflare.com/pages/framework-guides/deploy-a-hugo-site/),
[headers](https://developers.cloudflare.com/pages/configuration/headers/),
[custom domains](https://developers.cloudflare.com/pages/configuration/custom-domains/).


## License

This portfolio is open source under the MIT License. See `LICENSE`.

Third-party components retain their own licenses:
- `resume/modern-cv/LICENSE` covers the Typst resume template under
  `resume/modern-cv/`.
- `static/OFL.txt` covers the bundled fonts.
