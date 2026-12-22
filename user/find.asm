
user/_find:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <fmtname>:

//returns last component of a path
//main structure from ls.c file
char *
fmtname(char *path)
{
   0:	1101                	addi	sp,sp,-32
   2:	ec06                	sd	ra,24(sp)
   4:	e822                	sd	s0,16(sp)
   6:	e426                	sd	s1,8(sp)
   8:	1000                	addi	s0,sp,32
   a:	84aa                	mv	s1,a0
  static char buf[DIRSIZ + 1];
  char *p; //pointer used to move backwards through path

   // Find first character after last slash.
  for (p = path + strlen(path); p >= path && *p != '/'; p--)
   c:	2ea000ef          	jal	2f6 <strlen>
  10:	02051793          	slli	a5,a0,0x20
  14:	9381                	srli	a5,a5,0x20
  16:	97a6                	add	a5,a5,s1
  18:	02f00693          	li	a3,47
  1c:	0097e963          	bltu	a5,s1,2e <fmtname+0x2e>
  20:	0007c703          	lbu	a4,0(a5)
  24:	00d70563          	beq	a4,a3,2e <fmtname+0x2e>
  28:	17fd                	addi	a5,a5,-1
  2a:	fe97fbe3          	bgeu	a5,s1,20 <fmtname+0x20>
    ;
  p++;
  2e:	00178493          	addi	s1,a5,1

   // Return blank-padded name.
  if (strlen(p) >= DIRSIZ){
  32:	8526                	mv	a0,s1
  34:	2c2000ef          	jal	2f6 <strlen>
  38:	47b5                	li	a5,13
  3a:	00a7f863          	bgeu	a5,a0,4a <fmtname+0x4a>
  }
  memmove(buf, p, strlen(p));
  memset(buf + strlen(p), ' ', DIRSIZ - strlen(p));
  buf[sizeof(buf) - 1] = '\0';
  return buf;
}
  3e:	8526                	mv	a0,s1
  40:	60e2                	ld	ra,24(sp)
  42:	6442                	ld	s0,16(sp)
  44:	64a2                	ld	s1,8(sp)
  46:	6105                	addi	sp,sp,32
  48:	8082                	ret
  4a:	e04a                	sd	s2,0(sp)
  memmove(buf, p, strlen(p));
  4c:	8526                	mv	a0,s1
  4e:	2a8000ef          	jal	2f6 <strlen>
  52:	862a                	mv	a2,a0
  54:	85a6                	mv	a1,s1
  56:	00001517          	auipc	a0,0x1
  5a:	fba50513          	addi	a0,a0,-70 # 1010 <buf.0>
  5e:	414000ef          	jal	472 <memmove>
  memset(buf + strlen(p), ' ', DIRSIZ - strlen(p));
  62:	8526                	mv	a0,s1
  64:	292000ef          	jal	2f6 <strlen>
  68:	892a                	mv	s2,a0
  6a:	8526                	mv	a0,s1
  6c:	28a000ef          	jal	2f6 <strlen>
  70:	02091793          	slli	a5,s2,0x20
  74:	9381                	srli	a5,a5,0x20
  76:	4639                	li	a2,14
  78:	9e09                	subw	a2,a2,a0
  7a:	02000593          	li	a1,32
  7e:	00001717          	auipc	a4,0x1
  82:	f9270713          	addi	a4,a4,-110 # 1010 <buf.0>
  86:	84ba                	mv	s1,a4
  88:	00f70533          	add	a0,a4,a5
  8c:	296000ef          	jal	322 <memset>
  buf[sizeof(buf) - 1] = '\0';
  90:	00048723          	sb	zero,14(s1)
  return buf;
  94:	6902                	ld	s2,0(sp)
  96:	b765                	j	3e <fmtname+0x3e>

0000000000000098 <find>:

