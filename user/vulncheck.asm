
user/_vulncheck:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <report>:
int vulns = 0;

// Print one result line and count vulnerabilities.
void
report(char *name, int vulnerable, char *why)
{
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
  if (vulnerable) {
   8:	c19d                	beqz	a1,2e <report+0x2e>
    printf("VULNERABLE       %s\n             -> %s\n", name, why);
   a:	85aa                	mv	a1,a0
   c:	00001517          	auipc	a0,0x1
  10:	ad450513          	addi	a0,a0,-1324 # ae0 <malloc+0xf8>
  14:	119000ef          	jal	92c <printf>
    vulns++;
  18:	00001717          	auipc	a4,0x1
  1c:	fe870713          	addi	a4,a4,-24 # 1000 <vulns>
  20:	431c                	lw	a5,0(a4)
  22:	2785                	addiw	a5,a5,1
  24:	c31c                	sw	a5,0(a4)
  } else {
    printf("SAFE       %s\n", name);
  }
}
  26:	60a2                	ld	ra,8(sp)
  28:	6402                	ld	s0,0(sp)
  2a:	0141                	addi	sp,sp,16
  2c:	8082                	ret
    printf("SAFE       %s\n", name);
  2e:	85aa                	mv	a1,a0
  30:	00001517          	auipc	a0,0x1
  34:	ad850513          	addi	a0,a0,-1320 # b08 <malloc+0x120>
  38:	0f5000ef          	jal	92c <printf>
}
  3c:	b7ed                	j	26 <report+0x26>

000000000000003e <test_overread>:

