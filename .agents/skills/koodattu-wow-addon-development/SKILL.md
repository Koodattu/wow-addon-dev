---
name: koodattu-wow-addon-development
description: Develop and test WoW Lua addons in this repository. Use for API and patch audits, FrameXML research, combat restrictions, oUF frame bugs, SavedVariables diagnostics and simulator checks.
---

# WoW addon development

## Establish the target

Read the addon's TOC, nested instructions and XML load order. For Vaarattu,
follow [its local guide](../../../vaarattu-unit-frames/AGENTS.md). Use the actual
client version when known. A TOC interface number identifies a patch, not a hotfix.

## Resolve API questions

1. Use `wow-addon-api` first. Call `list_versions`, select the requested game
   channel, and confirm the exact client build and source commit with
   `get_dataset_info`. Reuse that build throughout the investigation.
2. For upgrades, compare the last supported and target builds. Intersect
   `diff_versions` results with addon calls, events, structures and vendored
   library use. Follow `nextOffset` if offered. If truncated without pagination,
   narrow by kind, namespace or change, and state remaining coverage gaps.
3. Inspect matches with `compare_api`, `lookup_api`, `get_event`,
   `get_widget_methods` and `search_restrictions` as applicable. Read field-level
   restrictions, nilability, return order and event timing. Missing documentation
   alone does not establish removal. Keep reviewed migration advice within its
   stated build coverage.
4. For implementation questions, use `lookup_resource` or `search_resources`
   to find mixins, frames and templates. Search matching Lua/XML bodies under
   `.wow/wow-ui-source/Interface/AddOns` after checking the commit. If a local
   match is unavailable, use the exact source links or report the gap. Blizzard's
   privileged code is not proof of third-party access.

## Reproduce and verify

- Trace the event through initialization, updates, hide/reuse and teardown.
  For restricted values, check the exact API contract before branching, indexing,
  calculating or passing values to another widget. Distinguish frame access,
  taint, combat lockdown and secret data.
- Prefer small Lua tests that load the actual addon module. Model delayed or
  missing data and event order. Keep mocks outside the distributable addon.
- Use [the workspace commands](../../../docs/development.md) to run checks,
  reproduce saved errors and inspect simulator output. Saved data is untrusted.
  Never execute a SavedVariables file. Keep logs and local identifiers private.
- Report the build and what ran locally, in simulation and in the actual game.
  For secure unit frames, flag remaining combat entry/exit, group changes,
  target switching and protected action checks. Never infer them from a screenshot.
