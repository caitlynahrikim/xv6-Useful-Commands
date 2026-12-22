
user/_password:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
   0:	1141                	addi	sp,sp,-16
   2:	e406                	sd	ra,8(sp)
   4:	e022                	sd	s0,0(sp)
   6:	0800                	addi	s0,sp,16
  // readpassword will print the flag if root or error message if not
  readpassword(0);
   8:	4501                	li	a0,0
   a:	378000ef          	jal	382 <readpassword>
  exit(0);
   e:	4501                	li	a0,0
  10:	2ba000ef          	jal	2ca <exit>

0000000000000014 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
  14:	1141                	addi	sp,sp,-16
  16:	e406                	sd	ra,8(sp)
  18:	e022                	sd	s0,0(sp)
  1a:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
  1c:	fe5ff0ef          	jal	0 <main>
  exit(r);
  20:	2aa000ef          	jal	2ca <exit>

0000000000000024 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
  24:	1141                	addi	sp,sp,-16
  26:	e406                	sd	ra,8(sp)
  28:	e022                	sd	s0,0(sp)
  2a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
  2c:	87aa                	mv	a5,a0
  2e:	0585                	addi	a1,a1,1
  30:	0785                	addi	a5,a5,1
  32:	fff5c703          	lbu	a4,-1(a1)
  36:	fee78fa3          	sb	a4,-1(a5)
  3a:	fb75                	bnez	a4,2e <strcpy+0xa>
    ;
  return os;
}
  3c:	60a2                	ld	ra,8(sp)
  3e:	6402                	ld	s0,0(sp)
  40:	0141                	addi	sp,sp,16
  42:	8082                	ret

0000000000000044 <strcmp>:

int
strcmp(const char *p, const char *q)
{
  44:	1141                	addi	sp,sp,-16
  46:	e406                	sd	ra,8(sp)
  48:	e022                	sd	s0,0(sp)
  4a:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
  4c:	00054783          	lbu	a5,0(a0)
  50:	cb91                	beqz	a5,64 <strcmp+0x20>
  52:	0005c703          	lbu	a4,0(a1)
  56:	00f71763          	bne	a4,a5,64 <strcmp+0x20>
    p++, q++;
  5a:	0505                	addi	a0,a0,1
  5c:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
  5e:	00054783          	lbu	a5,0(a0)
  62:	fbe5                	bnez	a5,52 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
  64:	0005c503          	lbu	a0,0(a1)
}
  68:	40a7853b          	subw	a0,a5,a0
  6c:	60a2                	ld	ra,8(sp)
  6e:	6402                	ld	s0,0(sp)
  70:	0141                	addi	sp,sp,16
  72:	8082                	ret

0000000000000074 <strlen>:

uint
strlen(const char *s)
{
  74:	1141                	addi	sp,sp,-16
  76:	e406                	sd	ra,8(sp)
  78:	e022                	sd	s0,0(sp)
  7a:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
  7c:	00054783          	lbu	a5,0(a0)
  80:	cf91                	beqz	a5,9c <strlen+0x28>
  82:	00150793          	addi	a5,a0,1
  86:	86be                	mv	a3,a5
  88:	0785                	addi	a5,a5,1
  8a:	fff7c703          	lbu	a4,-1(a5)
  8e:	ff65                	bnez	a4,86 <strlen+0x12>
  90:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
  94:	60a2                	ld	ra,8(sp)
  96:	6402                	ld	s0,0(sp)
  98:	0141                	addi	sp,sp,16
  9a:	8082                	ret
  for (n = 0; s[n]; n++)
  9c:	4501                	li	a0,0
  9e:	bfdd                	j	94 <strlen+0x20>

00000000000000a0 <memset>:

void *
memset(void *dst, int c, uint n)
{
  a0:	1141                	addi	sp,sp,-16
  a2:	e406                	sd	ra,8(sp)
  a4:	e022                	sd	s0,0(sp)
  a6:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
  a8:	ca19                	beqz	a2,be <memset+0x1e>
  aa:	87aa                	mv	a5,a0
  ac:	1602                	slli	a2,a2,0x20
  ae:	9201                	srli	a2,a2,0x20
  b0:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
  b4:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
  b8:	0785                	addi	a5,a5,1
  ba:	fee79de3          	bne	a5,a4,b4 <memset+0x14>
  }
  return dst;
}
  be:	60a2                	ld	ra,8(sp)
  c0:	6402                	ld	s0,0(sp)
  c2:	0141                	addi	sp,sp,16
  c4:	8082                	ret

00000000000000c6 <strchr>:

char *
strchr(const char *s, char c)
{
  c6:	1141                	addi	sp,sp,-16
  c8:	e406                	sd	ra,8(sp)
  ca:	e022                	sd	s0,0(sp)
  cc:	0800                	addi	s0,sp,16
  for (; *s; s++)
  ce:	00054783          	lbu	a5,0(a0)
  d2:	c799                	beqz	a5,e0 <strchr+0x1a>
    if (*s == c)
  d4:	00f58763          	beq	a1,a5,e2 <strchr+0x1c>
  for (; *s; s++)
  d8:	0505                	addi	a0,a0,1
  da:	00054783          	lbu	a5,0(a0)
  de:	fbfd                	bnez	a5,d4 <strchr+0xe>
      return (char *)s;
  return 0;
  e0:	4501                	li	a0,0
}
  e2:	60a2                	ld	ra,8(sp)
  e4:	6402                	ld	s0,0(sp)
  e6:	0141                	addi	sp,sp,16
  e8:	8082                	ret

00000000000000ea <gets>:

