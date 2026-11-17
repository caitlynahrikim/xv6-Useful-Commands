
user/_xargs:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <run_line>:
#include "kernel/param.h"
#include "user/user.h"

void
run_line(char *line, char **cmd_argv, int base_argc)
{
   0:	716d                	addi	sp,sp,-272
   2:	e606                	sd	ra,264(sp)
   4:	e222                	sd	s0,256(sp)
   6:	0a00                	addi	s0,sp,272
  char *args[MAXARG];
  int argc = base_argc;
  char *p = line;

  // Copy the original command arguments.
  for (int i = 0; i < base_argc; i++)
   8:	00c05e63          	blez	a2,24 <run_line+0x24>
   c:	87ae                	mv	a5,a1
   e:	ef040713          	addi	a4,s0,-272
  12:	00361693          	slli	a3,a2,0x3
  16:	95b6                	add	a1,a1,a3
    args[i] = cmd_argv[i];
  18:	6394                	ld	a3,0(a5)
  1a:	e314                	sd	a3,0(a4)
  for (int i = 0; i < base_argc; i++)
  1c:	07a1                	addi	a5,a5,8
  1e:	0721                	addi	a4,a4,8
  20:	feb79ce3          	bne	a5,a1,18 <run_line+0x18>

  // Split the input line into words.
  while (*p != '\0') {
  24:	00054783          	lbu	a5,0(a0)
  28:	c7cd                	beqz	a5,d2 <run_line+0xd2>
  2a:	00361693          	slli	a3,a2,0x3
  2e:	ef040793          	addi	a5,s0,-272
  32:	96be                	add	a3,a3,a5
  int argc = base_argc;
  34:	85b2                	mv	a1,a2
      p++;

    if (*p == '\0')
      break;

    if (argc >= MAXARG - 1) {
  36:	4879                	li	a6,30
  38:	a00d                	j	5a <run_line+0x5a>
      fprintf(2, "xargs: too many arguments\n");
  3a:	00001597          	auipc	a1,0x1
  3e:	a9658593          	addi	a1,a1,-1386 # ad0 <malloc+0xf2>
  42:	4509                	li	a0,2
  44:	0b9000ef          	jal	8fc <fprintf>
      return;
  48:	a069                	j	d2 <run_line+0xd2>

    while (*p != '\0' && *p != ' ' &&
           *p != '\t' && *p != '\r')
      p++;

    if (*p != '\0')
  4a:	c701                	beqz	a4,52 <run_line+0x52>
      *p++ = '\0';
  4c:	00050023          	sb	zero,0(a0)
  50:	0505                	addi	a0,a0,1
  while (*p != '\0') {
  52:	06a1                	addi	a3,a3,8
  54:	00054783          	lbu	a5,0(a0)
  58:	cfa9                	beqz	a5,b2 <run_line+0xb2>
    while (*p == ' ' || *p == '\t' || *p == '\r')
  5a:	00054703          	lbu	a4,0(a0)
  5e:	0fb77793          	andi	a5,a4,251
  62:	17dd                	addi	a5,a5,-9
  64:	c781                	beqz	a5,6c <run_line+0x6c>
  66:	fe070793          	addi	a5,a4,-32
  6a:	eb99                	bnez	a5,80 <run_line+0x80>
      p++;
  6c:	0505                	addi	a0,a0,1
    while (*p == ' ' || *p == '\t' || *p == '\r')
  6e:	00054703          	lbu	a4,0(a0)
  72:	0fb77793          	andi	a5,a4,251
  76:	17dd                	addi	a5,a5,-9
  78:	dbf5                	beqz	a5,6c <run_line+0x6c>
  7a:	fe070793          	addi	a5,a4,-32
  7e:	d7fd                	beqz	a5,6c <run_line+0x6c>
    if (*p == '\0')
  80:	cb0d                	beqz	a4,b2 <run_line+0xb2>
    if (argc >= MAXARG - 1) {
  82:	fab84ce3          	blt	a6,a1,3a <run_line+0x3a>
    args[argc++] = p;
  86:	2585                	addiw	a1,a1,1
  88:	e288                	sd	a0,0(a3)
    while (*p != '\0' && *p != ' ' &&
  8a:	00054703          	lbu	a4,0(a0)
  8e:	0df77793          	andi	a5,a4,223
           *p != '\t' && *p != '\r')
  92:	dfc5                	beqz	a5,4a <run_line+0x4a>
    while (*p != '\0' && *p != ' ' &&
  94:	0fb77793          	andi	a5,a4,251
  98:	17dd                	addi	a5,a5,-9
           *p != '\t' && *p != '\r')
  9a:	dbc5                	beqz	a5,4a <run_line+0x4a>
      p++;
  9c:	0505                	addi	a0,a0,1
    while (*p != '\0' && *p != ' ' &&
  9e:	00054703          	lbu	a4,0(a0)
  a2:	0fb77793          	andi	a5,a4,251
  a6:	17dd                	addi	a5,a5,-9
           *p != '\t' && *p != '\r')
  a8:	d3cd                	beqz	a5,4a <run_line+0x4a>
    while (*p != '\0' && *p != ' ' &&
  aa:	0df77793          	andi	a5,a4,223
           *p != '\t' && *p != '\r')
  ae:	f7fd                	bnez	a5,9c <run_line+0x9c>
  b0:	bf69                	j	4a <run_line+0x4a>
  }

  // Skip blank lines.
  if (argc == base_argc)
  b2:	02b60063          	beq	a2,a1,d2 <run_line+0xd2>
    return;

  args[argc] = 0;
  b6:	00359793          	slli	a5,a1,0x3
  ba:	17c1                	addi	a5,a5,-16
  bc:	97a2                	add	a5,a5,s0
  be:	f007b023          	sd	zero,-256(a5)

  int pid = fork();
  c2:	40e000ef          	jal	4d0 <fork>

  if (pid < 0) {
  c6:	00054a63          	bltz	a0,da <run_line+0xda>
    fprintf(2, "xargs: fork failed\n");
    return;
  }

  if (pid == 0) {
  ca:	c105                	beqz	a0,ea <run_line+0xea>
    exec(args[0], args);
    fprintf(2, "xargs: exec failed\n");
    exit(1);
  }

  wait(0);
  cc:	4501                	li	a0,0
  ce:	412000ef          	jal	4e0 <wait>
}
  d2:	60b2                	ld	ra,264(sp)
  d4:	6412                	ld	s0,256(sp)
  d6:	6151                	addi	sp,sp,272
  d8:	8082                	ret
    fprintf(2, "xargs: fork failed\n");
  da:	00001597          	auipc	a1,0x1
  de:	a1658593          	addi	a1,a1,-1514 # af0 <malloc+0x112>
  e2:	4509                	li	a0,2
  e4:	019000ef          	jal	8fc <fprintf>
    return;
  e8:	b7ed                	j	d2 <run_line+0xd2>
    exec(args[0], args);
  ea:	ef040593          	addi	a1,s0,-272
  ee:	ef043503          	ld	a0,-272(s0)
  f2:	41e000ef          	jal	510 <exec>
    fprintf(2, "xargs: exec failed\n");
  f6:	00001597          	auipc	a1,0x1
  fa:	a1258593          	addi	a1,a1,-1518 # b08 <malloc+0x12a>
  fe:	4509                	li	a0,2
 100:	7fc000ef          	jal	8fc <fprintf>
    exit(1);
 104:	4505                	li	a0,1
 106:	3d2000ef          	jal	4d8 <exit>

000000000000010a <main>:

int
main(int argc, char *argv[])
{
 10a:	ca010113          	addi	sp,sp,-864
 10e:	34113c23          	sd	ra,856(sp)
 112:	34813823          	sd	s0,848(sp)
 116:	34913423          	sd	s1,840(sp)
 11a:	35213023          	sd	s2,832(sp)
 11e:	33313c23          	sd	s3,824(sp)
 122:	33413823          	sd	s4,816(sp)
 126:	33513423          	sd	s5,808(sp)
 12a:	33613023          	sd	s6,800(sp)
 12e:	31713c23          	sd	s7,792(sp)
 132:	31813823          	sd	s8,784(sp)
 136:	1680                	addi	s0,sp,864
  if (argc < 2) {
 138:	4785                	li	a5,1
 13a:	04a7d263          	bge	a5,a0,17e <main+0x74>
    exit(1);
  }

  // Preserve the command and its original arguments.
  char *cmd_argv[MAXARG];
  int base_argc = argc - 1;
 13e:	fff5091b          	addiw	s2,a0,-1

  for (int i = 0; i < base_argc; i++)
 142:	05a1                	addi	a1,a1,8
 144:	eb040793          	addi	a5,s0,-336
 148:	ffe5071b          	addiw	a4,a0,-2
 14c:	02071693          	slli	a3,a4,0x20
 150:	01d6d713          	srli	a4,a3,0x1d
 154:	eb840693          	addi	a3,s0,-328
 158:	9736                	add	a4,a4,a3
    cmd_argv[i] = argv[i + 1];
 15a:	6194                	ld	a3,0(a1)
 15c:	e394                	sd	a3,0(a5)
  for (int i = 0; i < base_argc; i++)
 15e:	05a1                	addi	a1,a1,8
 160:	07a1                	addi	a5,a5,8
 162:	fee79ce3          	bne	a5,a4,15a <main+0x50>

  char line[512];
  int n = 0;
 166:	4481                	li	s1,0
  char c;

  while (1) {
    int bytes = read(0, &c, 1);
 168:	caf40a13          	addi	s4,s0,-849
 16c:	4985                	li	s3,1
    }

    if (bytes == 0)
      break;

    if (c == '\n') {
 16e:	4aa9                	li	s5,10
      line[n] = '\0';
      run_line(line, cmd_argv, base_argc);
      n = 0;
    } else if (n < sizeof(line) - 1) {
 170:	1fe00b13          	li	s6,510
      run_line(line, cmd_argv, base_argc);
 174:	eb040c13          	addi	s8,s0,-336
 178:	cb040b93          	addi	s7,s0,-848
 17c:	a089                	j	1be <main+0xb4>
    fprintf(2, "Usage: xargs command [arguments...]\n");
 17e:	00001597          	auipc	a1,0x1
 182:	9a258593          	addi	a1,a1,-1630 # b20 <malloc+0x142>
 186:	4509                	li	a0,2
 188:	774000ef          	jal	8fc <fprintf>
    exit(1);
 18c:	4505                	li	a0,1
 18e:	34a000ef          	jal	4d8 <exit>
      fprintf(2, "xargs: read failed\n");
 192:	00001597          	auipc	a1,0x1
 196:	9b658593          	addi	a1,a1,-1610 # b48 <malloc+0x16a>
 19a:	4509                	li	a0,2
 19c:	760000ef          	jal	8fc <fprintf>
      exit(1);
 1a0:	4505                	li	a0,1
 1a2:	336000ef          	jal	4d8 <exit>
      line[n] = '\0';
 1a6:	fb048793          	addi	a5,s1,-80
 1aa:	008784b3          	add	s1,a5,s0
 1ae:	d0048023          	sb	zero,-768(s1)
      run_line(line, cmd_argv, base_argc);
 1b2:	864a                	mv	a2,s2
 1b4:	85e2                	mv	a1,s8
 1b6:	855e                	mv	a0,s7
 1b8:	e49ff0ef          	jal	0 <run_line>
      n = 0;
 1bc:	4481                	li	s1,0
    int bytes = read(0, &c, 1);
 1be:	864e                	mv	a2,s3
 1c0:	85d2                	mv	a1,s4
 1c2:	4501                	li	a0,0
 1c4:	32c000ef          	jal	4f0 <read>
    if (bytes < 0) {
 1c8:	fc0545e3          	bltz	a0,192 <main+0x88>
    if (bytes == 0)
 1cc:	c905                	beqz	a0,1fc <main+0xf2>
    if (c == '\n') {
 1ce:	caf44783          	lbu	a5,-849(s0)
 1d2:	fd578ae3          	beq	a5,s5,1a6 <main+0x9c>
    } else if (n < sizeof(line) - 1) {
 1d6:	009b6963          	bltu	s6,s1,1e8 <main+0xde>
      line[n++] = c;
 1da:	fb048713          	addi	a4,s1,-80
 1de:	9722                	add	a4,a4,s0
 1e0:	d0f70023          	sb	a5,-768(a4)
 1e4:	2485                	addiw	s1,s1,1
 1e6:	bfe1                	j	1be <main+0xb4>
    } else {
      fprintf(2, "xargs: input line too long\n");
 1e8:	00001597          	auipc	a1,0x1
 1ec:	97858593          	addi	a1,a1,-1672 # b60 <malloc+0x182>
 1f0:	4509                	li	a0,2
 1f2:	70a000ef          	jal	8fc <fprintf>
      exit(1);
 1f6:	4505                	li	a0,1
 1f8:	2e0000ef          	jal	4d8 <exit>
    }
  }

  // Handle a final line without a newline.
  if (n > 0) {
 1fc:	00904563          	bgtz	s1,206 <main+0xfc>
    line[n] = '\0';
    run_line(line, cmd_argv, base_argc);
  }

  exit(0);
 200:	4501                	li	a0,0
 202:	2d6000ef          	jal	4d8 <exit>
    line[n] = '\0';
 206:	fb048793          	addi	a5,s1,-80
 20a:	008784b3          	add	s1,a5,s0
 20e:	d0048023          	sb	zero,-768(s1)
    run_line(line, cmd_argv, base_argc);
 212:	864a                	mv	a2,s2
 214:	eb040593          	addi	a1,s0,-336
 218:	cb040513          	addi	a0,s0,-848
 21c:	de5ff0ef          	jal	0 <run_line>
 220:	b7c5                	j	200 <main+0xf6>

0000000000000222 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 222:	1141                	addi	sp,sp,-16
 224:	e406                	sd	ra,8(sp)
 226:	e022                	sd	s0,0(sp)
 228:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 22a:	ee1ff0ef          	jal	10a <main>
  exit(r);
 22e:	2aa000ef          	jal	4d8 <exit>

0000000000000232 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 232:	1141                	addi	sp,sp,-16
 234:	e406                	sd	ra,8(sp)
 236:	e022                	sd	s0,0(sp)
 238:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 23a:	87aa                	mv	a5,a0
 23c:	0585                	addi	a1,a1,1
 23e:	0785                	addi	a5,a5,1
 240:	fff5c703          	lbu	a4,-1(a1)
 244:	fee78fa3          	sb	a4,-1(a5)
 248:	fb75                	bnez	a4,23c <strcpy+0xa>
    ;
  return os;
}
 24a:	60a2                	ld	ra,8(sp)
 24c:	6402                	ld	s0,0(sp)
 24e:	0141                	addi	sp,sp,16
 250:	8082                	ret

0000000000000252 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 252:	1141                	addi	sp,sp,-16
 254:	e406                	sd	ra,8(sp)
 256:	e022                	sd	s0,0(sp)
 258:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 25a:	00054783          	lbu	a5,0(a0)
 25e:	cb91                	beqz	a5,272 <strcmp+0x20>
 260:	0005c703          	lbu	a4,0(a1)
 264:	00f71763          	bne	a4,a5,272 <strcmp+0x20>
    p++, q++;
 268:	0505                	addi	a0,a0,1
 26a:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 26c:	00054783          	lbu	a5,0(a0)
 270:	fbe5                	bnez	a5,260 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 272:	0005c503          	lbu	a0,0(a1)
}
 276:	40a7853b          	subw	a0,a5,a0
 27a:	60a2                	ld	ra,8(sp)
 27c:	6402                	ld	s0,0(sp)
 27e:	0141                	addi	sp,sp,16
 280:	8082                	ret

0000000000000282 <strlen>:

uint
strlen(const char *s)
{
 282:	1141                	addi	sp,sp,-16
 284:	e406                	sd	ra,8(sp)
 286:	e022                	sd	s0,0(sp)
 288:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 28a:	00054783          	lbu	a5,0(a0)
 28e:	cf91                	beqz	a5,2aa <strlen+0x28>
 290:	00150793          	addi	a5,a0,1
 294:	86be                	mv	a3,a5
 296:	0785                	addi	a5,a5,1
 298:	fff7c703          	lbu	a4,-1(a5)
 29c:	ff65                	bnez	a4,294 <strlen+0x12>
 29e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 2a2:	60a2                	ld	ra,8(sp)
 2a4:	6402                	ld	s0,0(sp)
 2a6:	0141                	addi	sp,sp,16
 2a8:	8082                	ret
  for (n = 0; s[n]; n++)
 2aa:	4501                	li	a0,0
 2ac:	bfdd                	j	2a2 <strlen+0x20>

00000000000002ae <memset>:

void *
memset(void *dst, int c, uint n)
{
 2ae:	1141                	addi	sp,sp,-16
 2b0:	e406                	sd	ra,8(sp)
 2b2:	e022                	sd	s0,0(sp)
 2b4:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 2b6:	ca19                	beqz	a2,2cc <memset+0x1e>
 2b8:	87aa                	mv	a5,a0
 2ba:	1602                	slli	a2,a2,0x20
 2bc:	9201                	srli	a2,a2,0x20
 2be:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 2c2:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 2c6:	0785                	addi	a5,a5,1
 2c8:	fee79de3          	bne	a5,a4,2c2 <memset+0x14>
  }
  return dst;
}
 2cc:	60a2                	ld	ra,8(sp)
 2ce:	6402                	ld	s0,0(sp)
 2d0:	0141                	addi	sp,sp,16
 2d2:	8082                	ret

00000000000002d4 <strchr>:

char *
strchr(const char *s, char c)
{
 2d4:	1141                	addi	sp,sp,-16
 2d6:	e406                	sd	ra,8(sp)
 2d8:	e022                	sd	s0,0(sp)
 2da:	0800                	addi	s0,sp,16
  for (; *s; s++)
 2dc:	00054783          	lbu	a5,0(a0)
 2e0:	cf81                	beqz	a5,2f8 <strchr+0x24>
    if (*s == c)
 2e2:	00f58763          	beq	a1,a5,2f0 <strchr+0x1c>
  for (; *s; s++)
 2e6:	0505                	addi	a0,a0,1
 2e8:	00054783          	lbu	a5,0(a0)
 2ec:	fbfd                	bnez	a5,2e2 <strchr+0xe>
      return (char *)s;
  return 0;
 2ee:	4501                	li	a0,0
}
 2f0:	60a2                	ld	ra,8(sp)
 2f2:	6402                	ld	s0,0(sp)
 2f4:	0141                	addi	sp,sp,16
 2f6:	8082                	ret
  return 0;
 2f8:	4501                	li	a0,0
 2fa:	bfdd                	j	2f0 <strchr+0x1c>

00000000000002fc <gets>:

char *
gets(char *buf, int max)
{
 2fc:	711d                	addi	sp,sp,-96
 2fe:	ec86                	sd	ra,88(sp)
 300:	e8a2                	sd	s0,80(sp)
 302:	e4a6                	sd	s1,72(sp)
 304:	e0ca                	sd	s2,64(sp)
 306:	fc4e                	sd	s3,56(sp)
 308:	f852                	sd	s4,48(sp)
 30a:	f456                	sd	s5,40(sp)
 30c:	f05a                	sd	s6,32(sp)
 30e:	ec5e                	sd	s7,24(sp)
 310:	e862                	sd	s8,16(sp)
 312:	1080                	addi	s0,sp,96
 314:	8baa                	mv	s7,a0
 316:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 318:	892a                	mv	s2,a0
 31a:	4481                	li	s1,0
    cc = read(0, &c, 1);
 31c:	faf40b13          	addi	s6,s0,-81
 320:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 322:	8c26                	mv	s8,s1
 324:	0014899b          	addiw	s3,s1,1
 328:	84ce                	mv	s1,s3
 32a:	0349d463          	bge	s3,s4,352 <gets+0x56>
    cc = read(0, &c, 1);
 32e:	8656                	mv	a2,s5
 330:	85da                	mv	a1,s6
 332:	4501                	li	a0,0
 334:	1bc000ef          	jal	4f0 <read>
    if (cc < 1)
 338:	00a05d63          	blez	a0,352 <gets+0x56>
      break;
    buf[i++] = c;
 33c:	faf44783          	lbu	a5,-81(s0)
 340:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 344:	0905                	addi	s2,s2,1
 346:	ff678713          	addi	a4,a5,-10
 34a:	c319                	beqz	a4,350 <gets+0x54>
 34c:	17cd                	addi	a5,a5,-13
 34e:	fbf1                	bnez	a5,322 <gets+0x26>
    buf[i++] = c;
 350:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 352:	9c5e                	add	s8,s8,s7
 354:	000c0023          	sb	zero,0(s8)
  return buf;
}
 358:	855e                	mv	a0,s7
 35a:	60e6                	ld	ra,88(sp)
 35c:	6446                	ld	s0,80(sp)
 35e:	64a6                	ld	s1,72(sp)
 360:	6906                	ld	s2,64(sp)
 362:	79e2                	ld	s3,56(sp)
 364:	7a42                	ld	s4,48(sp)
 366:	7aa2                	ld	s5,40(sp)
 368:	7b02                	ld	s6,32(sp)
 36a:	6be2                	ld	s7,24(sp)
 36c:	6c42                	ld	s8,16(sp)
 36e:	6125                	addi	sp,sp,96
 370:	8082                	ret

0000000000000372 <stat>:

int
stat(const char *n, struct stat *st)
{
 372:	1101                	addi	sp,sp,-32
 374:	ec06                	sd	ra,24(sp)
 376:	e822                	sd	s0,16(sp)
 378:	e04a                	sd	s2,0(sp)
 37a:	1000                	addi	s0,sp,32
 37c:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 37e:	4581                	li	a1,0
 380:	198000ef          	jal	518 <open>
  if (fd < 0)
 384:	02054263          	bltz	a0,3a8 <stat+0x36>
 388:	e426                	sd	s1,8(sp)
 38a:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 38c:	85ca                	mv	a1,s2
 38e:	1a2000ef          	jal	530 <fstat>
 392:	892a                	mv	s2,a0
  close(fd);
 394:	8526                	mv	a0,s1
 396:	16a000ef          	jal	500 <close>
  return r;
 39a:	64a2                	ld	s1,8(sp)
}
 39c:	854a                	mv	a0,s2
 39e:	60e2                	ld	ra,24(sp)
 3a0:	6442                	ld	s0,16(sp)
 3a2:	6902                	ld	s2,0(sp)
 3a4:	6105                	addi	sp,sp,32
 3a6:	8082                	ret
    return -1;
 3a8:	57fd                	li	a5,-1
 3aa:	893e                	mv	s2,a5
 3ac:	bfc5                	j	39c <stat+0x2a>

00000000000003ae <atoi>:

int
atoi(const char *s)
{
 3ae:	1141                	addi	sp,sp,-16
 3b0:	e406                	sd	ra,8(sp)
 3b2:	e022                	sd	s0,0(sp)
 3b4:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 3b6:	00054683          	lbu	a3,0(a0)
 3ba:	fd06879b          	addiw	a5,a3,-48
 3be:	0ff7f793          	zext.b	a5,a5
 3c2:	4625                	li	a2,9
 3c4:	02f66963          	bltu	a2,a5,3f6 <atoi+0x48>
 3c8:	872a                	mv	a4,a0
  n = 0;
 3ca:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 3cc:	0705                	addi	a4,a4,1
 3ce:	0025179b          	slliw	a5,a0,0x2
 3d2:	9fa9                	addw	a5,a5,a0
 3d4:	0017979b          	slliw	a5,a5,0x1
 3d8:	9fb5                	addw	a5,a5,a3
 3da:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 3de:	00074683          	lbu	a3,0(a4)
 3e2:	fd06879b          	addiw	a5,a3,-48
 3e6:	0ff7f793          	zext.b	a5,a5
 3ea:	fef671e3          	bgeu	a2,a5,3cc <atoi+0x1e>
  return n;
}
 3ee:	60a2                	ld	ra,8(sp)
 3f0:	6402                	ld	s0,0(sp)
 3f2:	0141                	addi	sp,sp,16
 3f4:	8082                	ret
  n = 0;
 3f6:	4501                	li	a0,0
 3f8:	bfdd                	j	3ee <atoi+0x40>

00000000000003fa <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 3fa:	1141                	addi	sp,sp,-16
 3fc:	e406                	sd	ra,8(sp)
 3fe:	e022                	sd	s0,0(sp)
 400:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 402:	02b57563          	bgeu	a0,a1,42c <memmove+0x32>
    while (n-- > 0)
 406:	00c05f63          	blez	a2,424 <memmove+0x2a>
 40a:	1602                	slli	a2,a2,0x20
 40c:	9201                	srli	a2,a2,0x20
 40e:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 412:	872a                	mv	a4,a0
      *dst++ = *src++;
 414:	0585                	addi	a1,a1,1
 416:	0705                	addi	a4,a4,1
 418:	fff5c683          	lbu	a3,-1(a1)
 41c:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 420:	fee79ae3          	bne	a5,a4,414 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 424:	60a2                	ld	ra,8(sp)
 426:	6402                	ld	s0,0(sp)
 428:	0141                	addi	sp,sp,16
 42a:	8082                	ret
    while (n-- > 0)
 42c:	fec05ce3          	blez	a2,424 <memmove+0x2a>
    dst += n;
 430:	00c50733          	add	a4,a0,a2
    src += n;
 434:	95b2                	add	a1,a1,a2
 436:	fff6079b          	addiw	a5,a2,-1
 43a:	1782                	slli	a5,a5,0x20
 43c:	9381                	srli	a5,a5,0x20
 43e:	fff7c793          	not	a5,a5
 442:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 444:	15fd                	addi	a1,a1,-1
 446:	177d                	addi	a4,a4,-1
 448:	0005c683          	lbu	a3,0(a1)
 44c:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 450:	fef71ae3          	bne	a4,a5,444 <memmove+0x4a>
 454:	bfc1                	j	424 <memmove+0x2a>

0000000000000456 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 456:	1141                	addi	sp,sp,-16
 458:	e406                	sd	ra,8(sp)
 45a:	e022                	sd	s0,0(sp)
 45c:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 45e:	c61d                	beqz	a2,48c <memcmp+0x36>
 460:	1602                	slli	a2,a2,0x20
 462:	9201                	srli	a2,a2,0x20
 464:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 468:	00054783          	lbu	a5,0(a0)
 46c:	0005c703          	lbu	a4,0(a1)
 470:	00e79863          	bne	a5,a4,480 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
 474:	0505                	addi	a0,a0,1
    p2++;
 476:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 478:	fed518e3          	bne	a0,a3,468 <memcmp+0x12>
  }
  return 0;
 47c:	4501                	li	a0,0
 47e:	a019                	j	484 <memcmp+0x2e>
      return *p1 - *p2;
 480:	40e7853b          	subw	a0,a5,a4
}
 484:	60a2                	ld	ra,8(sp)
 486:	6402                	ld	s0,0(sp)
 488:	0141                	addi	sp,sp,16
 48a:	8082                	ret
  return 0;
 48c:	4501                	li	a0,0
 48e:	bfdd                	j	484 <memcmp+0x2e>

0000000000000490 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 490:	1141                	addi	sp,sp,-16
 492:	e406                	sd	ra,8(sp)
 494:	e022                	sd	s0,0(sp)
 496:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 498:	f63ff0ef          	jal	3fa <memmove>
}
 49c:	60a2                	ld	ra,8(sp)
 49e:	6402                	ld	s0,0(sp)
 4a0:	0141                	addi	sp,sp,16
 4a2:	8082                	ret