// Check 1: ask for 128 bytes when only 32 are allowed.
// If any byte after 32 changed, the kernel copied too much.
void
test_overread(void)
{
  3e:	7135                	addi	sp,sp,-160
  40:	ed06                	sd	ra,152(sp)
  42:	e922                	sd	s0,144(sp)
  44:	e526                	sd	s1,136(sp)
  46:	1100                	addi	s0,sp,160
  char buf[128];
  int leaked = 0;

  memset(buf, 'A', sizeof(buf));        // known fill value
  48:	f6040493          	addi	s1,s0,-160
  4c:	08000613          	li	a2,128
  50:	04100593          	li	a1,65
  54:	8526                	mv	a0,s1
  56:	236000ef          	jal	28c <memset>
  if (getprocinfo(128, buf) >= 0) {     // call the system call
  5a:	85a6                	mv	a1,s1
  5c:	08000513          	li	a0,128
  60:	4fe000ef          	jal	55e <getprocinfo>
  int leaked = 0;
  64:	4581                	li	a1,0
  if (getprocinfo(128, buf) >= 0) {     // call the system call
  66:	02054063          	bltz	a0,86 <test_overread+0x48>
  6a:	f8040713          	addi	a4,s0,-128
  6e:	fe040693          	addi	a3,s0,-32
    for (int i = 32; i < 128; i++)
      if (buf[i] != 'A')
  72:	00074783          	lbu	a5,0(a4)
  76:	fbf78793          	addi	a5,a5,-65
  7a:	00f037b3          	snez	a5,a5
  7e:	8ddd                	or	a1,a1,a5
    for (int i = 32; i < 128; i++)
  80:	0705                	addi	a4,a4,1
  82:	fed718e3          	bne	a4,a3,72 <test_overread+0x34>
        leaked = 1;
  }
  report("getprocinfo: size not validated (buffer overflow)", leaked,
  86:	00001617          	auipc	a2,0x1
  8a:	a9260613          	addi	a2,a2,-1390 # b18 <malloc+0x130>
  8e:	00001517          	auipc	a0,0x1
  92:	aba50513          	addi	a0,a0,-1350 # b48 <malloc+0x160>
  96:	f6bff0ef          	jal	0 <report>
         "kernel copied bytes over the 32-byte limit");
}
  9a:	60ea                	ld	ra,152(sp)
  9c:	644a                	ld	s0,144(sp)
  9e:	64aa                	ld	s1,136(sp)
  a0:	610d                	addi	sp,sp,160
  a2:	8082                	ret

00000000000000a4 <gets_root>:
// Check 2: try to become root with bad credentials.
// Done in a child process so root doesn't stick to this program.
// readpassword() returns 0 only if the caller is really root.
int
gets_root(int uid, int magic)
{
  a4:	7179                	addi	sp,sp,-48
  a6:	f406                	sd	ra,40(sp)
  a8:	f022                	sd	s0,32(sp)
  aa:	ec26                	sd	s1,24(sp)
  ac:	e84a                	sd	s2,16(sp)
  ae:	1800                	addi	s0,sp,48
  b0:	892a                	mv	s2,a0
  b2:	84ae                	mv	s1,a1
  int pid = fork();
  b4:	3fa000ef          	jal	4ae <fork>
  if (pid == 0) {
  b8:	e10d                	bnez	a0,da <gets_root+0x36>
    if (setroot(uid, magic) < 0)
  ba:	85a6                	mv	a1,s1
  bc:	854a                	mv	a0,s2
  be:	4a8000ef          	jal	566 <setroot>
  c2:	00054963          	bltz	a0,d4 <gets_root+0x30>
      exit(0);                          // rejected: good
    exit(readpassword(0) == 0 ? 1 : 0); // 1 = we are root
  c6:	4501                	li	a0,0
  c8:	4a6000ef          	jal	56e <readpassword>
  cc:	00153513          	seqz	a0,a0
  d0:	3e6000ef          	jal	4b6 <exit>
      exit(0);                          // rejected: good
  d4:	4501                	li	a0,0
  d6:	3e0000ef          	jal	4b6 <exit>
  }
  int status;
  wait(&status);
  da:	fdc40513          	addi	a0,s0,-36
  de:	3e0000ef          	jal	4be <wait>
  return status == 1;
  e2:	fdc42503          	lw	a0,-36(s0)
  e6:	157d                	addi	a0,a0,-1
}
  e8:	00153513          	seqz	a0,a0
  ec:	70a2                	ld	ra,40(sp)
  ee:	7402                	ld	s0,32(sp)
  f0:	64e2                	ld	s1,24(sp)
  f2:	6942                	ld	s2,16(sp)
  f4:	6145                	addi	sp,sp,48
  f6:	8082                	ret

00000000000000f8 <test_privesc>:

void
test_privesc(void)
{
  f8:	1141                	addi	sp,sp,-16
  fa:	e406                	sd	ra,8(sp)
  fc:	e022                	sd	s0,0(sp)
  fe:	0800                	addi	s0,sp,16
  // Correct rule: uid == 0 AND magic == 0x1337. Both calls must fail.
  int bad = gets_root(999, 0x1337) || gets_root(0, 0);
 100:	6585                	lui	a1,0x1
 102:	33758593          	addi	a1,a1,823 # 1337 <base+0x327>
 106:	3e700513          	li	a0,999
 10a:	f9bff0ef          	jal	a4 <gets_root>
 10e:	4585                	li	a1,1
 110:	cd19                	beqz	a0,12e <test_privesc+0x36>
  report("setroot: weak authentication (privilege escalation)", bad,
 112:	00001617          	auipc	a2,0x1
 116:	a6e60613          	addi	a2,a2,-1426 # b80 <malloc+0x198>
 11a:	00001517          	auipc	a0,0x1
 11e:	a9650513          	addi	a0,a0,-1386 # bb0 <malloc+0x1c8>
 122:	edfff0ef          	jal	0 <report>
         "root granted without BOTH correct uid and magic");
}
 126:	60a2                	ld	ra,8(sp)
 128:	6402                	ld	s0,0(sp)
 12a:	0141                	addi	sp,sp,16
 12c:	8082                	ret
  int bad = gets_root(999, 0x1337) || gets_root(0, 0);
 12e:	4581                	li	a1,0
 130:	f75ff0ef          	jal	a4 <gets_root>
 134:	00a035b3          	snez	a1,a0
 138:	bfe9                	j	112 <test_privesc+0x1a>

000000000000013a <test_bad_pointer>:

// Check 3: give system calls pointers that are never valid user memory.
// A safe kernel refuses them all (returns -1).
void
test_bad_pointer(void)
{
 13a:	1101                	addi	sp,sp,-32
 13c:	ec06                	sd	ra,24(sp)
 13e:	e822                	sd	s0,16(sp)
 140:	e426                	sd	s1,8(sp)
 142:	e04a                	sd	s2,0(sp)
 144:	1000                	addi	s0,sp,32
  char *kernel_addr = (char *)0x80000000L;       // inside the kernel
  char *huge_addr = (char *)0xffffffffffffffffL; // outside the address space
  int accepted = 0;                              // how many the kernel allowed

  // the kernel WRITES to the pointer
  if (getprocinfo(32, kernel_addr) >= 0)
 146:	4585                	li	a1,1
 148:	05fe                	slli	a1,a1,0x1f
 14a:	02000513          	li	a0,32
 14e:	410000ef          	jal	55e <getprocinfo>
 152:	fff54913          	not	s2,a0
 156:	01f9591b          	srliw	s2,s2,0x1f
    accepted++;
  if (getprocinfo(32, huge_addr) >= 0)
 15a:	55fd                	li	a1,-1
 15c:	02000513          	li	a0,32
 160:	3fe000ef          	jal	55e <getprocinfo>
    accepted++;
 164:	fff54493          	not	s1,a0
 168:	90fd                	srli	s1,s1,0x3f
 16a:	94ca                	add	s1,s1,s2
  if (pipe((int *)kernel_addr) >= 0)
 16c:	4505                	li	a0,1
 16e:	057e                	slli	a0,a0,0x1f
 170:	356000ef          	jal	4c6 <pipe>
 174:	00054363          	bltz	a0,17a <test_bad_pointer+0x40>
    accepted++;
 178:	2485                	addiw	s1,s1,1

  // the kernel READS from the pointer
  if (open(kernel_addr, 0) >= 0)
 17a:	4581                	li	a1,0
 17c:	4505                	li	a0,1
 17e:	057e                	slli	a0,a0,0x1f
 180:	376000ef          	jal	4f6 <open>
 184:	00054363          	bltz	a0,18a <test_bad_pointer+0x50>
    accepted++;
 188:	2485                	addiw	s1,s1,1

  report("syscalls: user pointers not validated", accepted > 0,
 18a:	00001617          	auipc	a2,0x1
 18e:	a5e60613          	addi	a2,a2,-1442 # be8 <malloc+0x200>
 192:	009025b3          	sgtz	a1,s1
 196:	00001517          	auipc	a0,0x1
 19a:	a8250513          	addi	a0,a0,-1406 # c18 <malloc+0x230>
 19e:	e63ff0ef          	jal	0 <report>
         "kernel accepted an address outside user memory");
}
 1a2:	60e2                	ld	ra,24(sp)
 1a4:	6442                	ld	s0,16(sp)
 1a6:	64a2                	ld	s1,8(sp)
 1a8:	6902                	ld	s2,0(sp)
 1aa:	6105                	addi	sp,sp,32
 1ac:	8082                	ret

00000000000001ae <main>:

int
main(void)
{
 1ae:	1141                	addi	sp,sp,-16
 1b0:	e406                	sd	ra,8(sp)
 1b2:	e022                	sd	s0,0(sp)
 1b4:	0800                	addi	s0,sp,16
  printf("----- xv6 vulnerability check -----\n");
 1b6:	00001517          	auipc	a0,0x1
 1ba:	a9a50513          	addi	a0,a0,-1382 # c50 <malloc+0x268>
 1be:	76e000ef          	jal	92c <printf>
  test_overread();
 1c2:	e7dff0ef          	jal	3e <test_overread>
  test_privesc();
 1c6:	f33ff0ef          	jal	f8 <test_privesc>
  test_bad_pointer();
 1ca:	f71ff0ef          	jal	13a <test_bad_pointer>
  printf("--- %d vulnerabilit%s found ---\n", vulns, vulns == 1 ? "y" : "ies");
 1ce:	00001597          	auipc	a1,0x1
 1d2:	e325a583          	lw	a1,-462(a1) # 1000 <vulns>
 1d6:	4785                	li	a5,1
 1d8:	00001617          	auipc	a2,0x1
 1dc:	a7060613          	addi	a2,a2,-1424 # c48 <malloc+0x260>
 1e0:	00f58b63          	beq	a1,a5,1f6 <main+0x48>
 1e4:	00001517          	auipc	a0,0x1
 1e8:	a9450513          	addi	a0,a0,-1388 # c78 <malloc+0x290>
 1ec:	740000ef          	jal	92c <printf>
  exit(0);
 1f0:	4501                	li	a0,0
 1f2:	2c4000ef          	jal	4b6 <exit>
  printf("--- %d vulnerabilit%s found ---\n", vulns, vulns == 1 ? "y" : "ies");
 1f6:	00001617          	auipc	a2,0x1
 1fa:	a4a60613          	addi	a2,a2,-1462 # c40 <malloc+0x258>
 1fe:	b7dd                	j	1e4 <main+0x36>

0000000000000200 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 200:	1141                	addi	sp,sp,-16
 202:	e406                	sd	ra,8(sp)
 204:	e022                	sd	s0,0(sp)
 206:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 208:	fa7ff0ef          	jal	1ae <main>
  exit(r);
 20c:	2aa000ef          	jal	4b6 <exit>

0000000000000210 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 210:	1141                	addi	sp,sp,-16
 212:	e406                	sd	ra,8(sp)
 214:	e022                	sd	s0,0(sp)
 216:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 218:	87aa                	mv	a5,a0
 21a:	0585                	addi	a1,a1,1
 21c:	0785                	addi	a5,a5,1
 21e:	fff5c703          	lbu	a4,-1(a1)
 222:	fee78fa3          	sb	a4,-1(a5)
 226:	fb75                	bnez	a4,21a <strcpy+0xa>
    ;
  return os;
}
 228:	60a2                	ld	ra,8(sp)
 22a:	6402                	ld	s0,0(sp)
 22c:	0141                	addi	sp,sp,16
 22e:	8082                	ret

0000000000000230 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 230:	1141                	addi	sp,sp,-16
 232:	e406                	sd	ra,8(sp)
 234:	e022                	sd	s0,0(sp)
 236:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 238:	00054783          	lbu	a5,0(a0)
 23c:	cb91                	beqz	a5,250 <strcmp+0x20>
 23e:	0005c703          	lbu	a4,0(a1)
 242:	00f71763          	bne	a4,a5,250 <strcmp+0x20>
    p++, q++;
 246:	0505                	addi	a0,a0,1
 248:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 24a:	00054783          	lbu	a5,0(a0)
 24e:	fbe5                	bnez	a5,23e <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 250:	0005c503          	lbu	a0,0(a1)
}
 254:	40a7853b          	subw	a0,a5,a0
 258:	60a2                	ld	ra,8(sp)
 25a:	6402                	ld	s0,0(sp)
 25c:	0141                	addi	sp,sp,16
 25e:	8082                	ret

0000000000000260 <strlen>:

