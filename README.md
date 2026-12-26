# GDependency Manager

A very simple dependency manager for Godot projects.

## Usage

Resolve them all with

```bash
godot --quit --headless --script addons/gdependency_manager/cli.gd -- resolve
```

Delete `addons/resolved` and everything inside it, including local edits, with

```bash
godot --quit --headless --script addons/gdependency_manager/cli.gd -- clear
```