00000000000004a4 <sbrk>:

char *
sbrk(int n)
{
 4a4:	1141                	addi	sp,sp,-16
 4a6:	e406                	sd	ra,8(sp)
 4a8:	e022                	sd	s0,0(sp)
 4aa:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 4ac:	4585                	li	a1,1
 4ae:	0b2000ef          	jal	560 <sys_sbrk>
}
 4b2:	60a2                	ld	ra,8(sp)
 4b4:	6402                	ld	s0,0(sp)
 4b6:	0141                	addi	sp,sp,16
 4b8:	8082                	ret

00000000000004ba <sbrklazy>:

char *
sbrklazy(int n)
{
 4ba:	1141                	addi	sp,sp,-16
 4bc:	e406                	sd	ra,8(sp)
 4be:	e022                	sd	s0,0(sp)
 4c0:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 4c2:	4589                	li	a1,2
 4c4:	09c000ef          	jal	560 <sys_sbrk>
}
 4c8:	60a2                	ld	ra,8(sp)
 4ca:	6402                	ld	s0,0(sp)
 4cc:	0141                	addi	sp,sp,16
 4ce:	8082                	ret

00000000000004d0 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 4d0:	4885                	li	a7,1
 ecall
 4d2:	00000073          	ecall
 ret
 4d6:	8082                	ret