uint
strlen(const char *s)
{
 260:	1141                	addi	sp,sp,-16
 262:	e406                	sd	ra,8(sp)
 264:	e022                	sd	s0,0(sp)
 266:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 268:	00054783          	lbu	a5,0(a0)
 26c:	cf91                	beqz	a5,288 <strlen+0x28>
 26e:	00150793          	addi	a5,a0,1
 272:	86be                	mv	a3,a5
 274:	0785                	addi	a5,a5,1
 276:	fff7c703          	lbu	a4,-1(a5)
 27a:	ff65                	bnez	a4,272 <strlen+0x12>
 27c:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 280:	60a2                	ld	ra,8(sp)
 282:	6402                	ld	s0,0(sp)
 284:	0141                	addi	sp,sp,16
 286:	8082                	ret
  for (n = 0; s[n]; n++)
 288:	4501                	li	a0,0
 28a:	bfdd                	j	280 <strlen+0x20>

000000000000028c <memset>:

void *
memset(void *dst, int c, uint n)
{
 28c:	1141                	addi	sp,sp,-16
 28e:	e406                	sd	ra,8(sp)
 290:	e022                	sd	s0,0(sp)
 292:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 294:	ca19                	beqz	a2,2aa <memset+0x1e>
 296:	87aa                	mv	a5,a0
 298:	1602                	slli	a2,a2,0x20
 29a:	9201                	srli	a2,a2,0x20
 29c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2a0:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 2a4:	0785                	addi	a5,a5,1
 2a6:	fee79de3          	bne	a5,a4,2a0 <memset+0x14>
  }
  return dst;
}
 2aa:	60a2                	ld	ra,8(sp)
 2ac:	6402                	ld	s0,0(sp)
 2ae:	0141                	addi	sp,sp,16
 2b0:	8082                	ret

00000000000002b2 <strchr>:

char *
strchr(const char *s, char c)
{
 2b2:	1141                	addi	sp,sp,-16
 2b4:	e406                	sd	ra,8(sp)
 2b6:	e022                	sd	s0,0(sp)
 2b8:	0800                	addi	s0,sp,16
  for (; *s; s++)
 2ba:	00054783          	lbu	a5,0(a0)
 2be:	c799                	beqz	a5,2cc <strchr+0x1a>
    if (*s == c)
 2c0:	00f58763          	beq	a1,a5,2ce <strchr+0x1c>
  for (; *s; s++)
 2c4:	0505                	addi	a0,a0,1
 2c6:	00054783          	lbu	a5,0(a0)
 2ca:	fbfd                	bnez	a5,2c0 <strchr+0xe>
      return (char *)s;
  return 0;
 2cc:	4501                	li	a0,0
}
 2ce:	60a2                	ld	ra,8(sp)
 2d0:	6402                	ld	s0,0(sp)
 2d2:	0141                	addi	sp,sp,16
 2d4:	8082                	ret

00000000000002d6 <gets>:

char *
gets(char *buf, int max)
{
 2d6:	711d                	addi	sp,sp,-96
 2d8:	ec86                	sd	ra,88(sp)
 2da:	e8a2                	sd	s0,80(sp)
 2dc:	e4a6                	sd	s1,72(sp)
 2de:	e0ca                	sd	s2,64(sp)
 2e0:	fc4e                	sd	s3,56(sp)
 2e2:	f852                	sd	s4,48(sp)
 2e4:	f456                	sd	s5,40(sp)
 2e6:	f05a                	sd	s6,32(sp)
 2e8:	ec5e                	sd	s7,24(sp)
 2ea:	e862                	sd	s8,16(sp)
 2ec:	1080                	addi	s0,sp,96
 2ee:	8baa                	mv	s7,a0
 2f0:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 2f2:	892a                	mv	s2,a0
 2f4:	4481                	li	s1,0
    cc = read(0, &c, 1);
 2f6:	faf40b13          	addi	s6,s0,-81
 2fa:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 2fc:	8c26                	mv	s8,s1
 2fe:	0014899b          	addiw	s3,s1,1
 302:	84ce                	mv	s1,s3
 304:	0349d863          	bge	s3,s4,334 <gets+0x5e>
    cc = read(0, &c, 1);
 308:	8656                	mv	a2,s5
 30a:	85da                	mv	a1,s6
 30c:	4501                	li	a0,0
 30e:	1c0000ef          	jal	4ce <read>
    if (cc < 1)
 312:	02a05163          	blez	a0,334 <gets+0x5e>
      break;
    buf[i++] = c;
 316:	faf44783          	lbu	a5,-81(s0)
 31a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 31e:	0905                	addi	s2,s2,1
 320:	ff678713          	addi	a4,a5,-10
 324:	00173713          	seqz	a4,a4
 328:	17cd                	addi	a5,a5,-13
 32a:	0017b793          	seqz	a5,a5
 32e:	8fd9                	or	a5,a5,a4
 330:	d7f1                	beqz	a5,2fc <gets+0x26>
    buf[i++] = c;
 332:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 334:	9c5e                	add	s8,s8,s7
 336:	000c0023          	sb	zero,0(s8)
  return buf;
}
 33a:	855e                	mv	a0,s7
 33c:	60e6                	ld	ra,88(sp)
 33e:	6446                	ld	s0,80(sp)
 340:	64a6                	ld	s1,72(sp)
 342:	6906                	ld	s2,64(sp)
 344:	79e2                	ld	s3,56(sp)
 346:	7a42                	ld	s4,48(sp)
 348:	7aa2                	ld	s5,40(sp)
 34a:	7b02                	ld	s6,32(sp)
 34c:	6be2                	ld	s7,24(sp)
 34e:	6c42                	ld	s8,16(sp)
 350:	6125                	addi	sp,sp,96
 352:	8082                	ret

0000000000000354 <stat>:

int
stat(const char *n, struct stat *st)
{
 354:	1101                	addi	sp,sp,-32
 356:	ec06                	sd	ra,24(sp)
 358:	e822                	sd	s0,16(sp)
 35a:	e04a                	sd	s2,0(sp)
 35c:	1000                	addi	s0,sp,32
 35e:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 360:	4581                	li	a1,0
 362:	194000ef          	jal	4f6 <open>
  if (fd < 0)
 366:	02054263          	bltz	a0,38a <stat+0x36>
 36a:	e426                	sd	s1,8(sp)
 36c:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 36e:	85ca                	mv	a1,s2
 370:	19e000ef          	jal	50e <fstat>
 374:	892a                	mv	s2,a0
  close(fd);
 376:	8526                	mv	a0,s1
 378:	166000ef          	jal	4de <close>
  return r;
 37c:	64a2                	ld	s1,8(sp)
}
 37e:	854a                	mv	a0,s2
 380:	60e2                	ld	ra,24(sp)
 382:	6442                	ld	s0,16(sp)
 384:	6902                	ld	s2,0(sp)
 386:	6105                	addi	sp,sp,32
 388:	8082                	ret
    return -1;
 38a:	57fd                	li	a5,-1
 38c:	893e                	mv	s2,a5
 38e:	bfc5                	j	37e <stat+0x2a>

0000000000000390 <atoi>:

