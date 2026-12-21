# xv6-useful-commands
CSC 262 Operating Systems Project: Extending xv6 with useful command-line utilities 
# JJ Cham's xv6 Contributions: Custom Shell and Process Monitor

This branch contains my individual contributions to the CSC 262 Operating Systems project. The goal of my work was to extend the xv6-RISC-V operating system with additional shell functionality and a process-monitoring utility.

My implementation focuses on two main features:

1. **Custom shell (`jj`)** – Adds command history, numbered command recall, aliases, and alias removal.
2. **Process monitor (`procs`)** – Introduces a new system call that retrieves process information directly from the xv6 kernel.

These features were developed while keeping the original xv6 shell (`user/sh.c`) unchanged.

## Branch

`process-monitor`

## Features

### 1. Custom Shell (`jj`)

The custom shell is implemented in `user/jj.c`. It provides additional command-line functionality while preserving the original xv6 shell.

| Feature | Description |
|---|---|
| Command history | Stores the ten most recently entered commands. |
| Numbered recall | Allows users to execute a previously entered command using its history number. |
| Aliases | Allows users to create shorter names for frequently used commands. |
| Alias listing | Displays all currently defined aliases. |
| Alias updating | Allows an existing alias to be assigned a different command. |
| Alias removal | Uses `unalias` to remove an existing alias. |
| Error handling | Displays usage messages for missing arguments and errors for aliases that do not exist. |

**Examples:**

```text
$ jj

$ history

$ alias ll ls

$ ll

$ alias

$ unalias ll
```

Aliases are stored in memory and remain available while the custom shell is running. The implementation supports up to ten aliases.

### 2. Process Monitor (`procs`)

The `procs` command displays information about processes currently maintained by the xv6 kernel.

Unlike a typical user-level command, `procs` requires access to kernel-level process information. To accomplish this, I implemented a new system call called `getprocs()`.

The command displays the following information:

| Field | Description |
|---|---|
| PID | Process ID |
| PPID | Parent process ID |
| SIZE | Process address-space size in bytes |
| STATE | Current process state |
| NAME | Process name |

**Example output:**

```text
$ procs

PID     PPID    SIZE(bytes)     STATE           NAME
1       0       20480           SLEEPING        init
2       1       24576           SLEEPING        sh
10      2       20480           RUNNING         procs
7       1       20480           SLEEPING        sleep
9       1       20480           SLEEPING        sleep
```

*Note: Process IDs, states, and memory sizes may vary depending on the processes currently running.*

The `SIZE` field uses xv6's `p->sz` value, representing the process's address-space size rather than its physical RAM usage.

## Implementation Details

### New System Call: `getprocs()`

To allow the user-level program to retrieve kernel process information, I registered a new system call using system-call number `23`.

The implementation includes:

- `procinfo.h` – Defines the shared `struct procinfo` structure.
- `kernel/syscall.h` – Defines the new system-call number.
- `kernel/syscall.c` – Registers the system call in the syscall table.
- `kernel/sysproc.c` – Implements the system-call handler.
- `kernel/defs.h` – Declares the kernel-level function.
- `kernel/proc.c` – Implements `kgetprocs()`, which retrieves information from the process table.
- `user/user.h` – Declares the user-level `getprocs()` function.
- `user/usys.pl` – Generates the user-level system-call entry.
- `user/procs.c` – Implements the command that displays the process information.
- `Makefile` – Includes the new `procs` executable in the xv6 build.

The kernel implementation skips unused process-table entries, retrieves information from active entries, and uses xv6's process locks and `copyout()` to safely transfer information to user space.

## Building and Running

### Prerequisites

- Linux or WSL environment
- RISC-V cross-compilation tools
- QEMU
- The xv6-RISC-V source code

### 1. Clone the repository

```bash
git clone https://github.com/JJ-Cham/xv6-useful-commands.git
cd xv6-useful-commands
```

### 2. Switch to my branch

```bash
git checkout process-monitor
```

### 3. Build and launch xv6

```bash
make qemu
```

### 4. Run the custom shell

Inside xv6:

```text
$ jj
```

You can then test the history, recall, alias, and unalias features.

### 5. Run the process monitor

Inside xv6:

```text
$ procs
```

The command displays the currently active processes and their information.

## Testing

The following tests were performed during development:

**Custom shell**
- Verified that command history stores and displays previous commands.
- Tested numbered command recall.
- Created, listed, and updated aliases.
- Removed aliases using `unalias`.
- Tested invalid alias-removal requests and missing arguments.

**Process monitor**
- Verified that xv6 compiled and launched successfully using `make qemu`.
- Confirmed that `procs` displayed the initial processes, including `init`, `sh`, and `procs`.
- Added and verified process address-space size information.
- Launched multiple `sleep` processes and confirmed that they appeared in the process listing.
- Tested invalid arguments using `procs hello` and verified that the command displayed a usage message.

## Design Decisions and Limitations

- The original `user/sh.c` was left unchanged. All custom shell enhancements were developed separately in `user/jj.c`.
- The history buffer stores a maximum of ten commands.
- The alias implementation supports a maximum of ten aliases.
- Aliases remain available only while the custom shell is running.
- Advanced job-control features such as `fg`, `bg`, and `kill` were researched but not implemented.
- The `procs` command displays information maintained by xv6; it is not intended to reproduce every feature of Linux's `ps` utility.

## Future Improvements

Possible extensions include:

- Adding foreground and background job control to the custom shell.
- Supporting more advanced alias functionality.
- Adding filtering options to `procs`.
- Displaying additional process information.
- Improving process-table output formatting and testing under different workloads.

## Author

**JJ Cham**  
CSC 262 – Operating Systems  
Smith College  
December 2026

This work was completed as part of a three-person group project extending the xv6-RISC-V operating system.