00000000000004d8 <exit>:
.global exit
exit:
 li a7, SYS_exit
 4d8:	4889                	li	a7,2
 ecall
 4da:	00000073          	ecall
 ret
 4de:	8082                	ret

00000000000004e0 <wait>:
.global wait
wait:
 li a7, SYS_wait
 4e0:	488d                	li	a7,3
 ecall
 4e2:	00000073          	ecall
 ret
 4e6:	8082                	ret

00000000000004e8 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 4e8:	4891                	li	a7,4
 ecall
 4ea:	00000073          	ecall
 ret
 4ee:	8082                	ret

00000000000004f0 <read>:
.global read
read:
 li a7, SYS_read
 4f0:	4895                	li	a7,5
 ecall
 4f2:	00000073          	ecall
 ret
 4f6:	8082                	ret

00000000000004f8 <write>:
.global write
write:
 li a7, SYS_write
 4f8:	48c1                	li	a7,16
 ecall
 4fa:	00000073          	ecall
 ret
 4fe:	8082                	ret

0000000000000500 <close>:
.global close
close:
 li a7, SYS_close
 500:	48d5                	li	a7,21
 ecall
 502:	00000073          	ecall
 ret
 506:	8082                	ret

0000000000000508 <kill>:
.global kill
kill:
 li a7, SYS_kill
 508:	4899                	li	a7,6
 ecall
 50a:	00000073          	ecall
 ret
 50e:	8082                	ret