int
atoi(const char *s)
{
 390:	1141                	addi	sp,sp,-16
 392:	e406                	sd	ra,8(sp)
 394:	e022                	sd	s0,0(sp)
 396:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 398:	00054683          	lbu	a3,0(a0)
 39c:	fd06879b          	addiw	a5,a3,-48
 3a0:	0ff7f793          	zext.b	a5,a5
 3a4:	4625                	li	a2,9
 3a6:	02f66963          	bltu	a2,a5,3d8 <atoi+0x48>
 3aa:	872a                	mv	a4,a0
  n = 0;
 3ac:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 3ae:	0705                	addi	a4,a4,1
 3b0:	0025179b          	slliw	a5,a0,0x2
 3b4:	9fa9                	addw	a5,a5,a0
 3b6:	0017979b          	slliw	a5,a5,0x1
 3ba:	9fb5                	addw	a5,a5,a3
 3bc:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 3c0:	00074683          	lbu	a3,0(a4)
 3c4:	fd06879b          	addiw	a5,a3,-48
 3c8:	0ff7f793          	zext.b	a5,a5
 3cc:	fef671e3          	bgeu	a2,a5,3ae <atoi+0x1e>
  return n;
}
 3d0:	60a2                	ld	ra,8(sp)
 3d2:	6402                	ld	s0,0(sp)
 3d4:	0141                	addi	sp,sp,16
 3d6:	8082                	ret
  n = 0;
 3d8:	4501                	li	a0,0
 3da:	bfdd                	j	3d0 <atoi+0x40>

00000000000003dc <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 3dc:	1141                	addi	sp,sp,-16
 3de:	e406                	sd	ra,8(sp)
 3e0:	e022                	sd	s0,0(sp)
 3e2:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 3e4:	02b57563          	bgeu	a0,a1,40e <memmove+0x32>
    while (n-- > 0)
 3e8:	00c05f63          	blez	a2,406 <memmove+0x2a>
 3ec:	1602                	slli	a2,a2,0x20
 3ee:	9201                	srli	a2,a2,0x20
 3f0:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 3f4:	872a                	mv	a4,a0
      *dst++ = *src++;
 3f6:	0585                	addi	a1,a1,1
 3f8:	0705                	addi	a4,a4,1
 3fa:	fff5c683          	lbu	a3,-1(a1)
 3fe:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 402:	fee79ae3          	bne	a5,a4,3f6 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 406:	60a2                	ld	ra,8(sp)
 408:	6402                	ld	s0,0(sp)
 40a:	0141                	addi	sp,sp,16
 40c:	8082                	ret
    while (n-- > 0)
 40e:	fec05ce3          	blez	a2,406 <memmove+0x2a>
    dst += n;
 412:	00c50733          	add	a4,a0,a2
    src += n;
 416:	95b2                	add	a1,a1,a2
 418:	fff6079b          	addiw	a5,a2,-1
 41c:	1782                	slli	a5,a5,0x20
 41e:	9381                	srli	a5,a5,0x20
 420:	fff7c793          	not	a5,a5
 424:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 426:	15fd                	addi	a1,a1,-1
 428:	177d                	addi	a4,a4,-1
 42a:	0005c683          	lbu	a3,0(a1)
 42e:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 432:	fef71ae3          	bne	a4,a5,426 <memmove+0x4a>
 436:	bfc1                	j	406 <memmove+0x2a>

0000000000000438 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 438:	1141                	addi	sp,sp,-16
 43a:	e406                	sd	ra,8(sp)
 43c:	e022                	sd	s0,0(sp)
 43e:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 440:	ce19                	beqz	a2,45e <memcmp+0x26>
 442:	1602                	slli	a2,a2,0x20
 444:	9201                	srli	a2,a2,0x20
 446:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 44a:	00054783          	lbu	a5,0(a0)
 44e:	0005c703          	lbu	a4,0(a1)
 452:	00e79b63          	bne	a5,a4,468 <memcmp+0x30>
      return *p1 - *p2;
    }
    p1++;
 456:	0505                	addi	a0,a0,1
    p2++;
 458:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 45a:	fed518e3          	bne	a0,a3,44a <memcmp+0x12>
  }
  return 0;
 45e:	4501                	li	a0,0
}
 460:	60a2                	ld	ra,8(sp)
 462:	6402                	ld	s0,0(sp)
 464:	0141                	addi	sp,sp,16
 466:	8082                	ret
      return *p1 - *p2;
 468:	40e7853b          	subw	a0,a5,a4
 46c:	bfd5                	j	460 <memcmp+0x28>

000000000000046e <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 46e:	1141                	addi	sp,sp,-16
 470:	e406                	sd	ra,8(sp)
 472:	e022                	sd	s0,0(sp)
 474:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 476:	f67ff0ef          	jal	3dc <memmove>
}
 47a:	60a2                	ld	ra,8(sp)
 47c:	6402                	ld	s0,0(sp)
 47e:	0141                	addi	sp,sp,16
 480:	8082                	ret

0000000000000482 <sbrk>:

char *
sbrk(int n)
{
 482:	1141                	addi	sp,sp,-16
 484:	e406                	sd	ra,8(sp)
 486:	e022                	sd	s0,0(sp)
 488:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 48a:	4585                	li	a1,1
 48c:	0b2000ef          	jal	53e <sys_sbrk>
}
 490:	60a2                	ld	ra,8(sp)
 492:	6402                	ld	s0,0(sp)
 494:	0141                	addi	sp,sp,16
 496:	8082                	ret

0000000000000498 <sbrklazy>:

char *
sbrklazy(int n)
{
 498:	1141                	addi	sp,sp,-16
 49a:	e406                	sd	ra,8(sp)
 49c:	e022                	sd	s0,0(sp)
 49e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 4a0:	4589                	li	a1,2
 4a2:	09c000ef          	jal	53e <sys_sbrk>
}
 4a6:	60a2                	ld	ra,8(sp)
 4a8:	6402                	ld	s0,0(sp)
 4aa:	0141                	addi	sp,sp,16
 4ac:	8082                	ret

00000000000004ae <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 4ae:	4885                	li	a7,1
 ecall
 4b0:	00000073          	ecall
 ret
 4b4:	8082                	ret

00000000000004b6 <exit>:
.global exit
exit:
 li a7, SYS_exit
 4b6:	4889                	li	a7,2
 ecall
 4b8:	00000073          	ecall
 ret
 4bc:	8082                	ret

00000000000004be <wait>:
.global wait
wait:
 li a7, SYS_wait
 4be:	488d                	li	a7,3
 ecall
 4c0:	00000073          	ecall
 ret
 4c4:	8082                	ret

00000000000004c6 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4c6:	4891                	li	a7,4
 ecall
 4c8:	00000073          	ecall
 ret
 4cc:	8082                	ret

00000000000004ce <read>:
.global read
read:
 li a7, SYS_read
 4ce:	4895                	li	a7,5
 ecall
 4d0:	00000073          	ecall
 ret
 4d4:	8082                	ret

00000000000004d6 <write>:
.global write
write:
 li a7, SYS_write
 4d6:	48c1                	li	a7,16
 ecall
 4d8:	00000073          	ecall
 ret
 4dc:	8082                	ret

00000000000004de <close>:
.global close
close:
 li a7, SYS_close
 4de:	48d5                	li	a7,21
 ecall
 4e0:	00000073          	ecall
 ret
 4e4:	8082                	ret

00000000000004e6 <kill>:
.global kill
kill:
 li a7, SYS_kill
 4e6:	4899                	li	a7,6
 ecall
 4e8:	00000073          	ecall
 ret
 4ec:	8082                	ret

00000000000004ee <exec>:
.global exec
exec:
 li a7, SYS_exec
 4ee:	489d                	li	a7,7
 ecall
 4f0:	00000073          	ecall
 ret
 4f4:	8082                	ret

00000000000004f6 <open>:
.global open
open:
 li a7, SYS_open
 4f6:	48bd                	li	a7,15
 ecall
 4f8:	00000073          	ecall
 ret
 4fc:	8082                	ret

