# hg to bbq cheat-sheet

| hg command | bbq command |
| --- | --- |
| `hg qseries` | `bbq ser` |
| `hg qapplied` | `bbq app` |
| `hg qpush` | `bbq push` |
| `hg qpush -a` | `bbq push -a` |
| `hg qpop` | `bbq pop` |
| `hg qpop -a` | `bbq pop -a` |
| `hg qgoto <patch>` | `bbq go <path>` |
| `hg qnew -m <msg> <name>` | `bbq new [-m <message>] <path>` |
| `hg qdelete <patch>` | `bbq del <path>` |
| `hg qrename <old> <new>` | `bbq ren <old> <new>` |
| `hg qfold <patch>` | `bbq fold <path>` |
| `hg qimport <url> -n <path>` | `bbq import <url> <path>` |
| `hg qrefresh` | `bbq ref` |
| `hg qrefresh -m <msg>` | `bbq msg <message>` |
| `hg export <rev>` | `bbq export <patch-or-commit>` |
| `hg log` (queue log) | `bbq log` |
| — | `bbq fail` (last apply errors) |
| `hg revert <file>` | `bbq revert <file>` |
| `hg revert --all` | `bbq revert` |
| `hg purge` | `bbq purge` |
| `hg status` | `bbq st` |
| (create mq queue) | `bbq init` |
| `hg pull -r <rev> && hg up -r <rev>` | `bbq update <rev>` |

Notes:

- `bbq update <rev>` requires all patches to be popped first (`bbq pop -a`).
- `bbq new` captures any uncommitted changes into the patch (like `hg qnew -f`).
- `bbq ser` marks applied patches with `(*)`.
- A partially failing `bbq push` commits the hunks that applied; fix the files up and run `bbq ref`.
- `bbq export` writes to stdout, like `hg export`.
- `*.rej` files are gitignored in the source trees: `bbq st` lists them explicitly, and `bbq purge` removes them.