0000000000000510 <exec>:
.global exec
exec:
 li a7, SYS_exec
 510:	489d                	li	a7,7
 ecall
 512:	00000073          	ecall
 ret
 516:	8082                	ret

0000000000000518 <open>:
.global open
open:
 li a7, SYS_open
 518:	48bd                	li	a7,15
 ecall
 51a:	00000073          	ecall
 ret
 51e:	8082                	ret

0000000000000520 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 520:	48c5                	li	a7,17
 ecall
 522:	00000073          	ecall
 ret
 526:	8082                	ret

0000000000000528 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 528:	48c9                	li	a7,18
 ecall
 52a:	00000073          	ecall
 ret
 52e:	8082                	ret

0000000000000530 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 530:	48a1                	li	a7,8
 ecall
 532:	00000073          	ecall
 ret
 536:	8082                	ret

0000000000000538 <link>:
.global link
link:
 li a7, SYS_link
 538:	48cd                	li	a7,19
 ecall
 53a:	00000073          	ecall
 ret
 53e:	8082                	ret

0000000000000540 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 540:	48d1                	li	a7,20
 ecall
 542:	00000073          	ecall
 ret
 546:	8082                	ret

0000000000000548 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 548:	48a5                	li	a7,9
 ecall
 54a:	00000073          	ecall
 ret
 54e:	8082                	ret