00000000000004fe <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 4fe:	48c5                	li	a7,17
 ecall
 500:	00000073          	ecall
 ret
 504:	8082                	ret

0000000000000506 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 506:	48c9                	li	a7,18
 ecall
 508:	00000073          	ecall
 ret
 50c:	8082                	ret

000000000000050e <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 50e:	48a1                	li	a7,8
 ecall
 510:	00000073          	ecall
 ret
 514:	8082                	ret

0000000000000516 <link>:
.global link
link:
 li a7, SYS_link
 516:	48cd                	li	a7,19
 ecall
 518:	00000073          	ecall
 ret
 51c:	8082                	ret

000000000000051e <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 51e:	48d1                	li	a7,20
 ecall
 520:	00000073          	ecall
 ret
 524:	8082                	ret

0000000000000526 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 526:	48a5                	li	a7,9
 ecall
 528:	00000073          	ecall
 ret
 52c:	8082                	ret

000000000000052e <dup>:
.global dup
dup:
 li a7, SYS_dup
 52e:	48a9                	li	a7,10
 ecall
 530:	00000073          	ecall
 ret
 534:	8082                	ret

0000000000000536 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 536:	48ad                	li	a7,11
 ecall
 538:	00000073          	ecall
 ret
 53c:	8082                	ret

000000000000053e <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 53e:	48b1                	li	a7,12
 ecall
 540:	00000073          	ecall
 ret
 544:	8082                	ret

0000000000000546 <pause>:
.global pause
pause:
 li a7, SYS_pause
 546:	48b5                	li	a7,13
 ecall
 548:	00000073          	ecall
 ret
 54c:	8082                	ret

000000000000054e <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 54e:	48b9                	li	a7,14
 ecall
 550:	00000073          	ecall
 ret
 554:	8082                	ret

0000000000000556 <sync>:
.global sync
sync:
 li a7, SYS_sync
 556:	48d9                	li	a7,22
 ecall
 558:	00000073          	ecall
 ret
 55c:	8082                	ret

000000000000055e <getprocinfo>:
.global getprocinfo
getprocinfo:
 li a7, SYS_getprocinfo
 55e:	48dd                	li	a7,23
 ecall
 560:	00000073          	ecall
 ret
 564:	8082                	ret

0000000000000566 <setroot>:
.global setroot
setroot:
 li a7, SYS_setroot
 566:	48e1                	li	a7,24
 ecall
 568:	00000073          	ecall
 ret
 56c:	8082                	ret

000000000000056e <readpassword>:
.global readpassword
readpassword:
 li a7, SYS_readpassword
 56e:	48e5                	li	a7,25
 ecall
 570:	00000073          	ecall
 ret
 574:	8082                	ret

0000000000000576 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 576:	1101                	addi	sp,sp,-32
 578:	ec06                	sd	ra,24(sp)
 57a:	e822                	sd	s0,16(sp)
 57c:	1000                	addi	s0,sp,32
 57e:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 582:	4605                	li	a2,1
 584:	fef40593          	addi	a1,s0,-17
 588:	f4fff0ef          	jal	4d6 <write>
}
 58c:	60e2                	ld	ra,24(sp)
 58e:	6442                	ld	s0,16(sp)
 590:	6105                	addi	sp,sp,32
 592:	8082                	ret

0000000000000594 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 594:	715d                	addi	sp,sp,-80
 596:	e486                	sd	ra,72(sp)
 598:	e0a2                	sd	s0,64(sp)
 59a:	f84a                	sd	s2,48(sp)
 59c:	f44e                	sd	s3,40(sp)
 59e:	0880                	addi	s0,sp,80
 5a0:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 5a2:	00d036b3          	snez	a3,a3
 5a6:	03f5d793          	srli	a5,a1,0x3f
 5aa:	8efd                	and	a3,a3,a5
  neg = 0;
 5ac:	4301                	li	t1,0
  if (sgn && xx < 0) {
 5ae:	c681                	beqz	a3,5b6 <printint+0x22>
    neg = 1;
    x = -xx;
 5b0:	40b005b3          	neg	a1,a1
    neg = 1;
 5b4:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 5b6:	fb840993          	addi	s3,s0,-72
  neg = 0;
 5ba:	86ce                	mv	a3,s3
  i = 0;
 5bc:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 5be:	00000817          	auipc	a6,0x0
 5c2:	6ea80813          	addi	a6,a6,1770 # ca8 <digits>
 5c6:	88ba                	mv	a7,a4
 5c8:	0017051b          	addiw	a0,a4,1
 5cc:	872a                	mv	a4,a0
 5ce:	02c5f7b3          	remu	a5,a1,a2
 5d2:	97c2                	add	a5,a5,a6
 5d4:	0007c783          	lbu	a5,0(a5)
 5d8:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 5dc:	87ae                	mv	a5,a1
 5de:	02c5d5b3          	divu	a1,a1,a2
 5e2:	0685                	addi	a3,a3,1
 5e4:	fec7f1e3          	bgeu	a5,a2,5c6 <printint+0x32>
  if (neg)
 5e8:	00030b63          	beqz	t1,5fe <printint+0x6a>
    buf[i++] = '-';
 5ec:	fd040793          	addi	a5,s0,-48
 5f0:	953e                	add	a0,a0,a5
 5f2:	02d00793          	li	a5,45
 5f6:	fef50423          	sb	a5,-24(a0)
 5fa:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 5fe:	02e05563          	blez	a4,628 <printint+0x94>
 602:	fc26                	sd	s1,56(sp)
 604:	377d                	addiw	a4,a4,-1
 606:	00e984b3          	add	s1,s3,a4
 60a:	19fd                	addi	s3,s3,-1
 60c:	99ba                	add	s3,s3,a4
 60e:	1702                	slli	a4,a4,0x20
 610:	9301                	srli	a4,a4,0x20
 612:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 616:	0004c583          	lbu	a1,0(s1)
 61a:	854a                	mv	a0,s2
 61c:	f5bff0ef          	jal	576 <putc>
  while (--i >= 0)
 620:	14fd                	addi	s1,s1,-1
 622:	ff349ae3          	bne	s1,s3,616 <printint+0x82>
 626:	74e2                	ld	s1,56(sp)
}
 628:	60a6                	ld	ra,72(sp)
 62a:	6406                	ld	s0,64(sp)
 62c:	7942                	ld	s2,48(sp)
 62e:	79a2                	ld	s3,40(sp)
 630:	6161                	addi	sp,sp,80
 632:	8082                	ret

