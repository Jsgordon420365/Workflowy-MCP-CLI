# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

A dual-interface tool for interacting with [Workflowy](https://workflowy.com):
1. **CLI Tool** — direct command-line access to Workflowy via the `workflowy` binary
2. **MCP Server** — exposes Workflowy as tools for AI assistants (Claude, etc.)

## Commands

```bash
# Build
just build

# Unit tests
go test ./...
just test

# Single package/test
go test -v ./pkg/workflowy -run TestSanitizeNodeID

# Integration tests (requires WORKFLOWY_API_KEY env var)
just test-integration        # reports
just test-integration-api    # read API
just test-integration-write  # write API (destructive — requires TEST_PARENT_ID)
just test-all                # unit + integration

# Release
just release VERSION
```

## Architecture

### Data Flow

```
User Input (CLI/MCP)
  → Argument parsing & validation (cmd/workflowy/ or pkg/mcp/)
  → ID resolution (full UUID, short ID, or target key)
  → Access guard (read/write root restrictions)
  → Workflowy client (HTTP API or local backup file)
  → Tree traversal & filtering
  → Formatter output (list / JSON / markdown)
```

### Three Data Access Methods

Selected via `--method` flag; method is chosen automatically based on depth:

| Method | Flag | Use case |
|--------|------|----------|
| GET API | `get` | Real-time, shallow queries (depth 1–3) |
| Export API | `export` | Cached, deep queries (depth 4+) |
| Backup file | `backup` | Offline, reads local Dropbox backup |

### Key Packages

| Package | Role |
|---------|------|
| `pkg/workflowy/` | Core API client, node fetching, ID resolution, tree operations |
| `pkg/mcp/` | MCP server setup (`server.go`) and all 21 tool definitions (`tools.go`) |
| `cmd/workflowy/` | CLI commands (`commands.go`), flags (`flags.go`), fetch logic (`fetch.go`) |
| `pkg/search/` | Text/regex search with grouping |
| `pkg/replace/` | Bulk find-and-replace |
| `pkg/reports/` | Analytics reports (count, children, created, modified, mirror) |
| `pkg/formatter/` | Output formatting (list, JSON, markdown) |
| `pkg/counter/` | Descendant counting and tree statistics |
| `pkg/cache/` | Export API response caching |
| `pkg/mirror/` | Mirror analysis from backup files |

### Tree Operations (`pkg/workflowy/tree.go`)

Core functions for traversal: `FindItemWithAncestors`, `BuildAncestorSpine`, `TruncateAncestors`, `SliceAncestorsTo`. When adding new traversal logic, extend here first.

### MCP vs CLI Parity

Every capability exposed via CLI should have a corresponding MCP tool in `pkg/mcp/tools.go`. The MCP tools call the same underlying `pkg/` logic as the CLI commands.

## Sandboxing

The MCP server supports restricting AI access to subtrees:
- `--read-root-id` — limits reads to a specific node subtree
- `--write-root-id` — limits writes to a specific node subtree

## Testing Conventions

- Unit tests live alongside source (`*_test.go`)
- Integration tests use BATS (`test/*.bats`)
- Write integration tests require `TEST_PARENT_ID` pointing to a sandbox Workflowy node
- Design docs for significant features go in `docs/plans/` before implementation

## Go Version

1.24.3+