0000000000000550 <dup>:
.global dup
dup:
 li a7, SYS_dup
 550:	48a9                	li	a7,10
 ecall
 552:	00000073          	ecall
 ret
 556:	8082                	ret

0000000000000558 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 558:	48ad                	li	a7,11
 ecall
 55a:	00000073          	ecall
 ret
 55e:	8082                	ret

0000000000000560 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 560:	48b1                	li	a7,12
 ecall
 562:	00000073          	ecall
 ret
 566:	8082                	ret

0000000000000568 <pause>:
.global pause
pause:
 li a7, SYS_pause
 568:	48b5                	li	a7,13
 ecall
 56a:	00000073          	ecall
 ret
 56e:	8082                	ret

0000000000000570 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 570:	48b9                	li	a7,14
 ecall
 572:	00000073          	ecall
 ret
 576:	8082                	ret

0000000000000578 <sync>:
.global sync
sync:
 li a7, SYS_sync
 578:	48d9                	li	a7,22
 ecall
 57a:	00000073          	ecall
 ret
 57e:	8082                	ret

0000000000000580 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 580:	1101                	addi	sp,sp,-32
 582:	ec06                	sd	ra,24(sp)
 584:	e822                	sd	s0,16(sp)
 586:	1000                	addi	s0,sp,32
 588:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 58c:	4605                	li	a2,1
 58e:	fef40593          	addi	a1,s0,-17
 592:	f67ff0ef          	jal	4f8 <write>
}
 596:	60e2                	ld	ra,24(sp)
 598:	6442                	ld	s0,16(sp)
 59a:	6105                	addi	sp,sp,32
 59c:	8082                	ret

000000000000059e <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 59e:	715d                	addi	sp,sp,-80
 5a0:	e486                	sd	ra,72(sp)
 5a2:	e0a2                	sd	s0,64(sp)
 5a4:	f84a                	sd	s2,48(sp)
 5a6:	f44e                	sd	s3,40(sp)
 5a8:	0880                	addi	s0,sp,80
 5aa:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 5ac:	c6d1                	beqz	a3,638 <printint+0x9a>
 5ae:	0805d563          	bgez	a1,638 <printint+0x9a>
    neg = 1;
    x = -xx;
 5b2:	40b005b3          	neg	a1,a1
    neg = 1;
 5b6:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 5b8:	fb840993          	addi	s3,s0,-72
  neg = 0;
 5bc:	86ce                	mv	a3,s3
  i = 0;
 5be:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 5c0:	00000817          	auipc	a6,0x0
 5c4:	5c880813          	addi	a6,a6,1480 # b88 <digits>
 5c8:	88ba                	mv	a7,a4
 5ca:	0017051b          	addiw	a0,a4,1
 5ce:	872a                	mv	a4,a0
 5d0:	02c5f7b3          	remu	a5,a1,a2
 5d4:	97c2                	add	a5,a5,a6
 5d6:	0007c783          	lbu	a5,0(a5)
 5da:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 5de:	87ae                	mv	a5,a1
 5e0:	02c5d5b3          	divu	a1,a1,a2
 5e4:	0685                	addi	a3,a3,1
 5e6:	fec7f1e3          	bgeu	a5,a2,5c8 <printint+0x2a>
  if (neg)
 5ea:	00030c63          	beqz	t1,602 <printint+0x64>
    buf[i++] = '-';
 5ee:	fd050793          	addi	a5,a0,-48
 5f2:	00878533          	add	a0,a5,s0
 5f6:	02d00793          	li	a5,45
 5fa:	fef50423          	sb	a5,-24(a0)
 5fe:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 602:	02e05563          	blez	a4,62c <printint+0x8e>
 606:	fc26                	sd	s1,56(sp)
 608:	377d                	addiw	a4,a4,-1
 60a:	00e984b3          	add	s1,s3,a4
 60e:	19fd                	addi	s3,s3,-1
 610:	99ba                	add	s3,s3,a4
 612:	1702                	slli	a4,a4,0x20
 614:	9301                	srli	a4,a4,0x20
 616:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 61a:	0004c583          	lbu	a1,0(s1)
 61e:	854a                	mv	a0,s2
 620:	f61ff0ef          	jal	580 <putc>
  while (--i >= 0)
 624:	14fd                	addi	s1,s1,-1
 626:	ff349ae3          	bne	s1,s3,61a <printint+0x7c>
 62a:	74e2                	ld	s1,56(sp)
}
 62c:	60a6                	ld	ra,72(sp)
 62e:	6406                	ld	s0,64(sp)
 630:	7942                	ld	s2,48(sp)
 632:	79a2                	ld	s3,40(sp)
 634:	6161                	addi	sp,sp,80
 636:	8082                	ret
  neg = 0;
 638:	4301                	li	t1,0
 63a:	bfbd                	j	5b8 <printint+0x1a>