char *
gets(char *buf, int max)
{
  ea:	711d                	addi	sp,sp,-96
  ec:	ec86                	sd	ra,88(sp)
  ee:	e8a2                	sd	s0,80(sp)
  f0:	e4a6                	sd	s1,72(sp)
  f2:	e0ca                	sd	s2,64(sp)
  f4:	fc4e                	sd	s3,56(sp)
  f6:	f852                	sd	s4,48(sp)
  f8:	f456                	sd	s5,40(sp)
  fa:	f05a                	sd	s6,32(sp)
  fc:	ec5e                	sd	s7,24(sp)
  fe:	e862                	sd	s8,16(sp)
 100:	1080                	addi	s0,sp,96
 102:	8baa                	mv	s7,a0
 104:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 106:	892a                	mv	s2,a0
 108:	4481                	li	s1,0
    cc = read(0, &c, 1);
 10a:	faf40b13          	addi	s6,s0,-81
 10e:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 110:	8c26                	mv	s8,s1
 112:	0014899b          	addiw	s3,s1,1
 116:	84ce                	mv	s1,s3
 118:	0349d863          	bge	s3,s4,148 <gets+0x5e>
    cc = read(0, &c, 1);
 11c:	8656                	mv	a2,s5
 11e:	85da                	mv	a1,s6
 120:	4501                	li	a0,0
 122:	1c0000ef          	jal	2e2 <read>
    if (cc < 1)
 126:	02a05163          	blez	a0,148 <gets+0x5e>
      break;
    buf[i++] = c;
 12a:	faf44783          	lbu	a5,-81(s0)
 12e:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 132:	0905                	addi	s2,s2,1
 134:	ff678713          	addi	a4,a5,-10
 138:	00173713          	seqz	a4,a4
 13c:	17cd                	addi	a5,a5,-13
 13e:	0017b793          	seqz	a5,a5
 142:	8fd9                	or	a5,a5,a4
 144:	d7f1                	beqz	a5,110 <gets+0x26>
    buf[i++] = c;
 146:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 148:	9c5e                	add	s8,s8,s7
 14a:	000c0023          	sb	zero,0(s8)
  return buf;
}
 14e:	855e                	mv	a0,s7
 150:	60e6                	ld	ra,88(sp)
 152:	6446                	ld	s0,80(sp)
 154:	64a6                	ld	s1,72(sp)
 156:	6906                	ld	s2,64(sp)
 158:	79e2                	ld	s3,56(sp)
 15a:	7a42                	ld	s4,48(sp)
 15c:	7aa2                	ld	s5,40(sp)
 15e:	7b02                	ld	s6,32(sp)
 160:	6be2                	ld	s7,24(sp)
 162:	6c42                	ld	s8,16(sp)
 164:	6125                	addi	sp,sp,96
 166:	8082                	ret

0000000000000168 <stat>:

int
stat(const char *n, struct stat *st)
{
 168:	1101                	addi	sp,sp,-32
 16a:	ec06                	sd	ra,24(sp)
 16c:	e822                	sd	s0,16(sp)
 16e:	e04a                	sd	s2,0(sp)
 170:	1000                	addi	s0,sp,32
 172:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 174:	4581                	li	a1,0
 176:	194000ef          	jal	30a <open>
  if (fd < 0)
 17a:	02054263          	bltz	a0,19e <stat+0x36>
 17e:	e426                	sd	s1,8(sp)
 180:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 182:	85ca                	mv	a1,s2
 184:	19e000ef          	jal	322 <fstat>
 188:	892a                	mv	s2,a0
  close(fd);
 18a:	8526                	mv	a0,s1
 18c:	166000ef          	jal	2f2 <close>
  return r;
 190:	64a2                	ld	s1,8(sp)
}
 192:	854a                	mv	a0,s2
 194:	60e2                	ld	ra,24(sp)
 196:	6442                	ld	s0,16(sp)
 198:	6902                	ld	s2,0(sp)
 19a:	6105                	addi	sp,sp,32
 19c:	8082                	ret
    return -1;
 19e:	57fd                	li	a5,-1
 1a0:	893e                	mv	s2,a5
 1a2:	bfc5                	j	192 <stat+0x2a>

00000000000001a4 <atoi>:

int
atoi(const char *s)
{
 1a4:	1141                	addi	sp,sp,-16
 1a6:	e406                	sd	ra,8(sp)
 1a8:	e022                	sd	s0,0(sp)
 1aa:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 1ac:	00054683          	lbu	a3,0(a0)
 1b0:	fd06879b          	addiw	a5,a3,-48
 1b4:	0ff7f793          	zext.b	a5,a5
 1b8:	4625                	li	a2,9
 1ba:	02f66963          	bltu	a2,a5,1ec <atoi+0x48>
 1be:	872a                	mv	a4,a0
  n = 0;
 1c0:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 1c2:	0705                	addi	a4,a4,1
 1c4:	0025179b          	slliw	a5,a0,0x2
 1c8:	9fa9                	addw	a5,a5,a0
 1ca:	0017979b          	slliw	a5,a5,0x1
 1ce:	9fb5                	addw	a5,a5,a3
 1d0:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 1d4:	00074683          	lbu	a3,0(a4)
 1d8:	fd06879b          	addiw	a5,a3,-48
 1dc:	0ff7f793          	zext.b	a5,a5
 1e0:	fef671e3          	bgeu	a2,a5,1c2 <atoi+0x1e>
  return n;
}
 1e4:	60a2                	ld	ra,8(sp)
 1e6:	6402                	ld	s0,0(sp)
 1e8:	0141                	addi	sp,sp,16
 1ea:	8082                	ret
  n = 0;
 1ec:	4501                	li	a0,0
 1ee:	bfdd                	j	1e4 <atoi+0x40>