0000000000000634 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 634:	711d                	addi	sp,sp,-96
 636:	ec86                	sd	ra,88(sp)
 638:	e8a2                	sd	s0,80(sp)
 63a:	e4a6                	sd	s1,72(sp)
 63c:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 63e:	0005c483          	lbu	s1,0(a1)
 642:	2a048063          	beqz	s1,8e2 <vprintf+0x2ae>
 646:	e0ca                	sd	s2,64(sp)
 648:	fc4e                	sd	s3,56(sp)
 64a:	f852                	sd	s4,48(sp)
 64c:	f456                	sd	s5,40(sp)
 64e:	f05a                	sd	s6,32(sp)
 650:	ec5e                	sd	s7,24(sp)
 652:	e862                	sd	s8,16(sp)
 654:	8b2a                	mv	s6,a0
 656:	8a2e                	mv	s4,a1
 658:	8bb2                	mv	s7,a2
  state = 0;
 65a:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 65c:	4901                	li	s2,0
 65e:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 660:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 664:	06400c13          	li	s8,100
 668:	a00d                	j	68a <vprintf+0x56>
        putc(fd, c0);
 66a:	85a6                	mv	a1,s1
 66c:	855a                	mv	a0,s6
 66e:	f09ff0ef          	jal	576 <putc>
 672:	a019                	j	678 <vprintf+0x44>
    } else if (state == '%') {
 674:	03598363          	beq	s3,s5,69a <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 678:	0019079b          	addiw	a5,s2,1
 67c:	893e                	mv	s2,a5
 67e:	873e                	mv	a4,a5
 680:	97d2                	add	a5,a5,s4
 682:	0007c483          	lbu	s1,0(a5)
 686:	24048763          	beqz	s1,8d4 <vprintf+0x2a0>
    c0 = fmt[i] & 0xff;
 68a:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 68e:	fe0993e3          	bnez	s3,674 <vprintf+0x40>
      if (c0 == '%') {
 692:	fd579ce3          	bne	a5,s5,66a <vprintf+0x36>
        state = '%';
 696:	89be                	mv	s3,a5
 698:	b7c5                	j	678 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 69a:	00ea06b3          	add	a3,s4,a4
 69e:	0016c603          	lbu	a2,1(a3)
      if (c1)
 6a2:	24060563          	beqz	a2,8ec <vprintf+0x2b8>
      if (c0 == 'd') {
 6a6:	0b878763          	beq	a5,s8,754 <vprintf+0x120>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 6aa:	f9478693          	addi	a3,a5,-108
 6ae:	0016b693          	seqz	a3,a3
 6b2:	f9c60593          	addi	a1,a2,-100
 6b6:	0015b593          	seqz	a1,a1
 6ba:	8df5                	and	a1,a1,a3
 6bc:	e9c5                	bnez	a1,76c <vprintf+0x138>
        c2 = fmt[i + 2] & 0xff;
 6be:	9752                	add	a4,a4,s4
 6c0:	00274503          	lbu	a0,2(a4)
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 6c4:	f9460713          	addi	a4,a2,-108
 6c8:	00173713          	seqz	a4,a4
 6cc:	8f75                	and	a4,a4,a3
 6ce:	f9c50593          	addi	a1,a0,-100
 6d2:	0015b593          	seqz	a1,a1
 6d6:	8df9                	and	a1,a1,a4
 6d8:	e5dd                	bnez	a1,786 <vprintf+0x152>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 6da:	07500593          	li	a1,117
 6de:	0cb78163          	beq	a5,a1,7a0 <vprintf+0x16c>
        printint(fd, va_arg(ap, uint32), 10, 0);
      } else if (c0 == 'l' && c1 == 'u') {
 6e2:	f8b60593          	addi	a1,a2,-117
 6e6:	0015b593          	seqz	a1,a1
 6ea:	8df5                	and	a1,a1,a3
 6ec:	e5f1                	bnez	a1,7b8 <vprintf+0x184>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 6ee:	f8b50593          	addi	a1,a0,-117
 6f2:	0015b593          	seqz	a1,a1
 6f6:	8df9                	and	a1,a1,a4
 6f8:	ede9                	bnez	a1,7d2 <vprintf+0x19e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 6fa:	07800593          	li	a1,120
 6fe:	0eb78763          	beq	a5,a1,7ec <vprintf+0x1b8>
        printint(fd, va_arg(ap, uint32), 16, 0);
      } else if (c0 == 'l' && c1 == 'x') {
 702:	f8860613          	addi	a2,a2,-120
 706:	00163613          	seqz	a2,a2
 70a:	8ef1                	and	a3,a3,a2
 70c:	0e069c63          	bnez	a3,804 <vprintf+0x1d0>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 710:	f8850513          	addi	a0,a0,-120
 714:	00153513          	seqz	a0,a0
 718:	8f69                	and	a4,a4,a0
 71a:	10071263          	bnez	a4,81e <vprintf+0x1ea>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 71e:	07000713          	li	a4,112
 722:	10e78a63          	beq	a5,a4,836 <vprintf+0x202>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 726:	06300713          	li	a4,99
 72a:	14e78a63          	beq	a5,a4,87e <vprintf+0x24a>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 72e:	07300713          	li	a4,115
 732:	16e78063          	beq	a5,a4,892 <vprintf+0x25e>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 736:	02500713          	li	a4,37
 73a:	18e78863          	beq	a5,a4,8ca <vprintf+0x296>
        putc(fd, '%');
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 73e:	02500593          	li	a1,37
 742:	855a                	mv	a0,s6
 744:	e33ff0ef          	jal	576 <putc>
        putc(fd, c0);
 748:	85a6                	mv	a1,s1
 74a:	855a                	mv	a0,s6
 74c:	e2bff0ef          	jal	576 <putc>
      }

      state = 0;
 750:	4981                	li	s3,0
 752:	b71d                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 754:	008b8493          	addi	s1,s7,8
 758:	4685                	li	a3,1
 75a:	4629                	li	a2,10
 75c:	000ba583          	lw	a1,0(s7)
 760:	855a                	mv	a0,s6
 762:	e33ff0ef          	jal	594 <printint>
 766:	8ba6                	mv	s7,s1
      state = 0;
 768:	4981                	li	s3,0
 76a:	b739                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 76c:	008b8493          	addi	s1,s7,8
 770:	4685                	li	a3,1
 772:	4629                	li	a2,10
 774:	000bb583          	ld	a1,0(s7)
 778:	855a                	mv	a0,s6
 77a:	e1bff0ef          	jal	594 <printint>
        i += 1;
 77e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 780:	8ba6                	mv	s7,s1
      state = 0;
 782:	4981                	li	s3,0
 784:	bdd5                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 786:	008b8493          	addi	s1,s7,8
 78a:	4685                	li	a3,1
 78c:	4629                	li	a2,10
 78e:	000bb583          	ld	a1,0(s7)
 792:	855a                	mv	a0,s6
 794:	e01ff0ef          	jal	594 <printint>
        i += 2;
 798:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 79a:	8ba6                	mv	s7,s1
      state = 0;
 79c:	4981                	li	s3,0
        i += 2;
 79e:	bde9                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 7a0:	008b8493          	addi	s1,s7,8
 7a4:	4681                	li	a3,0
 7a6:	4629                	li	a2,10
 7a8:	000be583          	lwu	a1,0(s7)
 7ac:	855a                	mv	a0,s6
 7ae:	de7ff0ef          	jal	594 <printint>
 7b2:	8ba6                	mv	s7,s1
      state = 0;
 7b4:	4981                	li	s3,0
 7b6:	b5c9                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7b8:	008b8493          	addi	s1,s7,8
 7bc:	4681                	li	a3,0
 7be:	4629                	li	a2,10
 7c0:	000bb583          	ld	a1,0(s7)
 7c4:	855a                	mv	a0,s6
 7c6:	dcfff0ef          	jal	594 <printint>
        i += 1;
 7ca:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 7cc:	8ba6                	mv	s7,s1
      state = 0;
 7ce:	4981                	li	s3,0
 7d0:	b565                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 7d2:	008b8493          	addi	s1,s7,8
 7d6:	4681                	li	a3,0
 7d8:	4629                	li	a2,10
 7da:	000bb583          	ld	a1,0(s7)
 7de:	855a                	mv	a0,s6
 7e0:	db5ff0ef          	jal	594 <printint>
        i += 2;
 7e4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 7e6:	8ba6                	mv	s7,s1
      state = 0;
 7e8:	4981                	li	s3,0
        i += 2;
 7ea:	b579                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 7ec:	008b8493          	addi	s1,s7,8
 7f0:	4681                	li	a3,0
 7f2:	4641                	li	a2,16
 7f4:	000be583          	lwu	a1,0(s7)
 7f8:	855a                	mv	a0,s6
 7fa:	d9bff0ef          	jal	594 <printint>
 7fe:	8ba6                	mv	s7,s1
      state = 0;
 800:	4981                	li	s3,0
 802:	bd9d                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 804:	008b8493          	addi	s1,s7,8
 808:	4681                	li	a3,0
 80a:	4641                	li	a2,16
 80c:	000bb583          	ld	a1,0(s7)
 810:	855a                	mv	a0,s6
 812:	d83ff0ef          	jal	594 <printint>
        i += 1;
 816:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 818:	8ba6                	mv	s7,s1
      state = 0;
 81a:	4981                	li	s3,0
 81c:	bdb1                	j	678 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 81e:	008b8493          	addi	s1,s7,8
 822:	4641                	li	a2,16
 824:	000bb583          	ld	a1,0(s7)
 828:	855a                	mv	a0,s6
 82a:	d6bff0ef          	jal	594 <printint>
        i += 2;
 82e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 830:	8ba6                	mv	s7,s1
      state = 0;
 832:	4981                	li	s3,0
        i += 2;
 834:	b591                	j	678 <vprintf+0x44>
 836:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 838:	008b8793          	addi	a5,s7,8
 83c:	8cbe                	mv	s9,a5
 83e:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 842:	03000593          	li	a1,48
 846:	855a                	mv	a0,s6
 848:	d2fff0ef          	jal	576 <putc>
  putc(fd, 'x');
 84c:	07800593          	li	a1,120
 850:	855a                	mv	a0,s6
 852:	d25ff0ef          	jal	576 <putc>
 856:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 858:	00000b97          	auipc	s7,0x0
 85c:	450b8b93          	addi	s7,s7,1104 # ca8 <digits>
 860:	03c9d793          	srli	a5,s3,0x3c
 864:	97de                	add	a5,a5,s7
 866:	0007c583          	lbu	a1,0(a5)
 86a:	855a                	mv	a0,s6
 86c:	d0bff0ef          	jal	576 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 870:	0992                	slli	s3,s3,0x4
 872:	34fd                	addiw	s1,s1,-1
 874:	f4f5                	bnez	s1,860 <vprintf+0x22c>
        printptr(fd, va_arg(ap, uint64));
 876:	8be6                	mv	s7,s9
      state = 0;
 878:	4981                	li	s3,0
 87a:	6ca2                	ld	s9,8(sp)
 87c:	bbf5                	j	678 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 87e:	008b8493          	addi	s1,s7,8
 882:	000bc583          	lbu	a1,0(s7)
 886:	855a                	mv	a0,s6
 888:	cefff0ef          	jal	576 <putc>
 88c:	8ba6                	mv	s7,s1
      state = 0;
 88e:	4981                	li	s3,0
 890:	b3e5                	j	678 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 892:	008b8993          	addi	s3,s7,8
 896:	000bb483          	ld	s1,0(s7)
 89a:	cc91                	beqz	s1,8b6 <vprintf+0x282>
        for (; *s; s++)
 89c:	0004c583          	lbu	a1,0(s1)
 8a0:	c195                	beqz	a1,8c4 <vprintf+0x290>
          putc(fd, *s);
 8a2:	855a                	mv	a0,s6
 8a4:	cd3ff0ef          	jal	576 <putc>
        for (; *s; s++)
 8a8:	0485                	addi	s1,s1,1
 8aa:	0004c583          	lbu	a1,0(s1)
 8ae:	f9f5                	bnez	a1,8a2 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 8b0:	8bce                	mv	s7,s3
      state = 0;
 8b2:	4981                	li	s3,0
 8b4:	b3d1                	j	678 <vprintf+0x44>
          s = "(null)";
 8b6:	00000497          	auipc	s1,0x0
 8ba:	3ea48493          	addi	s1,s1,1002 # ca0 <malloc+0x2b8>
        for (; *s; s++)
 8be:	02800593          	li	a1,40
 8c2:	b7c5                	j	8a2 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 8c4:	8bce                	mv	s7,s3
      state = 0;
 8c6:	4981                	li	s3,0
 8c8:	bb45                	j	678 <vprintf+0x44>
        putc(fd, '%');
 8ca:	85be                	mv	a1,a5
 8cc:	855a                	mv	a0,s6
 8ce:	ca9ff0ef          	jal	576 <putc>
 8d2:	bdbd                	j	750 <vprintf+0x11c>
 8d4:	6906                	ld	s2,64(sp)
 8d6:	79e2                	ld	s3,56(sp)
 8d8:	7a42                	ld	s4,48(sp)
 8da:	7aa2                	ld	s5,40(sp)
 8dc:	7b02                	ld	s6,32(sp)
 8de:	6be2                	ld	s7,24(sp)
 8e0:	6c42                	ld	s8,16(sp)
    }
  }
}
 8e2:	60e6                	ld	ra,88(sp)
 8e4:	6446                	ld	s0,80(sp)
 8e6:	64a6                	ld	s1,72(sp)
 8e8:	6125                	addi	sp,sp,96
 8ea:	8082                	ret
      if (c0 == 'd') {
 8ec:	06400713          	li	a4,100
 8f0:	e6e782e3          	beq	a5,a4,754 <vprintf+0x120>
      } else if (c0 == 'l' && c1 == 'd') {
 8f4:	f9478693          	addi	a3,a5,-108
 8f8:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 8fc:	8532                	mv	a0,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 8fe:	4701                	li	a4,0
 900:	bbe9                	j	6da <vprintf+0xa6>

0000000000000902 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 902:	715d                	addi	sp,sp,-80
 904:	ec06                	sd	ra,24(sp)
 906:	e822                	sd	s0,16(sp)
 908:	1000                	addi	s0,sp,32
 90a:	e010                	sd	a2,0(s0)
 90c:	e414                	sd	a3,8(s0)
 90e:	e818                	sd	a4,16(s0)
 910:	ec1c                	sd	a5,24(s0)
 912:	03043023          	sd	a6,32(s0)
 916:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 91a:	8622                	mv	a2,s0
 91c:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 920:	d15ff0ef          	jal	634 <vprintf>
}
 924:	60e2                	ld	ra,24(sp)
 926:	6442                	ld	s0,16(sp)
 928:	6161                	addi	sp,sp,80
 92a:	8082                	ret

