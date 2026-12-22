# xv6-RISC-V Operating Systems Project

## Overview

This project extends the xv6-RISC-V operating system through three individual contributions. Our team explored different areas of operating systems, including shell functionality, process management, file storage analysis, and kernel security.

Each team member developed and tested their work on a separate Git branch to avoid conflicts between kernel modifications and system call implementations.

## Project Features

Our project explores four main features:

- **Custom Shell (`jj`):** Adds command history, numbered command recall, aliases, and alias removal without modifying xv6's original shell.
- **Process Monitor (`procs`):** Adds a system call to retrieve process information, including PID, parent PID, memory size, state, and process name.
- **Directory Storage Analyzer (`filesize`):** Recursively calculates file and directory sizes, sorts them from largest to smallest, and reports total storage usage.
- **Vulnerability Checker (`vulncheck`):** Tests the xv6 kernel for security issues, including buffer overflows, privilege escalation, and improper user-pointer validation.

## Individual Contributions

Each contribution is available on its own branch:

| Contributor | Branch | Contribution |
|---|---|---|
| JJ Cham | `process-monitor` | Custom shell and process monitor |
| Caitlyn Kim | `vulnerability-checker` | Kernel vulnerability checker |
| Nazifa Ahmed | `disk-analyzer` | Directory storage analyzer |

**Note:** The features were developed separately and are not all integrated into the `main` branch. Switch to the corresponding branch to explore an individual contribution.

## Building and Running

### Requirements
- Linux, macOS, or WSL
- RISC-V cross-compilation toolchain
- QEMU emulator

### Getting Started

Clone the repository:

```bash
git clone https://github.com/JJ-Cham/xv6-useful-commands.git
cd xv6-useful-commands
```

Switch to the branch you want to explore. For example:

```bash
git checkout process-monitor
```

Build and launch xv6:

```bash
make clean qemu
```

Run the relevant programs from the xv6 shell. Available commands depend on the branch you checked out.

## Project Context

Developed for **CSC 262: Operating Systems** at Smith College, December 2026.

Through this project, we gained practical experience working with xv6's architecture, implementing user programs, adding system calls, interacting with kernel data structures, and testing operating system behavior.

## Team

- JJ Cham
- Caitlyn Kim
- Nazifa Ahmed