00000000000001f0 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 1f0:	1141                	addi	sp,sp,-16
 1f2:	e406                	sd	ra,8(sp)
 1f4:	e022                	sd	s0,0(sp)
 1f6:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 1f8:	02b57563          	bgeu	a0,a1,222 <memmove+0x32>
    while (n-- > 0)
 1fc:	00c05f63          	blez	a2,21a <memmove+0x2a>
 200:	1602                	slli	a2,a2,0x20
 202:	9201                	srli	a2,a2,0x20
 204:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 208:	872a                	mv	a4,a0
      *dst++ = *src++;
 20a:	0585                	addi	a1,a1,1
 20c:	0705                	addi	a4,a4,1
 20e:	fff5c683          	lbu	a3,-1(a1)
 212:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 216:	fee79ae3          	bne	a5,a4,20a <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 21a:	60a2                	ld	ra,8(sp)
 21c:	6402                	ld	s0,0(sp)
 21e:	0141                	addi	sp,sp,16
 220:	8082                	ret
    while (n-- > 0)
 222:	fec05ce3          	blez	a2,21a <memmove+0x2a>
    dst += n;
 226:	00c50733          	add	a4,a0,a2
    src += n;
 22a:	95b2                	add	a1,a1,a2
 22c:	fff6079b          	addiw	a5,a2,-1
 230:	1782                	slli	a5,a5,0x20
 232:	9381                	srli	a5,a5,0x20
 234:	fff7c793          	not	a5,a5
 238:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 23a:	15fd                	addi	a1,a1,-1
 23c:	177d                	addi	a4,a4,-1
 23e:	0005c683          	lbu	a3,0(a1)
 242:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 246:	fef71ae3          	bne	a4,a5,23a <memmove+0x4a>
 24a:	bfc1                	j	21a <memmove+0x2a>

000000000000024c <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 24c:	1141                	addi	sp,sp,-16
 24e:	e406                	sd	ra,8(sp)
 250:	e022                	sd	s0,0(sp)
 252:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 254:	ce19                	beqz	a2,272 <memcmp+0x26>
 256:	1602                	slli	a2,a2,0x20
 258:	9201                	srli	a2,a2,0x20
 25a:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 25e:	00054783          	lbu	a5,0(a0)
 262:	0005c703          	lbu	a4,0(a1)
 266:	00e79b63          	bne	a5,a4,27c <memcmp+0x30>
      return *p1 - *p2;
    }
    p1++;
 26a:	0505                	addi	a0,a0,1
    p2++;
 26c:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 26e:	fed518e3          	bne	a0,a3,25e <memcmp+0x12>
  }
  return 0;
 272:	4501                	li	a0,0
}
 274:	60a2                	ld	ra,8(sp)
 276:	6402                	ld	s0,0(sp)
 278:	0141                	addi	sp,sp,16
 27a:	8082                	ret
      return *p1 - *p2;
 27c:	40e7853b          	subw	a0,a5,a4
 280:	bfd5                	j	274 <memcmp+0x28>

0000000000000282 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 282:	1141                	addi	sp,sp,-16
 284:	e406                	sd	ra,8(sp)
 286:	e022                	sd	s0,0(sp)
 288:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 28a:	f67ff0ef          	jal	1f0 <memmove>
}
 28e:	60a2                	ld	ra,8(sp)
 290:	6402                	ld	s0,0(sp)
 292:	0141                	addi	sp,sp,16
 294:	8082                	ret

0000000000000296 <sbrk>:

char *
sbrk(int n)
{
 296:	1141                	addi	sp,sp,-16
 298:	e406                	sd	ra,8(sp)
 29a:	e022                	sd	s0,0(sp)
 29c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 29e:	4585                	li	a1,1
 2a0:	0b2000ef          	jal	352 <sys_sbrk>
}
 2a4:	60a2                	ld	ra,8(sp)
 2a6:	6402                	ld	s0,0(sp)
 2a8:	0141                	addi	sp,sp,16
 2aa:	8082                	ret

00000000000002ac <sbrklazy>:

char *
sbrklazy(int n)
{
 2ac:	1141                	addi	sp,sp,-16
 2ae:	e406                	sd	ra,8(sp)
 2b0:	e022                	sd	s0,0(sp)
 2b2:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 2b4:	4589                	li	a1,2
 2b6:	09c000ef          	jal	352 <sys_sbrk>
}
 2ba:	60a2                	ld	ra,8(sp)
 2bc:	6402                	ld	s0,0(sp)
 2be:	0141                	addi	sp,sp,16
 2c0:	8082                	ret

00000000000002c2 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 2c2:	4885                	li	a7,1
 ecall
 2c4:	00000073          	ecall
 ret
 2c8:	8082                	ret

00000000000002ca <exit>:
.global exit
exit:
 li a7, SYS_exit
 2ca:	4889                	li	a7,2
 ecall
 2cc:	00000073          	ecall
 ret
 2d0:	8082                	ret

00000000000002d2 <wait>:
.global wait
wait:
 li a7, SYS_wait
 2d2:	488d                	li	a7,3
 ecall
 2d4:	00000073          	ecall
 ret
 2d8:	8082                	ret

00000000000002da <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 2da:	4891                	li	a7,4
 ecall
 2dc:	00000073          	ecall
 ret
 2e0:	8082                	ret

00000000000002e2 <read>:
.global read
read:
 li a7, SYS_read
 2e2:	4895                	li	a7,5
 ecall
 2e4:	00000073          	ecall
 ret
 2e8:	8082                	ret

00000000000002ea <write>:
.global write
write:
 li a7, SYS_write
 2ea:	48c1                	li	a7,16
 ecall
 2ec:	00000073          	ecall
 ret
 2f0:	8082                	ret

00000000000002f2 <close>:
.global close
close:
 li a7, SYS_close
 2f2:	48d5                	li	a7,21
 ecall
 2f4:	00000073          	ecall
 ret
 2f8:	8082                	ret

00000000000002fa <kill>:
.global kill
kill:
 li a7, SYS_kill
 2fa:	4899                	li	a7,6
 ecall
 2fc:	00000073          	ecall
 ret
 300:	8082                	ret

0000000000000302 <exec>:
.global exec
exec:
 li a7, SYS_exec
 302:	489d                	li	a7,7
 ecall
 304:	00000073          	ecall
 ret
 308:	8082                	ret

000000000000030a <open>:
.global open
open:
 li a7, SYS_open
 30a:	48bd                	li	a7,15
 ecall
 30c:	00000073          	ecall
 ret
 310:	8082                	ret

0000000000000312 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 312:	48c5                	li	a7,17
 ecall
 314:	00000073          	ecall
 ret
 318:	8082                	ret

000000000000031a <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 31a:	48c9                	li	a7,18
 ecall
 31c:	00000073          	ecall
 ret
 320:	8082                	ret

