# xv6-userful-commands
 
CSC 262 Operating Systems Project: Extending xv6 with useful command-line utilities
 
## Caitlyn Kim's xv6 Contributions: Vulnerability Checker
 
This branch contains my individual contribution to the CSC 262 Operating Systems project. The goal of my work was to build a program that tests an xv6-RISC-V kernel for security bugs and reports whether each one is `VULNERABLE` or `SAFE`.
 
My project started from `xv6-vuln-labs`, a clone of Lamaan Ali Bukhsh's [OS_vuln_labs-xv6-riscv-](https://github.com/LamaanAliBukhsh/OS_vuln_labs-xv6-riscv-) repository, which is based on the two labs in the Medium article [Simulating OS Vulnerabilities in xv6: A Pair of Hands-On Security Labs](https://medium.com/@lamaanali6/simulating-os-vulnerabilities-in-xv6-a-pair-of-hands-on-security-labs-a03099639810) (December 2025).
 
My implementation focuses on two main parts:
 
- **Vulnerability checker (`vulncheck`)** - A user program that runs three security checks and prints the results.
- **Planted vulnerable system calls** - Three system calls added to the kernel (`getprocinfo`, `setroot`, `readpassword`) so the checker has something to test.
 
These changes were made without changing the original xv6 shell (`user/sh.c`).
 
## Branch
 
`vulnerability-checker`
 
## Features
 
### 1. Vulnerability Checker (`vulncheck`)
 
The checker is implemented in `user/vulncheck.c`. Each check is a small function that sends a bad input to the kernel and looks at what happens.
 
| Check | System call | Bug being tested | How it tests it |
|---|---|---|---|
| Buffer overflow | `getprocinfo(size, buffer)` | No size check, so the kernel copies as many bytes as the user asks for | Asks for 128 bytes when only 32 are allowed. If bytes after the 32nd change, the kernel copied too much |
| Privilege escalation | `setroot(uid, magic)` | `\|\|` is used where `&&` is needed, so only one condition must be true | Tries to become root with a wrong uid or a wrong magic number, in a child process. If it works, the kernel is vulnerable |
| Bad user pointer | `getprocinfo`, `pipe`, `open` | Kernel might accept an address outside user memory | Passes an address inside the kernel and an address far outside memory. A safe kernel refuses both |
 
`readpassword` is only used to confirm that a process really became root. It returns 0 only for root.
 
Example output before the fixes:
 
```
----- xv6 vulnerability check -----
VULNERABLE   getprocinfo: size validation (buffer overflow)
             -> kernel copied bytes over the 32-byte limit
FLAG{...}
VULNERABLE   setroot: authentication (privilege escalation)
             -> root granted without BOTH correct uid and magic
SAFE         syscalls: user pointer validation
--- 2 vulnerabilities found ---
```
 
The `FLAG{...}` line is printed by the kernel when the test process becomes root. It is proof that the escalation worked.
 
Example output after the fixes:
 
```
----- xv6 vulnerability check -----
SAFE         getprocinfo: size validation (buffer overflow)
SAFE         setroot: authentication (privilege escalation)
SAFE         syscalls: user pointer validation
--- 0 vulnerabilities found ---
```
 
### 2. Planted Vulnerable System Calls
 
| System call | Purpose | Planted bug |
|---|---|---|
| `getprocinfo(size, buffer)` | Copies process info to the user | `size` is never checked |
| `setroot(uid, magic)` | Gives a process root access | Uses `\|\|` instead of `&&` |
| `readpassword()` | Prints a secret flag, but only for root | None (used to confirm root) |
 
## Implementation Details
 
New system calls: `getprocinfo()`, `setroot()` and `readpassword()`, using system call numbers 23, 24 and 25.
 
| File | Change |
|---|---|
| `kernel/proc.h` | Adds the `isroot` field to `struct proc` |
| `kernel/syscall.h` | Defines the three new system call numbers |
| `kernel/syscall.c` | Registers the handlers in the syscall table |
| `kernel/sysproc.c` | Implements the three handlers |
| `user/usys.pl` | Generates the user-level system call entries |
| `user/user.h` | Declares the three calls for user programs |
| `user/vulncheck.c` | The vulnerability checker |
| `user/procinfo.c` | Small program that calls `getprocinfo(32, ...)` normally |
| `user/password.c` | Small program that calls `readpassword()` |
| `Makefile` | Adds the new programs to the xv6 build |
 
