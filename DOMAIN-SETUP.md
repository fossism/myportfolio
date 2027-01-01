# kumarrohit.dev: portfolio hosting, DNS and subdomain guide

This guide records the January 2027 migration from Name.com parking to
Cloudflare Pages. To publish another app, go straight to
[Add a project on a subdomain](#add-a-project-on-a-subdomain).

## Hosting: GitHub + Cloudflare Pages

- Primary URL: https://kumarrohit.dev/
- Also served at: https://www.kumarrohit.dev/
- Cloudflare Pages URL: https://rohit-kumar.pages.dev/
- GitHub repository: https://github.com/fossism/myportfolio
- Cloudflare Pages project: `rohit-kumar`

The Pages project builds from `main`. On 1 January 2027, commit `8428320`
triggered two production builds: the native GitHub integration (`github:push`)
and a GitHub webhook calling a Pages deploy hook (`deploy_hook`). The native
build succeeded. To avoid duplicates, disable the redundant push webhook in
GitHub → Settings → Webhooks after confirming native deployments work.
Verify the next push produces one production deployment. Keep the hook URL private.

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
4. Deploy and verify the assigned `*.pages.dev` URL. Use native Git integration
   first. Only configure a separate deploy hook if the native trigger is unavailable.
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
6. **Optionally list the app on `/work/`.** Add an entry to `data/projects.yaml`
   as shown below. The current template links project names to GitHub. To include a
   live demo, add a URL field in `data/projects.yaml` and render it in
   `layouts/_default/single.html`. DNS does not update this list.

Repeat for other labels such as `weather.kumarrohit.dev` pointing to
`live-weather-tracker.pages.dev`. No extra domain purchase or nameserver
change is needed. For a project hosted elsewhere, use that host's custom
domain verification and DNS instructions.

### Starting with a new repository

For example, to publish `expenses.kumarrohit.dev`, create an empty GitHub
repository named `expense-tracker`. In the new app's folder, set up
`.gitignore` first, excluding `.env`, credentials, dependencies and build
output. Review the staged files before committing.

```sh
git init -b main
git add .
git diff --cached --stat
git commit -m "Initial expense tracker"
git remote add origin https://github.com/fossism/expense-tracker.git
git push -u origin main
```

For an existing repository, skip initialization. In Cloudflare → Workers &
Pages → Create application → Pages → Connect to Git, select the repository,
grant access to it and choose `main`. Set the app's root directory and check
its build configuration against these common defaults:

| Framework | Build command | Output directory |
| --- | --- | --- |
| React or Vue with Vite | `npm run build` | `dist` |
| Static Astro | `npm run build` | `dist` |
| Hugo | `hugo --minify` | `public` |
| Next.js with `output: 'export'` | `npm run build` | `out` |
| Plain HTML, CSS and JS | No build | Folder containing `index.html` |

Server-rendered apps and APIs may need Workers or another backend. After the
first deployment, test the assigned Pages URL, then attach the subdomain
using the procedure above. Use the actual assigned hostname in DNS.

### Suggested addresses

Only `@` and `www` were configured during this setup. The following addresses
are examples for future projects.

| Address | Project or target |
| --- | --- |
| `qr.kumarrohit.dev` | `opensourceqr.pages.dev` |
| `weather.kumarrohit.dev` | `live-weather-tracker.pages.dev` |
| `gec.kumarrohit.dev` | `explore-gec-sheikhpura.pages.dev` |
| `expenses.kumarrohit.dev` | Expense tracker |
| `laptop.kumarrohit.dev` | Laptop Finder |
| `blog.kumarrohit.dev` | Personal blog |
| `docs.kumarrohit.dev` | Documentation |
| `api.kumarrohit.dev` | Backend API |
| `lab.kumarrohit.dev` | Experiments |

To list a project on the portfolio, insert a record in `data/projects.yaml`
in the desired display order. The name must match the repository slug.

```yaml
- date: "Jan 2027"
  name: "expense-tracker"
  desc: "Track monthly expenses and spending by category."
```

## Maintenance and diagnosis

- Renew the registration at Name.com. The Cloudflare Free plan does not
  cover domain renewal. Keep recovery codes offline and enable two-factor
  authentication on Name.com, Cloudflare and GitHub.
- If the wrong site appears, compare the Pages project, its GitHub repository,
  the production branch and the hostname under Custom domains. Test the
  `pages.dev` URL first to separate build problems from DNS problems.
- If HTTPS fails, check DNS delegation, the custom domain status and certificate
  activation. Check for stale records before changing anything. Do not disable
  certificate validation to make a failed check pass.
- If a push does not deploy, compare its commit ID to the latest Pages
  deployment and review build logs and GitHub App repository access. If two
  builds start, check the native integration and webhook as described above.
- Test the site's assets and security headers after changes. Hugo's local
  preview does not apply `static/_headers`. Keep secrets out of `static/`,
  the repository, public documentation and deployment logs.

```sh
dig +short kumarrohit.dev
curl -I https://kumarrohit.dev/
curl -I https://www.kumarrohit.dev/
```

Additional tools: [Google Public DNS](https://dns.google/),
[DNS Checker](https://dnschecker.org/) and [SSL Labs](https://www.ssllabs.com/ssltest/).

References: [Pages Hugo guide](https://developers.cloudflare.com/pages/framework-guides/deploy-a-hugo-site/),
[headers](https://developers.cloudflare.com/pages/configuration/headers/),
[custom domains](https://developers.cloudflare.com/pages/configuration/custom-domains/).
