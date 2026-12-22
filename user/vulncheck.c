// vulncheck_simple.c - in-progress xv6 vulnerability checker for xv6-labs.
// Three checks:
//   1. buffer overflow  : getprocinfo copies more bytes than it should
//   2. privilege escal. : setroot grants root for the wrong credentials
//   3. bad user pointer : kernel accepts a pointer into kernel memory

#include "kernel/types.h"
#include "user/user.h"

int vulns = 0;

// Print one result line and count vulnerabilities.
void
report(char *name, int vulnerable, char *why)
{
  if (vulnerable) {
    printf("VULNERABLE       %s\n             -> %s\n", name, why);
    vulns++;
  } else {
    printf("SAFE       %s\n", name);
  }
}

// Check 1: ask for 128 bytes when only 32 are allowed.
// If any byte after 32 changed, the kernel copied too much.
void
test_overread(void)
{
  char buf[128];
  int leaked = 0;

  memset(buf, 'A', sizeof(buf));        // known fill value
  if (getprocinfo(128, buf) >= 0) {     // call the system call
    for (int i = 32; i < 128; i++)
      if (buf[i] != 'A')
        leaked = 1;
  }
  report("getprocinfo: size validation (buffer overflow)", leaked,
         "kernel copied bytes over the 32-byte limit");
}

// Check 2: try to become root with bad credentials.
// Done in a child process so root doesn't stick to this program.
// readpassword() returns 0 only if the caller is really root.
int
gets_root(int uid, int magic)
{
  int pid = fork();
  if (pid == 0) {
    if (setroot(uid, magic) < 0)
      exit(0);                          // rejected: good
    exit(readpassword(0) == 0 ? 1 : 0); // 1 = we are root
  }
  int status;
  wait(&status);
  return status == 1;
}

void
test_privesc(void)
{
  // Correct rule: uid == 0 AND magic == 0x1337. Both calls must fail.
  int bad = gets_root(999, 0x1337) || gets_root(0, 0);
  report("setroot: authentication (privilege escalation)", bad,
         "root granted without BOTH correct uid and magic");
}

// Check 3: give system calls pointers that are never valid user memory.
// A safe kernel refuses them all (returns -1).
void
test_bad_pointer(void)
{
  char *kernel_addr = (char *)0x80000000L;       // inside the kernel
  char *huge_addr = (char *)0xffffffffffffffffL; // outside the address space
  int accepted = 0;                              // how many the kernel allowed

  // the kernel WRITES to the pointer
  if (getprocinfo(32, kernel_addr) >= 0)
    accepted++;
  if (getprocinfo(32, huge_addr) >= 0)
    accepted++;
  if (pipe((int *)kernel_addr) >= 0)
    accepted++;

  // the kernel READS from the pointer
  if (open(kernel_addr, 0) >= 0)
    accepted++;

  report("syscalls: user pointer validation", accepted > 0,
         "kernel accepted an address outside user memory");
}

int
main(void)
{
  printf("----- xv6 vulnerability check -----\n");
  test_overread();
  test_privesc();
  test_bad_pointer();
  printf("--- %d vulnerabilit%s found ---\n", vulns, vulns == 1 ? "y" : "ies");
  exit(0);
}