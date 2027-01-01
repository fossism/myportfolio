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

## Hosting: GitHub + Cloudflare Pages

- Primary URL: https://kumarrohit.dev/
- Also served at: https://www.kumarrohit.dev/
- Cloudflare Pages URL: https://rohit-kumar.pages.dev/
- GitHub repository: https://github.com/fossism/myportfolio
- Cloudflare Pages project: `rohit-kumar`

The Pages project builds from `main`. A GitHub repository push webhook calls
the project's Cloudflare Pages deploy hook, so every push to `main` builds and
deploys automatically. The deploy hook URL is stored only in the GitHub webhook
settings; removing that webhook or the Cloudflare deploy hook stops automatic
deployments until it is recreated.

| Setting | Value |
| --- | --- |
| Root directory | `/` |
| Production branch | `main` |
| Build command | `hugo --minify --cleanDestinationDir` |
| Build output directory | `public` |
| Environment variables | `HUGO_VERSION=0.143.0`, `HUGO_ENV=production` (Production and Preview) |

To recreate the project from scratch:

1. In Cloudflare, open Workers & Pages → Create → Pages → Connect to Git.
2. Authorize the Cloudflare GitHub App for `fossism/myportfolio`.
3. Use the settings in the table above.
4. Deploy and verify the assigned `*.pages.dev` URL. The current project uses a
   GitHub `push` webhook linked to a Cloudflare deploy hook because Cloudflare's
   GitHub App is not granted access to this repository. If you grant the app
   access to `fossism/myportfolio`, you can remove the deploy-hook webhook and
   use Cloudflare's native Git integration.
5. A custom domain is optional; add it through the project's Custom domains
   screen before editing DNS, wait for certificate activation, and verify
   HTTPS.
6. Keep `baseURL = "https://kumarrohit.dev/"` in `hugo.toml`. If enabling
   RSS or sitemaps later, remove the relevant `disableKinds` entries.

For changes, push a branch and review the preview before merging to `main`.
With the deploy-hook setup, pushes trigger production builds; native Git
integration adds preview deployments for other branches. Preview URLs may be
public; protect them with Cloudflare Access if needed. To recover from a bad
deployment, roll back to a known good Pages deployment and revert the bad commit
on GitHub so the next build keeps the fix.

## How kumarrohit.dev was connected

Verified on 1 January 2027: Cloudflare marked the zone and both custom domains
**Active**. HTTPS requests to the root, `www` and the Pages URL returned HTTP
200 and the portfolio title. Both custom addresses serve the site directly;
there is no redirect from `www` to the root.

