# cfarfan's Claude Code plugins

A plugin marketplace with one plugin so far.

| Plugin | What it holds |
|---|---|
| `cfstack` | `cfstack:make-this-adhd-friendly`: turn a learning roadmap into an animated, ADHD-friendly crash course for cfarfan.github.io<br>`cfstack:omarchy-vendor-hardware-app`: build a zero-dependency Rust hardware daemon, Hyprland per-app profile switcher, and Omarchy Quickshell bar plugin for any laptop/hardware vendor (ASUS ROG, HP, Lenovo, Dell, MSI, Framework, Logitech, etc.) |

## Install

```
/plugin marketplace add cfarfan/claude-plugins     # or a local path to this repo
/plugin install cfstack@cfarfan-plugins
```

## Develop

```
claude --plugin-dir plugins/cfstack                # try changes without installing
claude plugin validate .                           # check the manifests and skills
```

Add a skill as `plugins/cfstack/skills/<name>/SKILL.md`. Bump `version` in
`plugins/cfstack/.claude-plugin/plugin.json` when you publish a change, so installed copies update.