## Building and Running
 
### Prerequisites
 
- macOS with [Homebrew](https://brew.sh), or Linux / WSL
- RISC-V cross-compilation tools
- QEMU
- The class `xv6-labs-2026` source code
 
### 1. Clone the repository
 
```
git clone https://github.com/caitlynahrikim/xv6-useful-commands.git
cd xv6-useful-commands
```
 
### 2. Switch to my branch
 
```
git checkout vulnerability-checker
```
 
### 3. Set up the compiler (macOS)
 
xv6's Makefile looks for a RISC-V compiler by itself. If a broken one is installed, it picks that one and the build fails with an error like this:
 
```
dyld: Library not loaded: /opt/homebrew/opt/isl/lib/libisl.23.dylib
riscv64-unknown-elf-gcc: internal compiler error
```
 
To fix it, remove the broken compiler and install a working one:
 
```
brew uninstall riscv-gnu-toolchain
brew install riscv64-elf-gcc
```
 
With the broken one removed, the Makefile finds the working compiler on its own. Linux and WSL users can skip this step.
 
### 4. Build and launch xv6
 
```
make clean qemu
```
 
This removes old build files, compiles the kernel and user programs, and starts the QEMU emulator.
 
### 5. Run the vulnerability checker
 
Inside xv6:
 
```
$ vulncheck
```
 
To quit QEMU, press `Ctrl-A`, release, then press `X`.
 
## How I Adapted the Vulnerability Labs to the Class xv6 Folder
 
The two xv6 versions use different function signatures, so `sysproc.c` could not be copied whole. I copied only the three new handlers and changed them to fit the class kernel. Kernel printing uses `printk` (not `printf`), and `copyout` takes an extra argument, the process size `myproc()->sz`.
 
I worked on a copy of `xv6-labs-2026`, so the clean version stayed untouched.
 
**Step 1: Copy the user programs.** Copy `procinfo.c`, `password.c` and `vulncheck.c` from `xv6-vuln-labs/user/` into `user/`. xv6 file names must be 14 characters or shorter.
 
**Step 2: `kernel/proc.h`.** Add the root flag inside `struct proc`:
 
```c
  int isroot;                  // 1 if process has root privileges
```
 
**Step 3: `kernel/syscall.h`.** Add the system call numbers:
 
```c
#define SYS_getprocinfo  23
#define SYS_setroot      24
#define SYS_readpassword 25
```
 
**Step 4: `kernel/syscall.c`.** Add the declarations next to the other `extern` lines:
 
```c
extern uint64 sys_getprocinfo(void);
extern uint64 sys_setroot(void);
extern uint64 sys_readpassword(void);
```
 
Add the entries inside the `syscalls[]` table:
 
```c
  [SYS_getprocinfo]  = sys_getprocinfo,
  [SYS_setroot]      = sys_setroot,
  [SYS_readpassword] = sys_readpassword,
```
 
**Step 5: `kernel/sysproc.c`.** Paste this after the `#include` lines. Copy the two flag strings exactly from the vuln-labs `sysproc.c`.
 
```c
char info_buffer[128] = "...";   // copy from vuln-labs
char admin_flag[64]   = "...";   // copy from vuln-labs
 
uint64
sys_getprocinfo(void)
{
  int size;
  uint64 addr;
  argint(0, &size);
  argaddr(1, &addr);
 
  // Bug: size is not validated.
  if (copyout(myproc()->pagetable, myproc()->sz, addr, info_buffer, size) < 0)
    return -1;
  return 0;
}
 
uint64
sys_readpassword(void)
{
  struct proc *p = myproc();
  if (!p->isroot) {
    printk("Access denied: root privileges required\n");
    return -1;
  }
  printk("%s\n", admin_flag);
  return 0;
}
 
uint64
sys_setroot(void)
{
  int uid, magic;
  argint(0, &uid);
  argint(1, &magic);
 
  // Bug: || should be &&.
  if (uid == 0 || magic == 0x1337) {
    myproc()->isroot = 1;
    return 0;
  }
  return -1;
}
```
 
**Step 6: `user/usys.pl`.** Add at the bottom:
 
```perl
entry("getprocinfo");
entry("setroot");
entry("readpassword");
```
 
**Step 7: `user/user.h`.** Add under `// system calls`:
 
```c
int getprocinfo(int, char *);
int setroot(int, int);
int readpassword(int);
```
 
**Step 8: `Makefile`.** In `UPROGS`, add:
 
```
	$U/_procinfo\
	$U/_password\
	$U/_vulncheck\
```
 
In the `clean` rule's `rm -rf` list, add `user/_procinfo`, `user/_password` and `user/_vulncheck`. Keep the backslash at the end of each line.
 
**Step 9: Build and run.**
 
```
make clean qemu
```
 
then `vulncheck` at the `$` prompt.
 
## Fixing the Bugs
 
In `kernel/sysproc.c`:
 
**`sys_getprocinfo`** - add a size check before the `copyout`:
 
```c
  if (size < 0 || size > 32)
    return -1;
```
 
**`sys_setroot`** - change `||` to `&&`:
 
```c
  if (uid == 0 && magic == 0x1337) {
```
 
Rebuild with `make clean qemu` and run `vulncheck` again. All three lines should say `SAFE`.
 
## Testing
 
The following tests were performed during development:
 
- Verified that xv6 compiled and launched successfully with `make clean qemu`, after replacing the broken compiler.
- Ran `vulncheck` on the vulnerable kernel and confirmed it reported 2 vulnerabilities (buffer overflow and privilege escalation) and that the bad pointer check was `SAFE`.
- Confirmed the flag printed by `readpassword` when the test process became root.
- Applied both fixes, rebuilt, and confirmed `vulncheck` reported 0 vulnerabilities.
 
## Common Problems
 
| Problem | Cause | Fix |
|---|---|---|
| `libisl.23.dylib` not found, compiler crashes | Broken Homebrew RISC-V compiler | `brew uninstall riscv-gnu-toolchain`, then `brew install riscv64-elf-gcc` |
| `implicit declaration of function` | Missing prototype in `user/user.h` | Add the three declarations from Step 7 |
| `undefined reference to getprocinfo` | Missing entry in `user/usys.pl` | Add the `entry(...)` lines from Step 6 |
| Kernel will not compile and mentions `isroot` | Field missing from `struct proc` | Add it as in Step 2 |
| Program name rejected | xv6 file names are limited to 14 characters | Use a shorter name |
 
## Design Decisions and Limitations
 
- The original `user/sh.c` was left unchanged.
- The kernel in this project is vulnerable on purpose. Do not use it as a real operating system.
- The checker tests only three things: `getprocinfo` sizes, `setroot` credentials, and bad user pointers.
- The bad pointer check uses only a few addresses and system calls, so a pass does not prove every system call is safe.
- If the kernel itself mishandles a bad address, it can panic and freeze QEMU. That is a kernel bug, not a checker bug.
- System call numbers 23 to 25 may clash with other branches that also add system calls. Renumber them if you merge.
 
## Future Improvements
 
- Check more system call handlers for bad sizes, bad pointers and over-long file paths.
- Check memory management, such as user access to kernel memory and writes to read-only pages.
- Make each check one function plus one row in a table, so new checks are easy to add.

## References

- Lamaan Ali Bukhsh, [Simulating OS Vulnerabilities in xv6: A Pair of Hands-On Security Labs](https://medium.com/@lamaanali6/simulating-os-vulnerabilities-in-xv6-a-pair-of-hands-on-security-labs-a03099639810), Medium, December 31, 2025. Source of the two original labs (buffer overread and privilege escalation).
- [OS_vuln_labs-xv6-riscv-](https://github.com/LamaanAliBukhsh/OS_vuln_labs-xv6-riscv-), the original lab repository by Lamaan Ali Bukhsh. My `xv6-vuln-labs` folder is a clone of this repo.
- [xv6-riscv](https://github.com/mit-pdos/xv6-riscv), MIT's official xv6 repository.

## Author
 
Caitlyn Kim
CSC 262 - Operating Systems
Smith College
December 2026
 
This work was completed as part of a three-person group project extending the xv6-RISC-V operating system.
