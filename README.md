# GDependency Manager

A very simple dependency manager for Godot projects.

## Usage

Run commands from the project root. For example, to resolve all dependencies, run

```bash
godot --quit --headless --script addons/gdependency_manager/cli.gd -- resolve
```

Delete `addons/resolved` and everything inside it, including local edits, with

```bash
godot --quit --headless --script addons/gdependency_manager/cli.gd -- clean
```

| Command after `--` | Behaviour |
| --- | --- |
| `resolve` | Install missing dependencies recursively. |
| `install <id> <git-url>` | Clone one addon without resolving its dependencies or editing the manifest. |
| `clean` | Delete the resolved directory and its contents. |
| `inspect <manifest-path>` | Validate one manifest and display its dependencies. |
| `list dependencies` | Show declarations from all discovered manifests. |
| `list installed` | Show addon directory names, including addons without manifests. |
| `list manifests` | Show discovered manifest paths. |

For existing scripts, replace `retrieve` with `install`, `clear` with `clean`,
`list_found` with `list installed`, `list_dependencies` with `list dependencies`
and `list_manifests` with `list manifests`.

## TODO

- [ ] Allow reading JSONC
- [ ] Implement in DwarfHold (this is a real Jon note)

## Development

Keep the public entry point in `cli.gd` and project defaults in `configuration.gd`.

| Folder | Owns | May use |
| --- | --- | --- |
| `src/cli` | Argument handling, command bindings, terminal output and exit codes | Application, domain, direct read-only infrastructure queries |
| `src/application` | Resolution, installation, clearing and dependency aggregation | Domain and infrastructure |
| `src/domain` | Dependency rules, manifest validation and resolution state | Pure GDScript only |
| `src/infrastructure` | Git, filesystem operations, addon discovery and JSON decoding | Domain and Godot APIs |

All layers can use `src/result.gd`. Check `is_ok()` before reading `value`.
Return failures with an error code and diagnostic message. Only the CLI prints them.
Keep mutable state on instances and use static functions for stateless operations.
Move each script with its `.gd.uid` and update relative preloads.

### Checking CLI changes

Use a temporary Godot project with local Git repositories for a parent addon and
its child dependency. Run `install` for the parent and check that only the parent
appears in `list installed`. Run `resolve` and verify that the child appears too.
Run `clean` only in the temporary project.