000000000000063c <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 63c:	711d                	addi	sp,sp,-96
 63e:	ec86                	sd	ra,88(sp)
 640:	e8a2                	sd	s0,80(sp)
 642:	e4a6                	sd	s1,72(sp)
 644:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 646:	0005c483          	lbu	s1,0(a1)
 64a:	22048363          	beqz	s1,870 <vprintf+0x234>
 64e:	e0ca                	sd	s2,64(sp)
 650:	fc4e                	sd	s3,56(sp)
 652:	f852                	sd	s4,48(sp)
 654:	f456                	sd	s5,40(sp)
 656:	f05a                	sd	s6,32(sp)
 658:	ec5e                	sd	s7,24(sp)
 65a:	e862                	sd	s8,16(sp)
 65c:	8b2a                	mv	s6,a0
 65e:	8a2e                	mv	s4,a1
 660:	8bb2                	mv	s7,a2
  state = 0;
 662:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 664:	4901                	li	s2,0
 666:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 668:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 66c:	06400c13          	li	s8,100
 670:	a00d                	j	692 <vprintf+0x56>
        putc(fd, c0);
 672:	85a6                	mv	a1,s1
 674:	855a                	mv	a0,s6
 676:	f0bff0ef          	jal	580 <putc>
 67a:	a019                	j	680 <vprintf+0x44>
    } else if (state == '%') {
 67c:	03598363          	beq	s3,s5,6a2 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 680:	0019079b          	addiw	a5,s2,1
 684:	893e                	mv	s2,a5
 686:	873e                	mv	a4,a5
 688:	97d2                	add	a5,a5,s4
 68a:	0007c483          	lbu	s1,0(a5)
 68e:	1c048a63          	beqz	s1,862 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
 692:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 696:	fe0993e3          	bnez	s3,67c <vprintf+0x40>
      if (c0 == '%') {
 69a:	fd579ce3          	bne	a5,s5,672 <vprintf+0x36>
        state = '%';
 69e:	89be                	mv	s3,a5
 6a0:	b7c5                	j	680 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 6a2:	00ea06b3          	add	a3,s4,a4
 6a6:	0016c603          	lbu	a2,1(a3)
      if (c1)
 6aa:	1c060863          	beqz	a2,87a <vprintf+0x23e>
      if (c0 == 'd') {
 6ae:	03878763          	beq	a5,s8,6dc <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 6b2:	f9478693          	addi	a3,a5,-108
 6b6:	0016b693          	seqz	a3,a3
 6ba:	f9c60593          	addi	a1,a2,-100
 6be:	e99d                	bnez	a1,6f4 <vprintf+0xb8>
 6c0:	ca95                	beqz	a3,6f4 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
 6c2:	008b8493          	addi	s1,s7,8
 6c6:	4685                	li	a3,1
 6c8:	4629                	li	a2,10
 6ca:	000bb583          	ld	a1,0(s7)
 6ce:	855a                	mv	a0,s6
 6d0:	ecfff0ef          	jal	59e <printint>
        i += 1;
 6d4:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 6d6:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
 6d8:	4981                	li	s3,0
 6da:	b75d                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 6dc:	008b8493          	addi	s1,s7,8
 6e0:	4685                	li	a3,1
 6e2:	4629                	li	a2,10
 6e4:	000ba583          	lw	a1,0(s7)
 6e8:	855a                	mv	a0,s6
 6ea:	eb5ff0ef          	jal	59e <printint>
 6ee:	8ba6                	mv	s7,s1
      state = 0;
 6f0:	4981                	li	s3,0
 6f2:	b779                	j	680 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
 6f4:	9752                	add	a4,a4,s4
 6f6:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 6fa:	f9460713          	addi	a4,a2,-108
 6fe:	00173713          	seqz	a4,a4
 702:	8f75                	and	a4,a4,a3
 704:	f9c58513          	addi	a0,a1,-100
 708:	18051363          	bnez	a0,88e <vprintf+0x252>
 70c:	18070163          	beqz	a4,88e <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
 710:	008b8493          	addi	s1,s7,8
 714:	4685                	li	a3,1
 716:	4629                	li	a2,10
 718:	000bb583          	ld	a1,0(s7)
 71c:	855a                	mv	a0,s6
 71e:	e81ff0ef          	jal	59e <printint>
        i += 2;
 722:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 724:	8ba6                	mv	s7,s1
      state = 0;
 726:	4981                	li	s3,0
        i += 2;
 728:	bfa1                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 72a:	008b8493          	addi	s1,s7,8
 72e:	4681                	li	a3,0
 730:	4629                	li	a2,10
 732:	000be583          	lwu	a1,0(s7)
 736:	855a                	mv	a0,s6
 738:	e67ff0ef          	jal	59e <printint>
 73c:	8ba6                	mv	s7,s1
      state = 0;
 73e:	4981                	li	s3,0
 740:	b781                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 742:	008b8493          	addi	s1,s7,8
 746:	4681                	li	a3,0
 748:	4629                	li	a2,10
 74a:	000bb583          	ld	a1,0(s7)
 74e:	855a                	mv	a0,s6
 750:	e4fff0ef          	jal	59e <printint>
        i += 1;
 754:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 756:	8ba6                	mv	s7,s1
      state = 0;
 758:	4981                	li	s3,0
 75a:	b71d                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 75c:	008b8493          	addi	s1,s7,8
 760:	4681                	li	a3,0
 762:	4629                	li	a2,10
 764:	000bb583          	ld	a1,0(s7)
 768:	855a                	mv	a0,s6
 76a:	e35ff0ef          	jal	59e <printint>
        i += 2;
 76e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 770:	8ba6                	mv	s7,s1
      state = 0;
 772:	4981                	li	s3,0
        i += 2;
 774:	b731                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 776:	008b8493          	addi	s1,s7,8
 77a:	4681                	li	a3,0
 77c:	4641                	li	a2,16
 77e:	000be583          	lwu	a1,0(s7)
 782:	855a                	mv	a0,s6
 784:	e1bff0ef          	jal	59e <printint>
 788:	8ba6                	mv	s7,s1
      state = 0;
 78a:	4981                	li	s3,0
 78c:	bdd5                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 78e:	008b8493          	addi	s1,s7,8
 792:	4681                	li	a3,0
 794:	4641                	li	a2,16
 796:	000bb583          	ld	a1,0(s7)
 79a:	855a                	mv	a0,s6
 79c:	e03ff0ef          	jal	59e <printint>
        i += 1;
 7a0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 7a2:	8ba6                	mv	s7,s1
      state = 0;
 7a4:	4981                	li	s3,0
 7a6:	bde9                	j	680 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 7a8:	008b8493          	addi	s1,s7,8
 7ac:	4681                	li	a3,0
 7ae:	4641                	li	a2,16
 7b0:	000bb583          	ld	a1,0(s7)
 7b4:	855a                	mv	a0,s6
 7b6:	de9ff0ef          	jal	59e <printint>
        i += 2;
 7ba:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 7bc:	8ba6                	mv	s7,s1
      state = 0;
 7be:	4981                	li	s3,0
        i += 2;
 7c0:	b5c1                	j	680 <vprintf+0x44>
 7c2:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 7c4:	008b8793          	addi	a5,s7,8
 7c8:	8cbe                	mv	s9,a5
 7ca:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 7ce:	03000593          	li	a1,48
 7d2:	855a                	mv	a0,s6
 7d4:	dadff0ef          	jal	580 <putc>
  putc(fd, 'x');
 7d8:	07800593          	li	a1,120
 7dc:	855a                	mv	a0,s6
 7de:	da3ff0ef          	jal	580 <putc>
 7e2:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 7e4:	00000b97          	auipc	s7,0x0
 7e8:	3a4b8b93          	addi	s7,s7,932 # b88 <digits>
 7ec:	03c9d793          	srli	a5,s3,0x3c
 7f0:	97de                	add	a5,a5,s7
 7f2:	0007c583          	lbu	a1,0(a5)
 7f6:	855a                	mv	a0,s6
 7f8:	d89ff0ef          	jal	580 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 7fc:	0992                	slli	s3,s3,0x4
 7fe:	34fd                	addiw	s1,s1,-1
 800:	f4f5                	bnez	s1,7ec <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
 802:	8be6                	mv	s7,s9
      state = 0;
 804:	4981                	li	s3,0
 806:	6ca2                	ld	s9,8(sp)
 808:	bda5                	j	680 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 80a:	008b8493          	addi	s1,s7,8
 80e:	000bc583          	lbu	a1,0(s7)
 812:	855a                	mv	a0,s6
 814:	d6dff0ef          	jal	580 <putc>
 818:	8ba6                	mv	s7,s1
      state = 0;
 81a:	4981                	li	s3,0
 81c:	b595                	j	680 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 81e:	008b8993          	addi	s3,s7,8
 822:	000bb483          	ld	s1,0(s7)
 826:	cc91                	beqz	s1,842 <vprintf+0x206>
        for (; *s; s++)
 828:	0004c583          	lbu	a1,0(s1)
 82c:	c985                	beqz	a1,85c <vprintf+0x220>
          putc(fd, *s);
 82e:	855a                	mv	a0,s6
 830:	d51ff0ef          	jal	580 <putc>
        for (; *s; s++)
 834:	0485                	addi	s1,s1,1
 836:	0004c583          	lbu	a1,0(s1)
 83a:	f9f5                	bnez	a1,82e <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
 83c:	8bce                	mv	s7,s3
      state = 0;
 83e:	4981                	li	s3,0
 840:	b581                	j	680 <vprintf+0x44>
          s = "(null)";
 842:	00000497          	auipc	s1,0x0
 846:	33e48493          	addi	s1,s1,830 # b80 <malloc+0x1a2>
        for (; *s; s++)
 84a:	02800593          	li	a1,40
 84e:	b7c5                	j	82e <vprintf+0x1f2>
        putc(fd, '%');
 850:	85be                	mv	a1,a5
 852:	855a                	mv	a0,s6
 854:	d2dff0ef          	jal	580 <putc>
      state = 0;
 858:	4981                	li	s3,0
 85a:	b51d                	j	680 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 85c:	8bce                	mv	s7,s3
      state = 0;
 85e:	4981                	li	s3,0
 860:	b505                	j	680 <vprintf+0x44>
 862:	6906                	ld	s2,64(sp)
 864:	79e2                	ld	s3,56(sp)
 866:	7a42                	ld	s4,48(sp)
 868:	7aa2                	ld	s5,40(sp)
 86a:	7b02                	ld	s6,32(sp)
 86c:	6be2                	ld	s7,24(sp)
 86e:	6c42                	ld	s8,16(sp)
    }
  }
}
 870:	60e6                	ld	ra,88(sp)
 872:	6446                	ld	s0,80(sp)
 874:	64a6                	ld	s1,72(sp)
 876:	6125                	addi	sp,sp,96
 878:	8082                	ret
      if (c0 == 'd') {
 87a:	06400713          	li	a4,100
 87e:	e4e78fe3          	beq	a5,a4,6dc <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
 882:	f9478693          	addi	a3,a5,-108
 886:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 88a:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 88c:	4701                	li	a4,0
      } else if (c0 == 'u') {
 88e:	07500513          	li	a0,117
 892:	e8a78ce3          	beq	a5,a0,72a <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
 896:	f8b60513          	addi	a0,a2,-117
 89a:	e119                	bnez	a0,8a0 <vprintf+0x264>
 89c:	ea0693e3          	bnez	a3,742 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 8a0:	f8b58513          	addi	a0,a1,-117
 8a4:	e119                	bnez	a0,8aa <vprintf+0x26e>
 8a6:	ea071be3          	bnez	a4,75c <vprintf+0x120>
      } else if (c0 == 'x') {
 8aa:	07800513          	li	a0,120
 8ae:	eca784e3          	beq	a5,a0,776 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
 8b2:	f8860613          	addi	a2,a2,-120
 8b6:	e219                	bnez	a2,8bc <vprintf+0x280>
 8b8:	ec069be3          	bnez	a3,78e <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 8bc:	f8858593          	addi	a1,a1,-120
 8c0:	e199                	bnez	a1,8c6 <vprintf+0x28a>
 8c2:	ee0713e3          	bnez	a4,7a8 <vprintf+0x16c>
      } else if (c0 == 'p') {
 8c6:	07000713          	li	a4,112
 8ca:	eee78ce3          	beq	a5,a4,7c2 <vprintf+0x186>
      } else if (c0 == 'c') {
 8ce:	06300713          	li	a4,99
 8d2:	f2e78ce3          	beq	a5,a4,80a <vprintf+0x1ce>
      } else if (c0 == 's') {
 8d6:	07300713          	li	a4,115
 8da:	f4e782e3          	beq	a5,a4,81e <vprintf+0x1e2>
      } else if (c0 == '%') {
 8de:	02500713          	li	a4,37
 8e2:	f6e787e3          	beq	a5,a4,850 <vprintf+0x214>
        putc(fd, '%');
 8e6:	02500593          	li	a1,37
 8ea:	855a                	mv	a0,s6
 8ec:	c95ff0ef          	jal	580 <putc>
        putc(fd, c0);
 8f0:	85a6                	mv	a1,s1
 8f2:	855a                	mv	a0,s6
 8f4:	c8dff0ef          	jal	580 <putc>
      state = 0;
 8f8:	4981                	li	s3,0
 8fa:	b359                	j	680 <vprintf+0x44>

00000000000008fc <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 8fc:	715d                	addi	sp,sp,-80
 8fe:	ec06                	sd	ra,24(sp)
 900:	e822                	sd	s0,16(sp)
 902:	1000                	addi	s0,sp,32
 904:	e010                	sd	a2,0(s0)
 906:	e414                	sd	a3,8(s0)
 908:	e818                	sd	a4,16(s0)
 90a:	ec1c                	sd	a5,24(s0)
 90c:	03043023          	sd	a6,32(s0)
 910:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 914:	8622                	mv	a2,s0
 916:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 91a:	d23ff0ef          	jal	63c <vprintf>
}
 91e:	60e2                	ld	ra,24(sp)
 920:	6442                	ld	s0,16(sp)
 922:	6161                	addi	sp,sp,80
 924:	8082                	ret