000000000000092c <printf>:

void
printf(const char *fmt, ...)
{
 92c:	711d                	addi	sp,sp,-96
 92e:	ec06                	sd	ra,24(sp)
 930:	e822                	sd	s0,16(sp)
 932:	1000                	addi	s0,sp,32
 934:	e40c                	sd	a1,8(s0)
 936:	e810                	sd	a2,16(s0)
 938:	ec14                	sd	a3,24(s0)
 93a:	f018                	sd	a4,32(s0)
 93c:	f41c                	sd	a5,40(s0)
 93e:	03043823          	sd	a6,48(s0)
 942:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 946:	00840613          	addi	a2,s0,8
 94a:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 94e:	85aa                	mv	a1,a0
 950:	4505                	li	a0,1
 952:	ce3ff0ef          	jal	634 <vprintf>
}
 956:	60e2                	ld	ra,24(sp)
 958:	6442                	ld	s0,16(sp)
 95a:	6125                	addi	sp,sp,96
 95c:	8082                	ret

000000000000095e <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 95e:	1141                	addi	sp,sp,-16
 960:	e406                	sd	ra,8(sp)
 962:	e022                	sd	s0,0(sp)
 964:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 966:	ff050713          	addi	a4,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 96a:	00000797          	auipc	a5,0x0
 96e:	69e7b783          	ld	a5,1694(a5) # 1008 <freep>
 972:	a095                	j	9d6 <free+0x78>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
 974:	ff852583          	lw	a1,-8(a0)
 978:	6390                	ld	a2,0(a5)
 97a:	02059813          	slli	a6,a1,0x20
 97e:	01c85693          	srli	a3,a6,0x1c
 982:	96ba                	add	a3,a3,a4
 984:	02d60563          	beq	a2,a3,9ae <free+0x50>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 988:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 98c:	4790                	lw	a2,8(a5)
 98e:	02061593          	slli	a1,a2,0x20
 992:	01c5d693          	srli	a3,a1,0x1c
 996:	96be                	add	a3,a3,a5
 998:	02d70263          	beq	a4,a3,9bc <free+0x5e>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 99c:	e398                	sd	a4,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 99e:	00000717          	auipc	a4,0x0
 9a2:	66f73523          	sd	a5,1642(a4) # 1008 <freep>
}
 9a6:	60a2                	ld	ra,8(sp)
 9a8:	6402                	ld	s0,0(sp)
 9aa:	0141                	addi	sp,sp,16
 9ac:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 9ae:	4614                	lw	a3,8(a2)
 9b0:	9ead                	addw	a3,a3,a1
 9b2:	fed52c23          	sw	a3,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9b6:	6394                	ld	a3,0(a5)
 9b8:	6290                	ld	a2,0(a3)
 9ba:	b7f9                	j	988 <free+0x2a>
    p->s.size += bp->s.size;
 9bc:	ff852703          	lw	a4,-8(a0)
 9c0:	9f31                	addw	a4,a4,a2
 9c2:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9c4:	ff053703          	ld	a4,-16(a0)
 9c8:	bfd1                	j	99c <free+0x3e>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9ca:	6394                	ld	a3,0(a5)
 9cc:	00d7e463          	bltu	a5,a3,9d4 <free+0x76>
 9d0:	fad762e3          	bltu	a4,a3,974 <free+0x16>
 9d4:	87b6                	mv	a5,a3
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9d6:	fee7fae3          	bgeu	a5,a4,9ca <free+0x6c>
 9da:	6394                	ld	a3,0(a5)
 9dc:	f8d76ce3          	bltu	a4,a3,974 <free+0x16>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 9e0:	f8d7fae3          	bgeu	a5,a3,974 <free+0x16>
 9e4:	87b6                	mv	a5,a3
 9e6:	bfc5                	j	9d6 <free+0x78>