0000000000000322 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 322:	48a1                	li	a7,8
 ecall
 324:	00000073          	ecall
 ret
 328:	8082                	ret

000000000000032a <link>:
.global link
link:
 li a7, SYS_link
 32a:	48cd                	li	a7,19
 ecall
 32c:	00000073          	ecall
 ret
 330:	8082                	ret

0000000000000332 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 332:	48d1                	li	a7,20
 ecall
 334:	00000073          	ecall
 ret
 338:	8082                	ret

000000000000033a <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 33a:	48a5                	li	a7,9
 ecall
 33c:	00000073          	ecall
 ret
 340:	8082                	ret

0000000000000342 <dup>:
.global dup
dup:
 li a7, SYS_dup
 342:	48a9                	li	a7,10
 ecall
 344:	00000073          	ecall
 ret
 348:	8082                	ret

000000000000034a <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 34a:	48ad                	li	a7,11
 ecall
 34c:	00000073          	ecall
 ret
 350:	8082                	ret

0000000000000352 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 352:	48b1                	li	a7,12
 ecall
 354:	00000073          	ecall
 ret
 358:	8082                	ret

000000000000035a <pause>:
.global pause
pause:
 li a7, SYS_pause
 35a:	48b5                	li	a7,13
 ecall
 35c:	00000073          	ecall
 ret
 360:	8082                	ret

0000000000000362 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 362:	48b9                	li	a7,14
 ecall
 364:	00000073          	ecall
 ret
 368:	8082                	ret

000000000000036a <sync>:
.global sync
sync:
 li a7, SYS_sync
 36a:	48d9                	li	a7,22
 ecall
 36c:	00000073          	ecall
 ret
 370:	8082                	ret

0000000000000372 <getprocinfo>:
.global getprocinfo
getprocinfo:
 li a7, SYS_getprocinfo
 372:	48dd                	li	a7,23
 ecall
 374:	00000073          	ecall
 ret
 378:	8082                	ret

000000000000037a <setroot>:
.global setroot
setroot:
 li a7, SYS_setroot
 37a:	48e1                	li	a7,24
 ecall
 37c:	00000073          	ecall
 ret
 380:	8082                	ret

0000000000000382 <readpassword>:
.global readpassword
readpassword:
 li a7, SYS_readpassword
 382:	48e5                	li	a7,25
 ecall
 384:	00000073          	ecall
 ret
 388:	8082                	ret

000000000000038a <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 38a:	1101                	addi	sp,sp,-32
 38c:	ec06                	sd	ra,24(sp)
 38e:	e822                	sd	s0,16(sp)
 390:	1000                	addi	s0,sp,32
 392:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 396:	4605                	li	a2,1
 398:	fef40593          	addi	a1,s0,-17
 39c:	f4fff0ef          	jal	2ea <write>
}
 3a0:	60e2                	ld	ra,24(sp)
 3a2:	6442                	ld	s0,16(sp)
 3a4:	6105                	addi	sp,sp,32
 3a6:	8082                	ret

00000000000003a8 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 3a8:	715d                	addi	sp,sp,-80
 3aa:	e486                	sd	ra,72(sp)
 3ac:	e0a2                	sd	s0,64(sp)
 3ae:	f84a                	sd	s2,48(sp)
 3b0:	f44e                	sd	s3,40(sp)
 3b2:	0880                	addi	s0,sp,80
 3b4:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 3b6:	00d036b3          	snez	a3,a3
 3ba:	03f5d793          	srli	a5,a1,0x3f
 3be:	8efd                	and	a3,a3,a5
  neg = 0;
 3c0:	4301                	li	t1,0
  if (sgn && xx < 0) {
 3c2:	c681                	beqz	a3,3ca <printint+0x22>
    neg = 1;
    x = -xx;
 3c4:	40b005b3          	neg	a1,a1
    neg = 1;
 3c8:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 3ca:	fb840993          	addi	s3,s0,-72
  neg = 0;
 3ce:	86ce                	mv	a3,s3
  i = 0;
 3d0:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 3d2:	00000817          	auipc	a6,0x0
 3d6:	52680813          	addi	a6,a6,1318 # 8f8 <digits>
 3da:	88ba                	mv	a7,a4
 3dc:	0017051b          	addiw	a0,a4,1
 3e0:	872a                	mv	a4,a0
 3e2:	02c5f7b3          	remu	a5,a1,a2
 3e6:	97c2                	add	a5,a5,a6
 3e8:	0007c783          	lbu	a5,0(a5)
 3ec:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 3f0:	87ae                	mv	a5,a1
 3f2:	02c5d5b3          	divu	a1,a1,a2
 3f6:	0685                	addi	a3,a3,1
 3f8:	fec7f1e3          	bgeu	a5,a2,3da <printint+0x32>
  if (neg)
 3fc:	00030b63          	beqz	t1,412 <printint+0x6a>
    buf[i++] = '-';
 400:	fd040793          	addi	a5,s0,-48
 404:	953e                	add	a0,a0,a5
 406:	02d00793          	li	a5,45
 40a:	fef50423          	sb	a5,-24(a0)
 40e:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 412:	02e05563          	blez	a4,43c <printint+0x94>
 416:	fc26                	sd	s1,56(sp)
 418:	377d                	addiw	a4,a4,-1
 41a:	00e984b3          	add	s1,s3,a4
 41e:	19fd                	addi	s3,s3,-1
 420:	99ba                	add	s3,s3,a4
 422:	1702                	slli	a4,a4,0x20
 424:	9301                	srli	a4,a4,0x20
 426:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 42a:	0004c583          	lbu	a1,0(s1)
 42e:	854a                	mv	a0,s2
 430:	f5bff0ef          	jal	38a <putc>
  while (--i >= 0)
 434:	14fd                	addi	s1,s1,-1
 436:	ff349ae3          	bne	s1,s3,42a <printint+0x82>
 43a:	74e2                	ld	s1,56(sp)
}
 43c:	60a6                	ld	ra,72(sp)
 43e:	6406                	ld	s0,64(sp)
 440:	7942                	ld	s2,48(sp)
 442:	79a2                	ld	s3,40(sp)
 444:	6161                	addi	sp,sp,80
 446:	8082                	ret

