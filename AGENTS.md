# WoW addon workspace

Use the repository skill at `.agents/skills/koodattu-wow-addon-development/SKILL.md`
for addon development, patch research and testing. The initial target is Retail
`vaarattu-unit-frames/`. Keep other addons out of the change unless requested.

Work from the repository root. Read [development.md](docs/development.md) for
setup, command details and simulator limitations. Keep tool installations, source
checkouts, images and diagnostic data under ignored `.wow/`. Avoid global changes
and never include game files or account data in a commit.

Run local checks. Keep GitHub Actions manual-only and do not dispatch workflows
unless specifically requested. Keep tooling changes separate from addon changes.