0000000000000926 <printf>:

void
printf(const char *fmt, ...)
{
 926:	711d                	addi	sp,sp,-96
 928:	ec06                	sd	ra,24(sp)
 92a:	e822                	sd	s0,16(sp)
 92c:	1000                	addi	s0,sp,32
 92e:	e40c                	sd	a1,8(s0)
 930:	e810                	sd	a2,16(s0)
 932:	ec14                	sd	a3,24(s0)
 934:	f018                	sd	a4,32(s0)
 936:	f41c                	sd	a5,40(s0)
 938:	03043823          	sd	a6,48(s0)
 93c:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 940:	00840613          	addi	a2,s0,8
 944:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 948:	85aa                	mv	a1,a0
 94a:	4505                	li	a0,1
 94c:	cf1ff0ef          	jal	63c <vprintf>
}
 950:	60e2                	ld	ra,24(sp)
 952:	6442                	ld	s0,16(sp)
 954:	6125                	addi	sp,sp,96
 956:	8082                	ret

0000000000000958 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 958:	1141                	addi	sp,sp,-16
 95a:	e406                	sd	ra,8(sp)
 95c:	e022                	sd	s0,0(sp)
 95e:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 960:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 964:	00001797          	auipc	a5,0x1
 968:	69c7b783          	ld	a5,1692(a5) # 2000 <freep>
 96c:	a039                	j	97a <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 96e:	6398                	ld	a4,0(a5)
 970:	00e7e463          	bltu	a5,a4,978 <free+0x20>
 974:	00e6ea63          	bltu	a3,a4,988 <free+0x30>
{
 978:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 97a:	fed7fae3          	bgeu	a5,a3,96e <free+0x16>
 97e:	6398                	ld	a4,0(a5)
 980:	00e6e463          	bltu	a3,a4,988 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 984:	fee7eae3          	bltu	a5,a4,978 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
 988:	ff852583          	lw	a1,-8(a0)
 98c:	6390                	ld	a2,0(a5)
 98e:	02059813          	slli	a6,a1,0x20
 992:	01c85713          	srli	a4,a6,0x1c
 996:	9736                	add	a4,a4,a3
 998:	02e60563          	beq	a2,a4,9c2 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 99c:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 9a0:	4790                	lw	a2,8(a5)
 9a2:	02061593          	slli	a1,a2,0x20
 9a6:	01c5d713          	srli	a4,a1,0x1c
 9aa:	973e                	add	a4,a4,a5
 9ac:	02e68263          	beq	a3,a4,9d0 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 9b0:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 9b2:	00001717          	auipc	a4,0x1
 9b6:	64f73723          	sd	a5,1614(a4) # 2000 <freep>
}
 9ba:	60a2                	ld	ra,8(sp)
 9bc:	6402                	ld	s0,0(sp)
 9be:	0141                	addi	sp,sp,16
 9c0:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 9c2:	4618                	lw	a4,8(a2)
 9c4:	9f2d                	addw	a4,a4,a1
 9c6:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9ca:	6398                	ld	a4,0(a5)
 9cc:	6310                	ld	a2,0(a4)
 9ce:	b7f9                	j	99c <free+0x44>
    p->s.size += bp->s.size;
 9d0:	ff852703          	lw	a4,-8(a0)
 9d4:	9f31                	addw	a4,a4,a2
 9d6:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 9d8:	ff053683          	ld	a3,-16(a0)
 9dc:	bfd1                	j	9b0 <free+0x58>