0000000000000448 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 448:	711d                	addi	sp,sp,-96
 44a:	ec86                	sd	ra,88(sp)
 44c:	e8a2                	sd	s0,80(sp)
 44e:	e4a6                	sd	s1,72(sp)
 450:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 452:	0005c483          	lbu	s1,0(a1)
 456:	2a048063          	beqz	s1,6f6 <vprintf+0x2ae>
 45a:	e0ca                	sd	s2,64(sp)
 45c:	fc4e                	sd	s3,56(sp)
 45e:	f852                	sd	s4,48(sp)
 460:	f456                	sd	s5,40(sp)
 462:	f05a                	sd	s6,32(sp)
 464:	ec5e                	sd	s7,24(sp)
 466:	e862                	sd	s8,16(sp)
 468:	8b2a                	mv	s6,a0
 46a:	8a2e                	mv	s4,a1
 46c:	8bb2                	mv	s7,a2
  state = 0;
 46e:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 470:	4901                	li	s2,0
 472:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 474:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 478:	06400c13          	li	s8,100
 47c:	a00d                	j	49e <vprintf+0x56>
        putc(fd, c0);
 47e:	85a6                	mv	a1,s1
 480:	855a                	mv	a0,s6
 482:	f09ff0ef          	jal	38a <putc>
 486:	a019                	j	48c <vprintf+0x44>
    } else if (state == '%') {
 488:	03598363          	beq	s3,s5,4ae <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 48c:	0019079b          	addiw	a5,s2,1
 490:	893e                	mv	s2,a5
 492:	873e                	mv	a4,a5
 494:	97d2                	add	a5,a5,s4
 496:	0007c483          	lbu	s1,0(a5)
 49a:	24048763          	beqz	s1,6e8 <vprintf+0x2a0>
    c0 = fmt[i] & 0xff;
 49e:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 4a2:	fe0993e3          	bnez	s3,488 <vprintf+0x40>
      if (c0 == '%') {
 4a6:	fd579ce3          	bne	a5,s5,47e <vprintf+0x36>
        state = '%';
 4aa:	89be                	mv	s3,a5
 4ac:	b7c5                	j	48c <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 4ae:	00ea06b3          	add	a3,s4,a4
 4b2:	0016c603          	lbu	a2,1(a3)
      if (c1)
 4b6:	24060563          	beqz	a2,700 <vprintf+0x2b8>
      if (c0 == 'd') {
 4ba:	0b878763          	beq	a5,s8,568 <vprintf+0x120>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 4be:	f9478693          	addi	a3,a5,-108
 4c2:	0016b693          	seqz	a3,a3
 4c6:	f9c60593          	addi	a1,a2,-100
 4ca:	0015b593          	seqz	a1,a1
 4ce:	8df5                	and	a1,a1,a3
 4d0:	e9c5                	bnez	a1,580 <vprintf+0x138>
        c2 = fmt[i + 2] & 0xff;
 4d2:	9752                	add	a4,a4,s4
 4d4:	00274503          	lbu	a0,2(a4)
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 4d8:	f9460713          	addi	a4,a2,-108
 4dc:	00173713          	seqz	a4,a4
 4e0:	8f75                	and	a4,a4,a3
 4e2:	f9c50593          	addi	a1,a0,-100
 4e6:	0015b593          	seqz	a1,a1
 4ea:	8df9                	and	a1,a1,a4
 4ec:	e5dd                	bnez	a1,59a <vprintf+0x152>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 4ee:	07500593          	li	a1,117
 4f2:	0cb78163          	beq	a5,a1,5b4 <vprintf+0x16c>
        printint(fd, va_arg(ap, uint32), 10, 0);
      } else if (c0 == 'l' && c1 == 'u') {
 4f6:	f8b60593          	addi	a1,a2,-117
 4fa:	0015b593          	seqz	a1,a1
 4fe:	8df5                	and	a1,a1,a3
 500:	e5f1                	bnez	a1,5cc <vprintf+0x184>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 502:	f8b50593          	addi	a1,a0,-117
 506:	0015b593          	seqz	a1,a1
 50a:	8df9                	and	a1,a1,a4
 50c:	ede9                	bnez	a1,5e6 <vprintf+0x19e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 50e:	07800593          	li	a1,120
 512:	0eb78763          	beq	a5,a1,600 <vprintf+0x1b8>
        printint(fd, va_arg(ap, uint32), 16, 0);
      } else if (c0 == 'l' && c1 == 'x') {
 516:	f8860613          	addi	a2,a2,-120
 51a:	00163613          	seqz	a2,a2
 51e:	8ef1                	and	a3,a3,a2
 520:	0e069c63          	bnez	a3,618 <vprintf+0x1d0>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 524:	f8850513          	addi	a0,a0,-120
 528:	00153513          	seqz	a0,a0
 52c:	8f69                	and	a4,a4,a0
 52e:	10071263          	bnez	a4,632 <vprintf+0x1ea>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 532:	07000713          	li	a4,112
 536:	10e78a63          	beq	a5,a4,64a <vprintf+0x202>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 53a:	06300713          	li	a4,99
 53e:	14e78a63          	beq	a5,a4,692 <vprintf+0x24a>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 542:	07300713          	li	a4,115
 546:	16e78063          	beq	a5,a4,6a6 <vprintf+0x25e>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 54a:	02500713          	li	a4,37
 54e:	18e78863          	beq	a5,a4,6de <vprintf+0x296>
        putc(fd, '%');
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 552:	02500593          	li	a1,37
 556:	855a                	mv	a0,s6
 558:	e33ff0ef          	jal	38a <putc>
        putc(fd, c0);
 55c:	85a6                	mv	a1,s1
 55e:	855a                	mv	a0,s6
 560:	e2bff0ef          	jal	38a <putc>
      }

      state = 0;
 564:	4981                	li	s3,0
 566:	b71d                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 568:	008b8493          	addi	s1,s7,8
 56c:	4685                	li	a3,1
 56e:	4629                	li	a2,10
 570:	000ba583          	lw	a1,0(s7)
 574:	855a                	mv	a0,s6
 576:	e33ff0ef          	jal	3a8 <printint>
 57a:	8ba6                	mv	s7,s1
      state = 0;
 57c:	4981                	li	s3,0
 57e:	b739                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 580:	008b8493          	addi	s1,s7,8
 584:	4685                	li	a3,1
 586:	4629                	li	a2,10
 588:	000bb583          	ld	a1,0(s7)
 58c:	855a                	mv	a0,s6
 58e:	e1bff0ef          	jal	3a8 <printint>
        i += 1;
 592:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 594:	8ba6                	mv	s7,s1
      state = 0;
 596:	4981                	li	s3,0
 598:	bdd5                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 59a:	008b8493          	addi	s1,s7,8
 59e:	4685                	li	a3,1
 5a0:	4629                	li	a2,10
 5a2:	000bb583          	ld	a1,0(s7)
 5a6:	855a                	mv	a0,s6
 5a8:	e01ff0ef          	jal	3a8 <printint>
        i += 2;
 5ac:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 5ae:	8ba6                	mv	s7,s1
      state = 0;
 5b0:	4981                	li	s3,0
        i += 2;
 5b2:	bde9                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 5b4:	008b8493          	addi	s1,s7,8
 5b8:	4681                	li	a3,0
 5ba:	4629                	li	a2,10
 5bc:	000be583          	lwu	a1,0(s7)
 5c0:	855a                	mv	a0,s6
 5c2:	de7ff0ef          	jal	3a8 <printint>
 5c6:	8ba6                	mv	s7,s1
      state = 0;
 5c8:	4981                	li	s3,0
 5ca:	b5c9                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 5cc:	008b8493          	addi	s1,s7,8
 5d0:	4681                	li	a3,0
 5d2:	4629                	li	a2,10
 5d4:	000bb583          	ld	a1,0(s7)
 5d8:	855a                	mv	a0,s6
 5da:	dcfff0ef          	jal	3a8 <printint>
        i += 1;
 5de:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 5e0:	8ba6                	mv	s7,s1
      state = 0;
 5e2:	4981                	li	s3,0
 5e4:	b565                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 5e6:	008b8493          	addi	s1,s7,8
 5ea:	4681                	li	a3,0
 5ec:	4629                	li	a2,10
 5ee:	000bb583          	ld	a1,0(s7)
 5f2:	855a                	mv	a0,s6
 5f4:	db5ff0ef          	jal	3a8 <printint>
        i += 2;
 5f8:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 5fa:	8ba6                	mv	s7,s1
      state = 0;
 5fc:	4981                	li	s3,0
        i += 2;
 5fe:	b579                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 600:	008b8493          	addi	s1,s7,8
 604:	4681                	li	a3,0
 606:	4641                	li	a2,16
 608:	000be583          	lwu	a1,0(s7)
 60c:	855a                	mv	a0,s6
 60e:	d9bff0ef          	jal	3a8 <printint>
 612:	8ba6                	mv	s7,s1
      state = 0;
 614:	4981                	li	s3,0
 616:	bd9d                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 618:	008b8493          	addi	s1,s7,8
 61c:	4681                	li	a3,0
 61e:	4641                	li	a2,16
 620:	000bb583          	ld	a1,0(s7)
 624:	855a                	mv	a0,s6
 626:	d83ff0ef          	jal	3a8 <printint>
        i += 1;
 62a:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 62c:	8ba6                	mv	s7,s1
      state = 0;
 62e:	4981                	li	s3,0
 630:	bdb1                	j	48c <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 632:	008b8493          	addi	s1,s7,8
 636:	4641                	li	a2,16
 638:	000bb583          	ld	a1,0(s7)
 63c:	855a                	mv	a0,s6
 63e:	d6bff0ef          	jal	3a8 <printint>
        i += 2;
 642:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 644:	8ba6                	mv	s7,s1
      state = 0;
 646:	4981                	li	s3,0
        i += 2;
 648:	b591                	j	48c <vprintf+0x44>
 64a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 64c:	008b8793          	addi	a5,s7,8
 650:	8cbe                	mv	s9,a5
 652:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 656:	03000593          	li	a1,48
 65a:	855a                	mv	a0,s6
 65c:	d2fff0ef          	jal	38a <putc>
  putc(fd, 'x');
 660:	07800593          	li	a1,120
 664:	855a                	mv	a0,s6
 666:	d25ff0ef          	jal	38a <putc>
 66a:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 66c:	00000b97          	auipc	s7,0x0
 670:	28cb8b93          	addi	s7,s7,652 # 8f8 <digits>
 674:	03c9d793          	srli	a5,s3,0x3c
 678:	97de                	add	a5,a5,s7
 67a:	0007c583          	lbu	a1,0(a5)
 67e:	855a                	mv	a0,s6
 680:	d0bff0ef          	jal	38a <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 684:	0992                	slli	s3,s3,0x4
 686:	34fd                	addiw	s1,s1,-1
 688:	f4f5                	bnez	s1,674 <vprintf+0x22c>
        printptr(fd, va_arg(ap, uint64));
 68a:	8be6                	mv	s7,s9
      state = 0;
 68c:	4981                	li	s3,0
 68e:	6ca2                	ld	s9,8(sp)
 690:	bbf5                	j	48c <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 692:	008b8493          	addi	s1,s7,8
 696:	000bc583          	lbu	a1,0(s7)
 69a:	855a                	mv	a0,s6
 69c:	cefff0ef          	jal	38a <putc>
 6a0:	8ba6                	mv	s7,s1
      state = 0;
 6a2:	4981                	li	s3,0
 6a4:	b3e5                	j	48c <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 6a6:	008b8993          	addi	s3,s7,8
 6aa:	000bb483          	ld	s1,0(s7)
 6ae:	cc91                	beqz	s1,6ca <vprintf+0x282>
        for (; *s; s++)
 6b0:	0004c583          	lbu	a1,0(s1)
 6b4:	c195                	beqz	a1,6d8 <vprintf+0x290>
          putc(fd, *s);
 6b6:	855a                	mv	a0,s6
 6b8:	cd3ff0ef          	jal	38a <putc>
        for (; *s; s++)
 6bc:	0485                	addi	s1,s1,1
 6be:	0004c583          	lbu	a1,0(s1)
 6c2:	f9f5                	bnez	a1,6b6 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 6c4:	8bce                	mv	s7,s3
      state = 0;
 6c6:	4981                	li	s3,0
 6c8:	b3d1                	j	48c <vprintf+0x44>
          s = "(null)";
 6ca:	00000497          	auipc	s1,0x0
 6ce:	22648493          	addi	s1,s1,550 # 8f0 <malloc+0xf4>
        for (; *s; s++)
 6d2:	02800593          	li	a1,40
 6d6:	b7c5                	j	6b6 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 6d8:	8bce                	mv	s7,s3
      state = 0;
 6da:	4981                	li	s3,0
 6dc:	bb45                	j	48c <vprintf+0x44>
        putc(fd, '%');
 6de:	85be                	mv	a1,a5
 6e0:	855a                	mv	a0,s6
 6e2:	ca9ff0ef          	jal	38a <putc>
 6e6:	bdbd                	j	564 <vprintf+0x11c>
 6e8:	6906                	ld	s2,64(sp)
 6ea:	79e2                	ld	s3,56(sp)
 6ec:	7a42                	ld	s4,48(sp)
 6ee:	7aa2                	ld	s5,40(sp)
 6f0:	7b02                	ld	s6,32(sp)
 6f2:	6be2                	ld	s7,24(sp)
 6f4:	6c42                	ld	s8,16(sp)
    }
  }
}
 6f6:	60e6                	ld	ra,88(sp)
 6f8:	6446                	ld	s0,80(sp)
 6fa:	64a6                	ld	s1,72(sp)
 6fc:	6125                	addi	sp,sp,96
 6fe:	8082                	ret
      if (c0 == 'd') {
 700:	06400713          	li	a4,100
 704:	e6e782e3          	beq	a5,a4,568 <vprintf+0x120>
      } else if (c0 == 'l' && c1 == 'd') {
 708:	f9478693          	addi	a3,a5,-108
 70c:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 710:	8532                	mv	a0,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 712:	4701                	li	a4,0
 714:	bbe9                	j	4ee <vprintf+0xa6>

0000000000000716 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 716:	715d                	addi	sp,sp,-80
 718:	ec06                	sd	ra,24(sp)
 71a:	e822                	sd	s0,16(sp)
 71c:	1000                	addi	s0,sp,32
 71e:	e010                	sd	a2,0(s0)
 720:	e414                	sd	a3,8(s0)
 722:	e818                	sd	a4,16(s0)
 724:	ec1c                	sd	a5,24(s0)
 726:	03043023          	sd	a6,32(s0)
 72a:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 72e:	8622                	mv	a2,s0
 730:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 734:	d15ff0ef          	jal	448 <vprintf>
}
 738:	60e2                	ld	ra,24(sp)
 73a:	6442                	ld	s0,16(sp)
 73c:	6161                	addi	sp,sp,80
 73e:	8082                	ret