00000000000009e8 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 9e8:	7139                	addi	sp,sp,-64
 9ea:	fc06                	sd	ra,56(sp)
 9ec:	f822                	sd	s0,48(sp)
 9ee:	f04a                	sd	s2,32(sp)
 9f0:	ec4e                	sd	s3,24(sp)
 9f2:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 9f4:	02051993          	slli	s3,a0,0x20
 9f8:	0209d993          	srli	s3,s3,0x20
 9fc:	09bd                	addi	s3,s3,15
 9fe:	0049d993          	srli	s3,s3,0x4
 a02:	2985                	addiw	s3,s3,1
 a04:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 a06:	00000517          	auipc	a0,0x0
 a0a:	60253503          	ld	a0,1538(a0) # 1008 <freep>
 a0e:	c905                	beqz	a0,a3e <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a10:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a12:	4798                	lw	a4,8(a5)
 a14:	09377663          	bgeu	a4,s3,aa0 <malloc+0xb8>
 a18:	f426                	sd	s1,40(sp)
 a1a:	e852                	sd	s4,16(sp)
 a1c:	e456                	sd	s5,8(sp)
 a1e:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 a20:	8a4e                	mv	s4,s3
 a22:	6705                	lui	a4,0x1
 a24:	00e9f363          	bgeu	s3,a4,a2a <malloc+0x42>
 a28:	6a05                	lui	s4,0x1
 a2a:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a2e:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 a32:	00000497          	auipc	s1,0x0
 a36:	5d648493          	addi	s1,s1,1494 # 1008 <freep>
  if (p == SBRK_ERROR)
 a3a:	5afd                	li	s5,-1
 a3c:	a83d                	j	a7a <malloc+0x92>
 a3e:	f426                	sd	s1,40(sp)
 a40:	e852                	sd	s4,16(sp)
 a42:	e456                	sd	s5,8(sp)
 a44:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a46:	00000797          	auipc	a5,0x0
 a4a:	5ca78793          	addi	a5,a5,1482 # 1010 <base>
 a4e:	00000717          	auipc	a4,0x0
 a52:	5af73d23          	sd	a5,1466(a4) # 1008 <freep>
 a56:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a58:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 a5c:	b7d1                	j	a20 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 a5e:	6398                	ld	a4,0(a5)
 a60:	e118                	sd	a4,0(a0)
 a62:	a899                	j	ab8 <malloc+0xd0>
  hp->s.size = nu;
 a64:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 a68:	0541                	addi	a0,a0,16
 a6a:	ef5ff0ef          	jal	95e <free>
  return freep;
 a6e:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 a70:	c125                	beqz	a0,ad0 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a72:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a74:	4798                	lw	a4,8(a5)
 a76:	03277163          	bgeu	a4,s2,a98 <malloc+0xb0>
    if (p == freep)
 a7a:	6098                	ld	a4,0(s1)
 a7c:	853e                	mv	a0,a5
 a7e:	fef71ae3          	bne	a4,a5,a72 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 a82:	8552                	mv	a0,s4
 a84:	9ffff0ef          	jal	482 <sbrk>
  if (p == SBRK_ERROR)
 a88:	fd551ee3          	bne	a0,s5,a64 <malloc+0x7c>
        return 0;
 a8c:	4501                	li	a0,0
 a8e:	74a2                	ld	s1,40(sp)
 a90:	6a42                	ld	s4,16(sp)
 a92:	6aa2                	ld	s5,8(sp)
 a94:	6b02                	ld	s6,0(sp)
 a96:	a03d                	j	ac4 <malloc+0xdc>
 a98:	74a2                	ld	s1,40(sp)
 a9a:	6a42                	ld	s4,16(sp)
 a9c:	6aa2                	ld	s5,8(sp)
 a9e:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 aa0:	fae90fe3          	beq	s2,a4,a5e <malloc+0x76>
        p->s.size -= nunits;
 aa4:	4137073b          	subw	a4,a4,s3
 aa8:	c798                	sw	a4,8(a5)
        p += p->s.size;
 aaa:	02071693          	slli	a3,a4,0x20
 aae:	01c6d713          	srli	a4,a3,0x1c
 ab2:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ab4:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ab8:	00000717          	auipc	a4,0x0
 abc:	54a73823          	sd	a0,1360(a4) # 1008 <freep>
      return (void *)(p + 1);
 ac0:	01078513          	addi	a0,a5,16
  }
}
 ac4:	70e2                	ld	ra,56(sp)
 ac6:	7442                	ld	s0,48(sp)
 ac8:	7902                	ld	s2,32(sp)
 aca:	69e2                	ld	s3,24(sp)
 acc:	6121                	addi	sp,sp,64
 ace:	8082                	ret
 ad0:	74a2                	ld	s1,40(sp)
 ad2:	6a42                	ld	s4,16(sp)
 ad4:	6aa2                	ld	s5,8(sp)
 ad6:	6b02                	ld	s6,0(sp)
 ad8:	b7f5                	j	ac4 <malloc+0xdc>