00000000000009de <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 9de:	7139                	addi	sp,sp,-64
 9e0:	fc06                	sd	ra,56(sp)
 9e2:	f822                	sd	s0,48(sp)
 9e4:	f04a                	sd	s2,32(sp)
 9e6:	ec4e                	sd	s3,24(sp)
 9e8:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 9ea:	02051993          	slli	s3,a0,0x20
 9ee:	0209d993          	srli	s3,s3,0x20
 9f2:	09bd                	addi	s3,s3,15
 9f4:	0049d993          	srli	s3,s3,0x4
 9f8:	2985                	addiw	s3,s3,1
 9fa:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 9fc:	00001517          	auipc	a0,0x1
 a00:	60453503          	ld	a0,1540(a0) # 2000 <freep>
 a04:	c905                	beqz	a0,a34 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a06:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a08:	4798                	lw	a4,8(a5)
 a0a:	09377663          	bgeu	a4,s3,a96 <malloc+0xb8>
 a0e:	f426                	sd	s1,40(sp)
 a10:	e852                	sd	s4,16(sp)
 a12:	e456                	sd	s5,8(sp)
 a14:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 a16:	8a4e                	mv	s4,s3
 a18:	6705                	lui	a4,0x1
 a1a:	00e9f363          	bgeu	s3,a4,a20 <malloc+0x42>
 a1e:	6a05                	lui	s4,0x1
 a20:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 a24:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 a28:	00001497          	auipc	s1,0x1
 a2c:	5d848493          	addi	s1,s1,1496 # 2000 <freep>
  if (p == SBRK_ERROR)
 a30:	5afd                	li	s5,-1
 a32:	a83d                	j	a70 <malloc+0x92>
 a34:	f426                	sd	s1,40(sp)
 a36:	e852                	sd	s4,16(sp)
 a38:	e456                	sd	s5,8(sp)
 a3a:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 a3c:	00001797          	auipc	a5,0x1
 a40:	5d478793          	addi	a5,a5,1492 # 2010 <base>
 a44:	00001717          	auipc	a4,0x1
 a48:	5af73e23          	sd	a5,1468(a4) # 2000 <freep>
 a4c:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 a4e:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 a52:	b7d1                	j	a16 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 a54:	6398                	ld	a4,0(a5)
 a56:	e118                	sd	a4,0(a0)
 a58:	a899                	j	aae <malloc+0xd0>
  hp->s.size = nu;
 a5a:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 a5e:	0541                	addi	a0,a0,16
 a60:	ef9ff0ef          	jal	958 <free>
  return freep;
 a64:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 a66:	c125                	beqz	a0,ac6 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 a68:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 a6a:	4798                	lw	a4,8(a5)
 a6c:	03277163          	bgeu	a4,s2,a8e <malloc+0xb0>
    if (p == freep)
 a70:	6098                	ld	a4,0(s1)
 a72:	853e                	mv	a0,a5
 a74:	fef71ae3          	bne	a4,a5,a68 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 a78:	8552                	mv	a0,s4
 a7a:	a2bff0ef          	jal	4a4 <sbrk>
  if (p == SBRK_ERROR)
 a7e:	fd551ee3          	bne	a0,s5,a5a <malloc+0x7c>
        return 0;
 a82:	4501                	li	a0,0
 a84:	74a2                	ld	s1,40(sp)
 a86:	6a42                	ld	s4,16(sp)
 a88:	6aa2                	ld	s5,8(sp)
 a8a:	6b02                	ld	s6,0(sp)
 a8c:	a03d                	j	aba <malloc+0xdc>
 a8e:	74a2                	ld	s1,40(sp)
 a90:	6a42                	ld	s4,16(sp)
 a92:	6aa2                	ld	s5,8(sp)
 a94:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 a96:	fae90fe3          	beq	s2,a4,a54 <malloc+0x76>
        p->s.size -= nunits;
 a9a:	4137073b          	subw	a4,a4,s3
 a9e:	c798                	sw	a4,8(a5)
        p += p->s.size;
 aa0:	02071693          	slli	a3,a4,0x20
 aa4:	01c6d713          	srli	a4,a3,0x1c
 aa8:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 aaa:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 aae:	00001717          	auipc	a4,0x1
 ab2:	54a73923          	sd	a0,1362(a4) # 2000 <freep>
      return (void *)(p + 1);
 ab6:	01078513          	addi	a0,a5,16
  }
}
 aba:	70e2                	ld	ra,56(sp)
 abc:	7442                	ld	s0,48(sp)
 abe:	7902                	ld	s2,32(sp)
 ac0:	69e2                	ld	s3,24(sp)
 ac2:	6121                	addi	sp,sp,64
 ac4:	8082                	ret
 ac6:	74a2                	ld	s1,40(sp)
 ac8:	6a42                	ld	s4,16(sp)
 aca:	6aa2                	ld	s5,8(sp)
 acc:	6b02                	ld	s6,0(sp)
 ace:	b7f5                	j	aba <malloc+0xdc>
