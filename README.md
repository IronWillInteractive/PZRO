# PZRO — Project REDEMPTION

[![Redemption Overhaul](https://img.shields.io/badge/Mod-Redemption%20Overhaul-8B0000?style=flat-square)](#)
[![Iron Will Interactive *](https://img.shields.io/badge/Iron%20Will%20Interactive-%2A-FF6B35?style=flat-square)](#)
[![Project Zomboid](https://img.shields.io/badge/Project%20Zomboid-Build%2042-5C8A4E?style=flat-square&logo=steam)](https://projectzomboid.com/)
[![License](https://img.shields.io/badge/License-Iron%20Will%20Terms-red?style=flat-square)](ProjectREDEMPTION/legal/LICENSE)

**PZRO** is the public release home for **Redemption Overhaul** — a quality-of-life and arcade-feel pack for **Project Zomboid Build 42+**, by **Iron Will Interactive \***.

## Table of contents

- [Quick start](#quick-start)
- [Repository layout](#repository-layout)
- [License](#license)
- [Legal framework](#legal-framework)
- [Planned for Later](#planned-for-later)

---

## Quick start

| Step | What to do |
|------|------------|
| **Browse** | Open [`index.html`](index.html) in a browser — showcase reel and **How It Compares** (plain English vs Build 42). |
| **Install** | Run <a href="INSTALL.bat"><strong>[INSTALL]</strong></a> (Windows) — copies the mod into your local PZ `mods` folder. |
| **Uninstall** | Run <a href="UNINSTALL.bat"><strong>[UNINSTALL]</strong></a> — removes the mod from your local `mods` folder. |
| **Enable** | In-game mod list → enable **Redemption Overhaul** → restart. |

Full mod notes, sandbox intent, and paths: [`ProjectREDEMPTION/README.md`](ProjectREDEMPTION/README.md). Implementation checklist: [`MASTER_PLAN.md`](MASTER_PLAN.md).

---

## Repository layout

```text
PZRO/
├── index.html
├── INSTALL.bat
├── UNINSTALL.bat
├── README.md
├── .gitattributes
├── .gitignore
└── ProjectREDEMPTION/
    ├── legal/                    # LICENSE, EULA.md, PRIVACY_POLICY.md
    ├── showcase/                 # showcase.mp4, showcase2.mp4
    └── …                         # mod package + installer
```

---

## License

**Iron Will Interactive License Terms** — see [LICENSE](./ProjectREDEMPTION/legal/LICENSE). Required credit: **Iron Will Interactive, formerly Progressive Game Design**; **Joshua Taylor Harrell** (CEO, Founder, and Owner); **Asterisk**; and **Kellek** (see LICENSE Article I). No AI training. Community extensions only via the shared contributor list in this repo (no pull requests).

Game assets and **Project Zomboid** content © respective owners; not affiliated with The Indie Stone.

## Legal framework

| Document | Purpose |
|----------|---------|
| [LICENSE](./ProjectREDEMPTION/legal/LICENSE) | Rights, credit, UGC rules, redistribution, Oklahoma law |
| [EULA.md](./ProjectREDEMPTION/legal/EULA.md) | Install and in-game use |
| [PRIVACY_POLICY.md](./ProjectREDEMPTION/legal/PRIVACY_POLICY.md) | What we do and do not collect |

---

## Planned for Later

This is our player-facing roadmap — what we want to grow next. Timelines can shift; nothing here is a promise until it ships in a release.

| Focus | What we're aiming for |
|-------|------------------------|
| **Lighting overhauls** | Major upgrades to how the world looks after dark — brighter reads on interiors, streets, and fights without washing out the apocalypse mood. |
| **Combat overhauls** | Deeper combat work on top of the arcade feel already in the mod today — snappier threat, clearer feedback, and room for hosts to tune intensity. |
| **Planes** *(aspirational — engine unknown)* | We would love to add aircraft as an optional layer — flyovers, travel fantasies, or set-piece moments — but it is **not promised**. Nobody on the team has confirmed yet whether Build 42’s engine can support planes in a stable, fun way, or what hard limits (physics, maps, multiplayer) would get in the way. If the tech cooperates, we will explore it; if not, this row stays a wish, not a roadmap lock. |
| **Everything we've already touched** | Ongoing passes on loot, survival pressure, vehicles, cooking, branding, and every other system Redemption already adjusts — more polish, more options, more reason to stay in one save. |

Want a feature to climb this list? Watch releases here and in [`ProjectREDEMPTION/README.md`](ProjectREDEMPTION/README.md) for changelog-style notes as builds drop.