| Where | What to manage |
| --- | --- |
| [Name.com](https://www.name.com/) | Registration, renewal, domain lock and nameserver delegation |
| [Cloudflare](https://dash.cloudflare.com/) → `kumarrohit.dev` → DNS → Records | Live DNS records, including future subdomains |
| Cloudflare → Workers & Pages → `rohit-kumar` | Portfolio builds, deployments and custom domains |
| [GitHub](https://github.com/fossism/myportfolio) | Hugo source, commits and deployment webhook |

### Setup history and troubleshooting

These are the steps taken for this domain. For a new project under the same
domain, skip directly to [Add a project on a subdomain](#add-a-project-on-a-subdomain).

1. **Verify the existing deployment.** The repository's `main` commit matched
   the deployed commit on `rohit-kumar.pages.dev`. The Hugo `baseURL` was
   already correct. Setting `baseURL` tells Hugo how to build links; DNS and
   HTTPS still have to be configured separately.
2. **Check the starting DNS state.** Name.com was authoritative. The root and
   `www` resolved to a parking address, and HTTPS failed. The registrar's DNS
   list was empty. No existing mail records or DNSSEC delegation were found.
   Before moving another domain, inventory all records, including MX, TXT,
   DKIM, DMARC and other subdomains. Preserve them and check for a DS record
   at the registrar before switching nameservers.
3. **Select the account that owns the Pages project.** The first Brave session
   used a different Cloudflare account. Dashboard links failed or showed the
   wrong projects. Signing in to the correct account in a private window
   resolved this. Check the project name and linked repository before editing DNS.
4. **Register both hostnames with Pages.** In Workers & Pages → `rohit-kumar`
   → Custom domains, attach `www.kumarrohit.dev` and `kumarrohit.dev`
   separately. This lets Pages route requests and provision HTTPS certificates.
5. **Understand the failed shortcut.** While Name.com still hosted DNS, a
   `www` CNAME pointing to `rohit-kumar.pages.dev` worked. An ANAME at the
   root pointed to the same destination and returned the expected IPs, but
   Pages reported **CNAME record not set**. The ANAME returned IP addresses
   rather than the alias Pages needed to verify. Cloudflare requires the
   root domain to be a zone in the account hosting the Pages project.
   Skip this temporary ANAME step when repeating the setup.
6. **Add the domain to Cloudflare.** Choose Add a domain, enter
   `kumarrohit.dev`, choose automatic DNS import and the Free plan. Review
   the results before changing nameservers. The scan imported two A and two
   AAAA records from the temporary ANAME. These were snapshots of Cloudflare
   IPs. We removed those four imported root records, kept the `www` CNAME
   and created the root CNAME shown below. Never copy those IPs into DNS.
7. **Delegate DNS at Name.com.** Under My Domains → `kumarrohit.dev` →
   Manage Nameservers, replace the previous set with the two nameservers
   assigned to this zone: `elias.ns.cloudflare.com` and `raina.ns.cloudflare.com`.
   Save the entire list. These values are specific to this zone. For another
   domain, use the pair shown in its Cloudflare overview. The registration
   stays at Name.com; future DNS edits belong in Cloudflare.
8. **Activate and verify.** In Cloudflare, select **I updated my nameservers**
   and **Check nameservers now**. The public NS records changed before the
   dashboard finished verification. The root initially failed its TLS handshake
   while `www` was already working. Wait for the zone and both Pages domains
   to become Active. Check HTTPS separately for each hostname: `.dev` browsers
   require HTTPS, so an HTTP-only test is insufficient.

### Current Cloudflare DNS records

| Type | Name | Target | Proxy | TTL |
| --- | --- | --- | --- | --- |
| CNAME | `@` (root) | `rohit-kumar.pages.dev` | Proxied | Auto |
| CNAME | `www` | `rohit-kumar.pages.dev` | Proxied | Auto |

Cloudflare flattens the root CNAME. Public queries can return IP addresses
even when the dashboard correctly shows a CNAME. Check the dashboard for the
target and use these commands to test the public result:

```sh
dig +short NS kumarrohit.dev
for host in kumarrohit.dev www.kumarrohit.dev rohit-kumar.pages.dev; do
  curl -fsSL -o /dev/null -w '%{http_code} %{url_effective}\n' "https://$host/"
  curl -fsSL "https://$host/" | grep -o '<title>[^<]*'
done
```

Expect the two assigned nameservers, HTTP 200 and the Rohit Kumar portfolio
title. A request with the default Python urllib user agent returned 403 during
testing, while curl returned 200. If only an automated client fails, inspect
Cloudflare Security Events for that request before changing DNS.

## Add a project on a subdomain

Example: publish OpenQR at `qr.kumarrohit.dev`. This example is a proposed
address. The portfolio setup only created the root and `www` mappings.

1. **Choose the project.** In the same Cloudflare account, open Workers &
   Pages → `opensourceqr`. Verify `https://opensourceqr.pages.dev/` serves
   the intended app. For a new app, first create a Pages project, connect
   its own GitHub repository and production branch, set its build command
   and output folder, and deploy. For example, a default static Vite app
   commonly uses `npm run build` and `dist`; use the app's actual settings.
2. **Check the name is free.** In `kumarrohit.dev` → DNS → Records, search
   for `qr`. If another service uses it, choose a different label. Leave
   `@`, `www`, mail records and the registrar's nameservers alone.
3. **Attach the hostname to the app.** In **`opensourceqr` → Custom domains
   → Set up a custom domain**, enter `qr.kumarrohit.dev`. Confirm the DNS
   change. Pages normally creates the record automatically in the same
   account. If prompted to create it manually, add a CNAME named `qr`
   targeting `opensourceqr.pages.dev` with automatic TTL. Use the hostname
   alone, without `https://` or a path. Creating DNS alone skips Pages routing.
4. **Verify the app.** Wait for Active, then open `https://qr.kumarrohit.dev/`
   and run `curl -I https://qr.kumarrohit.dev/`. Check the actual app, assets
   and deep links. Update any app-specific public URL, OAuth callback URLs
   or allowed origins that still reference the preview domain.
5. **Test independent deployments.** Push a normal change to the app's
   production branch. Confirm the new commit appears in that project's
   Deployments tab. Each project needs its own Git integration or deploy
   hook. Keep webhook URLs private. The portfolio's hook only builds the
   portfolio.
6. **Optionally list the app on `/work/`.** Follow [Add a project](#add-a-project)
   above. The current template links project names to GitHub. To include a
   live demo, add a URL field in `data/projects.yaml` and render it in
   `layouts/_default/single.html`. DNS does not update this list.

Repeat for other labels such as `weather.kumarrohit.dev` pointing to
`live-weather-tracker.pages.dev`. No extra domain purchase or nameserver
change is needed. For a project hosted elsewhere, use that host's custom
domain verification and DNS instructions.

## Before publishing

- Enable passkeys or two-factor authentication on GitHub, Cloudflare and the
  domain registrar. Save recovery codes offline and enable domain renewal.
- Review the public email address, portrait and biography.
- Everything under `static/` can become public, even files with no links.
  Keep credentials, drafts and private photos outside that directory.
- Security headers live in `static/_headers`. This policy assumes the current
  script-free design and self-hosted assets. Revisit it before adding embeds,
  scripts or forms.
- After deployment, check `curl -I https://rohit-kumar.pages.dev/` for the
  headers. Hugo's local server does not apply Cloudflare headers. Review the
  browser console for blocked assets and test an unknown URL.
- Add `layouts/404.html` for a custom missing-page response; without a top-level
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
