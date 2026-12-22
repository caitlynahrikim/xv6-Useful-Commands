
user/_xargs:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <main>:
#include "kernel/types.h"
#include "user/user.h"
#include "kernel/param.h" // to use MAXARG

int main(int argc, char *argv[])
{
   0:	7129                	addi	sp,sp,-320
   2:	fe06                	sd	ra,312(sp)
   4:	fa22                	sd	s0,304(sp)
   6:	f626                	sd	s1,296(sp)
   8:	f24a                	sd	s2,288(sp)
   a:	ee4e                	sd	s3,280(sp)
   c:	ea52                	sd	s4,272(sp)
   e:	e656                	sd	s5,264(sp)
  10:	e25a                	sd	s6,256(sp)
  12:	fdde                	sd	s7,248(sp)
  14:	0280                	addi	s0,sp,320
  16:	81010113          	addi	sp,sp,-2032
    char *newargv[MAXARG];
    char buf[2000];
    char whitespace[] = " \t\r\n\v";
  1a:	77fd                	lui	a5,0xfffff
  1c:	fb078793          	addi	a5,a5,-80 # ffffffffffffefb0 <base+0xffffffffffffdfa0>
  20:	97a2                	add	a5,a5,s0
  22:	0a0d1737          	lui	a4,0xa0d1
  26:	92070713          	addi	a4,a4,-1760 # a0d0920 <base+0xa0cf910>
  2a:	72e7a423          	sw	a4,1832(a5)
  2e:	472d                	li	a4,11
  30:	72e79623          	sh	a4,1836(a5)
    int i = 0;
    int num_bytes = 0;
    int num_args = 0;
    int total = 0;

    if (argc < 2) { // no arguments for xargs command
  34:	4785                	li	a5,1
  36:	02a7d963          	bge	a5,a0,68 <main+0x68>
  3a:	892a                	mv	s2,a0
  3c:	84ae                	mv	s1,a1
        fprintf(2, "Usage: no arguments for xargs command \n");
        exit(1);
    }
    if (argc - 1 + 1 + 1 > MAXARG) { // -1 for xargs command, +1 for null terminator, +1 for at least one argument from stdin
  3e:	47fd                	li	a5,31
    int total = 0;
  40:	4a01                	li	s4,0

    //read(0, ...) read from standard input
    //buf + total - where to put next chunk of bytes
    //sizeof(buf) - total - 1: max num of bytes to read/saves one byte for null terminator
    //loop ends when read returns 0 (EOF) or negative number
    while ((num_bytes = read(0, buf + total, sizeof(buf) - total - 1)) > 0) {
  42:	7cf00993          	li	s3,1999
    if (argc - 1 + 1 + 1 > MAXARG) { // -1 for xargs command, +1 for null terminator, +1 for at least one argument from stdin
  46:	02a7cb63          	blt	a5,a0,7c <main+0x7c>
    while ((num_bytes = read(0, buf + total, sizeof(buf) - total - 1)) > 0) {
  4a:	ee040593          	addi	a1,s0,-288
  4e:	80058593          	addi	a1,a1,-2048
  52:	4149863b          	subw	a2,s3,s4
  56:	95d2                	add	a1,a1,s4
  58:	4501                	li	a0,0
  5a:	3fa000ef          	jal	454 <read>
  5e:	02a05963          	blez	a0,90 <main+0x90>
        total += num_bytes;
  62:	00aa0a3b          	addw	s4,s4,a0
  66:	b7d5                	j	4a <main+0x4a>
        fprintf(2, "Usage: no arguments for xargs command \n");
  68:	00001597          	auipc	a1,0x1
  6c:	9f858593          	addi	a1,a1,-1544 # a60 <malloc+0xf2>
  70:	4509                	li	a0,2
  72:	017000ef          	jal	888 <fprintf>
        exit(1);
  76:	4505                	li	a0,1
  78:	3c4000ef          	jal	43c <exit>
        fprintf(2, "Usage: too many arguments for xargs command \n");
  7c:	00001597          	auipc	a1,0x1
  80:	a0c58593          	addi	a1,a1,-1524 # a88 <malloc+0x11a>
  84:	4509                	li	a0,2
  86:	003000ef          	jal	888 <fprintf>
        exit(1);
  8a:	4505                	li	a0,1
  8c:	3b0000ef          	jal	43c <exit>
    }
    buf[total] = 0; //null terminates string
  90:	77fd                	lui	a5,0xfffff
  92:	fb078793          	addi	a5,a5,-80 # ffffffffffffefb0 <base+0xffffffffffffdfa0>
  96:	97a2                	add	a5,a5,s0
  98:	97d2                	add	a5,a5,s4
  9a:	72078823          	sb	zero,1840(a5)

    //build new array with command line arguments
    for (i = 1; i < argc; i++) {
  9e:	00848593          	addi	a1,s1,8
  a2:	eb040613          	addi	a2,s0,-336
  a6:	ffe9069b          	addiw	a3,s2,-2
  aa:	02069793          	slli	a5,a3,0x20
  ae:	01d7d693          	srli	a3,a5,0x1d
  b2:	eb840793          	addi	a5,s0,-328
  b6:	96be                	add	a3,a3,a5
    buf[total] = 0; //null terminates string
  b8:	87b2                	mv	a5,a2
        newargv[num_args] = argv[i];
  ba:	6198                	ld	a4,0(a1)
  bc:	e398                	sd	a4,0(a5)
    for (i = 1; i < argc; i++) {
  be:	05a1                	addi	a1,a1,8
  c0:	07a1                	addi	a5,a5,8
  c2:	fed79ce3          	bne	a5,a3,ba <main+0xba>
  c6:	397d                	addiw	s2,s2,-1
  c8:	8b4a                	mv	s6,s2
    }

    i = 0; //reset i to 0 to begin parsing through buf
    //buf - strings' whitespace is overwritten with null terminator
    //newargv - contains pointers to start of strings, new pointer added per string
    while (i < total) {
  ca:	09405763          	blez	s4,158 <main+0x158>
  ce:	090e                	slli	s2,s2,0x3
  d0:	00c90ab3          	add	s5,s2,a2
    i = 0; //reset i to 0 to begin parsing through buf
  d4:	4481                	li	s1,0

        if (i >= total) {
            break;
        }

        if (num_args >= MAXARG - 1) {
  d6:	4bf9                	li	s7,30
  d8:	a899                	j	12e <main+0x12e>
        if (i >= total) {
  da:	0744df63          	bge	s1,s4,158 <main+0x158>
        if (num_args >= MAXARG - 1) {
  de:	036bc963          	blt	s7,s6,110 <main+0x110>
            fprintf(2, "Usage: too many arguments for xargs command \n");
            exit(1);
        }
        newargv[num_args] = &buf[i];
  e2:	ee040793          	addi	a5,s0,-288
  e6:	80078793          	addi	a5,a5,-2048
  ea:	97a6                	add	a5,a5,s1
  ec:	00fab023          	sd	a5,0(s5)
        num_args++;
  f0:	2b05                	addiw	s6,s6,1

        while (i < total && !strchr(whitespace, buf[i])) {
  f2:	99a6                	add	s3,s3,s1
  f4:	0009c583          	lbu	a1,0(s3)
  f8:	ed840513          	addi	a0,s0,-296
  fc:	80050513          	addi	a0,a0,-2048
 100:	138000ef          	jal	238 <strchr>
 104:	e105                	bnez	a0,124 <main+0x124>
            i++;
 106:	2485                	addiw	s1,s1,1
        while (i < total && !strchr(whitespace, buf[i])) {
 108:	0985                	addi	s3,s3,1
 10a:	fe9a15e3          	bne	s4,s1,f4 <main+0xf4>
 10e:	a0a9                	j	158 <main+0x158>
            fprintf(2, "Usage: too many arguments for xargs command \n");
 110:	00001597          	auipc	a1,0x1
 114:	97858593          	addi	a1,a1,-1672 # a88 <malloc+0x11a>
 118:	4509                	li	a0,2
 11a:	76e000ef          	jal	888 <fprintf>
            exit(1);
 11e:	4505                	li	a0,1
 120:	31c000ef          	jal	43c <exit>
    while (i < total) {
 124:	0aa1                	addi	s5,s5,8
 126:	0344d963          	bge	s1,s4,158 <main+0x158>
        while (i < total && strchr(whitespace, buf[i])) {
 12a:	0344d763          	bge	s1,s4,158 <main+0x158>
 12e:	ee040993          	addi	s3,s0,-288
 132:	80098993          	addi	s3,s3,-2048
 136:	01348933          	add	s2,s1,s3
 13a:	00094583          	lbu	a1,0(s2)
 13e:	ed840513          	addi	a0,s0,-296
 142:	80050513          	addi	a0,a0,-2048
 146:	0f2000ef          	jal	238 <strchr>
 14a:	d941                	beqz	a0,da <main+0xda>
            buf[i] = 0;
 14c:	00090023          	sb	zero,0(s2)
            i++;
 150:	2485                	addiw	s1,s1,1
        while (i < total && strchr(whitespace, buf[i])) {
 152:	0905                	addi	s2,s2,1
 154:	fe9a13e3          	bne	s4,s1,13a <main+0x13a>
        }
    }
    newargv[num_args] = 0; //null terminates array after all arguments are added
 158:	eb040593          	addi	a1,s0,-336
 15c:	003b1793          	slli	a5,s6,0x3
 160:	97ae                	add	a5,a5,a1
 162:	0007b023          	sd	zero,0(a5)

    exec(newargv[0], newargv);
 166:	eb043503          	ld	a0,-336(s0)
 16a:	30a000ef          	jal	474 <exec>

    // if exec fails statement is printed out
    fprintf(2, "xargs: exec %s failed\n", newargv[0]);
 16e:	eb043603          	ld	a2,-336(s0)
 172:	00001597          	auipc	a1,0x1
 176:	94658593          	addi	a1,a1,-1722 # ab8 <malloc+0x14a>
 17a:	4509                	li	a0,2
 17c:	70c000ef          	jal	888 <fprintf>
    exit(1);
 180:	4505                	li	a0,1
 182:	2ba000ef          	jal	43c <exit>

0000000000000186 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 186:	1141                	addi	sp,sp,-16
 188:	e406                	sd	ra,8(sp)
 18a:	e022                	sd	s0,0(sp)
 18c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 18e:	e73ff0ef          	jal	0 <main>
  exit(r);
 192:	2aa000ef          	jal	43c <exit>

0000000000000196 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 196:	1141                	addi	sp,sp,-16
 198:	e406                	sd	ra,8(sp)
 19a:	e022                	sd	s0,0(sp)
 19c:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 19e:	87aa                	mv	a5,a0
 1a0:	0585                	addi	a1,a1,1
 1a2:	0785                	addi	a5,a5,1
 1a4:	fff5c703          	lbu	a4,-1(a1)
 1a8:	fee78fa3          	sb	a4,-1(a5)
 1ac:	fb75                	bnez	a4,1a0 <strcpy+0xa>
    ;
  return os;
}
 1ae:	60a2                	ld	ra,8(sp)
 1b0:	6402                	ld	s0,0(sp)
 1b2:	0141                	addi	sp,sp,16
 1b4:	8082                	ret

00000000000001b6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 1b6:	1141                	addi	sp,sp,-16
 1b8:	e406                	sd	ra,8(sp)
 1ba:	e022                	sd	s0,0(sp)
 1bc:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 1be:	00054783          	lbu	a5,0(a0)
 1c2:	cb91                	beqz	a5,1d6 <strcmp+0x20>
 1c4:	0005c703          	lbu	a4,0(a1)
 1c8:	00f71763          	bne	a4,a5,1d6 <strcmp+0x20>
    p++, q++;
 1cc:	0505                	addi	a0,a0,1
 1ce:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 1d0:	00054783          	lbu	a5,0(a0)
 1d4:	fbe5                	bnez	a5,1c4 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 1d6:	0005c503          	lbu	a0,0(a1)
}
 1da:	40a7853b          	subw	a0,a5,a0
 1de:	60a2                	ld	ra,8(sp)
 1e0:	6402                	ld	s0,0(sp)
 1e2:	0141                	addi	sp,sp,16
 1e4:	8082                	ret

00000000000001e6 <strlen>:

uint
strlen(const char *s)
{
 1e6:	1141                	addi	sp,sp,-16
 1e8:	e406                	sd	ra,8(sp)
 1ea:	e022                	sd	s0,0(sp)
 1ec:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 1ee:	00054783          	lbu	a5,0(a0)
 1f2:	cf91                	beqz	a5,20e <strlen+0x28>
 1f4:	00150793          	addi	a5,a0,1
 1f8:	86be                	mv	a3,a5
 1fa:	0785                	addi	a5,a5,1
 1fc:	fff7c703          	lbu	a4,-1(a5)
 200:	ff65                	bnez	a4,1f8 <strlen+0x12>
 202:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 206:	60a2                	ld	ra,8(sp)
 208:	6402                	ld	s0,0(sp)
 20a:	0141                	addi	sp,sp,16
 20c:	8082                	ret
  for (n = 0; s[n]; n++)
 20e:	4501                	li	a0,0
 210:	bfdd                	j	206 <strlen+0x20>

0000000000000212 <memset>:

void *
memset(void *dst, int c, uint n)
{
 212:	1141                	addi	sp,sp,-16
 214:	e406                	sd	ra,8(sp)
 216:	e022                	sd	s0,0(sp)
 218:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 21a:	ca19                	beqz	a2,230 <memset+0x1e>
 21c:	87aa                	mv	a5,a0
 21e:	1602                	slli	a2,a2,0x20
 220:	9201                	srli	a2,a2,0x20
 222:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 226:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 22a:	0785                	addi	a5,a5,1
 22c:	fee79de3          	bne	a5,a4,226 <memset+0x14>
  }
  return dst;
}
 230:	60a2                	ld	ra,8(sp)
 232:	6402                	ld	s0,0(sp)
 234:	0141                	addi	sp,sp,16
 236:	8082                	ret

0000000000000238 <strchr>:

char *
strchr(const char *s, char c)
{
 238:	1141                	addi	sp,sp,-16
 23a:	e406                	sd	ra,8(sp)
 23c:	e022                	sd	s0,0(sp)
 23e:	0800                	addi	s0,sp,16
  for (; *s; s++)
 240:	00054783          	lbu	a5,0(a0)
 244:	c799                	beqz	a5,252 <strchr+0x1a>
    if (*s == c)
 246:	00f58763          	beq	a1,a5,254 <strchr+0x1c>
  for (; *s; s++)
 24a:	0505                	addi	a0,a0,1
 24c:	00054783          	lbu	a5,0(a0)
 250:	fbfd                	bnez	a5,246 <strchr+0xe>
      return (char *)s;
  return 0;
 252:	4501                	li	a0,0
}
 254:	60a2                	ld	ra,8(sp)
 256:	6402                	ld	s0,0(sp)
 258:	0141                	addi	sp,sp,16
 25a:	8082                	ret

000000000000025c <gets>:

char *
gets(char *buf, int max)
{
 25c:	711d                	addi	sp,sp,-96
 25e:	ec86                	sd	ra,88(sp)
 260:	e8a2                	sd	s0,80(sp)
 262:	e4a6                	sd	s1,72(sp)
 264:	e0ca                	sd	s2,64(sp)
 266:	fc4e                	sd	s3,56(sp)
 268:	f852                	sd	s4,48(sp)
 26a:	f456                	sd	s5,40(sp)
 26c:	f05a                	sd	s6,32(sp)
 26e:	ec5e                	sd	s7,24(sp)
 270:	e862                	sd	s8,16(sp)
 272:	1080                	addi	s0,sp,96
 274:	8baa                	mv	s7,a0
 276:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 278:	892a                	mv	s2,a0
 27a:	4481                	li	s1,0
    cc = read(0, &c, 1);
 27c:	faf40b13          	addi	s6,s0,-81
 280:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 282:	8c26                	mv	s8,s1
 284:	0014899b          	addiw	s3,s1,1
 288:	84ce                	mv	s1,s3
 28a:	0349d863          	bge	s3,s4,2ba <gets+0x5e>
    cc = read(0, &c, 1);
 28e:	8656                	mv	a2,s5
 290:	85da                	mv	a1,s6
 292:	4501                	li	a0,0
 294:	1c0000ef          	jal	454 <read>
    if (cc < 1)
 298:	02a05163          	blez	a0,2ba <gets+0x5e>
      break;
    buf[i++] = c;
 29c:	faf44783          	lbu	a5,-81(s0)
 2a0:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 2a4:	0905                	addi	s2,s2,1
 2a6:	ff678713          	addi	a4,a5,-10
 2aa:	00173713          	seqz	a4,a4
 2ae:	17cd                	addi	a5,a5,-13
 2b0:	0017b793          	seqz	a5,a5
 2b4:	8fd9                	or	a5,a5,a4
 2b6:	d7f1                	beqz	a5,282 <gets+0x26>
    buf[i++] = c;
 2b8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 2ba:	9c5e                	add	s8,s8,s7
 2bc:	000c0023          	sb	zero,0(s8)
  return buf;
}
 2c0:	855e                	mv	a0,s7
 2c2:	60e6                	ld	ra,88(sp)
 2c4:	6446                	ld	s0,80(sp)
 2c6:	64a6                	ld	s1,72(sp)
 2c8:	6906                	ld	s2,64(sp)
 2ca:	79e2                	ld	s3,56(sp)
 2cc:	7a42                	ld	s4,48(sp)
 2ce:	7aa2                	ld	s5,40(sp)
 2d0:	7b02                	ld	s6,32(sp)
 2d2:	6be2                	ld	s7,24(sp)
 2d4:	6c42                	ld	s8,16(sp)
 2d6:	6125                	addi	sp,sp,96
 2d8:	8082                	ret

00000000000002da <stat>:

int
stat(const char *n, struct stat *st)
{
 2da:	1101                	addi	sp,sp,-32
 2dc:	ec06                	sd	ra,24(sp)
 2de:	e822                	sd	s0,16(sp)
 2e0:	e04a                	sd	s2,0(sp)
 2e2:	1000                	addi	s0,sp,32
 2e4:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 2e6:	4581                	li	a1,0
 2e8:	194000ef          	jal	47c <open>
  if (fd < 0)
 2ec:	02054263          	bltz	a0,310 <stat+0x36>
 2f0:	e426                	sd	s1,8(sp)
 2f2:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 2f4:	85ca                	mv	a1,s2
 2f6:	19e000ef          	jal	494 <fstat>
 2fa:	892a                	mv	s2,a0
  close(fd);
 2fc:	8526                	mv	a0,s1
 2fe:	166000ef          	jal	464 <close>
  return r;
 302:	64a2                	ld	s1,8(sp)
}
 304:	854a                	mv	a0,s2
 306:	60e2                	ld	ra,24(sp)
 308:	6442                	ld	s0,16(sp)
 30a:	6902                	ld	s2,0(sp)
 30c:	6105                	addi	sp,sp,32
 30e:	8082                	ret
    return -1;
 310:	57fd                	li	a5,-1
 312:	893e                	mv	s2,a5
 314:	bfc5                	j	304 <stat+0x2a>

0000000000000316 <atoi>:

int
atoi(const char *s)
{
 316:	1141                	addi	sp,sp,-16
 318:	e406                	sd	ra,8(sp)
 31a:	e022                	sd	s0,0(sp)
 31c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 31e:	00054683          	lbu	a3,0(a0)
 322:	fd06879b          	addiw	a5,a3,-48
 326:	0ff7f793          	zext.b	a5,a5
 32a:	4625                	li	a2,9
 32c:	02f66963          	bltu	a2,a5,35e <atoi+0x48>
 330:	872a                	mv	a4,a0
  n = 0;
 332:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 334:	0705                	addi	a4,a4,1
 336:	0025179b          	slliw	a5,a0,0x2
 33a:	9fa9                	addw	a5,a5,a0
 33c:	0017979b          	slliw	a5,a5,0x1
 340:	9fb5                	addw	a5,a5,a3
 342:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 346:	00074683          	lbu	a3,0(a4)
 34a:	fd06879b          	addiw	a5,a3,-48
 34e:	0ff7f793          	zext.b	a5,a5
 352:	fef671e3          	bgeu	a2,a5,334 <atoi+0x1e>
  return n;
}
 356:	60a2                	ld	ra,8(sp)
 358:	6402                	ld	s0,0(sp)
 35a:	0141                	addi	sp,sp,16
 35c:	8082                	ret
  n = 0;
 35e:	4501                	li	a0,0
 360:	bfdd                	j	356 <atoi+0x40>

0000000000000362 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 362:	1141                	addi	sp,sp,-16
 364:	e406                	sd	ra,8(sp)
 366:	e022                	sd	s0,0(sp)
 368:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 36a:	02b57563          	bgeu	a0,a1,394 <memmove+0x32>
    while (n-- > 0)
 36e:	00c05f63          	blez	a2,38c <memmove+0x2a>
 372:	1602                	slli	a2,a2,0x20
 374:	9201                	srli	a2,a2,0x20
 376:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 37a:	872a                	mv	a4,a0
      *dst++ = *src++;
 37c:	0585                	addi	a1,a1,1
 37e:	0705                	addi	a4,a4,1
 380:	fff5c683          	lbu	a3,-1(a1)
 384:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 388:	fee79ae3          	bne	a5,a4,37c <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 38c:	60a2                	ld	ra,8(sp)
 38e:	6402                	ld	s0,0(sp)
 390:	0141                	addi	sp,sp,16
 392:	8082                	ret
    while (n-- > 0)
 394:	fec05ce3          	blez	a2,38c <memmove+0x2a>
    dst += n;
 398:	00c50733          	add	a4,a0,a2
    src += n;
 39c:	95b2                	add	a1,a1,a2
 39e:	fff6079b          	addiw	a5,a2,-1
 3a2:	1782                	slli	a5,a5,0x20
 3a4:	9381                	srli	a5,a5,0x20
 3a6:	fff7c793          	not	a5,a5
 3aa:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 3ac:	15fd                	addi	a1,a1,-1
 3ae:	177d                	addi	a4,a4,-1
 3b0:	0005c683          	lbu	a3,0(a1)
 3b4:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 3b8:	fef71ae3          	bne	a4,a5,3ac <memmove+0x4a>
 3bc:	bfc1                	j	38c <memmove+0x2a>

00000000000003be <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 3be:	1141                	addi	sp,sp,-16
 3c0:	e406                	sd	ra,8(sp)
 3c2:	e022                	sd	s0,0(sp)
 3c4:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 3c6:	ce19                	beqz	a2,3e4 <memcmp+0x26>
 3c8:	1602                	slli	a2,a2,0x20
 3ca:	9201                	srli	a2,a2,0x20
 3cc:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 3d0:	00054783          	lbu	a5,0(a0)
 3d4:	0005c703          	lbu	a4,0(a1)
 3d8:	00e79b63          	bne	a5,a4,3ee <memcmp+0x30>
      return *p1 - *p2;
    }
    p1++;
 3dc:	0505                	addi	a0,a0,1
    p2++;
 3de:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 3e0:	fed518e3          	bne	a0,a3,3d0 <memcmp+0x12>
  }
  return 0;
 3e4:	4501                	li	a0,0
}
 3e6:	60a2                	ld	ra,8(sp)
 3e8:	6402                	ld	s0,0(sp)
 3ea:	0141                	addi	sp,sp,16
 3ec:	8082                	ret
      return *p1 - *p2;
 3ee:	40e7853b          	subw	a0,a5,a4
 3f2:	bfd5                	j	3e6 <memcmp+0x28>

00000000000003f4 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 3f4:	1141                	addi	sp,sp,-16
 3f6:	e406                	sd	ra,8(sp)
 3f8:	e022                	sd	s0,0(sp)
 3fa:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 3fc:	f67ff0ef          	jal	362 <memmove>
}
 400:	60a2                	ld	ra,8(sp)
 402:	6402                	ld	s0,0(sp)
 404:	0141                	addi	sp,sp,16
 406:	8082                	ret

0000000000000408 <sbrk>:

char *
sbrk(int n)
{
 408:	1141                	addi	sp,sp,-16
 40a:	e406                	sd	ra,8(sp)
 40c:	e022                	sd	s0,0(sp)
 40e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 410:	4585                	li	a1,1
 412:	0b2000ef          	jal	4c4 <sys_sbrk>
}
 416:	60a2                	ld	ra,8(sp)
 418:	6402                	ld	s0,0(sp)
 41a:	0141                	addi	sp,sp,16
 41c:	8082                	ret

000000000000041e <sbrklazy>:

char *
sbrklazy(int n)
{
 41e:	1141                	addi	sp,sp,-16
 420:	e406                	sd	ra,8(sp)
 422:	e022                	sd	s0,0(sp)
 424:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 426:	4589                	li	a1,2
 428:	09c000ef          	jal	4c4 <sys_sbrk>
}
 42c:	60a2                	ld	ra,8(sp)
 42e:	6402                	ld	s0,0(sp)
 430:	0141                	addi	sp,sp,16
 432:	8082                	ret

0000000000000434 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 434:	4885                	li	a7,1
 ecall
 436:	00000073          	ecall
 ret
 43a:	8082                	ret

000000000000043c <exit>:
.global exit
exit:
 li a7, SYS_exit
 43c:	4889                	li	a7,2
 ecall
 43e:	00000073          	ecall
 ret
 442:	8082                	ret

0000000000000444 <wait>:
.global wait
wait:
 li a7, SYS_wait
 444:	488d                	li	a7,3
 ecall
 446:	00000073          	ecall
 ret
 44a:	8082                	ret

000000000000044c <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 44c:	4891                	li	a7,4
 ecall
 44e:	00000073          	ecall
 ret
 452:	8082                	ret

0000000000000454 <read>:
.global read
read:
 li a7, SYS_read
 454:	4895                	li	a7,5
 ecall
 456:	00000073          	ecall
 ret
 45a:	8082                	ret

000000000000045c <write>:
.global write
write:
 li a7, SYS_write
 45c:	48c1                	li	a7,16
 ecall
 45e:	00000073          	ecall
 ret
 462:	8082                	ret

0000000000000464 <close>:
.global close
close:
 li a7, SYS_close
 464:	48d5                	li	a7,21
 ecall
 466:	00000073          	ecall
 ret
 46a:	8082                	ret

000000000000046c <kill>:
.global kill
kill:
 li a7, SYS_kill
 46c:	4899                	li	a7,6
 ecall
 46e:	00000073          	ecall
 ret
 472:	8082                	ret

0000000000000474 <exec>:
.global exec
exec:
 li a7, SYS_exec
 474:	489d                	li	a7,7
 ecall
 476:	00000073          	ecall
 ret
 47a:	8082                	ret

000000000000047c <open>:
.global open
open:
 li a7, SYS_open
 47c:	48bd                	li	a7,15
 ecall
 47e:	00000073          	ecall
 ret
 482:	8082                	ret

0000000000000484 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 484:	48c5                	li	a7,17
 ecall
 486:	00000073          	ecall
 ret
 48a:	8082                	ret

000000000000048c <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 48c:	48c9                	li	a7,18
 ecall
 48e:	00000073          	ecall
 ret
 492:	8082                	ret

0000000000000494 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 494:	48a1                	li	a7,8
 ecall
 496:	00000073          	ecall
 ret
 49a:	8082                	ret

000000000000049c <link>:
.global link
link:
 li a7, SYS_link
 49c:	48cd                	li	a7,19
 ecall
 49e:	00000073          	ecall
 ret
 4a2:	8082                	ret

00000000000004a4 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 4a4:	48d1                	li	a7,20
 ecall
 4a6:	00000073          	ecall
 ret
 4aa:	8082                	ret

00000000000004ac <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 4ac:	48a5                	li	a7,9
 ecall
 4ae:	00000073          	ecall
 ret
 4b2:	8082                	ret

00000000000004b4 <dup>:
.global dup
dup:
 li a7, SYS_dup
 4b4:	48a9                	li	a7,10
 ecall
 4b6:	00000073          	ecall
 ret
 4ba:	8082                	ret

00000000000004bc <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 4bc:	48ad                	li	a7,11
 ecall
 4be:	00000073          	ecall
 ret
 4c2:	8082                	ret

00000000000004c4 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 4c4:	48b1                	li	a7,12
 ecall
 4c6:	00000073          	ecall
 ret
 4ca:	8082                	ret

00000000000004cc <pause>:
.global pause
pause:
 li a7, SYS_pause
 4cc:	48b5                	li	a7,13
 ecall
 4ce:	00000073          	ecall
 ret
 4d2:	8082                	ret

00000000000004d4 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 4d4:	48b9                	li	a7,14
 ecall
 4d6:	00000073          	ecall
 ret
 4da:	8082                	ret

00000000000004dc <sync>:
.global sync
sync:
 li a7, SYS_sync
 4dc:	48d9                	li	a7,22
 ecall
 4de:	00000073          	ecall
 ret
 4e2:	8082                	ret

00000000000004e4 <getprocinfo>:
.global getprocinfo
getprocinfo:
 li a7, SYS_getprocinfo
 4e4:	48dd                	li	a7,23
 ecall
 4e6:	00000073          	ecall
 ret
 4ea:	8082                	ret

00000000000004ec <setroot>:
.global setroot
setroot:
 li a7, SYS_setroot
 4ec:	48e1                	li	a7,24
 ecall
 4ee:	00000073          	ecall
 ret
 4f2:	8082                	ret

00000000000004f4 <readpassword>:
.global readpassword
readpassword:
 li a7, SYS_readpassword
 4f4:	48e5                	li	a7,25
 ecall
 4f6:	00000073          	ecall
 ret
 4fa:	8082                	ret

00000000000004fc <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 4fc:	1101                	addi	sp,sp,-32
 4fe:	ec06                	sd	ra,24(sp)
 500:	e822                	sd	s0,16(sp)
 502:	1000                	addi	s0,sp,32
 504:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 508:	4605                	li	a2,1
 50a:	fef40593          	addi	a1,s0,-17
 50e:	f4fff0ef          	jal	45c <write>
}
 512:	60e2                	ld	ra,24(sp)
 514:	6442                	ld	s0,16(sp)
 516:	6105                	addi	sp,sp,32
 518:	8082                	ret

000000000000051a <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 51a:	715d                	addi	sp,sp,-80
 51c:	e486                	sd	ra,72(sp)
 51e:	e0a2                	sd	s0,64(sp)
 520:	f84a                	sd	s2,48(sp)
 522:	f44e                	sd	s3,40(sp)
 524:	0880                	addi	s0,sp,80
 526:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 528:	00d036b3          	snez	a3,a3
 52c:	03f5d793          	srli	a5,a1,0x3f
 530:	8efd                	and	a3,a3,a5
  neg = 0;
 532:	4301                	li	t1,0
  if (sgn && xx < 0) {
 534:	c681                	beqz	a3,53c <printint+0x22>
    neg = 1;
    x = -xx;
 536:	40b005b3          	neg	a1,a1
    neg = 1;
 53a:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 53c:	fb840993          	addi	s3,s0,-72
  neg = 0;
 540:	86ce                	mv	a3,s3
  i = 0;
 542:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 544:	00000817          	auipc	a6,0x0
 548:	59480813          	addi	a6,a6,1428 # ad8 <digits>
 54c:	88ba                	mv	a7,a4
 54e:	0017051b          	addiw	a0,a4,1
 552:	872a                	mv	a4,a0
 554:	02c5f7b3          	remu	a5,a1,a2
 558:	97c2                	add	a5,a5,a6
 55a:	0007c783          	lbu	a5,0(a5)
 55e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 562:	87ae                	mv	a5,a1
 564:	02c5d5b3          	divu	a1,a1,a2
 568:	0685                	addi	a3,a3,1
 56a:	fec7f1e3          	bgeu	a5,a2,54c <printint+0x32>
  if (neg)
 56e:	00030b63          	beqz	t1,584 <printint+0x6a>
    buf[i++] = '-';
 572:	fd040793          	addi	a5,s0,-48
 576:	953e                	add	a0,a0,a5
 578:	02d00793          	li	a5,45
 57c:	fef50423          	sb	a5,-24(a0)
 580:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 584:	02e05563          	blez	a4,5ae <printint+0x94>
 588:	fc26                	sd	s1,56(sp)
 58a:	377d                	addiw	a4,a4,-1
 58c:	00e984b3          	add	s1,s3,a4
 590:	19fd                	addi	s3,s3,-1
 592:	99ba                	add	s3,s3,a4
 594:	1702                	slli	a4,a4,0x20
 596:	9301                	srli	a4,a4,0x20
 598:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 59c:	0004c583          	lbu	a1,0(s1)
 5a0:	854a                	mv	a0,s2
 5a2:	f5bff0ef          	jal	4fc <putc>
  while (--i >= 0)
 5a6:	14fd                	addi	s1,s1,-1
 5a8:	ff349ae3          	bne	s1,s3,59c <printint+0x82>
 5ac:	74e2                	ld	s1,56(sp)
}
 5ae:	60a6                	ld	ra,72(sp)
 5b0:	6406                	ld	s0,64(sp)
 5b2:	7942                	ld	s2,48(sp)
 5b4:	79a2                	ld	s3,40(sp)
 5b6:	6161                	addi	sp,sp,80
 5b8:	8082                	ret

00000000000005ba <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 5ba:	711d                	addi	sp,sp,-96
 5bc:	ec86                	sd	ra,88(sp)
 5be:	e8a2                	sd	s0,80(sp)
 5c0:	e4a6                	sd	s1,72(sp)
 5c2:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 5c4:	0005c483          	lbu	s1,0(a1)
 5c8:	2a048063          	beqz	s1,868 <vprintf+0x2ae>
 5cc:	e0ca                	sd	s2,64(sp)
 5ce:	fc4e                	sd	s3,56(sp)
 5d0:	f852                	sd	s4,48(sp)
 5d2:	f456                	sd	s5,40(sp)
 5d4:	f05a                	sd	s6,32(sp)
 5d6:	ec5e                	sd	s7,24(sp)
 5d8:	e862                	sd	s8,16(sp)
 5da:	8b2a                	mv	s6,a0
 5dc:	8a2e                	mv	s4,a1
 5de:	8bb2                	mv	s7,a2
  state = 0;
 5e0:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 5e2:	4901                	li	s2,0
 5e4:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 5e6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 5ea:	06400c13          	li	s8,100
 5ee:	a00d                	j	610 <vprintf+0x56>
        putc(fd, c0);
 5f0:	85a6                	mv	a1,s1
 5f2:	855a                	mv	a0,s6
 5f4:	f09ff0ef          	jal	4fc <putc>
 5f8:	a019                	j	5fe <vprintf+0x44>
    } else if (state == '%') {
 5fa:	03598363          	beq	s3,s5,620 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 5fe:	0019079b          	addiw	a5,s2,1
 602:	893e                	mv	s2,a5
 604:	873e                	mv	a4,a5
 606:	97d2                	add	a5,a5,s4
 608:	0007c483          	lbu	s1,0(a5)
 60c:	24048763          	beqz	s1,85a <vprintf+0x2a0>
    c0 = fmt[i] & 0xff;
 610:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 614:	fe0993e3          	bnez	s3,5fa <vprintf+0x40>
      if (c0 == '%') {
 618:	fd579ce3          	bne	a5,s5,5f0 <vprintf+0x36>
        state = '%';
 61c:	89be                	mv	s3,a5
 61e:	b7c5                	j	5fe <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 620:	00ea06b3          	add	a3,s4,a4
 624:	0016c603          	lbu	a2,1(a3)
      if (c1)
 628:	24060563          	beqz	a2,872 <vprintf+0x2b8>
      if (c0 == 'd') {
 62c:	0b878763          	beq	a5,s8,6da <vprintf+0x120>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 630:	f9478693          	addi	a3,a5,-108
 634:	0016b693          	seqz	a3,a3
 638:	f9c60593          	addi	a1,a2,-100
 63c:	0015b593          	seqz	a1,a1
 640:	8df5                	and	a1,a1,a3
 642:	e9c5                	bnez	a1,6f2 <vprintf+0x138>
        c2 = fmt[i + 2] & 0xff;
 644:	9752                	add	a4,a4,s4
 646:	00274503          	lbu	a0,2(a4)
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 64a:	f9460713          	addi	a4,a2,-108
 64e:	00173713          	seqz	a4,a4
 652:	8f75                	and	a4,a4,a3
 654:	f9c50593          	addi	a1,a0,-100
 658:	0015b593          	seqz	a1,a1
 65c:	8df9                	and	a1,a1,a4
 65e:	e5dd                	bnez	a1,70c <vprintf+0x152>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 660:	07500593          	li	a1,117
 664:	0cb78163          	beq	a5,a1,726 <vprintf+0x16c>
        printint(fd, va_arg(ap, uint32), 10, 0);
      } else if (c0 == 'l' && c1 == 'u') {
 668:	f8b60593          	addi	a1,a2,-117
 66c:	0015b593          	seqz	a1,a1
 670:	8df5                	and	a1,a1,a3
 672:	e5f1                	bnez	a1,73e <vprintf+0x184>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 674:	f8b50593          	addi	a1,a0,-117
 678:	0015b593          	seqz	a1,a1
 67c:	8df9                	and	a1,a1,a4
 67e:	ede9                	bnez	a1,758 <vprintf+0x19e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 680:	07800593          	li	a1,120
 684:	0eb78763          	beq	a5,a1,772 <vprintf+0x1b8>
        printint(fd, va_arg(ap, uint32), 16, 0);
      } else if (c0 == 'l' && c1 == 'x') {
 688:	f8860613          	addi	a2,a2,-120
 68c:	00163613          	seqz	a2,a2
 690:	8ef1                	and	a3,a3,a2
 692:	0e069c63          	bnez	a3,78a <vprintf+0x1d0>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 696:	f8850513          	addi	a0,a0,-120
 69a:	00153513          	seqz	a0,a0
 69e:	8f69                	and	a4,a4,a0
 6a0:	10071263          	bnez	a4,7a4 <vprintf+0x1ea>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 6a4:	07000713          	li	a4,112
 6a8:	10e78a63          	beq	a5,a4,7bc <vprintf+0x202>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 6ac:	06300713          	li	a4,99
 6b0:	14e78a63          	beq	a5,a4,804 <vprintf+0x24a>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 6b4:	07300713          	li	a4,115
 6b8:	16e78063          	beq	a5,a4,818 <vprintf+0x25e>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 6bc:	02500713          	li	a4,37
 6c0:	18e78863          	beq	a5,a4,850 <vprintf+0x296>
        putc(fd, '%');
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 6c4:	02500593          	li	a1,37
 6c8:	855a                	mv	a0,s6
 6ca:	e33ff0ef          	jal	4fc <putc>
        putc(fd, c0);
 6ce:	85a6                	mv	a1,s1
 6d0:	855a                	mv	a0,s6
 6d2:	e2bff0ef          	jal	4fc <putc>
      }

      state = 0;
 6d6:	4981                	li	s3,0
 6d8:	b71d                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 6da:	008b8493          	addi	s1,s7,8
 6de:	4685                	li	a3,1
 6e0:	4629                	li	a2,10
 6e2:	000ba583          	lw	a1,0(s7)
 6e6:	855a                	mv	a0,s6
 6e8:	e33ff0ef          	jal	51a <printint>
 6ec:	8ba6                	mv	s7,s1
      state = 0;
 6ee:	4981                	li	s3,0
 6f0:	b739                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6f2:	008b8493          	addi	s1,s7,8
 6f6:	4685                	li	a3,1
 6f8:	4629                	li	a2,10
 6fa:	000bb583          	ld	a1,0(s7)
 6fe:	855a                	mv	a0,s6
 700:	e1bff0ef          	jal	51a <printint>
        i += 1;
 704:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 706:	8ba6                	mv	s7,s1
      state = 0;
 708:	4981                	li	s3,0
 70a:	bdd5                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 70c:	008b8493          	addi	s1,s7,8
 710:	4685                	li	a3,1
 712:	4629                	li	a2,10
 714:	000bb583          	ld	a1,0(s7)
 718:	855a                	mv	a0,s6
 71a:	e01ff0ef          	jal	51a <printint>
        i += 2;
 71e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 720:	8ba6                	mv	s7,s1
      state = 0;
 722:	4981                	li	s3,0
        i += 2;
 724:	bde9                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 726:	008b8493          	addi	s1,s7,8
 72a:	4681                	li	a3,0
 72c:	4629                	li	a2,10
 72e:	000be583          	lwu	a1,0(s7)
 732:	855a                	mv	a0,s6
 734:	de7ff0ef          	jal	51a <printint>
 738:	8ba6                	mv	s7,s1
      state = 0;
 73a:	4981                	li	s3,0
 73c:	b5c9                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 73e:	008b8493          	addi	s1,s7,8
 742:	4681                	li	a3,0
 744:	4629                	li	a2,10
 746:	000bb583          	ld	a1,0(s7)
 74a:	855a                	mv	a0,s6
 74c:	dcfff0ef          	jal	51a <printint>
        i += 1;
 750:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 752:	8ba6                	mv	s7,s1
      state = 0;
 754:	4981                	li	s3,0
 756:	b565                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 758:	008b8493          	addi	s1,s7,8
 75c:	4681                	li	a3,0
 75e:	4629                	li	a2,10
 760:	000bb583          	ld	a1,0(s7)
 764:	855a                	mv	a0,s6
 766:	db5ff0ef          	jal	51a <printint>
        i += 2;
 76a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 76c:	8ba6                	mv	s7,s1
      state = 0;
 76e:	4981                	li	s3,0
        i += 2;
 770:	b579                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 772:	008b8493          	addi	s1,s7,8
 776:	4681                	li	a3,0
 778:	4641                	li	a2,16
 77a:	000be583          	lwu	a1,0(s7)
 77e:	855a                	mv	a0,s6
 780:	d9bff0ef          	jal	51a <printint>
 784:	8ba6                	mv	s7,s1
      state = 0;
 786:	4981                	li	s3,0
 788:	bd9d                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 78a:	008b8493          	addi	s1,s7,8
 78e:	4681                	li	a3,0
 790:	4641                	li	a2,16
 792:	000bb583          	ld	a1,0(s7)
 796:	855a                	mv	a0,s6
 798:	d83ff0ef          	jal	51a <printint>
        i += 1;
 79c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 79e:	8ba6                	mv	s7,s1
      state = 0;
 7a0:	4981                	li	s3,0
 7a2:	bdb1                	j	5fe <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7a4:	008b8493          	addi	s1,s7,8
 7a8:	4641                	li	a2,16
 7aa:	000bb583          	ld	a1,0(s7)
 7ae:	855a                	mv	a0,s6
 7b0:	d6bff0ef          	jal	51a <printint>
        i += 2;
 7b4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 7b6:	8ba6                	mv	s7,s1
      state = 0;
 7b8:	4981                	li	s3,0
        i += 2;
 7ba:	b591                	j	5fe <vprintf+0x44>
 7bc:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 7be:	008b8793          	addi	a5,s7,8
 7c2:	8cbe                	mv	s9,a5
 7c4:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 7c8:	03000593          	li	a1,48
 7cc:	855a                	mv	a0,s6
 7ce:	d2fff0ef          	jal	4fc <putc>
  putc(fd, 'x');
 7d2:	07800593          	li	a1,120
 7d6:	855a                	mv	a0,s6
 7d8:	d25ff0ef          	jal	4fc <putc>
 7dc:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 7de:	00000b97          	auipc	s7,0x0
 7e2:	2fab8b93          	addi	s7,s7,762 # ad8 <digits>
 7e6:	03c9d793          	srli	a5,s3,0x3c
 7ea:	97de                	add	a5,a5,s7
 7ec:	0007c583          	lbu	a1,0(a5)
 7f0:	855a                	mv	a0,s6
 7f2:	d0bff0ef          	jal	4fc <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7f6:	0992                	slli	s3,s3,0x4
 7f8:	34fd                	addiw	s1,s1,-1
 7fa:	f4f5                	bnez	s1,7e6 <vprintf+0x22c>
        printptr(fd, va_arg(ap, uint64));
 7fc:	8be6                	mv	s7,s9
      state = 0;
 7fe:	4981                	li	s3,0
 800:	6ca2                	ld	s9,8(sp)
 802:	bbf5                	j	5fe <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 804:	008b8493          	addi	s1,s7,8
 808:	000bc583          	lbu	a1,0(s7)
 80c:	855a                	mv	a0,s6
 80e:	cefff0ef          	jal	4fc <putc>
 812:	8ba6                	mv	s7,s1
      state = 0;
 814:	4981                	li	s3,0
 816:	b3e5                	j	5fe <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 818:	008b8993          	addi	s3,s7,8
 81c:	000bb483          	ld	s1,0(s7)
 820:	cc91                	beqz	s1,83c <vprintf+0x282>
        for (; *s; s++)
 822:	0004c583          	lbu	a1,0(s1)
 826:	c195                	beqz	a1,84a <vprintf+0x290>
          putc(fd, *s);
 828:	855a                	mv	a0,s6
 82a:	cd3ff0ef          	jal	4fc <putc>
        for (; *s; s++)
 82e:	0485                	addi	s1,s1,1
 830:	0004c583          	lbu	a1,0(s1)
 834:	f9f5                	bnez	a1,828 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 836:	8bce                	mv	s7,s3
      state = 0;
 838:	4981                	li	s3,0
 83a:	b3d1                	j	5fe <vprintf+0x44>
          s = "(null)";
 83c:	00000497          	auipc	s1,0x0
 840:	29448493          	addi	s1,s1,660 # ad0 <malloc+0x162>
        for (; *s; s++)
 844:	02800593          	li	a1,40
 848:	b7c5                	j	828 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 84a:	8bce                	mv	s7,s3
      state = 0;
 84c:	4981                	li	s3,0
 84e:	bb45                	j	5fe <vprintf+0x44>
        putc(fd, '%');
 850:	85be                	mv	a1,a5
 852:	855a                	mv	a0,s6
 854:	ca9ff0ef          	jal	4fc <putc>
 858:	bdbd                	j	6d6 <vprintf+0x11c>
 85a:	6906                	ld	s2,64(sp)
 85c:	79e2                	ld	s3,56(sp)
 85e:	7a42                	ld	s4,48(sp)
 860:	7aa2                	ld	s5,40(sp)
 862:	7b02                	ld	s6,32(sp)
 864:	6be2                	ld	s7,24(sp)
 866:	6c42                	ld	s8,16(sp)
    }
  }
}
 868:	60e6                	ld	ra,88(sp)
 86a:	6446                	ld	s0,80(sp)
 86c:	64a6                	ld	s1,72(sp)
 86e:	6125                	addi	sp,sp,96
 870:	8082                	ret
      if (c0 == 'd') {
 872:	06400713          	li	a4,100
 876:	e6e782e3          	beq	a5,a4,6da <vprintf+0x120>
      } else if (c0 == 'l' && c1 == 'd') {
 87a:	f9478693          	addi	a3,a5,-108
 87e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 882:	8532                	mv	a0,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 884:	4701                	li	a4,0
 886:	bbe9                	j	660 <vprintf+0xa6>

0000000000000888 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 888:	715d                	addi	sp,sp,-80
 88a:	ec06                	sd	ra,24(sp)
 88c:	e822                	sd	s0,16(sp)
 88e:	1000                	addi	s0,sp,32
 890:	e010                	sd	a2,0(s0)
 892:	e414                	sd	a3,8(s0)
 894:	e818                	sd	a4,16(s0)
 896:	ec1c                	sd	a5,24(s0)
 898:	03043023          	sd	a6,32(s0)
 89c:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 8a0:	8622                	mv	a2,s0
 8a2:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 8a6:	d15ff0ef          	jal	5ba <vprintf>
}
 8aa:	60e2                	ld	ra,24(sp)
 8ac:	6442                	ld	s0,16(sp)
 8ae:	6161                	addi	sp,sp,80
 8b0:	8082                	ret

00000000000008b2 <printf>:

void
printf(const char *fmt, ...)
{
 8b2:	711d                	addi	sp,sp,-96
 8b4:	ec06                	sd	ra,24(sp)
 8b6:	e822                	sd	s0,16(sp)
 8b8:	1000                	addi	s0,sp,32
 8ba:	e40c                	sd	a1,8(s0)
 8bc:	e810                	sd	a2,16(s0)
 8be:	ec14                	sd	a3,24(s0)
 8c0:	f018                	sd	a4,32(s0)
 8c2:	f41c                	sd	a5,40(s0)
 8c4:	03043823          	sd	a6,48(s0)
 8c8:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 8cc:	00840613          	addi	a2,s0,8
 8d0:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 8d4:	85aa                	mv	a1,a0
 8d6:	4505                	li	a0,1
 8d8:	ce3ff0ef          	jal	5ba <vprintf>
}
 8dc:	60e2                	ld	ra,24(sp)
 8de:	6442                	ld	s0,16(sp)
 8e0:	6125                	addi	sp,sp,96
 8e2:	8082                	ret

00000000000008e4 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 8e4:	1141                	addi	sp,sp,-16
 8e6:	e406                	sd	ra,8(sp)
 8e8:	e022                	sd	s0,0(sp)
 8ea:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 8ec:	ff050713          	addi	a4,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8f0:	00000797          	auipc	a5,0x0
 8f4:	7107b783          	ld	a5,1808(a5) # 1000 <freep>
 8f8:	a095                	j	95c <free+0x78>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
 8fa:	ff852583          	lw	a1,-8(a0)
 8fe:	6390                	ld	a2,0(a5)
 900:	02059813          	slli	a6,a1,0x20
 904:	01c85693          	srli	a3,a6,0x1c
 908:	96ba                	add	a3,a3,a4
 90a:	02d60563          	beq	a2,a3,934 <free+0x50>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 90e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 912:	4790                	lw	a2,8(a5)
 914:	02061593          	slli	a1,a2,0x20
 918:	01c5d693          	srli	a3,a1,0x1c
 91c:	96be                	add	a3,a3,a5
 91e:	02d70263          	beq	a4,a3,942 <free+0x5e>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 922:	e398                	sd	a4,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 924:	00000717          	auipc	a4,0x0
 928:	6cf73e23          	sd	a5,1756(a4) # 1000 <freep>
}
 92c:	60a2                	ld	ra,8(sp)
 92e:	6402                	ld	s0,0(sp)
 930:	0141                	addi	sp,sp,16
 932:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 934:	4614                	lw	a3,8(a2)
 936:	9ead                	addw	a3,a3,a1
 938:	fed52c23          	sw	a3,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 93c:	6394                	ld	a3,0(a5)
 93e:	6290                	ld	a2,0(a3)
 940:	b7f9                	j	90e <free+0x2a>
    p->s.size += bp->s.size;
 942:	ff852703          	lw	a4,-8(a0)
 946:	9f31                	addw	a4,a4,a2
 948:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 94a:	ff053703          	ld	a4,-16(a0)
 94e:	bfd1                	j	922 <free+0x3e>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 950:	6394                	ld	a3,0(a5)
 952:	00d7e463          	bltu	a5,a3,95a <free+0x76>
 956:	fad762e3          	bltu	a4,a3,8fa <free+0x16>
 95a:	87b6                	mv	a5,a3
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 95c:	fee7fae3          	bgeu	a5,a4,950 <free+0x6c>
 960:	6394                	ld	a3,0(a5)
 962:	f8d76ce3          	bltu	a4,a3,8fa <free+0x16>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 966:	f8d7fae3          	bgeu	a5,a3,8fa <free+0x16>
 96a:	87b6                	mv	a5,a3
 96c:	bfc5                	j	95c <free+0x78>

000000000000096e <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 96e:	7139                	addi	sp,sp,-64
 970:	fc06                	sd	ra,56(sp)
 972:	f822                	sd	s0,48(sp)
 974:	f04a                	sd	s2,32(sp)
 976:	ec4e                	sd	s3,24(sp)
 978:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 97a:	02051993          	slli	s3,a0,0x20
 97e:	0209d993          	srli	s3,s3,0x20
 982:	09bd                	addi	s3,s3,15
 984:	0049d993          	srli	s3,s3,0x4
 988:	2985                	addiw	s3,s3,1
 98a:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 98c:	00000517          	auipc	a0,0x0
 990:	67453503          	ld	a0,1652(a0) # 1000 <freep>
 994:	c905                	beqz	a0,9c4 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 996:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 998:	4798                	lw	a4,8(a5)
 99a:	09377663          	bgeu	a4,s3,a26 <malloc+0xb8>
 99e:	f426                	sd	s1,40(sp)
 9a0:	e852                	sd	s4,16(sp)
 9a2:	e456                	sd	s5,8(sp)
 9a4:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 9a6:	8a4e                	mv	s4,s3
 9a8:	6705                	lui	a4,0x1
 9aa:	00e9f363          	bgeu	s3,a4,9b0 <malloc+0x42>
 9ae:	6a05                	lui	s4,0x1
 9b0:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 9b4:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 9b8:	00000497          	auipc	s1,0x0
 9bc:	64848493          	addi	s1,s1,1608 # 1000 <freep>
  if (p == SBRK_ERROR)
 9c0:	5afd                	li	s5,-1
 9c2:	a83d                	j	a00 <malloc+0x92>
 9c4:	f426                	sd	s1,40(sp)
 9c6:	e852                	sd	s4,16(sp)
 9c8:	e456                	sd	s5,8(sp)
 9ca:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 9cc:	00000797          	auipc	a5,0x0
 9d0:	64478793          	addi	a5,a5,1604 # 1010 <base>
 9d4:	00000717          	auipc	a4,0x0
 9d8:	62f73623          	sd	a5,1580(a4) # 1000 <freep>
 9dc:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 9de:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 9e2:	b7d1                	j	9a6 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 9e4:	6398                	ld	a4,0(a5)
 9e6:	e118                	sd	a4,0(a0)
 9e8:	a899                	j	a3e <malloc+0xd0>
  hp->s.size = nu;
 9ea:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 9ee:	0541                	addi	a0,a0,16
 9f0:	ef5ff0ef          	jal	8e4 <free>
  return freep;
 9f4:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 9f6:	c125                	beqz	a0,a56 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 9f8:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 9fa:	4798                	lw	a4,8(a5)
 9fc:	03277163          	bgeu	a4,s2,a1e <malloc+0xb0>
    if (p == freep)
 a00:	6098                	ld	a4,0(s1)
 a02:	853e                	mv	a0,a5
 a04:	fef71ae3          	bne	a4,a5,9f8 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 a08:	8552                	mv	a0,s4
 a0a:	9ffff0ef          	jal	408 <sbrk>
  if (p == SBRK_ERROR)
 a0e:	fd551ee3          	bne	a0,s5,9ea <malloc+0x7c>
        return 0;
 a12:	4501                	li	a0,0
 a14:	74a2                	ld	s1,40(sp)
 a16:	6a42                	ld	s4,16(sp)
 a18:	6aa2                	ld	s5,8(sp)
 a1a:	6b02                	ld	s6,0(sp)
 a1c:	a03d                	j	a4a <malloc+0xdc>
 a1e:	74a2                	ld	s1,40(sp)
 a20:	6a42                	ld	s4,16(sp)
 a22:	6aa2                	ld	s5,8(sp)
 a24:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 a26:	fae90fe3          	beq	s2,a4,9e4 <malloc+0x76>
        p->s.size -= nunits;
 a2a:	4137073b          	subw	a4,a4,s3
 a2e:	c798                	sw	a4,8(a5)
        p += p->s.size;
 a30:	02071693          	slli	a3,a4,0x20
 a34:	01c6d713          	srli	a4,a3,0x1c
 a38:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 a3a:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 a3e:	00000717          	auipc	a4,0x0
 a42:	5ca73123          	sd	a0,1474(a4) # 1000 <freep>
      return (void *)(p + 1);
 a46:	01078513          	addi	a0,a5,16
  }
}
 a4a:	70e2                	ld	ra,56(sp)
 a4c:	7442                	ld	s0,48(sp)
 a4e:	7902                	ld	s2,32(sp)
 a50:	69e2                	ld	s3,24(sp)
 a52:	6121                	addi	sp,sp,64
 a54:	8082                	ret
 a56:	74a2                	ld	s1,40(sp)
 a58:	6a42                	ld	s4,16(sp)
 a5a:	6aa2                	ld	s5,8(sp)
 a5c:	6b02                	ld	s6,0(sp)
 a5e:	b7f5                	j	a4a <malloc+0xdc>
