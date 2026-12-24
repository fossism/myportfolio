#import "modern-cv/lib.typ": *

#show: resume.with(
  author: (
    firstname: "Rohit Kumar",
    lastname: "",
    email: "fossrohit@gmail.com",
    phone: "+91 8235103450",
    github: "fossism",
    linkedin: "rohitfoss",
    website: "https://imrohit.bearblog.dev",
    address: "Bihar, India",
    positions: (
      "Open Source Developer",
      "Go · TypeScript · FOSS Communities"
    )
  ),
  profile-picture: none,
  date: datetime.today().display("[month repr:long] [day], [year]"),
  accent-color: rgb("#1e40af"),
  font: ("EB Garamond", "Georgia", "Times New Roman", "Liberation Serif"),
  header-font: ("EB Garamond", "Georgia", "Times New Roman"),
  show-footer: false,
  paper-size: "a4"
)

#set text(fill: rgb("#191919"))

#let dark-ink = rgb("#141414")

#let resume-entry(
  title: none,
  location: "",
  location-link: none,
  date: "",
  description: "",
  title-link: none,
) = {
  let title-content = if title-link != none {
    link(title-link)[#title #text(size: 8pt, fill: rgb("#5d5d5d"))[↗]]
  } else {
    title
  }
  let location-content = if location-link != none {
    link(location-link)[#location]
  } else {
    location
  }
  block(above: 0.55em, below: 0.3em)[
    #pad[
      #justified-header(title-content, location-content)
      #if description != "" or date != "" [
        #block[
          #box(width: 1fr)[
            #align(left)[
              #text(fill: dark-ink, size: 10pt, weight: "regular")[
                #description
              ]
            ]
          ]
          #box(width: 1fr)[
            #align(right)[
              #text(fill: dark-ink, size: 10pt, weight: "regular")[#date]
            ]
          ]
        ]
      ]
    ]
  ]
}

#let resume-item(body) = {
  set text(
    size: 10pt,
    style: "normal",
    weight: "regular",
    fill: dark-ink,
  )
  set block(
    above: 0.5em,
    below: 0.65em,
  )
  set par(leading: 0.5em)
  block(above: 0.3em)[
    #body
  ]
}

= Summary
Open-source developer and community builder from Bihar, India. I build private, practical software in Go and TypeScript, and volunteer with FOSS United and Bodhya to grow open-source communities and opportunities for students.

= Projects
#resume-entry(
  title: "chaind-cli — Chat Apps to Local AI Agents",
  location: "Go · SQLite · Unix Sockets",
  title-link: "https://github.com/fossism/chaind-cli",
  date: "Mar 2026 – Present",
  description: "Creator & Maintainer"
)
#resume-item[
  - Built a local-first Go daemon connecting WhatsApp, Matrix, and Telegram to local AI agents over a permission-gated Unix socket.
  - Syncs messages to a local SQLite (WAL) database and streams live events, avoiding cloud webhooks, third-party databases, and exposed network ports.
]

#resume-entry(
  title: "OpenQR — Privacy-first QR Code Generator",
  location: "TypeScript · Web",
  title-link: "https://fossism.github.io/openqr/",
  date: "Jul 2026 – Present",
  description: "Creator"
)
#resume-item[
  - Built a fully client-side QR generator for links, Wi-Fi, vCards, UPI/crypto payments, and more; designs never leave the browser, with no tracking or paywall.
  - Added real-time scanability and contrast checks, batch export, PNG/SVG/PDF output, shareable theme links, and five themes including Terracotta.
]

#resume-entry(
  title: "ChhathPooja Global — Offline-first Chhath Mahaparv Companion",
  location: "Next.js · React · Tailwind · PWA",
  title-link: "https://chhathpooja-global.vercel.app/",
  date: "Sep 2026 – Present",
  description: "Creator"
)
#resume-item[
  - Built an ad-free, privacy-first PWA with worldwide Arghya timings, a four-day vidhi guide, samagri checklist, ghat map, and songs in five languages.
  - Engineered offline support for riverbanks with weak connectivity, with local data storage, no login, and no tracking.
]

= Experience
#resume-entry(
  title: "Bodhya",
  location: "Bihar, India",
  location-link: "https://bodhya.net",
  title-link: "https://bodhya.net",
  date: "Jan 2026 – Present",
  description: "Building Bodhya"
)
#resume-item[
  - Build open-source tools and assets for Bodhya's programmes, including its certificate generator and branding, for an initiative connecting Bihar students with mentors and industry.
  - Help run FOSS meetups, workshops, and hackathons across Bihar with FOSS United, including FOSS Hack 2026 in Patna.
]

#resume-entry(
  title: "FOSS United",
  location: "Bihar, India",
  location-link: "https://fossunited.org/c/bihar",
  title-link: "https://fossunited.org/c/bihar",
  date: "Apr 2025 – Present",
  description: "Volunteer"
)
#resume-item[
  - Core team member of FOSS United Bihar and FOSS Club GEC Sheikhpura; help organise meetups, workshops, and hackathons, including FOSS Hack 2026 Patna localhost.
  - Volunteered at IndiaFOSS 2026 and spoke on "Digital Commons and Open Model" (Katihar) and "Digital Commons and Public AI"; wrote on technical internships in Bihar.
]

= Technical Skills
#v(0.35em)
#resume-item[
  #set par(leading: 0.8em)
  *Languages:* Python, TypeScript, JavaScript, Go, C, Bash, SQL \
  *Frontend:* React, Astro, Tailwind CSS, HTML/CSS \
  *Backend & Cloud:* Node.js, FastAPI, REST APIs, PostgreSQL, Supabase, Cloudflare Workers \
  *Tools & Systems:* Git/GitHub, GitHub Actions, Linux (Arch), Frappe \
  *AI & Automation:* NLP, LLMs, Web scraping, OCR, vision-language models, ETL, CI/CD
]

= Education
#resume-entry(
  title: "Government Engineering College (GEC), Sheikhpura",
  location: "Sheikhpura, Bihar, India",
  date: "2024 – 2028 (expected)",
  description: "B.Tech CSE · Bihar Engineering University (BEU)"
)
#resume-item[
  - Certifications: Google Cloud Skills Boost — Generative AI, Large Language Models & Responsible AI (2024)
]