0000000000000740 <printf>:

void
printf(const char *fmt, ...)
{
 740:	711d                	addi	sp,sp,-96
 742:	ec06                	sd	ra,24(sp)
 744:	e822                	sd	s0,16(sp)
 746:	1000                	addi	s0,sp,32
 748:	e40c                	sd	a1,8(s0)
 74a:	e810                	sd	a2,16(s0)
 74c:	ec14                	sd	a3,24(s0)
 74e:	f018                	sd	a4,32(s0)
 750:	f41c                	sd	a5,40(s0)
 752:	03043823          	sd	a6,48(s0)
 756:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 75a:	00840613          	addi	a2,s0,8
 75e:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 762:	85aa                	mv	a1,a0
 764:	4505                	li	a0,1
 766:	ce3ff0ef          	jal	448 <vprintf>
}
 76a:	60e2                	ld	ra,24(sp)
 76c:	6442                	ld	s0,16(sp)
 76e:	6125                	addi	sp,sp,96
 770:	8082                	ret

0000000000000772 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 772:	1141                	addi	sp,sp,-16
 774:	e406                	sd	ra,8(sp)
 776:	e022                	sd	s0,0(sp)
 778:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 77a:	ff050713          	addi	a4,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 77e:	00001797          	auipc	a5,0x1
 782:	8827b783          	ld	a5,-1918(a5) # 1000 <freep>
 786:	a095                	j	7ea <free+0x78>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
 788:	ff852583          	lw	a1,-8(a0)
 78c:	6390                	ld	a2,0(a5)
 78e:	02059813          	slli	a6,a1,0x20
 792:	01c85693          	srli	a3,a6,0x1c
 796:	96ba                	add	a3,a3,a4
 798:	02d60563          	beq	a2,a3,7c2 <free+0x50>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 79c:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 7a0:	4790                	lw	a2,8(a5)
 7a2:	02061593          	slli	a1,a2,0x20
 7a6:	01c5d693          	srli	a3,a1,0x1c
 7aa:	96be                	add	a3,a3,a5
 7ac:	02d70263          	beq	a4,a3,7d0 <free+0x5e>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 7b0:	e398                	sd	a4,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 7b2:	00001717          	auipc	a4,0x1
 7b6:	84f73723          	sd	a5,-1970(a4) # 1000 <freep>
}
 7ba:	60a2                	ld	ra,8(sp)
 7bc:	6402                	ld	s0,0(sp)
 7be:	0141                	addi	sp,sp,16
 7c0:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 7c2:	4614                	lw	a3,8(a2)
 7c4:	9ead                	addw	a3,a3,a1
 7c6:	fed52c23          	sw	a3,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 7ca:	6394                	ld	a3,0(a5)
 7cc:	6290                	ld	a2,0(a3)
 7ce:	b7f9                	j	79c <free+0x2a>
    p->s.size += bp->s.size;
 7d0:	ff852703          	lw	a4,-8(a0)
 7d4:	9f31                	addw	a4,a4,a2
 7d6:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 7d8:	ff053703          	ld	a4,-16(a0)
 7dc:	bfd1                	j	7b0 <free+0x3e>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7de:	6394                	ld	a3,0(a5)
 7e0:	00d7e463          	bltu	a5,a3,7e8 <free+0x76>
 7e4:	fad762e3          	bltu	a4,a3,788 <free+0x16>
 7e8:	87b6                	mv	a5,a3
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7ea:	fee7fae3          	bgeu	a5,a4,7de <free+0x6c>
 7ee:	6394                	ld	a3,0(a5)
 7f0:	f8d76ce3          	bltu	a4,a3,788 <free+0x16>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 7f4:	f8d7fae3          	bgeu	a5,a3,788 <free+0x16>
 7f8:	87b6                	mv	a5,a3
 7fa:	bfc5                	j	7ea <free+0x78>