void
find(char *path, char *name)
{
  98:	da010113          	addi	sp,sp,-608
  9c:	24113c23          	sd	ra,600(sp)
  a0:	24813823          	sd	s0,592(sp)
  a4:	25213023          	sd	s2,576(sp)
  a8:	23313c23          	sd	s3,568(sp)
  ac:	1480                	addi	s0,sp,608
  ae:	89aa                	mv	s3,a0
  b0:	892e                	mv	s2,a1
    //p - pointer into buf marking where entry's name gets written
  int fd; //file descriptor for currently open path (file or directory)
  struct dirent de; //a directory entry read from a directory (inode num + name)
  struct stat st; //file status info (type, inode num, size) for currently open path

  if ((fd = open(path, O_RDONLY)) < 0) { //catches if directory from main doesn't exist or if subdirectory can't be opened
  b2:	4581                	li	a1,0
  b4:	4d8000ef          	jal	58c <open>
  b8:	06054563          	bltz	a0,122 <find+0x8a>
  bc:	24913423          	sd	s1,584(sp)
  c0:	84aa                	mv	s1,a0
    fprintf(2, "find: %s: No such file or directory\n", path);
    return; //give up on this path, continue with program
  }

  if (fstat(fd, &st) < 0) { //directory is opened, but can't get its metadata
  c2:	da840593          	addi	a1,s0,-600
  c6:	4de000ef          	jal	5a4 <fstat>
  ca:	06054563          	bltz	a0,134 <find+0x9c>
  }

//stat - identifies file by its string pathname
//fstat - identifies file by its opened file descriptor

  switch (st.type) { //different actions based on if path is a file or directory
  ce:	db041783          	lh	a5,-592(s0)
  d2:	4705                	li	a4,1
  d4:	06e78e63          	beq	a5,a4,150 <find+0xb8>
  d8:	37f9                	addiw	a5,a5,-2
  da:	17c2                	slli	a5,a5,0x30
  dc:	93c1                	srli	a5,a5,0x30
  de:	02f76263          	bltu	a4,a5,102 <find+0x6a>
  case T_DEVICE: //devices treated as files
  case T_FILE:
    if (name == 0 || strcmp(fmtname(path), name) == 0) //no name entered, or file matches name
  e2:	00090963          	beqz	s2,f4 <find+0x5c>
  e6:	854e                	mv	a0,s3
  e8:	f19ff0ef          	jal	0 <fmtname>
  ec:	85ca                	mv	a1,s2
  ee:	1d8000ef          	jal	2c6 <strcmp>
  f2:	e901                	bnez	a0,102 <find+0x6a>
	printf("%s\n", path); //print full path
  f4:	85ce                	mv	a1,s3
  f6:	00001517          	auipc	a0,0x1
  fa:	aba50513          	addi	a0,a0,-1350 # bb0 <malloc+0x132>
  fe:	0c5000ef          	jal	9c2 <printf>
        }
      }
    }
    break;  //exit out of T_DIR case, leave switch
 }
 close(fd); //close file descriptor
 102:	8526                	mv	a0,s1
 104:	470000ef          	jal	574 <close>
 108:	24813483          	ld	s1,584(sp)
}
 10c:	25813083          	ld	ra,600(sp)
 110:	25013403          	ld	s0,592(sp)
 114:	24013903          	ld	s2,576(sp)
 118:	23813983          	ld	s3,568(sp)
 11c:	26010113          	addi	sp,sp,608
 120:	8082                	ret
    fprintf(2, "find: %s: No such file or directory\n", path);
 122:	864e                	mv	a2,s3
 124:	00001597          	auipc	a1,0x1
 128:	a4c58593          	addi	a1,a1,-1460 # b70 <malloc+0xf2>
 12c:	4509                	li	a0,2
 12e:	06b000ef          	jal	998 <fprintf>
    return; //give up on this path, continue with program
 132:	bfe9                	j	10c <find+0x74>
    fprintf(2, "find: cannot stat %s\n", path);
 134:	864e                	mv	a2,s3
 136:	00001597          	auipc	a1,0x1
 13a:	a6258593          	addi	a1,a1,-1438 # b98 <malloc+0x11a>
 13e:	4509                	li	a0,2
 140:	059000ef          	jal	998 <fprintf>
    close(fd); //close file descriptor
 144:	8526                	mv	a0,s1
 146:	42e000ef          	jal	574 <close>
    return;
 14a:	24813483          	ld	s1,584(sp)
 14e:	bf7d                	j	10c <find+0x74>
    if (strlen(path) + 1 + DIRSIZ + 1 > sizeof buf) {
 150:	854e                	mv	a0,s3
 152:	1a4000ef          	jal	2f6 <strlen>
 156:	2541                	addiw	a0,a0,16
 158:	20000793          	li	a5,512
 15c:	00a7f963          	bgeu	a5,a0,16e <find+0xd6>
      printf("find: path too long\n");
 160:	00001517          	auipc	a0,0x1
 164:	a5850513          	addi	a0,a0,-1448 # bb8 <malloc+0x13a>
 168:	05b000ef          	jal	9c2 <printf>
      break;
 16c:	bf59                	j	102 <find+0x6a>
 16e:	23413823          	sd	s4,560(sp)
    strcpy(buf, path); //copy directory path into buf
 172:	85ce                	mv	a1,s3
 174:	dd040513          	addi	a0,s0,-560
 178:	12e000ef          	jal	2a6 <strcpy>
    p = buf + strlen(buf); //p points past the end of path
 17c:	dd040513          	addi	a0,s0,-560
 180:	176000ef          	jal	2f6 <strlen>
 184:	1502                	slli	a0,a0,0x20
 186:	9101                	srli	a0,a0,0x20
 188:	dd040793          	addi	a5,s0,-560
 18c:	00a78733          	add	a4,a5,a0
 190:	89ba                	mv	s3,a4
    *p++ = '/'; //append '/' to end of path and p points right after the '/'
 192:	00170793          	addi	a5,a4,1
 196:	8a3e                	mv	s4,a5
 198:	02f00793          	li	a5,47
 19c:	00f70023          	sb	a5,0(a4)
    while (read(fd, &de, sizeof(de)) == sizeof(de)) { //read each directory entry in the directory 
 1a0:	4641                	li	a2,16
 1a2:	dc040593          	addi	a1,s0,-576
 1a6:	8526                	mv	a0,s1
 1a8:	3bc000ef          	jal	564 <read>
 1ac:	47c1                	li	a5,16
 1ae:	08f51c63          	bne	a0,a5,246 <find+0x1ae>
      if (de.inum == 0) //means entry slot is empty
 1b2:	dc045783          	lhu	a5,-576(s0)
 1b6:	d7ed                	beqz	a5,1a0 <find+0x108>
      if (strcmp(de.name, ".") == 0 || strcmp(de.name, "..") == 0) //skip '.' and '..' --> infinite loop
 1b8:	00001597          	auipc	a1,0x1
 1bc:	a1858593          	addi	a1,a1,-1512 # bd0 <malloc+0x152>
 1c0:	dc240513          	addi	a0,s0,-574
 1c4:	102000ef          	jal	2c6 <strcmp>
 1c8:	dd61                	beqz	a0,1a0 <find+0x108>
 1ca:	00001597          	auipc	a1,0x1
 1ce:	a0e58593          	addi	a1,a1,-1522 # bd8 <malloc+0x15a>
 1d2:	dc240513          	addi	a0,s0,-574
 1d6:	0f0000ef          	jal	2c6 <strcmp>
 1da:	d179                	beqz	a0,1a0 <find+0x108>
      memmove(p, de.name, DIRSIZ); //copies raw bytes from de.name (ignores if de.name is null-terminated) into buf - copies entry name into buf
 1dc:	4639                	li	a2,14
 1de:	dc240593          	addi	a1,s0,-574
 1e2:	8552                	mv	a0,s4
 1e4:	28e000ef          	jal	472 <memmove>
      p[DIRSIZ] = 0; //null-terminates string after DIRSIZ bytes
 1e8:	000987a3          	sb	zero,15(s3)
      if (stat(buf, &st) < 0) { //looks up file's metadata and stores in st, if fails - print error and read next iter
 1ec:	da840593          	addi	a1,s0,-600
 1f0:	dd040513          	addi	a0,s0,-560
 1f4:	1f6000ef          	jal	3ea <stat>
 1f8:	02054863          	bltz	a0,228 <find+0x190>
      if (st.type == T_DIR) { //entry is a subdirectory - recurse into it
 1fc:	db041703          	lh	a4,-592(s0)
 200:	4785                	li	a5,1
 202:	02f70c63          	beq	a4,a5,23a <find+0x1a2>
        if (name == 0 || strcmp(de.name, name) == 0) { //no target name, or entry's name equals target name
 206:	00090863          	beqz	s2,216 <find+0x17e>
 20a:	85ca                	mv	a1,s2
 20c:	dc240513          	addi	a0,s0,-574
 210:	0b6000ef          	jal	2c6 <strcmp>
 214:	f551                	bnez	a0,1a0 <find+0x108>
          printf("%s\n", buf);
 216:	dd040593          	addi	a1,s0,-560
 21a:	00001517          	auipc	a0,0x1
 21e:	99650513          	addi	a0,a0,-1642 # bb0 <malloc+0x132>
 222:	7a0000ef          	jal	9c2 <printf>
 226:	bfad                	j	1a0 <find+0x108>
        printf("find: cannot stat %s\n", buf);
 228:	dd040593          	addi	a1,s0,-560
 22c:	00001517          	auipc	a0,0x1
 230:	96c50513          	addi	a0,a0,-1684 # b98 <malloc+0x11a>
 234:	78e000ef          	jal	9c2 <printf>
        continue;
 238:	b7a5                	j	1a0 <find+0x108>
        find(buf, name); //buf has full path of subdirect
 23a:	85ca                	mv	a1,s2
 23c:	dd040513          	addi	a0,s0,-560
 240:	e59ff0ef          	jal	98 <find>
 244:	bfb1                	j	1a0 <find+0x108>
 246:	23013a03          	ld	s4,560(sp)
 24a:	bd65                	j	102 <find+0x6a>

000000000000024c <main>:
{
 24c:	1141                	addi	sp,sp,-16
 24e:	e406                	sd	ra,8(sp)
 250:	e022                	sd	s0,0(sp)
 252:	0800                	addi	s0,sp,16
  if (argc < 2) { //if argc = 1, only program name passed no additional arguments exist
 254:	4705                	li	a4,1
 256:	00a75c63          	bge	a4,a0,26e <main+0x22>
 25a:	87ae                	mv	a5,a1
  if (argc == 2) { //only path passed
 25c:	4709                	li	a4,2
 25e:	02e50263          	beq	a0,a4,282 <main+0x36>
  if (argc == 3) { //path and filename passed
 262:	470d                	li	a4,3
 264:	02e50463          	beq	a0,a4,28c <main+0x40>
  exit(0);
 268:	4501                	li	a0,0
 26a:	2e2000ef          	jal	54c <exit>
     fprintf(2, "Usage: find path [name]\n"); //standard error output stream, message goes to stderr
 26e:	00001597          	auipc	a1,0x1
 272:	97258593          	addi	a1,a1,-1678 # be0 <malloc+0x162>
 276:	4509                	li	a0,2
 278:	720000ef          	jal	998 <fprintf>
     exit(1); //exit with failure status
 27c:	4505                	li	a0,1
 27e:	2ce000ef          	jal	54c <exit>
     find(argv[1], 0); //no name given, print all files
 282:	4581                	li	a1,0
 284:	6788                	ld	a0,8(a5)
 286:	e13ff0ef          	jal	98 <find>
  if (argc == 3) { //path and filename passed
 28a:	bff9                	j	268 <main+0x1c>
     find(argv[1], argv[2]); //begin search at argv[1], match file name argv[2]
 28c:	698c                	ld	a1,16(a1)
 28e:	6788                	ld	a0,8(a5)
 290:	e09ff0ef          	jal	98 <find>
 294:	bfd1                	j	268 <main+0x1c>

0000000000000296 <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
 296:	1141                	addi	sp,sp,-16
 298:	e406                	sd	ra,8(sp)
 29a:	e022                	sd	s0,0(sp)
 29c:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
 29e:	fafff0ef          	jal	24c <main>
  exit(r);
 2a2:	2aa000ef          	jal	54c <exit>

00000000000002a6 <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
 2a6:	1141                	addi	sp,sp,-16
 2a8:	e406                	sd	ra,8(sp)
 2aa:	e022                	sd	s0,0(sp)
 2ac:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
 2ae:	87aa                	mv	a5,a0
 2b0:	0585                	addi	a1,a1,1
 2b2:	0785                	addi	a5,a5,1
 2b4:	fff5c703          	lbu	a4,-1(a1)
 2b8:	fee78fa3          	sb	a4,-1(a5)
 2bc:	fb75                	bnez	a4,2b0 <strcpy+0xa>
    ;
  return os;
}
 2be:	60a2                	ld	ra,8(sp)
 2c0:	6402                	ld	s0,0(sp)
 2c2:	0141                	addi	sp,sp,16
 2c4:	8082                	ret

00000000000002c6 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 2c6:	1141                	addi	sp,sp,-16
 2c8:	e406                	sd	ra,8(sp)
 2ca:	e022                	sd	s0,0(sp)
 2cc:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
 2ce:	00054783          	lbu	a5,0(a0)
 2d2:	cb91                	beqz	a5,2e6 <strcmp+0x20>
 2d4:	0005c703          	lbu	a4,0(a1)
 2d8:	00f71763          	bne	a4,a5,2e6 <strcmp+0x20>
    p++, q++;
 2dc:	0505                	addi	a0,a0,1
 2de:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
 2e0:	00054783          	lbu	a5,0(a0)
 2e4:	fbe5                	bnez	a5,2d4 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
 2e6:	0005c503          	lbu	a0,0(a1)
}
 2ea:	40a7853b          	subw	a0,a5,a0
 2ee:	60a2                	ld	ra,8(sp)
 2f0:	6402                	ld	s0,0(sp)
 2f2:	0141                	addi	sp,sp,16
 2f4:	8082                	ret

00000000000002f6 <strlen>:

uint
strlen(const char *s)
{
 2f6:	1141                	addi	sp,sp,-16
 2f8:	e406                	sd	ra,8(sp)
 2fa:	e022                	sd	s0,0(sp)
 2fc:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
 2fe:	00054783          	lbu	a5,0(a0)
 302:	cf91                	beqz	a5,31e <strlen+0x28>
 304:	00150793          	addi	a5,a0,1
 308:	86be                	mv	a3,a5
 30a:	0785                	addi	a5,a5,1
 30c:	fff7c703          	lbu	a4,-1(a5)
 310:	ff65                	bnez	a4,308 <strlen+0x12>
 312:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
 316:	60a2                	ld	ra,8(sp)
 318:	6402                	ld	s0,0(sp)
 31a:	0141                	addi	sp,sp,16
 31c:	8082                	ret
  for (n = 0; s[n]; n++)
 31e:	4501                	li	a0,0
 320:	bfdd                	j	316 <strlen+0x20>

0000000000000322 <memset>:

void *
memset(void *dst, int c, uint n)
{
 322:	1141                	addi	sp,sp,-16
 324:	e406                	sd	ra,8(sp)
 326:	e022                	sd	s0,0(sp)
 328:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
 32a:	ca19                	beqz	a2,340 <memset+0x1e>
 32c:	87aa                	mv	a5,a0
 32e:	1602                	slli	a2,a2,0x20
 330:	9201                	srli	a2,a2,0x20
 332:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
 336:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
 33a:	0785                	addi	a5,a5,1
 33c:	fee79de3          	bne	a5,a4,336 <memset+0x14>
  }
  return dst;
}
 340:	60a2                	ld	ra,8(sp)
 342:	6402                	ld	s0,0(sp)
 344:	0141                	addi	sp,sp,16
 346:	8082                	ret

0000000000000348 <strchr>:

char *
strchr(const char *s, char c)
{
 348:	1141                	addi	sp,sp,-16
 34a:	e406                	sd	ra,8(sp)
 34c:	e022                	sd	s0,0(sp)
 34e:	0800                	addi	s0,sp,16
  for (; *s; s++)
 350:	00054783          	lbu	a5,0(a0)
 354:	c799                	beqz	a5,362 <strchr+0x1a>
    if (*s == c)
 356:	00f58763          	beq	a1,a5,364 <strchr+0x1c>
  for (; *s; s++)
 35a:	0505                	addi	a0,a0,1
 35c:	00054783          	lbu	a5,0(a0)
 360:	fbfd                	bnez	a5,356 <strchr+0xe>
      return (char *)s;
  return 0;
 362:	4501                	li	a0,0
}
 364:	60a2                	ld	ra,8(sp)
 366:	6402                	ld	s0,0(sp)
 368:	0141                	addi	sp,sp,16
 36a:	8082                	ret

000000000000036c <gets>:

char *
gets(char *buf, int max)
{
 36c:	711d                	addi	sp,sp,-96
 36e:	ec86                	sd	ra,88(sp)
 370:	e8a2                	sd	s0,80(sp)
 372:	e4a6                	sd	s1,72(sp)
 374:	e0ca                	sd	s2,64(sp)
 376:	fc4e                	sd	s3,56(sp)
 378:	f852                	sd	s4,48(sp)
 37a:	f456                	sd	s5,40(sp)
 37c:	f05a                	sd	s6,32(sp)
 37e:	ec5e                	sd	s7,24(sp)
 380:	e862                	sd	s8,16(sp)
 382:	1080                	addi	s0,sp,96
 384:	8baa                	mv	s7,a0
 386:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
 388:	892a                	mv	s2,a0
 38a:	4481                	li	s1,0
    cc = read(0, &c, 1);
 38c:	faf40b13          	addi	s6,s0,-81
 390:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
 392:	8c26                	mv	s8,s1
 394:	0014899b          	addiw	s3,s1,1
 398:	84ce                	mv	s1,s3
 39a:	0349d863          	bge	s3,s4,3ca <gets+0x5e>
    cc = read(0, &c, 1);
 39e:	8656                	mv	a2,s5
 3a0:	85da                	mv	a1,s6
 3a2:	4501                	li	a0,0
 3a4:	1c0000ef          	jal	564 <read>
    if (cc < 1)
 3a8:	02a05163          	blez	a0,3ca <gets+0x5e>
      break;
    buf[i++] = c;
 3ac:	faf44783          	lbu	a5,-81(s0)
 3b0:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
 3b4:	0905                	addi	s2,s2,1
 3b6:	ff678713          	addi	a4,a5,-10
 3ba:	00173713          	seqz	a4,a4
 3be:	17cd                	addi	a5,a5,-13
 3c0:	0017b793          	seqz	a5,a5
 3c4:	8fd9                	or	a5,a5,a4
 3c6:	d7f1                	beqz	a5,392 <gets+0x26>
    buf[i++] = c;
 3c8:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
 3ca:	9c5e                	add	s8,s8,s7
 3cc:	000c0023          	sb	zero,0(s8)
  return buf;
}
 3d0:	855e                	mv	a0,s7
 3d2:	60e6                	ld	ra,88(sp)
 3d4:	6446                	ld	s0,80(sp)
 3d6:	64a6                	ld	s1,72(sp)
 3d8:	6906                	ld	s2,64(sp)
 3da:	79e2                	ld	s3,56(sp)
 3dc:	7a42                	ld	s4,48(sp)
 3de:	7aa2                	ld	s5,40(sp)
 3e0:	7b02                	ld	s6,32(sp)
 3e2:	6be2                	ld	s7,24(sp)
 3e4:	6c42                	ld	s8,16(sp)
 3e6:	6125                	addi	sp,sp,96
 3e8:	8082                	ret

00000000000003ea <stat>:

int
stat(const char *n, struct stat *st)
{
 3ea:	1101                	addi	sp,sp,-32
 3ec:	ec06                	sd	ra,24(sp)
 3ee:	e822                	sd	s0,16(sp)
 3f0:	e04a                	sd	s2,0(sp)
 3f2:	1000                	addi	s0,sp,32
 3f4:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 3f6:	4581                	li	a1,0
 3f8:	194000ef          	jal	58c <open>
  if (fd < 0)
 3fc:	02054263          	bltz	a0,420 <stat+0x36>
 400:	e426                	sd	s1,8(sp)
 402:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 404:	85ca                	mv	a1,s2
 406:	19e000ef          	jal	5a4 <fstat>
 40a:	892a                	mv	s2,a0
  close(fd);
 40c:	8526                	mv	a0,s1
 40e:	166000ef          	jal	574 <close>
  return r;
 412:	64a2                	ld	s1,8(sp)
}
 414:	854a                	mv	a0,s2
 416:	60e2                	ld	ra,24(sp)
 418:	6442                	ld	s0,16(sp)
 41a:	6902                	ld	s2,0(sp)
 41c:	6105                	addi	sp,sp,32
 41e:	8082                	ret
    return -1;
 420:	57fd                	li	a5,-1
 422:	893e                	mv	s2,a5
 424:	bfc5                	j	414 <stat+0x2a>

0000000000000426 <atoi>:

int
atoi(const char *s)
{
 426:	1141                	addi	sp,sp,-16
 428:	e406                	sd	ra,8(sp)
 42a:	e022                	sd	s0,0(sp)
 42c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
 42e:	00054683          	lbu	a3,0(a0)
 432:	fd06879b          	addiw	a5,a3,-48
 436:	0ff7f793          	zext.b	a5,a5
 43a:	4625                	li	a2,9
 43c:	02f66963          	bltu	a2,a5,46e <atoi+0x48>
 440:	872a                	mv	a4,a0
  n = 0;
 442:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
 444:	0705                	addi	a4,a4,1
 446:	0025179b          	slliw	a5,a0,0x2
 44a:	9fa9                	addw	a5,a5,a0
 44c:	0017979b          	slliw	a5,a5,0x1
 450:	9fb5                	addw	a5,a5,a3
 452:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
 456:	00074683          	lbu	a3,0(a4)
 45a:	fd06879b          	addiw	a5,a3,-48
 45e:	0ff7f793          	zext.b	a5,a5
 462:	fef671e3          	bgeu	a2,a5,444 <atoi+0x1e>
  return n;
}
 466:	60a2                	ld	ra,8(sp)
 468:	6402                	ld	s0,0(sp)
 46a:	0141                	addi	sp,sp,16
 46c:	8082                	ret
  n = 0;
 46e:	4501                	li	a0,0
 470:	bfdd                	j	466 <atoi+0x40>

0000000000000472 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
 472:	1141                	addi	sp,sp,-16
 474:	e406                	sd	ra,8(sp)
 476:	e022                	sd	s0,0(sp)
 478:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 47a:	02b57563          	bgeu	a0,a1,4a4 <memmove+0x32>
    while (n-- > 0)
 47e:	00c05f63          	blez	a2,49c <memmove+0x2a>
 482:	1602                	slli	a2,a2,0x20
 484:	9201                	srli	a2,a2,0x20
 486:	00c507b3          	add	a5,a0,a2
  dst = vdst;
 48a:	872a                	mv	a4,a0
      *dst++ = *src++;
 48c:	0585                	addi	a1,a1,1
 48e:	0705                	addi	a4,a4,1
 490:	fff5c683          	lbu	a3,-1(a1)
 494:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
 498:	fee79ae3          	bne	a5,a4,48c <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 49c:	60a2                	ld	ra,8(sp)
 49e:	6402                	ld	s0,0(sp)
 4a0:	0141                	addi	sp,sp,16
 4a2:	8082                	ret
    while (n-- > 0)
 4a4:	fec05ce3          	blez	a2,49c <memmove+0x2a>
    dst += n;
 4a8:	00c50733          	add	a4,a0,a2
    src += n;
 4ac:	95b2                	add	a1,a1,a2
 4ae:	fff6079b          	addiw	a5,a2,-1
 4b2:	1782                	slli	a5,a5,0x20
 4b4:	9381                	srli	a5,a5,0x20
 4b6:	fff7c793          	not	a5,a5
 4ba:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 4bc:	15fd                	addi	a1,a1,-1
 4be:	177d                	addi	a4,a4,-1
 4c0:	0005c683          	lbu	a3,0(a1)
 4c4:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
 4c8:	fef71ae3          	bne	a4,a5,4bc <memmove+0x4a>
 4cc:	bfc1                	j	49c <memmove+0x2a>

00000000000004ce <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 4ce:	1141                	addi	sp,sp,-16
 4d0:	e406                	sd	ra,8(sp)
 4d2:	e022                	sd	s0,0(sp)
 4d4:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 4d6:	ce19                	beqz	a2,4f4 <memcmp+0x26>
 4d8:	1602                	slli	a2,a2,0x20
 4da:	9201                	srli	a2,a2,0x20
 4dc:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
 4e0:	00054783          	lbu	a5,0(a0)
 4e4:	0005c703          	lbu	a4,0(a1)
 4e8:	00e79b63          	bne	a5,a4,4fe <memcmp+0x30>
      return *p1 - *p2;
    }
    p1++;
 4ec:	0505                	addi	a0,a0,1
    p2++;
 4ee:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 4f0:	fed518e3          	bne	a0,a3,4e0 <memcmp+0x12>
  }
  return 0;
 4f4:	4501                	li	a0,0
}
 4f6:	60a2                	ld	ra,8(sp)
 4f8:	6402                	ld	s0,0(sp)
 4fa:	0141                	addi	sp,sp,16
 4fc:	8082                	ret
      return *p1 - *p2;
 4fe:	40e7853b          	subw	a0,a5,a4
 502:	bfd5                	j	4f6 <memcmp+0x28>

0000000000000504 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 504:	1141                	addi	sp,sp,-16
 506:	e406                	sd	ra,8(sp)
 508:	e022                	sd	s0,0(sp)
 50a:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 50c:	f67ff0ef          	jal	472 <memmove>
}
 510:	60a2                	ld	ra,8(sp)
 512:	6402                	ld	s0,0(sp)
 514:	0141                	addi	sp,sp,16
 516:	8082                	ret

0000000000000518 <sbrk>:

char *
sbrk(int n)
{
 518:	1141                	addi	sp,sp,-16
 51a:	e406                	sd	ra,8(sp)
 51c:	e022                	sd	s0,0(sp)
 51e:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
 520:	4585                	li	a1,1
 522:	0b2000ef          	jal	5d4 <sys_sbrk>
}
 526:	60a2                	ld	ra,8(sp)
 528:	6402                	ld	s0,0(sp)
 52a:	0141                	addi	sp,sp,16
 52c:	8082                	ret

000000000000052e <sbrklazy>:

char *
sbrklazy(int n)
{
 52e:	1141                	addi	sp,sp,-16
 530:	e406                	sd	ra,8(sp)
 532:	e022                	sd	s0,0(sp)
 534:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
 536:	4589                	li	a1,2
 538:	09c000ef          	jal	5d4 <sys_sbrk>
}
 53c:	60a2                	ld	ra,8(sp)
 53e:	6402                	ld	s0,0(sp)
 540:	0141                	addi	sp,sp,16
 542:	8082                	ret

0000000000000544 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 544:	4885                	li	a7,1
 ecall
 546:	00000073          	ecall
 ret
 54a:	8082                	ret

000000000000054c <exit>:
.global exit
exit:
 li a7, SYS_exit
 54c:	4889                	li	a7,2
 ecall
 54e:	00000073          	ecall
 ret
 552:	8082                	ret

0000000000000554 <wait>:
.global wait
wait:
 li a7, SYS_wait
 554:	488d                	li	a7,3
 ecall
 556:	00000073          	ecall
 ret
 55a:	8082                	ret

000000000000055c <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 55c:	4891                	li	a7,4
 ecall
 55e:	00000073          	ecall
 ret
 562:	8082                	ret

0000000000000564 <read>:
.global read
read:
 li a7, SYS_read
 564:	4895                	li	a7,5
 ecall
 566:	00000073          	ecall
 ret
 56a:	8082                	ret

000000000000056c <write>:
.global write
write:
 li a7, SYS_write
 56c:	48c1                	li	a7,16
 ecall
 56e:	00000073          	ecall
 ret
 572:	8082                	ret

0000000000000574 <close>:
.global close
close:
 li a7, SYS_close
 574:	48d5                	li	a7,21
 ecall
 576:	00000073          	ecall
 ret
 57a:	8082                	ret

000000000000057c <kill>:
.global kill
kill:
 li a7, SYS_kill
 57c:	4899                	li	a7,6
 ecall
 57e:	00000073          	ecall
 ret
 582:	8082                	ret

0000000000000584 <exec>:
.global exec
exec:
 li a7, SYS_exec
 584:	489d                	li	a7,7
 ecall
 586:	00000073          	ecall
 ret
 58a:	8082                	ret

000000000000058c <open>:
.global open
open:
 li a7, SYS_open
 58c:	48bd                	li	a7,15
 ecall
 58e:	00000073          	ecall
 ret
 592:	8082                	ret

0000000000000594 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 594:	48c5                	li	a7,17
 ecall
 596:	00000073          	ecall
 ret
 59a:	8082                	ret

000000000000059c <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 59c:	48c9                	li	a7,18
 ecall
 59e:	00000073          	ecall
 ret
 5a2:	8082                	ret

00000000000005a4 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 5a4:	48a1                	li	a7,8
 ecall
 5a6:	00000073          	ecall
 ret
 5aa:	8082                	ret

00000000000005ac <link>:
.global link
link:
 li a7, SYS_link
 5ac:	48cd                	li	a7,19
 ecall
 5ae:	00000073          	ecall
 ret
 5b2:	8082                	ret

00000000000005b4 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 5b4:	48d1                	li	a7,20
 ecall
 5b6:	00000073          	ecall
 ret
 5ba:	8082                	ret

00000000000005bc <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 5bc:	48a5                	li	a7,9
 ecall
 5be:	00000073          	ecall
 ret
 5c2:	8082                	ret

00000000000005c4 <dup>:
.global dup
dup:
 li a7, SYS_dup
 5c4:	48a9                	li	a7,10
 ecall
 5c6:	00000073          	ecall
 ret
 5ca:	8082                	ret

00000000000005cc <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 5cc:	48ad                	li	a7,11
 ecall
 5ce:	00000073          	ecall
 ret
 5d2:	8082                	ret

00000000000005d4 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
 5d4:	48b1                	li	a7,12
 ecall
 5d6:	00000073          	ecall
 ret
 5da:	8082                	ret

00000000000005dc <pause>:
.global pause
pause:
 li a7, SYS_pause
 5dc:	48b5                	li	a7,13
 ecall
 5de:	00000073          	ecall
 ret
 5e2:	8082                	ret

00000000000005e4 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 5e4:	48b9                	li	a7,14
 ecall
 5e6:	00000073          	ecall
 ret
 5ea:	8082                	ret

00000000000005ec <sync>:
.global sync
sync:
 li a7, SYS_sync
 5ec:	48d9                	li	a7,22
 ecall
 5ee:	00000073          	ecall
 ret
 5f2:	8082                	ret

00000000000005f4 <getprocinfo>:
.global getprocinfo
getprocinfo:
 li a7, SYS_getprocinfo
 5f4:	48dd                	li	a7,23
 ecall
 5f6:	00000073          	ecall
 ret
 5fa:	8082                	ret

00000000000005fc <setroot>:
.global setroot
setroot:
 li a7, SYS_setroot
 5fc:	48e1                	li	a7,24
 ecall
 5fe:	00000073          	ecall
 ret
 602:	8082                	ret

0000000000000604 <readpassword>:
.global readpassword
readpassword:
 li a7, SYS_readpassword
 604:	48e5                	li	a7,25
 ecall
 606:	00000073          	ecall
 ret
 60a:	8082                	ret

000000000000060c <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 60c:	1101                	addi	sp,sp,-32
 60e:	ec06                	sd	ra,24(sp)
 610:	e822                	sd	s0,16(sp)
 612:	1000                	addi	s0,sp,32
 614:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 618:	4605                	li	a2,1
 61a:	fef40593          	addi	a1,s0,-17
 61e:	f4fff0ef          	jal	56c <write>
}
 622:	60e2                	ld	ra,24(sp)
 624:	6442                	ld	s0,16(sp)
 626:	6105                	addi	sp,sp,32
 628:	8082                	ret

000000000000062a <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
 62a:	715d                	addi	sp,sp,-80
 62c:	e486                	sd	ra,72(sp)
 62e:	e0a2                	sd	s0,64(sp)
 630:	f84a                	sd	s2,48(sp)
 632:	f44e                	sd	s3,40(sp)
 634:	0880                	addi	s0,sp,80
 636:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
 638:	00d036b3          	snez	a3,a3
 63c:	03f5d793          	srli	a5,a1,0x3f
 640:	8efd                	and	a3,a3,a5
  neg = 0;
 642:	4301                	li	t1,0
  if (sgn && xx < 0) {
 644:	c681                	beqz	a3,64c <printint+0x22>
    neg = 1;
    x = -xx;
 646:	40b005b3          	neg	a1,a1
    neg = 1;
 64a:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
 64c:	fb840993          	addi	s3,s0,-72
  neg = 0;
 650:	86ce                	mv	a3,s3
  i = 0;
 652:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
 654:	00000817          	auipc	a6,0x0
 658:	5b480813          	addi	a6,a6,1460 # c08 <digits>
 65c:	88ba                	mv	a7,a4
 65e:	0017051b          	addiw	a0,a4,1
 662:	872a                	mv	a4,a0
 664:	02c5f7b3          	remu	a5,a1,a2
 668:	97c2                	add	a5,a5,a6
 66a:	0007c783          	lbu	a5,0(a5)
 66e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
 672:	87ae                	mv	a5,a1
 674:	02c5d5b3          	divu	a1,a1,a2
 678:	0685                	addi	a3,a3,1
 67a:	fec7f1e3          	bgeu	a5,a2,65c <printint+0x32>
  if (neg)
 67e:	00030b63          	beqz	t1,694 <printint+0x6a>
    buf[i++] = '-';
 682:	fd040793          	addi	a5,s0,-48
 686:	953e                	add	a0,a0,a5
 688:	02d00793          	li	a5,45
 68c:	fef50423          	sb	a5,-24(a0)
 690:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
 694:	02e05563          	blez	a4,6be <printint+0x94>
 698:	fc26                	sd	s1,56(sp)
 69a:	377d                	addiw	a4,a4,-1
 69c:	00e984b3          	add	s1,s3,a4
 6a0:	19fd                	addi	s3,s3,-1
 6a2:	99ba                	add	s3,s3,a4
 6a4:	1702                	slli	a4,a4,0x20
 6a6:	9301                	srli	a4,a4,0x20
 6a8:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 6ac:	0004c583          	lbu	a1,0(s1)
 6b0:	854a                	mv	a0,s2
 6b2:	f5bff0ef          	jal	60c <putc>
  while (--i >= 0)
 6b6:	14fd                	addi	s1,s1,-1
 6b8:	ff349ae3          	bne	s1,s3,6ac <printint+0x82>
 6bc:	74e2                	ld	s1,56(sp)
}
 6be:	60a6                	ld	ra,72(sp)
 6c0:	6406                	ld	s0,64(sp)
 6c2:	7942                	ld	s2,48(sp)
 6c4:	79a2                	ld	s3,40(sp)
 6c6:	6161                	addi	sp,sp,80
 6c8:	8082                	ret

00000000000006ca <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 6ca:	711d                	addi	sp,sp,-96
 6cc:	ec86                	sd	ra,88(sp)
 6ce:	e8a2                	sd	s0,80(sp)
 6d0:	e4a6                	sd	s1,72(sp)
 6d2:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
 6d4:	0005c483          	lbu	s1,0(a1)
 6d8:	2a048063          	beqz	s1,978 <vprintf+0x2ae>
 6dc:	e0ca                	sd	s2,64(sp)
 6de:	fc4e                	sd	s3,56(sp)
 6e0:	f852                	sd	s4,48(sp)
 6e2:	f456                	sd	s5,40(sp)
 6e4:	f05a                	sd	s6,32(sp)
 6e6:	ec5e                	sd	s7,24(sp)
 6e8:	e862                	sd	s8,16(sp)
 6ea:	8b2a                	mv	s6,a0
 6ec:	8a2e                	mv	s4,a1
 6ee:	8bb2                	mv	s7,a2
  state = 0;
 6f0:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
 6f2:	4901                	li	s2,0
 6f4:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
 6f6:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
 6fa:	06400c13          	li	s8,100
 6fe:	a00d                	j	720 <vprintf+0x56>
        putc(fd, c0);
 700:	85a6                	mv	a1,s1
 702:	855a                	mv	a0,s6
 704:	f09ff0ef          	jal	60c <putc>
 708:	a019                	j	70e <vprintf+0x44>
    } else if (state == '%') {
 70a:	03598363          	beq	s3,s5,730 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
 70e:	0019079b          	addiw	a5,s2,1
 712:	893e                	mv	s2,a5
 714:	873e                	mv	a4,a5
 716:	97d2                	add	a5,a5,s4
 718:	0007c483          	lbu	s1,0(a5)
 71c:	24048763          	beqz	s1,96a <vprintf+0x2a0>
    c0 = fmt[i] & 0xff;
 720:	0004879b          	sext.w	a5,s1
    if (state == 0) {
 724:	fe0993e3          	bnez	s3,70a <vprintf+0x40>
      if (c0 == '%') {
 728:	fd579ce3          	bne	a5,s5,700 <vprintf+0x36>
        state = '%';
 72c:	89be                	mv	s3,a5
 72e:	b7c5                	j	70e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
 730:	00ea06b3          	add	a3,s4,a4
 734:	0016c603          	lbu	a2,1(a3)
      if (c1)
 738:	24060563          	beqz	a2,982 <vprintf+0x2b8>
      if (c0 == 'd') {
 73c:	0b878763          	beq	a5,s8,7ea <vprintf+0x120>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
 740:	f9478693          	addi	a3,a5,-108
 744:	0016b693          	seqz	a3,a3
 748:	f9c60593          	addi	a1,a2,-100
 74c:	0015b593          	seqz	a1,a1
 750:	8df5                	and	a1,a1,a3
 752:	e9c5                	bnez	a1,802 <vprintf+0x138>
        c2 = fmt[i + 2] & 0xff;
 754:	9752                	add	a4,a4,s4
 756:	00274503          	lbu	a0,2(a4)
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 75a:	f9460713          	addi	a4,a2,-108
 75e:	00173713          	seqz	a4,a4
 762:	8f75                	and	a4,a4,a3
 764:	f9c50593          	addi	a1,a0,-100
 768:	0015b593          	seqz	a1,a1
 76c:	8df9                	and	a1,a1,a4
 76e:	e5dd                	bnez	a1,81c <vprintf+0x152>
        printint(fd, va_arg(ap, uint64), 10, 1);
        i += 2;
      } else if (c0 == 'u') {
 770:	07500593          	li	a1,117
 774:	0cb78163          	beq	a5,a1,836 <vprintf+0x16c>
        printint(fd, va_arg(ap, uint32), 10, 0);
      } else if (c0 == 'l' && c1 == 'u') {
 778:	f8b60593          	addi	a1,a2,-117
 77c:	0015b593          	seqz	a1,a1
 780:	8df5                	and	a1,a1,a3
 782:	e5f1                	bnez	a1,84e <vprintf+0x184>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
 784:	f8b50593          	addi	a1,a0,-117
 788:	0015b593          	seqz	a1,a1
 78c:	8df9                	and	a1,a1,a4
 78e:	ede9                	bnez	a1,868 <vprintf+0x19e>
        printint(fd, va_arg(ap, uint64), 10, 0);
        i += 2;
      } else if (c0 == 'x') {
 790:	07800593          	li	a1,120
 794:	0eb78763          	beq	a5,a1,882 <vprintf+0x1b8>
        printint(fd, va_arg(ap, uint32), 16, 0);
      } else if (c0 == 'l' && c1 == 'x') {
 798:	f8860613          	addi	a2,a2,-120
 79c:	00163613          	seqz	a2,a2
 7a0:	8ef1                	and	a3,a3,a2
 7a2:	0e069c63          	bnez	a3,89a <vprintf+0x1d0>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 1;
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
 7a6:	f8850513          	addi	a0,a0,-120
 7aa:	00153513          	seqz	a0,a0
 7ae:	8f69                	and	a4,a4,a0
 7b0:	10071263          	bnez	a4,8b4 <vprintf+0x1ea>
        printint(fd, va_arg(ap, uint64), 16, 0);
        i += 2;
      } else if (c0 == 'p') {
 7b4:	07000713          	li	a4,112
 7b8:	10e78a63          	beq	a5,a4,8cc <vprintf+0x202>
        printptr(fd, va_arg(ap, uint64));
      } else if (c0 == 'c') {
 7bc:	06300713          	li	a4,99
 7c0:	14e78a63          	beq	a5,a4,914 <vprintf+0x24a>
        putc(fd, va_arg(ap, uint32));
      } else if (c0 == 's') {
 7c4:	07300713          	li	a4,115
 7c8:	16e78063          	beq	a5,a4,928 <vprintf+0x25e>
        if ((s = va_arg(ap, char *)) == 0)
          s = "(null)";
        for (; *s; s++)
          putc(fd, *s);
      } else if (c0 == '%') {
 7cc:	02500713          	li	a4,37
 7d0:	18e78863          	beq	a5,a4,960 <vprintf+0x296>
        putc(fd, '%');
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 7d4:	02500593          	li	a1,37
 7d8:	855a                	mv	a0,s6
 7da:	e33ff0ef          	jal	60c <putc>
        putc(fd, c0);
 7de:	85a6                	mv	a1,s1
 7e0:	855a                	mv	a0,s6
 7e2:	e2bff0ef          	jal	60c <putc>
      }

      state = 0;
 7e6:	4981                	li	s3,0
 7e8:	b71d                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
 7ea:	008b8493          	addi	s1,s7,8
 7ee:	4685                	li	a3,1
 7f0:	4629                	li	a2,10
 7f2:	000ba583          	lw	a1,0(s7)
 7f6:	855a                	mv	a0,s6
 7f8:	e33ff0ef          	jal	62a <printint>
 7fc:	8ba6                	mv	s7,s1
      state = 0;
 7fe:	4981                	li	s3,0
 800:	b739                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 802:	008b8493          	addi	s1,s7,8
 806:	4685                	li	a3,1
 808:	4629                	li	a2,10
 80a:	000bb583          	ld	a1,0(s7)
 80e:	855a                	mv	a0,s6
 810:	e1bff0ef          	jal	62a <printint>
        i += 1;
 814:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
 816:	8ba6                	mv	s7,s1
      state = 0;
 818:	4981                	li	s3,0
 81a:	bdd5                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 1);
 81c:	008b8493          	addi	s1,s7,8
 820:	4685                	li	a3,1
 822:	4629                	li	a2,10
 824:	000bb583          	ld	a1,0(s7)
 828:	855a                	mv	a0,s6
 82a:	e01ff0ef          	jal	62a <printint>
        i += 2;
 82e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
 830:	8ba6                	mv	s7,s1
      state = 0;
 832:	4981                	li	s3,0
        i += 2;
 834:	bde9                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
 836:	008b8493          	addi	s1,s7,8
 83a:	4681                	li	a3,0
 83c:	4629                	li	a2,10
 83e:	000be583          	lwu	a1,0(s7)
 842:	855a                	mv	a0,s6
 844:	de7ff0ef          	jal	62a <printint>
 848:	8ba6                	mv	s7,s1
      state = 0;
 84a:	4981                	li	s3,0
 84c:	b5c9                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 84e:	008b8493          	addi	s1,s7,8
 852:	4681                	li	a3,0
 854:	4629                	li	a2,10
 856:	000bb583          	ld	a1,0(s7)
 85a:	855a                	mv	a0,s6
 85c:	dcfff0ef          	jal	62a <printint>
        i += 1;
 860:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
 862:	8ba6                	mv	s7,s1
      state = 0;
 864:	4981                	li	s3,0
 866:	b565                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
 868:	008b8493          	addi	s1,s7,8
 86c:	4681                	li	a3,0
 86e:	4629                	li	a2,10
 870:	000bb583          	ld	a1,0(s7)
 874:	855a                	mv	a0,s6
 876:	db5ff0ef          	jal	62a <printint>
        i += 2;
 87a:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
 87c:	8ba6                	mv	s7,s1
      state = 0;
 87e:	4981                	li	s3,0
        i += 2;
 880:	b579                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
 882:	008b8493          	addi	s1,s7,8
 886:	4681                	li	a3,0
 888:	4641                	li	a2,16
 88a:	000be583          	lwu	a1,0(s7)
 88e:	855a                	mv	a0,s6
 890:	d9bff0ef          	jal	62a <printint>
 894:	8ba6                	mv	s7,s1
      state = 0;
 896:	4981                	li	s3,0
 898:	bd9d                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 89a:	008b8493          	addi	s1,s7,8
 89e:	4681                	li	a3,0
 8a0:	4641                	li	a2,16
 8a2:	000bb583          	ld	a1,0(s7)
 8a6:	855a                	mv	a0,s6
 8a8:	d83ff0ef          	jal	62a <printint>
        i += 1;
 8ac:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
 8ae:	8ba6                	mv	s7,s1
      state = 0;
 8b0:	4981                	li	s3,0
 8b2:	bdb1                	j	70e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
 8b4:	008b8493          	addi	s1,s7,8
 8b8:	4641                	li	a2,16
 8ba:	000bb583          	ld	a1,0(s7)
 8be:	855a                	mv	a0,s6
 8c0:	d6bff0ef          	jal	62a <printint>
        i += 2;
 8c4:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
 8c6:	8ba6                	mv	s7,s1
      state = 0;
 8c8:	4981                	li	s3,0
        i += 2;
 8ca:	b591                	j	70e <vprintf+0x44>
 8cc:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
 8ce:	008b8793          	addi	a5,s7,8
 8d2:	8cbe                	mv	s9,a5
 8d4:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
 8d8:	03000593          	li	a1,48
 8dc:	855a                	mv	a0,s6
 8de:	d2fff0ef          	jal	60c <putc>
  putc(fd, 'x');
 8e2:	07800593          	li	a1,120
 8e6:	855a                	mv	a0,s6
 8e8:	d25ff0ef          	jal	60c <putc>
 8ec:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 8ee:	00000b97          	auipc	s7,0x0
 8f2:	31ab8b93          	addi	s7,s7,794 # c08 <digits>
 8f6:	03c9d793          	srli	a5,s3,0x3c
 8fa:	97de                	add	a5,a5,s7
 8fc:	0007c583          	lbu	a1,0(a5)
 900:	855a                	mv	a0,s6
 902:	d0bff0ef          	jal	60c <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 906:	0992                	slli	s3,s3,0x4
 908:	34fd                	addiw	s1,s1,-1
 90a:	f4f5                	bnez	s1,8f6 <vprintf+0x22c>
        printptr(fd, va_arg(ap, uint64));
 90c:	8be6                	mv	s7,s9
      state = 0;
 90e:	4981                	li	s3,0
 910:	6ca2                	ld	s9,8(sp)
 912:	bbf5                	j	70e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
 914:	008b8493          	addi	s1,s7,8
 918:	000bc583          	lbu	a1,0(s7)
 91c:	855a                	mv	a0,s6
 91e:	cefff0ef          	jal	60c <putc>
 922:	8ba6                	mv	s7,s1
      state = 0;
 924:	4981                	li	s3,0
 926:	b3e5                	j	70e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
 928:	008b8993          	addi	s3,s7,8
 92c:	000bb483          	ld	s1,0(s7)
 930:	cc91                	beqz	s1,94c <vprintf+0x282>
        for (; *s; s++)
 932:	0004c583          	lbu	a1,0(s1)
 936:	c195                	beqz	a1,95a <vprintf+0x290>
          putc(fd, *s);
 938:	855a                	mv	a0,s6
 93a:	cd3ff0ef          	jal	60c <putc>
        for (; *s; s++)
 93e:	0485                	addi	s1,s1,1
 940:	0004c583          	lbu	a1,0(s1)
 944:	f9f5                	bnez	a1,938 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 946:	8bce                	mv	s7,s3
      state = 0;
 948:	4981                	li	s3,0
 94a:	b3d1                	j	70e <vprintf+0x44>
          s = "(null)";
 94c:	00000497          	auipc	s1,0x0
 950:	2b448493          	addi	s1,s1,692 # c00 <malloc+0x182>
        for (; *s; s++)
 954:	02800593          	li	a1,40
 958:	b7c5                	j	938 <vprintf+0x26e>
        if ((s = va_arg(ap, char *)) == 0)
 95a:	8bce                	mv	s7,s3
      state = 0;
 95c:	4981                	li	s3,0
 95e:	bb45                	j	70e <vprintf+0x44>
        putc(fd, '%');
 960:	85be                	mv	a1,a5
 962:	855a                	mv	a0,s6
 964:	ca9ff0ef          	jal	60c <putc>
 968:	bdbd                	j	7e6 <vprintf+0x11c>
 96a:	6906                	ld	s2,64(sp)
 96c:	79e2                	ld	s3,56(sp)
 96e:	7a42                	ld	s4,48(sp)
 970:	7aa2                	ld	s5,40(sp)
 972:	7b02                	ld	s6,32(sp)
 974:	6be2                	ld	s7,24(sp)
 976:	6c42                	ld	s8,16(sp)
    }
  }
}
 978:	60e6                	ld	ra,88(sp)
 97a:	6446                	ld	s0,80(sp)
 97c:	64a6                	ld	s1,72(sp)
 97e:	6125                	addi	sp,sp,96
 980:	8082                	ret
      if (c0 == 'd') {
 982:	06400713          	li	a4,100
 986:	e6e782e3          	beq	a5,a4,7ea <vprintf+0x120>
      } else if (c0 == 'l' && c1 == 'd') {
 98a:	f9478693          	addi	a3,a5,-108
 98e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
 992:	8532                	mv	a0,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
 994:	4701                	li	a4,0
 996:	bbe9                	j	770 <vprintf+0xa6>

0000000000000998 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 998:	715d                	addi	sp,sp,-80
 99a:	ec06                	sd	ra,24(sp)
 99c:	e822                	sd	s0,16(sp)
 99e:	1000                	addi	s0,sp,32
 9a0:	e010                	sd	a2,0(s0)
 9a2:	e414                	sd	a3,8(s0)
 9a4:	e818                	sd	a4,16(s0)
 9a6:	ec1c                	sd	a5,24(s0)
 9a8:	03043023          	sd	a6,32(s0)
 9ac:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 9b0:	8622                	mv	a2,s0
 9b2:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 9b6:	d15ff0ef          	jal	6ca <vprintf>
}
 9ba:	60e2                	ld	ra,24(sp)
 9bc:	6442                	ld	s0,16(sp)
 9be:	6161                	addi	sp,sp,80
 9c0:	8082                	ret

00000000000009c2 <printf>:

void
printf(const char *fmt, ...)
{
 9c2:	711d                	addi	sp,sp,-96
 9c4:	ec06                	sd	ra,24(sp)
 9c6:	e822                	sd	s0,16(sp)
 9c8:	1000                	addi	s0,sp,32
 9ca:	e40c                	sd	a1,8(s0)
 9cc:	e810                	sd	a2,16(s0)
 9ce:	ec14                	sd	a3,24(s0)
 9d0:	f018                	sd	a4,32(s0)
 9d2:	f41c                	sd	a5,40(s0)
 9d4:	03043823          	sd	a6,48(s0)
 9d8:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9dc:	00840613          	addi	a2,s0,8
 9e0:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9e4:	85aa                	mv	a1,a0
 9e6:	4505                	li	a0,1
 9e8:	ce3ff0ef          	jal	6ca <vprintf>
}
 9ec:	60e2                	ld	ra,24(sp)
 9ee:	6442                	ld	s0,16(sp)
 9f0:	6125                	addi	sp,sp,96
 9f2:	8082                	ret

00000000000009f4 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9f4:	1141                	addi	sp,sp,-16
 9f6:	e406                	sd	ra,8(sp)
 9f8:	e022                	sd	s0,0(sp)
 9fa:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
 9fc:	ff050713          	addi	a4,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a00:	00000797          	auipc	a5,0x0
 a04:	6007b783          	ld	a5,1536(a5) # 1000 <freep>
 a08:	a095                	j	a6c <free+0x78>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if (bp + bp->s.size == p->s.ptr) {
 a0a:	ff852583          	lw	a1,-8(a0)
 a0e:	6390                	ld	a2,0(a5)
 a10:	02059813          	slli	a6,a1,0x20
 a14:	01c85693          	srli	a3,a6,0x1c
 a18:	96ba                	add	a3,a3,a4
 a1a:	02d60563          	beq	a2,a3,a44 <free+0x50>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
 a1e:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
 a22:	4790                	lw	a2,8(a5)
 a24:	02061593          	slli	a1,a2,0x20
 a28:	01c5d693          	srli	a3,a1,0x1c
 a2c:	96be                	add	a3,a3,a5
 a2e:	02d70263          	beq	a4,a3,a52 <free+0x5e>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
 a32:	e398                	sd	a4,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
 a34:	00000717          	auipc	a4,0x0
 a38:	5cf73623          	sd	a5,1484(a4) # 1000 <freep>
}
 a3c:	60a2                	ld	ra,8(sp)
 a3e:	6402                	ld	s0,0(sp)
 a40:	0141                	addi	sp,sp,16
 a42:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
 a44:	4614                	lw	a3,8(a2)
 a46:	9ead                	addw	a3,a3,a1
 a48:	fed52c23          	sw	a3,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 a4c:	6394                	ld	a3,0(a5)
 a4e:	6290                	ld	a2,0(a3)
 a50:	b7f9                	j	a1e <free+0x2a>
    p->s.size += bp->s.size;
 a52:	ff852703          	lw	a4,-8(a0)
 a56:	9f31                	addw	a4,a4,a2
 a58:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
 a5a:	ff053703          	ld	a4,-16(a0)
 a5e:	bfd1                	j	a32 <free+0x3e>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a60:	6394                	ld	a3,0(a5)
 a62:	00d7e463          	bltu	a5,a3,a6a <free+0x76>
 a66:	fad762e3          	bltu	a4,a3,a0a <free+0x16>
 a6a:	87b6                	mv	a5,a3
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a6c:	fee7fae3          	bgeu	a5,a4,a60 <free+0x6c>
 a70:	6394                	ld	a3,0(a5)
 a72:	f8d76ce3          	bltu	a4,a3,a0a <free+0x16>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a76:	f8d7fae3          	bgeu	a5,a3,a0a <free+0x16>
 a7a:	87b6                	mv	a5,a3
 a7c:	bfc5                	j	a6c <free+0x78>

0000000000000a7e <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
 a7e:	7139                	addi	sp,sp,-64
 a80:	fc06                	sd	ra,56(sp)
 a82:	f822                	sd	s0,48(sp)
 a84:	f04a                	sd	s2,32(sp)
 a86:	ec4e                	sd	s3,24(sp)
 a88:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
 a8a:	02051993          	slli	s3,a0,0x20
 a8e:	0209d993          	srli	s3,s3,0x20
 a92:	09bd                	addi	s3,s3,15
 a94:	0049d993          	srli	s3,s3,0x4
 a98:	2985                	addiw	s3,s3,1
 a9a:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
 a9c:	00000517          	auipc	a0,0x0
 aa0:	56453503          	ld	a0,1380(a0) # 1000 <freep>
 aa4:	c905                	beqz	a0,ad4 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 aa6:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 aa8:	4798                	lw	a4,8(a5)
 aaa:	09377663          	bgeu	a4,s3,b36 <malloc+0xb8>
 aae:	f426                	sd	s1,40(sp)
 ab0:	e852                	sd	s4,16(sp)
 ab2:	e456                	sd	s5,8(sp)
 ab4:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
 ab6:	8a4e                	mv	s4,s3
 ab8:	6705                	lui	a4,0x1
 aba:	00e9f363          	bgeu	s3,a4,ac0 <malloc+0x42>
 abe:	6a05                	lui	s4,0x1
 ac0:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 ac4:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
 ac8:	00000497          	auipc	s1,0x0
 acc:	53848493          	addi	s1,s1,1336 # 1000 <freep>
  if (p == SBRK_ERROR)
 ad0:	5afd                	li	s5,-1
 ad2:	a83d                	j	b10 <malloc+0x92>
 ad4:	f426                	sd	s1,40(sp)
 ad6:	e852                	sd	s4,16(sp)
 ad8:	e456                	sd	s5,8(sp)
 ada:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
 adc:	00000797          	auipc	a5,0x0
 ae0:	54478793          	addi	a5,a5,1348 # 1020 <base>
 ae4:	00000717          	auipc	a4,0x0
 ae8:	50f73e23          	sd	a5,1308(a4) # 1000 <freep>
 aec:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 aee:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
 af2:	b7d1                	j	ab6 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
 af4:	6398                	ld	a4,0(a5)
 af6:	e118                	sd	a4,0(a0)
 af8:	a899                	j	b4e <malloc+0xd0>
  hp->s.size = nu;
 afa:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
 afe:	0541                	addi	a0,a0,16
 b00:	ef5ff0ef          	jal	9f4 <free>
  return freep;
 b04:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
 b06:	c125                	beqz	a0,b66 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
 b08:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
 b0a:	4798                	lw	a4,8(a5)
 b0c:	03277163          	bgeu	a4,s2,b2e <malloc+0xb0>
    if (p == freep)
 b10:	6098                	ld	a4,0(s1)
 b12:	853e                	mv	a0,a5
 b14:	fef71ae3          	bne	a4,a5,b08 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
 b18:	8552                	mv	a0,s4
 b1a:	9ffff0ef          	jal	518 <sbrk>
  if (p == SBRK_ERROR)
 b1e:	fd551ee3          	bne	a0,s5,afa <malloc+0x7c>
        return 0;
 b22:	4501                	li	a0,0
 b24:	74a2                	ld	s1,40(sp)
 b26:	6a42                	ld	s4,16(sp)
 b28:	6aa2                	ld	s5,8(sp)
 b2a:	6b02                	ld	s6,0(sp)
 b2c:	a03d                	j	b5a <malloc+0xdc>
 b2e:	74a2                	ld	s1,40(sp)
 b30:	6a42                	ld	s4,16(sp)
 b32:	6aa2                	ld	s5,8(sp)
 b34:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
 b36:	fae90fe3          	beq	s2,a4,af4 <malloc+0x76>
        p->s.size -= nunits;
 b3a:	4137073b          	subw	a4,a4,s3
 b3e:	c798                	sw	a4,8(a5)
        p += p->s.size;
 b40:	02071693          	slli	a3,a4,0x20
 b44:	01c6d713          	srli	a4,a3,0x1c
 b48:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 b4a:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 b4e:	00000717          	auipc	a4,0x0
 b52:	4aa73923          	sd	a0,1202(a4) # 1000 <freep>
      return (void *)(p + 1);
 b56:	01078513          	addi	a0,a5,16
  }
}
 b5a:	70e2                	ld	ra,56(sp)
 b5c:	7442                	ld	s0,48(sp)
 b5e:	7902                	ld	s2,32(sp)
 b60:	69e2                	ld	s3,24(sp)
 b62:	6121                	addi	sp,sp,64
 b64:	8082                	ret
 b66:	74a2                	ld	s1,40(sp)
 b68:	6a42                	ld	s4,16(sp)
 b6a:	6aa2                	ld	s5,8(sp)
 b6c:	6b02                	ld	s6,0(sp)
 b6e:	b7f5                	j	b5a <malloc+0xdc>