00000000000007fc <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 7fc:	7139                	addi	sp,sp,-64
 7fe:	fc06                	sd	ra,56(sp)
 800:	f822                	sd	s0,48(sp)
 802:	f04a                	sd	s2,32(sp)
 804:	ec4e                	sd	s3,24(sp)
 806:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 808:	02051993          	slli	s3,a0,0x20
 80c:	0209d993          	srli	s3,s3,0x20
 810:	09bd                	addi	s3,s3,15
 812:	0049d993          	srli	s3,s3,0x4
 816:	2985                	addiw	s3,s3,1
 818:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 81a:	00000517          	auipc	a0,0x0
 81e:	7e653503          	ld	a0,2022(a0) # 1000 <freep>
 822:	c905                	beqz	a0,852 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 824:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 826:	4798                	lw	a4,8(a5)
 828:	09377663          	bgeu	a4,s3,8b4 <malloc+0xb8>
 82c:	f426                	sd	s1,40(sp)
 82e:	e852                	sd	s4,16(sp)
 830:	e456                	sd	s5,8(sp)
 832:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 834:	8a4e                	mv	s4,s3
 836:	6705                	lui	a4,0x1
 838:	00e9f363          	bgeu	s3,a4,83e <malloc+0x42>
 83c:	6a05                	lui	s4,0x1
 83e:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 842:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 846:	00000497          	auipc	s1,0x0
 84a:	7ba48493          	addi	s1,s1,1978 # 1000 <freep>
  if (p == SBRK_ERROR)
 84e:	5afd                	li	s5,-1
 850:	a83d                	j	88e <malloc+0x92>
 852:	f426                	sd	s1,40(sp)
 854:	e852                	sd	s4,16(sp)
 856:	e456                	sd	s5,8(sp)
 858:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 85a:	00000797          	auipc	a5,0x0
 85e:	7b678793          	addi	a5,a5,1974 # 1010 <base>
 862:	00000717          	auipc	a4,0x0
 866:	78f73f23          	sd	a5,1950(a4) # 1000 <freep>
 86a:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 86c:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 870:	b7d1                	j	834 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 872:	6398                	ld	a4,0(a5)
 874:	e118                	sd	a4,0(a0)
 876:	a899                	j	8cc <malloc+0xd0>
  hp->s.size = nu;
 878:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 87c:	0541                	addi	a0,a0,16
 87e:	ef5ff0ef          	jal	772 <free>
  return freep;
 882:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 884:	c125                	beqz	a0,8e4 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 886:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 888:	4798                	lw	a4,8(a5)
 88a:	03277163          	bgeu	a4,s2,8ac <malloc+0xb0>
    if (p == freep)
 88e:	6098                	ld	a4,0(s1)
 890:	853e                	mv	a0,a5
 892:	fef71ae3          	bne	a4,a5,886 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 896:	8552                	mv	a0,s4
 898:	9ffff0ef          	jal	296 <sbrk>
  if (p == SBRK_ERROR)
 89c:	fd551ee3          	bne	a0,s5,878 <malloc+0x7c>
        return 0;
 8a0:	4501                	li	a0,0
 8a2:	74a2                	ld	s1,40(sp)
 8a4:	6a42                	ld	s4,16(sp)
 8a6:	6aa2                	ld	s5,8(sp)
 8a8:	6b02                	ld	s6,0(sp)
 8aa:	a03d                	j	8d8 <malloc+0xdc>
 8ac:	74a2                	ld	s1,40(sp)
 8ae:	6a42                	ld	s4,16(sp)
 8b0:	6aa2                	ld	s5,8(sp)
 8b2:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 8b4:	fae90fe3          	beq	s2,a4,872 <malloc+0x76>
        p->s.size -= nunits;
 8b8:	4137073b          	subw	a4,a4,s3
 8bc:	c798                	sw	a4,8(a5)
        p += p->s.size;
 8be:	02071693          	slli	a3,a4,0x20
 8c2:	01c6d713          	srli	a4,a3,0x1c
 8c6:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 8c8:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 8cc:	00000717          	auipc	a4,0x0
 8d0:	72a73a23          	sd	a0,1844(a4) # 1000 <freep>
      return (void *)(p + 1);
 8d4:	01078513          	addi	a0,a5,16
  }
}
 8d8:	70e2                	ld	ra,56(sp)
 8da:	7442                	ld	s0,48(sp)
 8dc:	7902                	ld	s2,32(sp)
 8de:	69e2                	ld	s3,24(sp)
 8e0:	6121                	addi	sp,sp,64
 8e2:	8082                	ret
 8e4:	74a2                	ld	s1,40(sp)
 8e6:	6a42                	ld	s4,16(sp)
 8e8:	6aa2                	ld	s5,8(sp)
 8ea:	6b02                	ld	s6,0(sp)
 8ec:	b7f5                	j	8d8 <malloc+0xdc>
