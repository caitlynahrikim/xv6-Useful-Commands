
user/_sh:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <getcmd>:
  exit(0);
}

int
getcmd(char *buf, int nbuf)
{
       0:	1101                	addi	sp,sp,-32
       2:	ec06                	sd	ra,24(sp)
       4:	e822                	sd	s0,16(sp)
       6:	e426                	sd	s1,8(sp)
       8:	e04a                	sd	s2,0(sp)
       a:	1000                	addi	s0,sp,32
       c:	84aa                	mv	s1,a0
       e:	892e                	mv	s2,a1
  write(2, "$ ", 2);
      10:	4609                	li	a2,2
      12:	00001597          	auipc	a1,0x1
      16:	49e58593          	addi	a1,a1,1182 # 14b0 <malloc+0xfa>
      1a:	8532                	mv	a0,a2
      1c:	6b5000ef          	jal	ed0 <write>
  memset(buf, 0, nbuf);
      20:	864a                	mv	a2,s2
      22:	4581                	li	a1,0
      24:	8526                	mv	a0,s1
      26:	461000ef          	jal	c86 <memset>
  gets(buf, nbuf);
      2a:	85ca                	mv	a1,s2
      2c:	8526                	mv	a0,s1
      2e:	4a7000ef          	jal	cd4 <gets>
  if (buf[0] == 0) // EOF
      32:	0004c503          	lbu	a0,0(s1)
      36:	00153513          	seqz	a0,a0
    return -1;
  return 0;
}
      3a:	40a0053b          	negw	a0,a0
      3e:	60e2                	ld	ra,24(sp)
      40:	6442                	ld	s0,16(sp)
      42:	64a2                	ld	s1,8(sp)
      44:	6902                	ld	s2,0(sp)
      46:	6105                	addi	sp,sp,32
      48:	8082                	ret

000000000000004a <add_history>:
int history_count = 0;

// Save a command in the history.
void
add_history(char *cmd)
{
      4a:	1141                	addi	sp,sp,-16
      4c:	e406                	sd	ra,8(sp)
      4e:	e022                	sd	s0,0(sp)
      50:	0800                	addi	s0,sp,16
  int i = 0;

  // If history is full, remove the oldest command.
  if (history_count == HISTORY_SIZE) {
      52:	00002717          	auipc	a4,0x2
      56:	fbe72703          	lw	a4,-66(a4) # 2010 <history_count>
      5a:	47a9                	li	a5,10
      5c:	06f70463          	beq	a4,a5,c4 <add_history+0x7a>
    history_count--;
  }

  i = 0;
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
    history[history_count][i] = cmd[i];
      60:	00002817          	auipc	a6,0x2
      64:	fb082803          	lw	a6,-80(a6) # 2010 <history_count>
      68:	06400793          	li	a5,100
      6c:	02f807b3          	mul	a5,a6,a5
      70:	00002717          	auipc	a4,0x2
      74:	fb070713          	addi	a4,a4,-80 # 2020 <history>
      78:	973e                	add	a4,a4,a5
      7a:	4681                	li	a3,0
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
      7c:	06300593          	li	a1,99
      80:	00054783          	lbu	a5,0(a0)
      84:	ff678613          	addi	a2,a5,-10
      88:	ca09                	beqz	a2,9a <add_history+0x50>
      8a:	cb81                	beqz	a5,9a <add_history+0x50>
    history[history_count][i] = cmd[i];
      8c:	00f70023          	sb	a5,0(a4)
    i++;
      90:	2685                	addiw	a3,a3,1
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
      92:	0505                	addi	a0,a0,1
      94:	0705                	addi	a4,a4,1
      96:	feb695e3          	bne	a3,a1,80 <add_history+0x36>
  }

  history[history_count][i] = 0;
      9a:	06400713          	li	a4,100
      9e:	02e80733          	mul	a4,a6,a4
      a2:	00002797          	auipc	a5,0x2
      a6:	f7e78793          	addi	a5,a5,-130 # 2020 <history>
      aa:	97ba                	add	a5,a5,a4
      ac:	97b6                	add	a5,a5,a3
      ae:	00078023          	sb	zero,0(a5)
  history_count++;
      b2:	2805                	addiw	a6,a6,1
      b4:	00002797          	auipc	a5,0x2
      b8:	f507ae23          	sw	a6,-164(a5) # 2010 <history_count>
}
      bc:	60a2                	ld	ra,8(sp)
      be:	6402                	ld	s0,0(sp)
      c0:	0141                	addi	sp,sp,16
      c2:	8082                	ret
      c4:	00002817          	auipc	a6,0x2
      c8:	fc180813          	addi	a6,a6,-63 # 2085 <history+0x65>
  if (history_count == HISTORY_SIZE) {
      cc:	4601                	li	a2,0
      ce:	f9c00593          	li	a1,-100
    for (i = 1; i < HISTORY_SIZE; i++) {
      d2:	38400893          	li	a7,900
      while ((history[i - 1][j] = history[i][j]) != 0)
      d6:	fff84703          	lbu	a4,-1(a6)
      da:	f8e80da3          	sb	a4,-101(a6)
      de:	87c2                	mv	a5,a6
      e0:	cb11                	beqz	a4,f4 <add_history+0xaa>
      e2:	0007c683          	lbu	a3,0(a5)
      e6:	00b78733          	add	a4,a5,a1
      ea:	9732                	add	a4,a4,a2
      ec:	00d70023          	sb	a3,0(a4)
      f0:	0785                	addi	a5,a5,1
      f2:	fae5                	bnez	a3,e2 <add_history+0x98>
    for (i = 1; i < HISTORY_SIZE; i++) {
      f4:	06480813          	addi	a6,a6,100
      f8:	f9c58593          	addi	a1,a1,-100
      fc:	06460613          	addi	a2,a2,100
     100:	fd161be3          	bne	a2,a7,d6 <add_history+0x8c>
    history_count--;
     104:	47a5                	li	a5,9
     106:	00002717          	auipc	a4,0x2
     10a:	f0f72523          	sw	a5,-246(a4) # 2010 <history_count>
     10e:	bf89                	j	60 <add_history+0x16>

0000000000000110 <print_history>:
void
print_history(void)
{
  int i;

  for (i = 0; i < history_count; i++) {
     110:	00002797          	auipc	a5,0x2
     114:	f007a783          	lw	a5,-256(a5) # 2010 <history_count>
     118:	04f05c63          	blez	a5,170 <print_history+0x60>
{
     11c:	7179                	addi	sp,sp,-48
     11e:	f406                	sd	ra,40(sp)
     120:	f022                	sd	s0,32(sp)
     122:	ec26                	sd	s1,24(sp)
     124:	e84a                	sd	s2,16(sp)
     126:	e44e                	sd	s3,8(sp)
     128:	e052                	sd	s4,0(sp)
     12a:	1800                	addi	s0,sp,48
     12c:	00002917          	auipc	s2,0x2
     130:	ef490913          	addi	s2,s2,-268 # 2020 <history>
  for (i = 0; i < history_count; i++) {
     134:	4481                	li	s1,0
    printf("%d %s\n", i + 1, history[i]);
     136:	00001a17          	auipc	s4,0x1
     13a:	382a0a13          	addi	s4,s4,898 # 14b8 <malloc+0x102>
  for (i = 0; i < history_count; i++) {
     13e:	00002997          	auipc	s3,0x2
     142:	ed298993          	addi	s3,s3,-302 # 2010 <history_count>
    printf("%d %s\n", i + 1, history[i]);
     146:	0014859b          	addiw	a1,s1,1
     14a:	84ae                	mv	s1,a1
     14c:	864a                	mv	a2,s2
     14e:	8552                	mv	a0,s4
     150:	1ae010ef          	jal	12fe <printf>
  for (i = 0; i < history_count; i++) {
     154:	06490913          	addi	s2,s2,100
     158:	0009a783          	lw	a5,0(s3)
     15c:	fef4c5e3          	blt	s1,a5,146 <print_history+0x36>
  }
}
     160:	70a2                	ld	ra,40(sp)
     162:	7402                	ld	s0,32(sp)
     164:	64e2                	ld	s1,24(sp)
     166:	6942                	ld	s2,16(sp)
     168:	69a2                	ld	s3,8(sp)
     16a:	6a02                	ld	s4,0(sp)
     16c:	6145                	addi	sp,sp,48
     16e:	8082                	ret
     170:	8082                	ret

0000000000000172 <get_history>:

char *
get_history(int number)
{
     172:	1141                	addi	sp,sp,-16
     174:	e406                	sd	ra,8(sp)
     176:	e022                	sd	s0,0(sp)
     178:	0800                	addi	s0,sp,16
  if (number < 1 || number > history_count)
     17a:	02a05663          	blez	a0,1a6 <get_history+0x34>
     17e:	00002797          	auipc	a5,0x2
     182:	e927a783          	lw	a5,-366(a5) # 2010 <history_count>
     186:	02a7c263          	blt	a5,a0,1aa <get_history+0x38>
    return 0;

  return history[number - 1];
     18a:	357d                	addiw	a0,a0,-1
     18c:	06400793          	li	a5,100
     190:	02f50533          	mul	a0,a0,a5
     194:	00002797          	auipc	a5,0x2
     198:	e8c78793          	addi	a5,a5,-372 # 2020 <history>
     19c:	953e                	add	a0,a0,a5
}
     19e:	60a2                	ld	ra,8(sp)
     1a0:	6402                	ld	s0,0(sp)
     1a2:	0141                	addi	sp,sp,16
     1a4:	8082                	ret
    return 0;
     1a6:	4501                	li	a0,0
     1a8:	bfdd                	j	19e <get_history+0x2c>
     1aa:	4501                	li	a0,0
     1ac:	bfcd                	j	19e <get_history+0x2c>

00000000000001ae <panic>:
    exit(0);
  }

void
panic(char *s)
{
     1ae:	1141                	addi	sp,sp,-16
     1b0:	e406                	sd	ra,8(sp)
     1b2:	e022                	sd	s0,0(sp)
     1b4:	0800                	addi	s0,sp,16
     1b6:	862a                	mv	a2,a0
  fprintf(2, "%s\n", s);
     1b8:	00001597          	auipc	a1,0x1
     1bc:	30858593          	addi	a1,a1,776 # 14c0 <malloc+0x10a>
     1c0:	4509                	li	a0,2
     1c2:	112010ef          	jal	12d4 <fprintf>
  exit(1);
     1c6:	4505                	li	a0,1
     1c8:	4e9000ef          	jal	eb0 <exit>

00000000000001cc <fork1>:
}

int
fork1(void)
{
     1cc:	1141                	addi	sp,sp,-16
     1ce:	e406                	sd	ra,8(sp)
     1d0:	e022                	sd	s0,0(sp)
     1d2:	0800                	addi	s0,sp,16
  int pid;

  pid = fork();
     1d4:	4d5000ef          	jal	ea8 <fork>
  if (pid == -1)
     1d8:	57fd                	li	a5,-1
     1da:	00f50663          	beq	a0,a5,1e6 <fork1+0x1a>
    panic("fork");
  return pid;
}
     1de:	60a2                	ld	ra,8(sp)
     1e0:	6402                	ld	s0,0(sp)
     1e2:	0141                	addi	sp,sp,16
     1e4:	8082                	ret
    panic("fork");
     1e6:	00001517          	auipc	a0,0x1
     1ea:	2e250513          	addi	a0,a0,738 # 14c8 <malloc+0x112>
     1ee:	fc1ff0ef          	jal	1ae <panic>

00000000000001f2 <runcmd>:
{
     1f2:	7179                	addi	sp,sp,-48
     1f4:	f406                	sd	ra,40(sp)
     1f6:	f022                	sd	s0,32(sp)
     1f8:	1800                	addi	s0,sp,48
  if (cmd == 0)
     1fa:	c115                	beqz	a0,21e <runcmd+0x2c>
     1fc:	ec26                	sd	s1,24(sp)
     1fe:	84aa                	mv	s1,a0
  switch (cmd->type) {
     200:	4118                	lw	a4,0(a0)
     202:	4795                	li	a5,5
     204:	02e7e163          	bltu	a5,a4,226 <runcmd+0x34>
     208:	00056783          	lwu	a5,0(a0)
     20c:	078a                	slli	a5,a5,0x2
     20e:	00001717          	auipc	a4,0x1
     212:	41270713          	addi	a4,a4,1042 # 1620 <malloc+0x26a>
     216:	97ba                	add	a5,a5,a4
     218:	439c                	lw	a5,0(a5)
     21a:	97ba                	add	a5,a5,a4
     21c:	8782                	jr	a5
     21e:	ec26                	sd	s1,24(sp)
    exit(1);
     220:	4505                	li	a0,1
     222:	48f000ef          	jal	eb0 <exit>
    panic("runcmd");
     226:	00001517          	auipc	a0,0x1
     22a:	2aa50513          	addi	a0,a0,682 # 14d0 <malloc+0x11a>
     22e:	f81ff0ef          	jal	1ae <panic>
    if (ecmd->argv[0] == 0)
     232:	6508                	ld	a0,8(a0)
     234:	c105                	beqz	a0,254 <runcmd+0x62>
    exec(ecmd->argv[0], ecmd->argv);
     236:	00848593          	addi	a1,s1,8
     23a:	4af000ef          	jal	ee8 <exec>
    fprintf(2, "exec %s failed\n", ecmd->argv[0]);
     23e:	6490                	ld	a2,8(s1)
     240:	00001597          	auipc	a1,0x1
     244:	29858593          	addi	a1,a1,664 # 14d8 <malloc+0x122>
     248:	4509                	li	a0,2
     24a:	08a010ef          	jal	12d4 <fprintf>
  exit(0);
     24e:	4501                	li	a0,0
     250:	461000ef          	jal	eb0 <exit>
      exit(1);
     254:	4505                	li	a0,1
     256:	45b000ef          	jal	eb0 <exit>
    close(rcmd->fd);
     25a:	5148                	lw	a0,36(a0)
     25c:	47d000ef          	jal	ed8 <close>
    if (open(rcmd->file, rcmd->mode) < 0) {
     260:	508c                	lw	a1,32(s1)
     262:	6888                	ld	a0,16(s1)
     264:	48d000ef          	jal	ef0 <open>
     268:	00054563          	bltz	a0,272 <runcmd+0x80>
    runcmd(rcmd->cmd);
     26c:	6488                	ld	a0,8(s1)
     26e:	f85ff0ef          	jal	1f2 <runcmd>
      fprintf(2, "open %s failed\n", rcmd->file);
     272:	6890                	ld	a2,16(s1)
     274:	00001597          	auipc	a1,0x1
     278:	27458593          	addi	a1,a1,628 # 14e8 <malloc+0x132>
     27c:	4509                	li	a0,2
     27e:	056010ef          	jal	12d4 <fprintf>
      exit(1);
     282:	4505                	li	a0,1
     284:	42d000ef          	jal	eb0 <exit>
    if (fork1() == 0)
     288:	f45ff0ef          	jal	1cc <fork1>
     28c:	e501                	bnez	a0,294 <runcmd+0xa2>
      runcmd(lcmd->left);
     28e:	6488                	ld	a0,8(s1)
     290:	f63ff0ef          	jal	1f2 <runcmd>
    wait(0);
     294:	4501                	li	a0,0
     296:	423000ef          	jal	eb8 <wait>
    runcmd(lcmd->right);
     29a:	6888                	ld	a0,16(s1)
     29c:	f57ff0ef          	jal	1f2 <runcmd>
    if (pipe(p) < 0)
     2a0:	fd840513          	addi	a0,s0,-40
     2a4:	41d000ef          	jal	ec0 <pipe>
     2a8:	02054763          	bltz	a0,2d6 <runcmd+0xe4>
    if (fork1() == 0) {
     2ac:	f21ff0ef          	jal	1cc <fork1>
     2b0:	e90d                	bnez	a0,2e2 <runcmd+0xf0>
      close(1);
     2b2:	4505                	li	a0,1
     2b4:	425000ef          	jal	ed8 <close>
      dup(p[1]);
     2b8:	fdc42503          	lw	a0,-36(s0)
     2bc:	46d000ef          	jal	f28 <dup>
      close(p[0]);
     2c0:	fd842503          	lw	a0,-40(s0)
     2c4:	415000ef          	jal	ed8 <close>
      close(p[1]);
     2c8:	fdc42503          	lw	a0,-36(s0)
     2cc:	40d000ef          	jal	ed8 <close>
      runcmd(pcmd->left);
     2d0:	6488                	ld	a0,8(s1)
     2d2:	f21ff0ef          	jal	1f2 <runcmd>
      panic("pipe");
     2d6:	00001517          	auipc	a0,0x1
     2da:	22250513          	addi	a0,a0,546 # 14f8 <malloc+0x142>
     2de:	ed1ff0ef          	jal	1ae <panic>
    if (fork1() == 0) {
     2e2:	eebff0ef          	jal	1cc <fork1>
     2e6:	e115                	bnez	a0,30a <runcmd+0x118>
      close(0);
     2e8:	3f1000ef          	jal	ed8 <close>
      dup(p[0]);
     2ec:	fd842503          	lw	a0,-40(s0)
     2f0:	439000ef          	jal	f28 <dup>
      close(p[0]);
     2f4:	fd842503          	lw	a0,-40(s0)
     2f8:	3e1000ef          	jal	ed8 <close>
      close(p[1]);
     2fc:	fdc42503          	lw	a0,-36(s0)
     300:	3d9000ef          	jal	ed8 <close>
      runcmd(pcmd->right);
     304:	6888                	ld	a0,16(s1)
     306:	eedff0ef          	jal	1f2 <runcmd>
    close(p[0]);
     30a:	fd842503          	lw	a0,-40(s0)
     30e:	3cb000ef          	jal	ed8 <close>
    close(p[1]);
     312:	fdc42503          	lw	a0,-36(s0)
     316:	3c3000ef          	jal	ed8 <close>
    wait(0);
     31a:	4501                	li	a0,0
     31c:	39d000ef          	jal	eb8 <wait>
    wait(0);
     320:	4501                	li	a0,0
     322:	397000ef          	jal	eb8 <wait>
    break;
     326:	b725                	j	24e <runcmd+0x5c>
    if (fork1() == 0)
     328:	ea5ff0ef          	jal	1cc <fork1>
     32c:	f20511e3          	bnez	a0,24e <runcmd+0x5c>
      runcmd(bcmd->cmd);
     330:	6488                	ld	a0,8(s1)
     332:	ec1ff0ef          	jal	1f2 <runcmd>

0000000000000336 <execcmd>:
//PAGEBREAK!
// Constructors

struct cmd *
execcmd(void)
{
     336:	1101                	addi	sp,sp,-32
     338:	ec06                	sd	ra,24(sp)
     33a:	e822                	sd	s0,16(sp)
     33c:	e426                	sd	s1,8(sp)
     33e:	1000                	addi	s0,sp,32
  struct execcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     340:	0a800513          	li	a0,168
     344:	072010ef          	jal	13b6 <malloc>
     348:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     34a:	0a800613          	li	a2,168
     34e:	4581                	li	a1,0
     350:	137000ef          	jal	c86 <memset>
  cmd->type = EXEC;
     354:	4785                	li	a5,1
     356:	c09c                	sw	a5,0(s1)
  return (struct cmd *)cmd;
}
     358:	8526                	mv	a0,s1
     35a:	60e2                	ld	ra,24(sp)
     35c:	6442                	ld	s0,16(sp)
     35e:	64a2                	ld	s1,8(sp)
     360:	6105                	addi	sp,sp,32
     362:	8082                	ret

0000000000000364 <redircmd>:

struct cmd *
redircmd(struct cmd *subcmd, char *file, char *efile, int mode, int fd)
{
     364:	7139                	addi	sp,sp,-64
     366:	fc06                	sd	ra,56(sp)
     368:	f822                	sd	s0,48(sp)
     36a:	f426                	sd	s1,40(sp)
     36c:	f04a                	sd	s2,32(sp)
     36e:	ec4e                	sd	s3,24(sp)
     370:	e852                	sd	s4,16(sp)
     372:	e456                	sd	s5,8(sp)
     374:	e05a                	sd	s6,0(sp)
     376:	0080                	addi	s0,sp,64
     378:	892a                	mv	s2,a0
     37a:	89ae                	mv	s3,a1
     37c:	8a32                	mv	s4,a2
     37e:	8ab6                	mv	s5,a3
     380:	8b3a                	mv	s6,a4
  struct redircmd *cmd;

  cmd = malloc(sizeof(*cmd));
     382:	02800513          	li	a0,40
     386:	030010ef          	jal	13b6 <malloc>
     38a:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     38c:	02800613          	li	a2,40
     390:	4581                	li	a1,0
     392:	0f5000ef          	jal	c86 <memset>
  cmd->type = REDIR;
     396:	4789                	li	a5,2
     398:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     39a:	0124b423          	sd	s2,8(s1)
  cmd->file = file;
     39e:	0134b823          	sd	s3,16(s1)
  cmd->efile = efile;
     3a2:	0144bc23          	sd	s4,24(s1)
  cmd->mode = mode;
     3a6:	0354a023          	sw	s5,32(s1)
  cmd->fd = fd;
     3aa:	0364a223          	sw	s6,36(s1)
  return (struct cmd *)cmd;
}
     3ae:	8526                	mv	a0,s1
     3b0:	70e2                	ld	ra,56(sp)
     3b2:	7442                	ld	s0,48(sp)
     3b4:	74a2                	ld	s1,40(sp)
     3b6:	7902                	ld	s2,32(sp)
     3b8:	69e2                	ld	s3,24(sp)
     3ba:	6a42                	ld	s4,16(sp)
     3bc:	6aa2                	ld	s5,8(sp)
     3be:	6b02                	ld	s6,0(sp)
     3c0:	6121                	addi	sp,sp,64
     3c2:	8082                	ret

00000000000003c4 <pipecmd>:

struct cmd *
pipecmd(struct cmd *left, struct cmd *right)
{
     3c4:	7179                	addi	sp,sp,-48
     3c6:	f406                	sd	ra,40(sp)
     3c8:	f022                	sd	s0,32(sp)
     3ca:	ec26                	sd	s1,24(sp)
     3cc:	e84a                	sd	s2,16(sp)
     3ce:	e44e                	sd	s3,8(sp)
     3d0:	1800                	addi	s0,sp,48
     3d2:	892a                	mv	s2,a0
     3d4:	89ae                	mv	s3,a1
  struct pipecmd *cmd;

  cmd = malloc(sizeof(*cmd));
     3d6:	4561                	li	a0,24
     3d8:	7df000ef          	jal	13b6 <malloc>
     3dc:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     3de:	4661                	li	a2,24
     3e0:	4581                	li	a1,0
     3e2:	0a5000ef          	jal	c86 <memset>
  cmd->type = PIPE;
     3e6:	478d                	li	a5,3
     3e8:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     3ea:	0124b423          	sd	s2,8(s1)
  cmd->right = right;
     3ee:	0134b823          	sd	s3,16(s1)
  return (struct cmd *)cmd;
}
     3f2:	8526                	mv	a0,s1
     3f4:	70a2                	ld	ra,40(sp)
     3f6:	7402                	ld	s0,32(sp)
     3f8:	64e2                	ld	s1,24(sp)
     3fa:	6942                	ld	s2,16(sp)
     3fc:	69a2                	ld	s3,8(sp)
     3fe:	6145                	addi	sp,sp,48
     400:	8082                	ret

0000000000000402 <listcmd>:

struct cmd *
listcmd(struct cmd *left, struct cmd *right)
{
     402:	7179                	addi	sp,sp,-48
     404:	f406                	sd	ra,40(sp)
     406:	f022                	sd	s0,32(sp)
     408:	ec26                	sd	s1,24(sp)
     40a:	e84a                	sd	s2,16(sp)
     40c:	e44e                	sd	s3,8(sp)
     40e:	1800                	addi	s0,sp,48
     410:	892a                	mv	s2,a0
     412:	89ae                	mv	s3,a1
  struct listcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     414:	4561                	li	a0,24
     416:	7a1000ef          	jal	13b6 <malloc>
     41a:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     41c:	4661                	li	a2,24
     41e:	4581                	li	a1,0
     420:	067000ef          	jal	c86 <memset>
  cmd->type = LIST;
     424:	4791                	li	a5,4
     426:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     428:	0124b423          	sd	s2,8(s1)
  cmd->right = right;
     42c:	0134b823          	sd	s3,16(s1)
  return (struct cmd *)cmd;
}
     430:	8526                	mv	a0,s1
     432:	70a2                	ld	ra,40(sp)
     434:	7402                	ld	s0,32(sp)
     436:	64e2                	ld	s1,24(sp)
     438:	6942                	ld	s2,16(sp)
     43a:	69a2                	ld	s3,8(sp)
     43c:	6145                	addi	sp,sp,48
     43e:	8082                	ret

0000000000000440 <backcmd>:

struct cmd *
backcmd(struct cmd *subcmd)
{
     440:	1101                	addi	sp,sp,-32
     442:	ec06                	sd	ra,24(sp)
     444:	e822                	sd	s0,16(sp)
     446:	e426                	sd	s1,8(sp)
     448:	e04a                	sd	s2,0(sp)
     44a:	1000                	addi	s0,sp,32
     44c:	892a                	mv	s2,a0
  struct backcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     44e:	4541                	li	a0,16
     450:	767000ef          	jal	13b6 <malloc>
     454:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     456:	4641                	li	a2,16
     458:	4581                	li	a1,0
     45a:	02d000ef          	jal	c86 <memset>
  cmd->type = BACK;
     45e:	4795                	li	a5,5
     460:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     462:	0124b423          	sd	s2,8(s1)
  return (struct cmd *)cmd;
}
     466:	8526                	mv	a0,s1
     468:	60e2                	ld	ra,24(sp)
     46a:	6442                	ld	s0,16(sp)
     46c:	64a2                	ld	s1,8(sp)
     46e:	6902                	ld	s2,0(sp)
     470:	6105                	addi	sp,sp,32
     472:	8082                	ret

0000000000000474 <gettoken>:
char whitespace[] = " \t\r\n\v";
char symbols[] = "<|>&;()";

int
gettoken(char **ps, char *es, char **q, char **eq)
{
     474:	7139                	addi	sp,sp,-64
     476:	fc06                	sd	ra,56(sp)
     478:	f822                	sd	s0,48(sp)
     47a:	f426                	sd	s1,40(sp)
     47c:	f04a                	sd	s2,32(sp)
     47e:	ec4e                	sd	s3,24(sp)
     480:	e852                	sd	s4,16(sp)
     482:	e456                	sd	s5,8(sp)
     484:	e05a                	sd	s6,0(sp)
     486:	0080                	addi	s0,sp,64
     488:	8a2a                	mv	s4,a0
     48a:	892e                	mv	s2,a1
     48c:	8ab2                	mv	s5,a2
     48e:	8b36                	mv	s6,a3
  char *s;
  int ret;

  s = *ps;
     490:	6104                	ld	s1,0(a0)
  while (s < es && strchr(whitespace, *s))
     492:	00002997          	auipc	s3,0x2
     496:	b7698993          	addi	s3,s3,-1162 # 2008 <whitespace>
     49a:	00b4fc63          	bgeu	s1,a1,4b2 <gettoken+0x3e>
     49e:	0004c583          	lbu	a1,0(s1)
     4a2:	854e                	mv	a0,s3
     4a4:	009000ef          	jal	cac <strchr>
     4a8:	c509                	beqz	a0,4b2 <gettoken+0x3e>
    s++;
     4aa:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     4ac:	fe9919e3          	bne	s2,s1,49e <gettoken+0x2a>
     4b0:	84ca                	mv	s1,s2
  if (q)
     4b2:	000a8463          	beqz	s5,4ba <gettoken+0x46>
    *q = s;
     4b6:	009ab023          	sd	s1,0(s5)
  ret = *s;
     4ba:	0004c783          	lbu	a5,0(s1)
     4be:	00078a9b          	sext.w	s5,a5
  switch (*s) {
     4c2:	03c00713          	li	a4,60
     4c6:	06f76463          	bltu	a4,a5,52e <gettoken+0xba>
     4ca:	03a00713          	li	a4,58
     4ce:	00f76e63          	bltu	a4,a5,4ea <gettoken+0x76>
     4d2:	cf89                	beqz	a5,4ec <gettoken+0x78>
     4d4:	02600713          	li	a4,38
     4d8:	00e78963          	beq	a5,a4,4ea <gettoken+0x76>
     4dc:	fd87879b          	addiw	a5,a5,-40
     4e0:	0ff7f793          	zext.b	a5,a5
     4e4:	4705                	li	a4,1
     4e6:	06f76563          	bltu	a4,a5,550 <gettoken+0xdc>
  case '(':
  case ')':
  case ';':
  case '&':
  case '<':
    s++;
     4ea:	0485                	addi	s1,s1,1
    ret = 'a';
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
      s++;
    break;
  }
  if (eq)
     4ec:	000b0463          	beqz	s6,4f4 <gettoken+0x80>
    *eq = s;
     4f0:	009b3023          	sd	s1,0(s6)

  while (s < es && strchr(whitespace, *s))
     4f4:	00002997          	auipc	s3,0x2
     4f8:	b1498993          	addi	s3,s3,-1260 # 2008 <whitespace>
     4fc:	0124fc63          	bgeu	s1,s2,514 <gettoken+0xa0>
     500:	0004c583          	lbu	a1,0(s1)
     504:	854e                	mv	a0,s3
     506:	7a6000ef          	jal	cac <strchr>
     50a:	c509                	beqz	a0,514 <gettoken+0xa0>
    s++;
     50c:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     50e:	fe9919e3          	bne	s2,s1,500 <gettoken+0x8c>
     512:	84ca                	mv	s1,s2
  *ps = s;
     514:	009a3023          	sd	s1,0(s4)
  return ret;
}
     518:	8556                	mv	a0,s5
     51a:	70e2                	ld	ra,56(sp)
     51c:	7442                	ld	s0,48(sp)
     51e:	74a2                	ld	s1,40(sp)
     520:	7902                	ld	s2,32(sp)
     522:	69e2                	ld	s3,24(sp)
     524:	6a42                	ld	s4,16(sp)
     526:	6aa2                	ld	s5,8(sp)
     528:	6b02                	ld	s6,0(sp)
     52a:	6121                	addi	sp,sp,64
     52c:	8082                	ret
  switch (*s) {
     52e:	03e00713          	li	a4,62
     532:	00e79b63          	bne	a5,a4,548 <gettoken+0xd4>
    if (*s == '>') {
     536:	0014c703          	lbu	a4,1(s1)
     53a:	03e00793          	li	a5,62
     53e:	04f70863          	beq	a4,a5,58e <gettoken+0x11a>
    s++;
     542:	0485                	addi	s1,s1,1
  ret = *s;
     544:	8abe                	mv	s5,a5
     546:	b75d                	j	4ec <gettoken+0x78>
  switch (*s) {
     548:	07c00713          	li	a4,124
     54c:	f8e78fe3          	beq	a5,a4,4ea <gettoken+0x76>
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     550:	00002997          	auipc	s3,0x2
     554:	ab898993          	addi	s3,s3,-1352 # 2008 <whitespace>
     558:	00002a97          	auipc	s5,0x2
     55c:	aa8a8a93          	addi	s5,s5,-1368 # 2000 <symbols>
     560:	0524f163          	bgeu	s1,s2,5a2 <gettoken+0x12e>
     564:	0004c583          	lbu	a1,0(s1)
     568:	854e                	mv	a0,s3
     56a:	742000ef          	jal	cac <strchr>
     56e:	e51d                	bnez	a0,59c <gettoken+0x128>
     570:	0004c583          	lbu	a1,0(s1)
     574:	8556                	mv	a0,s5
     576:	736000ef          	jal	cac <strchr>
     57a:	ed11                	bnez	a0,596 <gettoken+0x122>
      s++;
     57c:	0485                	addi	s1,s1,1
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     57e:	fe9913e3          	bne	s2,s1,564 <gettoken+0xf0>
  if (eq)
     582:	84ca                	mv	s1,s2
    ret = 'a';
     584:	06100a93          	li	s5,97
  if (eq)
     588:	f60b14e3          	bnez	s6,4f0 <gettoken+0x7c>
     58c:	b761                	j	514 <gettoken+0xa0>
      s++;
     58e:	0489                	addi	s1,s1,2
      ret = '+';
     590:	02b00a93          	li	s5,43
     594:	bfa1                	j	4ec <gettoken+0x78>
    ret = 'a';
     596:	06100a93          	li	s5,97
     59a:	bf89                	j	4ec <gettoken+0x78>
     59c:	06100a93          	li	s5,97
     5a0:	b7b1                	j	4ec <gettoken+0x78>
     5a2:	06100a93          	li	s5,97
  if (eq)
     5a6:	f40b15e3          	bnez	s6,4f0 <gettoken+0x7c>
     5aa:	b7ad                	j	514 <gettoken+0xa0>

00000000000005ac <peek>:

int
peek(char **ps, char *es, char *toks)
{
     5ac:	7139                	addi	sp,sp,-64
     5ae:	fc06                	sd	ra,56(sp)
     5b0:	f822                	sd	s0,48(sp)
     5b2:	f426                	sd	s1,40(sp)
     5b4:	f04a                	sd	s2,32(sp)
     5b6:	ec4e                	sd	s3,24(sp)
     5b8:	e852                	sd	s4,16(sp)
     5ba:	e456                	sd	s5,8(sp)
     5bc:	0080                	addi	s0,sp,64
     5be:	8a2a                	mv	s4,a0
     5c0:	892e                	mv	s2,a1
     5c2:	8ab2                	mv	s5,a2
  char *s;

  s = *ps;
     5c4:	6104                	ld	s1,0(a0)
  while (s < es && strchr(whitespace, *s))
     5c6:	00002997          	auipc	s3,0x2
     5ca:	a4298993          	addi	s3,s3,-1470 # 2008 <whitespace>
     5ce:	00b4fc63          	bgeu	s1,a1,5e6 <peek+0x3a>
     5d2:	0004c583          	lbu	a1,0(s1)
     5d6:	854e                	mv	a0,s3
     5d8:	6d4000ef          	jal	cac <strchr>
     5dc:	c509                	beqz	a0,5e6 <peek+0x3a>
    s++;
     5de:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     5e0:	fe9919e3          	bne	s2,s1,5d2 <peek+0x26>
     5e4:	84ca                	mv	s1,s2
  *ps = s;
     5e6:	009a3023          	sd	s1,0(s4)
  return *s && strchr(toks, *s);
     5ea:	0004c583          	lbu	a1,0(s1)
     5ee:	4501                	li	a0,0
     5f0:	e991                	bnez	a1,604 <peek+0x58>
}
     5f2:	70e2                	ld	ra,56(sp)
     5f4:	7442                	ld	s0,48(sp)
     5f6:	74a2                	ld	s1,40(sp)
     5f8:	7902                	ld	s2,32(sp)
     5fa:	69e2                	ld	s3,24(sp)
     5fc:	6a42                	ld	s4,16(sp)
     5fe:	6aa2                	ld	s5,8(sp)
     600:	6121                	addi	sp,sp,64
     602:	8082                	ret
  return *s && strchr(toks, *s);
     604:	8556                	mv	a0,s5
     606:	6a6000ef          	jal	cac <strchr>
     60a:	00a03533          	snez	a0,a0
     60e:	b7d5                	j	5f2 <peek+0x46>

0000000000000610 <parseredirs>:
  return cmd;
}

struct cmd *
parseredirs(struct cmd *cmd, char **ps, char *es)
{
     610:	7159                	addi	sp,sp,-112
     612:	f486                	sd	ra,104(sp)
     614:	f0a2                	sd	s0,96(sp)
     616:	eca6                	sd	s1,88(sp)
     618:	e8ca                	sd	s2,80(sp)
     61a:	e4ce                	sd	s3,72(sp)
     61c:	e0d2                	sd	s4,64(sp)
     61e:	fc56                	sd	s5,56(sp)
     620:	f85a                	sd	s6,48(sp)
     622:	f45e                	sd	s7,40(sp)
     624:	f062                	sd	s8,32(sp)
     626:	ec66                	sd	s9,24(sp)
     628:	1880                	addi	s0,sp,112
     62a:	8a2a                	mv	s4,a0
     62c:	89ae                	mv	s3,a1
     62e:	8932                	mv	s2,a2
  int tok;
  char *q, *eq;

  while (peek(ps, es, "<>")) {
     630:	00001b17          	auipc	s6,0x1
     634:	ef0b0b13          	addi	s6,s6,-272 # 1520 <malloc+0x16a>
    tok = gettoken(ps, es, 0, 0);
    if (gettoken(ps, es, &q, &eq) != 'a')
     638:	f9040c93          	addi	s9,s0,-112
     63c:	f9840c13          	addi	s8,s0,-104
     640:	06100b93          	li	s7,97
  while (peek(ps, es, "<>")) {
     644:	a00d                	j	666 <parseredirs+0x56>
      panic("missing file for redirection");
     646:	00001517          	auipc	a0,0x1
     64a:	eba50513          	addi	a0,a0,-326 # 1500 <malloc+0x14a>
     64e:	b61ff0ef          	jal	1ae <panic>
    switch (tok) {
    case '<':
      cmd = redircmd(cmd, q, eq, O_RDONLY, 0);
     652:	4701                	li	a4,0
     654:	4681                	li	a3,0
     656:	f9043603          	ld	a2,-112(s0)
     65a:	f9843583          	ld	a1,-104(s0)
     65e:	8552                	mv	a0,s4
     660:	d05ff0ef          	jal	364 <redircmd>
     664:	8a2a                	mv	s4,a0
    switch (tok) {
     666:	03c00a93          	li	s5,60
  while (peek(ps, es, "<>")) {
     66a:	865a                	mv	a2,s6
     66c:	85ca                	mv	a1,s2
     66e:	854e                	mv	a0,s3
     670:	f3dff0ef          	jal	5ac <peek>
     674:	c135                	beqz	a0,6d8 <parseredirs+0xc8>
    tok = gettoken(ps, es, 0, 0);
     676:	4681                	li	a3,0
     678:	4601                	li	a2,0
     67a:	85ca                	mv	a1,s2
     67c:	854e                	mv	a0,s3
     67e:	df7ff0ef          	jal	474 <gettoken>
     682:	84aa                	mv	s1,a0
    if (gettoken(ps, es, &q, &eq) != 'a')
     684:	86e6                	mv	a3,s9
     686:	8662                	mv	a2,s8
     688:	85ca                	mv	a1,s2
     68a:	854e                	mv	a0,s3
     68c:	de9ff0ef          	jal	474 <gettoken>
     690:	fb751be3          	bne	a0,s7,646 <parseredirs+0x36>
    switch (tok) {
     694:	fb548fe3          	beq	s1,s5,652 <parseredirs+0x42>
     698:	03e00793          	li	a5,62
     69c:	02f48263          	beq	s1,a5,6c0 <parseredirs+0xb0>
     6a0:	02b00793          	li	a5,43
     6a4:	fcf493e3          	bne	s1,a5,66a <parseredirs+0x5a>
      break;
    case '>':
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE | O_TRUNC, 1);
      break;
    case '+': // >>
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE, 1);
     6a8:	4705                	li	a4,1
     6aa:	20100693          	li	a3,513
     6ae:	f9043603          	ld	a2,-112(s0)
     6b2:	f9843583          	ld	a1,-104(s0)
     6b6:	8552                	mv	a0,s4
     6b8:	cadff0ef          	jal	364 <redircmd>
     6bc:	8a2a                	mv	s4,a0
      break;
     6be:	b765                	j	666 <parseredirs+0x56>
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE | O_TRUNC, 1);
     6c0:	4705                	li	a4,1
     6c2:	60100693          	li	a3,1537
     6c6:	f9043603          	ld	a2,-112(s0)
     6ca:	f9843583          	ld	a1,-104(s0)
     6ce:	8552                	mv	a0,s4
     6d0:	c95ff0ef          	jal	364 <redircmd>
     6d4:	8a2a                	mv	s4,a0
      break;
     6d6:	bf41                	j	666 <parseredirs+0x56>
    }
  }
  return cmd;
}
     6d8:	8552                	mv	a0,s4
     6da:	70a6                	ld	ra,104(sp)
     6dc:	7406                	ld	s0,96(sp)
     6de:	64e6                	ld	s1,88(sp)
     6e0:	6946                	ld	s2,80(sp)
     6e2:	69a6                	ld	s3,72(sp)
     6e4:	6a06                	ld	s4,64(sp)
     6e6:	7ae2                	ld	s5,56(sp)
     6e8:	7b42                	ld	s6,48(sp)
     6ea:	7ba2                	ld	s7,40(sp)
     6ec:	7c02                	ld	s8,32(sp)
     6ee:	6ce2                	ld	s9,24(sp)
     6f0:	6165                	addi	sp,sp,112
     6f2:	8082                	ret

00000000000006f4 <parseexec>:
  return cmd;
}

struct cmd *
parseexec(char **ps, char *es)
{
     6f4:	7119                	addi	sp,sp,-128
     6f6:	fc86                	sd	ra,120(sp)
     6f8:	f8a2                	sd	s0,112(sp)
     6fa:	f4a6                	sd	s1,104(sp)
     6fc:	e8d2                	sd	s4,80(sp)
     6fe:	e4d6                	sd	s5,72(sp)
     700:	0100                	addi	s0,sp,128
     702:	8a2a                	mv	s4,a0
     704:	8aae                	mv	s5,a1
  char *q, *eq;
  int tok, argc;
  struct execcmd *cmd;
  struct cmd *ret;

  if (peek(ps, es, "("))
     706:	00001617          	auipc	a2,0x1
     70a:	e2260613          	addi	a2,a2,-478 # 1528 <malloc+0x172>
     70e:	e9fff0ef          	jal	5ac <peek>
     712:	e121                	bnez	a0,752 <parseexec+0x5e>
     714:	f0ca                	sd	s2,96(sp)
     716:	ecce                	sd	s3,88(sp)
     718:	e0da                	sd	s6,64(sp)
     71a:	fc5e                	sd	s7,56(sp)
     71c:	f862                	sd	s8,48(sp)
     71e:	f466                	sd	s9,40(sp)
     720:	f06a                	sd	s10,32(sp)
     722:	ec6e                	sd	s11,24(sp)
     724:	892a                	mv	s2,a0
    return parseblock(ps, es);

  ret = execcmd();
     726:	c11ff0ef          	jal	336 <execcmd>
     72a:	89aa                	mv	s3,a0
     72c:	8daa                	mv	s11,a0
  cmd = (struct execcmd *)ret;

  argc = 0;
  ret = parseredirs(ret, ps, es);
     72e:	8656                	mv	a2,s5
     730:	85d2                	mv	a1,s4
     732:	edfff0ef          	jal	610 <parseredirs>
     736:	84aa                	mv	s1,a0
  while (!peek(ps, es, "|)&;")) {
     738:	09a1                	addi	s3,s3,8
     73a:	00001b17          	auipc	s6,0x1
     73e:	e0eb0b13          	addi	s6,s6,-498 # 1548 <malloc+0x192>
    if ((tok = gettoken(ps, es, &q, &eq)) == 0)
     742:	f8040c13          	addi	s8,s0,-128
     746:	f8840b93          	addi	s7,s0,-120
      break;
    if (tok != 'a')
     74a:	06100d13          	li	s10,97
      panic("syntax");
    cmd->argv[argc] = q;
    cmd->eargv[argc] = eq;
    argc++;
    if (argc >= MAXARGS)
     74e:	4ca9                	li	s9,10
  while (!peek(ps, es, "|)&;")) {
     750:	a81d                	j	786 <parseexec+0x92>
    return parseblock(ps, es);
     752:	85d6                	mv	a1,s5
     754:	8552                	mv	a0,s4
     756:	178000ef          	jal	8ce <parseblock>
     75a:	84aa                	mv	s1,a0
    ret = parseredirs(ret, ps, es);
  }
  cmd->argv[argc] = 0;
  cmd->eargv[argc] = 0;
  return ret;
}
     75c:	8526                	mv	a0,s1
     75e:	70e6                	ld	ra,120(sp)
     760:	7446                	ld	s0,112(sp)
     762:	74a6                	ld	s1,104(sp)
     764:	6a46                	ld	s4,80(sp)
     766:	6aa6                	ld	s5,72(sp)
     768:	6109                	addi	sp,sp,128
     76a:	8082                	ret
      panic("syntax");
     76c:	00001517          	auipc	a0,0x1
     770:	dc450513          	addi	a0,a0,-572 # 1530 <malloc+0x17a>
     774:	a3bff0ef          	jal	1ae <panic>
    if (argc >= MAXARGS)
     778:	09a1                	addi	s3,s3,8
    ret = parseredirs(ret, ps, es);
     77a:	8656                	mv	a2,s5
     77c:	85d2                	mv	a1,s4
     77e:	8526                	mv	a0,s1
     780:	e91ff0ef          	jal	610 <parseredirs>
     784:	84aa                	mv	s1,a0
  while (!peek(ps, es, "|)&;")) {
     786:	865a                	mv	a2,s6
     788:	85d6                	mv	a1,s5
     78a:	8552                	mv	a0,s4
     78c:	e21ff0ef          	jal	5ac <peek>
     790:	e91d                	bnez	a0,7c6 <parseexec+0xd2>
    if ((tok = gettoken(ps, es, &q, &eq)) == 0)
     792:	86e2                	mv	a3,s8
     794:	865e                	mv	a2,s7
     796:	85d6                	mv	a1,s5
     798:	8552                	mv	a0,s4
     79a:	cdbff0ef          	jal	474 <gettoken>
     79e:	c505                	beqz	a0,7c6 <parseexec+0xd2>
    if (tok != 'a')
     7a0:	fda516e3          	bne	a0,s10,76c <parseexec+0x78>
    cmd->argv[argc] = q;
     7a4:	f8843783          	ld	a5,-120(s0)
     7a8:	00f9b023          	sd	a5,0(s3)
    cmd->eargv[argc] = eq;
     7ac:	f8043783          	ld	a5,-128(s0)
     7b0:	04f9b823          	sd	a5,80(s3)
    argc++;
     7b4:	2905                	addiw	s2,s2,1
    if (argc >= MAXARGS)
     7b6:	fd9911e3          	bne	s2,s9,778 <parseexec+0x84>
      panic("too many args");
     7ba:	00001517          	auipc	a0,0x1
     7be:	d7e50513          	addi	a0,a0,-642 # 1538 <malloc+0x182>
     7c2:	9edff0ef          	jal	1ae <panic>
  cmd->argv[argc] = 0;
     7c6:	090e                	slli	s2,s2,0x3
     7c8:	012d87b3          	add	a5,s11,s2
     7cc:	0007b423          	sd	zero,8(a5)
  cmd->eargv[argc] = 0;
     7d0:	0407bc23          	sd	zero,88(a5)
     7d4:	7906                	ld	s2,96(sp)
     7d6:	69e6                	ld	s3,88(sp)
     7d8:	6b06                	ld	s6,64(sp)
     7da:	7be2                	ld	s7,56(sp)
     7dc:	7c42                	ld	s8,48(sp)
     7de:	7ca2                	ld	s9,40(sp)
     7e0:	7d02                	ld	s10,32(sp)
     7e2:	6de2                	ld	s11,24(sp)
  return ret;
     7e4:	bfa5                	j	75c <parseexec+0x68>

00000000000007e6 <parsepipe>:
{
     7e6:	7179                	addi	sp,sp,-48
     7e8:	f406                	sd	ra,40(sp)
     7ea:	f022                	sd	s0,32(sp)
     7ec:	ec26                	sd	s1,24(sp)
     7ee:	e84a                	sd	s2,16(sp)
     7f0:	e44e                	sd	s3,8(sp)
     7f2:	e052                	sd	s4,0(sp)
     7f4:	1800                	addi	s0,sp,48
     7f6:	892a                	mv	s2,a0
     7f8:	8a2a                	mv	s4,a0
     7fa:	84ae                	mv	s1,a1
  cmd = parseexec(ps, es);
     7fc:	ef9ff0ef          	jal	6f4 <parseexec>
     800:	89aa                	mv	s3,a0
  if (peek(ps, es, "|")) {
     802:	00001617          	auipc	a2,0x1
     806:	d4e60613          	addi	a2,a2,-690 # 1550 <malloc+0x19a>
     80a:	85a6                	mv	a1,s1
     80c:	854a                	mv	a0,s2
     80e:	d9fff0ef          	jal	5ac <peek>
     812:	e911                	bnez	a0,826 <parsepipe+0x40>
}
     814:	854e                	mv	a0,s3
     816:	70a2                	ld	ra,40(sp)
     818:	7402                	ld	s0,32(sp)
     81a:	64e2                	ld	s1,24(sp)
     81c:	6942                	ld	s2,16(sp)
     81e:	69a2                	ld	s3,8(sp)
     820:	6a02                	ld	s4,0(sp)
     822:	6145                	addi	sp,sp,48
     824:	8082                	ret
    gettoken(ps, es, 0, 0);
     826:	4681                	li	a3,0
     828:	4601                	li	a2,0
     82a:	85a6                	mv	a1,s1
     82c:	8552                	mv	a0,s4
     82e:	c47ff0ef          	jal	474 <gettoken>
    cmd = pipecmd(cmd, parsepipe(ps, es));
     832:	85a6                	mv	a1,s1
     834:	8552                	mv	a0,s4
     836:	fb1ff0ef          	jal	7e6 <parsepipe>
     83a:	85aa                	mv	a1,a0
     83c:	854e                	mv	a0,s3
     83e:	b87ff0ef          	jal	3c4 <pipecmd>
     842:	89aa                	mv	s3,a0
  return cmd;
     844:	bfc1                	j	814 <parsepipe+0x2e>

0000000000000846 <parseline>:
{
     846:	7179                	addi	sp,sp,-48
     848:	f406                	sd	ra,40(sp)
     84a:	f022                	sd	s0,32(sp)
     84c:	ec26                	sd	s1,24(sp)
     84e:	e84a                	sd	s2,16(sp)
     850:	e44e                	sd	s3,8(sp)
     852:	e052                	sd	s4,0(sp)
     854:	1800                	addi	s0,sp,48
     856:	892a                	mv	s2,a0
     858:	89ae                	mv	s3,a1
  cmd = parsepipe(ps, es);
     85a:	f8dff0ef          	jal	7e6 <parsepipe>
     85e:	84aa                	mv	s1,a0
  while (peek(ps, es, "&")) {
     860:	00001a17          	auipc	s4,0x1
     864:	cf8a0a13          	addi	s4,s4,-776 # 1558 <malloc+0x1a2>
     868:	a819                	j	87e <parseline+0x38>
    gettoken(ps, es, 0, 0);
     86a:	4681                	li	a3,0
     86c:	4601                	li	a2,0
     86e:	85ce                	mv	a1,s3
     870:	854a                	mv	a0,s2
     872:	c03ff0ef          	jal	474 <gettoken>
    cmd = backcmd(cmd);
     876:	8526                	mv	a0,s1
     878:	bc9ff0ef          	jal	440 <backcmd>
     87c:	84aa                	mv	s1,a0
  while (peek(ps, es, "&")) {
     87e:	8652                	mv	a2,s4
     880:	85ce                	mv	a1,s3
     882:	854a                	mv	a0,s2
     884:	d29ff0ef          	jal	5ac <peek>
     888:	f16d                	bnez	a0,86a <parseline+0x24>
  if (peek(ps, es, ";")) {
     88a:	00001617          	auipc	a2,0x1
     88e:	cd660613          	addi	a2,a2,-810 # 1560 <malloc+0x1aa>
     892:	85ce                	mv	a1,s3
     894:	854a                	mv	a0,s2
     896:	d17ff0ef          	jal	5ac <peek>
     89a:	e911                	bnez	a0,8ae <parseline+0x68>
}
     89c:	8526                	mv	a0,s1
     89e:	70a2                	ld	ra,40(sp)
     8a0:	7402                	ld	s0,32(sp)
     8a2:	64e2                	ld	s1,24(sp)
     8a4:	6942                	ld	s2,16(sp)
     8a6:	69a2                	ld	s3,8(sp)
     8a8:	6a02                	ld	s4,0(sp)
     8aa:	6145                	addi	sp,sp,48
     8ac:	8082                	ret
    gettoken(ps, es, 0, 0);
     8ae:	4681                	li	a3,0
     8b0:	4601                	li	a2,0
     8b2:	85ce                	mv	a1,s3
     8b4:	854a                	mv	a0,s2
     8b6:	bbfff0ef          	jal	474 <gettoken>
    cmd = listcmd(cmd, parseline(ps, es));
     8ba:	85ce                	mv	a1,s3
     8bc:	854a                	mv	a0,s2
     8be:	f89ff0ef          	jal	846 <parseline>
     8c2:	85aa                	mv	a1,a0
     8c4:	8526                	mv	a0,s1
     8c6:	b3dff0ef          	jal	402 <listcmd>
     8ca:	84aa                	mv	s1,a0
  return cmd;
     8cc:	bfc1                	j	89c <parseline+0x56>

00000000000008ce <parseblock>:
{
     8ce:	7179                	addi	sp,sp,-48
     8d0:	f406                	sd	ra,40(sp)
     8d2:	f022                	sd	s0,32(sp)
     8d4:	ec26                	sd	s1,24(sp)
     8d6:	e84a                	sd	s2,16(sp)
     8d8:	e44e                	sd	s3,8(sp)
     8da:	1800                	addi	s0,sp,48
     8dc:	84aa                	mv	s1,a0
     8de:	892e                	mv	s2,a1
  if (!peek(ps, es, "("))
     8e0:	00001617          	auipc	a2,0x1
     8e4:	c4860613          	addi	a2,a2,-952 # 1528 <malloc+0x172>
     8e8:	cc5ff0ef          	jal	5ac <peek>
     8ec:	c539                	beqz	a0,93a <parseblock+0x6c>
  gettoken(ps, es, 0, 0);
     8ee:	4681                	li	a3,0
     8f0:	4601                	li	a2,0
     8f2:	85ca                	mv	a1,s2
     8f4:	8526                	mv	a0,s1
     8f6:	b7fff0ef          	jal	474 <gettoken>
  cmd = parseline(ps, es);
     8fa:	85ca                	mv	a1,s2
     8fc:	8526                	mv	a0,s1
     8fe:	f49ff0ef          	jal	846 <parseline>
     902:	89aa                	mv	s3,a0
  if (!peek(ps, es, ")"))
     904:	00001617          	auipc	a2,0x1
     908:	c7460613          	addi	a2,a2,-908 # 1578 <malloc+0x1c2>
     90c:	85ca                	mv	a1,s2
     90e:	8526                	mv	a0,s1
     910:	c9dff0ef          	jal	5ac <peek>
     914:	c90d                	beqz	a0,946 <parseblock+0x78>
  gettoken(ps, es, 0, 0);
     916:	4681                	li	a3,0
     918:	4601                	li	a2,0
     91a:	85ca                	mv	a1,s2
     91c:	8526                	mv	a0,s1
     91e:	b57ff0ef          	jal	474 <gettoken>
  cmd = parseredirs(cmd, ps, es);
     922:	864a                	mv	a2,s2
     924:	85a6                	mv	a1,s1
     926:	854e                	mv	a0,s3
     928:	ce9ff0ef          	jal	610 <parseredirs>
}
     92c:	70a2                	ld	ra,40(sp)
     92e:	7402                	ld	s0,32(sp)
     930:	64e2                	ld	s1,24(sp)
     932:	6942                	ld	s2,16(sp)
     934:	69a2                	ld	s3,8(sp)
     936:	6145                	addi	sp,sp,48
     938:	8082                	ret
    panic("parseblock");
     93a:	00001517          	auipc	a0,0x1
     93e:	c2e50513          	addi	a0,a0,-978 # 1568 <malloc+0x1b2>
     942:	86dff0ef          	jal	1ae <panic>
    panic("syntax - missing )");
     946:	00001517          	auipc	a0,0x1
     94a:	c3a50513          	addi	a0,a0,-966 # 1580 <malloc+0x1ca>
     94e:	861ff0ef          	jal	1ae <panic>

0000000000000952 <nulterminate>:

// NUL-terminate all the counted strings.
struct cmd *
nulterminate(struct cmd *cmd)
{
     952:	1101                	addi	sp,sp,-32
     954:	ec06                	sd	ra,24(sp)
     956:	e822                	sd	s0,16(sp)
     958:	e426                	sd	s1,8(sp)
     95a:	1000                	addi	s0,sp,32
     95c:	84aa                	mv	s1,a0
  struct execcmd *ecmd;
  struct listcmd *lcmd;
  struct pipecmd *pcmd;
  struct redircmd *rcmd;

  if (cmd == 0)
     95e:	c131                	beqz	a0,9a2 <nulterminate+0x50>
    return 0;

  switch (cmd->type) {
     960:	4118                	lw	a4,0(a0)
     962:	4795                	li	a5,5
     964:	02e7ef63          	bltu	a5,a4,9a2 <nulterminate+0x50>
     968:	00056783          	lwu	a5,0(a0)
     96c:	078a                	slli	a5,a5,0x2
     96e:	00001717          	auipc	a4,0x1
     972:	cca70713          	addi	a4,a4,-822 # 1638 <malloc+0x282>
     976:	97ba                	add	a5,a5,a4
     978:	439c                	lw	a5,0(a5)
     97a:	97ba                	add	a5,a5,a4
     97c:	8782                	jr	a5
  case EXEC:
    ecmd = (struct execcmd *)cmd;
    for (i = 0; ecmd->argv[i]; i++)
     97e:	651c                	ld	a5,8(a0)
     980:	c38d                	beqz	a5,9a2 <nulterminate+0x50>
     982:	01050793          	addi	a5,a0,16
      *ecmd->eargv[i] = 0;
     986:	67b8                	ld	a4,72(a5)
     988:	00070023          	sb	zero,0(a4)
    for (i = 0; ecmd->argv[i]; i++)
     98c:	07a1                	addi	a5,a5,8
     98e:	ff87b703          	ld	a4,-8(a5)
     992:	fb75                	bnez	a4,986 <nulterminate+0x34>
     994:	a039                	j	9a2 <nulterminate+0x50>
    break;

  case REDIR:
    rcmd = (struct redircmd *)cmd;
    nulterminate(rcmd->cmd);
     996:	6508                	ld	a0,8(a0)
     998:	fbbff0ef          	jal	952 <nulterminate>
    *rcmd->efile = 0;
     99c:	6c9c                	ld	a5,24(s1)
     99e:	00078023          	sb	zero,0(a5)
    bcmd = (struct backcmd *)cmd;
    nulterminate(bcmd->cmd);
    break;
  }
  return cmd;
}
     9a2:	8526                	mv	a0,s1
     9a4:	60e2                	ld	ra,24(sp)
     9a6:	6442                	ld	s0,16(sp)
     9a8:	64a2                	ld	s1,8(sp)
     9aa:	6105                	addi	sp,sp,32
     9ac:	8082                	ret
    nulterminate(pcmd->left);
     9ae:	6508                	ld	a0,8(a0)
     9b0:	fa3ff0ef          	jal	952 <nulterminate>
    nulterminate(pcmd->right);
     9b4:	6888                	ld	a0,16(s1)
     9b6:	f9dff0ef          	jal	952 <nulterminate>
    break;
     9ba:	b7e5                	j	9a2 <nulterminate+0x50>
    nulterminate(lcmd->left);
     9bc:	6508                	ld	a0,8(a0)
     9be:	f95ff0ef          	jal	952 <nulterminate>
    nulterminate(lcmd->right);
     9c2:	6888                	ld	a0,16(s1)
     9c4:	f8fff0ef          	jal	952 <nulterminate>
    break;
     9c8:	bfe9                	j	9a2 <nulterminate+0x50>
    nulterminate(bcmd->cmd);
     9ca:	6508                	ld	a0,8(a0)
     9cc:	f87ff0ef          	jal	952 <nulterminate>
    break;
     9d0:	bfc9                	j	9a2 <nulterminate+0x50>

00000000000009d2 <parsecmd>:
{
     9d2:	7139                	addi	sp,sp,-64
     9d4:	fc06                	sd	ra,56(sp)
     9d6:	f822                	sd	s0,48(sp)
     9d8:	f426                	sd	s1,40(sp)
     9da:	f04a                	sd	s2,32(sp)
     9dc:	ec4e                	sd	s3,24(sp)
     9de:	0080                	addi	s0,sp,64
     9e0:	fca43423          	sd	a0,-56(s0)
  es = s + strlen(s);
     9e4:	84aa                	mv	s1,a0
     9e6:	274000ef          	jal	c5a <strlen>
     9ea:	1502                	slli	a0,a0,0x20
     9ec:	9101                	srli	a0,a0,0x20
     9ee:	94aa                	add	s1,s1,a0
  cmd = parseline(&s, es);
     9f0:	fc840913          	addi	s2,s0,-56
     9f4:	85a6                	mv	a1,s1
     9f6:	854a                	mv	a0,s2
     9f8:	e4fff0ef          	jal	846 <parseline>
     9fc:	89aa                	mv	s3,a0
  peek(&s, es, "");
     9fe:	00001617          	auipc	a2,0x1
     a02:	bd260613          	addi	a2,a2,-1070 # 15d0 <malloc+0x21a>
     a06:	85a6                	mv	a1,s1
     a08:	854a                	mv	a0,s2
     a0a:	ba3ff0ef          	jal	5ac <peek>
  if (s != es) {
     a0e:	fc843603          	ld	a2,-56(s0)
     a12:	00961d63          	bne	a2,s1,a2c <parsecmd+0x5a>
  nulterminate(cmd);
     a16:	854e                	mv	a0,s3
     a18:	f3bff0ef          	jal	952 <nulterminate>
}
     a1c:	854e                	mv	a0,s3
     a1e:	70e2                	ld	ra,56(sp)
     a20:	7442                	ld	s0,48(sp)
     a22:	74a2                	ld	s1,40(sp)
     a24:	7902                	ld	s2,32(sp)
     a26:	69e2                	ld	s3,24(sp)
     a28:	6121                	addi	sp,sp,64
     a2a:	8082                	ret
    fprintf(2, "leftovers: %s\n", s);
     a2c:	00001597          	auipc	a1,0x1
     a30:	b6c58593          	addi	a1,a1,-1172 # 1598 <malloc+0x1e2>
     a34:	4509                	li	a0,2
     a36:	09f000ef          	jal	12d4 <fprintf>
    panic("syntax");
     a3a:	00001517          	auipc	a0,0x1
     a3e:	af650513          	addi	a0,a0,-1290 # 1530 <malloc+0x17a>
     a42:	f6cff0ef          	jal	1ae <panic>

0000000000000a46 <main>:
{
     a46:	7131                	addi	sp,sp,-192
     a48:	fd06                	sd	ra,184(sp)
     a4a:	f922                	sd	s0,176(sp)
     a4c:	f526                	sd	s1,168(sp)
     a4e:	f14a                	sd	s2,160(sp)
     a50:	ed4e                	sd	s3,152(sp)
     a52:	e952                	sd	s4,144(sp)
     a54:	e556                	sd	s5,136(sp)
     a56:	e15a                	sd	s6,128(sp)
     a58:	fcde                	sd	s7,120(sp)
     a5a:	f8e2                	sd	s8,112(sp)
     a5c:	0180                	addi	s0,sp,192
  while ((fd = open("console", O_RDWR)) >= 0) {
     a5e:	4489                	li	s1,2
     a60:	00001917          	auipc	s2,0x1
     a64:	b4890913          	addi	s2,s2,-1208 # 15a8 <malloc+0x1f2>
     a68:	85a6                	mv	a1,s1
     a6a:	854a                	mv	a0,s2
     a6c:	484000ef          	jal	ef0 <open>
     a70:	00054663          	bltz	a0,a7c <main+0x36>
    if (fd >= 3) {
     a74:	fea4dae3          	bge	s1,a0,a68 <main+0x22>
      close(fd);
     a78:	460000ef          	jal	ed8 <close>
  while (getcmd(buf, sizeof(buf)) >= 0) {
     a7c:	06400913          	li	s2,100
     a80:	00002997          	auipc	s3,0x2
     a84:	98898993          	addi	s3,s3,-1656 # 2408 <buf.0>
    while (*cmd == ' ' || *cmd == '\t')
     a88:	00001a97          	auipc	s5,0x1
     a8c:	598a8a93          	addi	s5,s5,1432 # 2020 <history>
    if (*cmd == '\n')
     a90:	4a29                	li	s4,10
    if (cmd[0] == '!') {
     a92:	02100b13          	li	s6,33
    if (strcmp(cmd, "history\n") == 0) {
     a96:	00001b97          	auipc	s7,0x1
     a9a:	b62b8b93          	addi	s7,s7,-1182 # 15f8 <malloc+0x242>
      if (cmd[0] == 'c' && cmd[1] == 'd' && cmd[2] == ' ') {
     a9e:	06300c13          	li	s8,99
     aa2:	a055                	j	b46 <main+0x100>
       while (cmd[i] >= '0' && cmd[i] <= '9') {
     aa4:	0014c783          	lbu	a5,1(s1)
     aa8:	fd07871b          	addiw	a4,a5,-48
     aac:	0ff77713          	zext.b	a4,a4
     ab0:	46a5                	li	a3,9
     ab2:	06e6e363          	bltu	a3,a4,b18 <main+0xd2>
     ab6:	8826                	mv	a6,s1
     ab8:	0489                	addi	s1,s1,2
    int number = 0;
     aba:	4681                	li	a3,0
       while (cmd[i] >= '0' && cmd[i] <= '9') {
     abc:	45a5                	li	a1,9
            number = number * 10 + (cmd[i] - '0');
     abe:	0026951b          	slliw	a0,a3,0x2
     ac2:	9d35                	addw	a0,a0,a3
     ac4:	0015151b          	slliw	a0,a0,0x1
     ac8:	fd07879b          	addiw	a5,a5,-48
     acc:	9d3d                	addw	a0,a0,a5
     ace:	86aa                	mv	a3,a0
       while (cmd[i] >= '0' && cmd[i] <= '9') {
     ad0:	0004c783          	lbu	a5,0(s1)
     ad4:	8626                	mv	a2,s1
     ad6:	0485                	addi	s1,s1,1
     ad8:	fd07871b          	addiw	a4,a5,-48
     adc:	0ff77713          	zext.b	a4,a4
     ae0:	fce5ffe3          	bgeu	a1,a4,abe <main+0x78>
       if (i == 1 || (cmd[i] != '\n' && cmd[i] != 0)) {
     ae4:	4106063b          	subw	a2,a2,a6
     ae8:	4705                	li	a4,1
     aea:	02e60763          	beq	a2,a4,b18 <main+0xd2>
     aee:	ff678713          	addi	a4,a5,-10
     af2:	c311                	beqz	a4,af6 <main+0xb0>
     af4:	e395                	bnez	a5,b18 <main+0xd2>
      oldcmd = get_history(number);
     af6:	e7cff0ef          	jal	172 <get_history>
     afa:	85aa                	mv	a1,a0
      if (oldcmd == 0) {
     afc:	c50d                	beqz	a0,b26 <main+0xe0>
      strcpy(recall, oldcmd);
     afe:	f4840493          	addi	s1,s0,-184
     b02:	8526                	mv	a0,s1
     b04:	106000ef          	jal	c0a <strcpy>
      printf("%s\n", cmd);
     b08:	85a6                	mv	a1,s1
     b0a:	00001517          	auipc	a0,0x1
     b0e:	9b650513          	addi	a0,a0,-1610 # 14c0 <malloc+0x10a>
     b12:	7ec000ef          	jal	12fe <printf>
     b16:	a89d                	j	b8c <main+0x146>
           printf("history: invalid command number\n");
     b18:	00001517          	auipc	a0,0x1
     b1c:	a9850513          	addi	a0,a0,-1384 # 15b0 <malloc+0x1fa>
     b20:	7de000ef          	jal	12fe <printf>
           continue;
     b24:	a00d                	j	b46 <main+0x100>
         printf("history: no such command\n");
     b26:	00001517          	auipc	a0,0x1
     b2a:	ab250513          	addi	a0,a0,-1358 # 15d8 <malloc+0x222>
     b2e:	7d0000ef          	jal	12fe <printf>
         continue;
     b32:	a811                	j	b46 <main+0x100>
      print_history();
     b34:	ddcff0ef          	jal	110 <print_history>
      continue;
     b38:	a039                	j	b46 <main+0x100>
        if (fork1() == 0)
     b3a:	e92ff0ef          	jal	1cc <fork1>
     b3e:	c555                	beqz	a0,bea <main+0x1a4>
        wait(0);
     b40:	4501                	li	a0,0
     b42:	376000ef          	jal	eb8 <wait>
  while (getcmd(buf, sizeof(buf)) >= 0) {
     b46:	85ca                	mv	a1,s2
     b48:	854e                	mv	a0,s3
     b4a:	cb6ff0ef          	jal	0 <getcmd>
     b4e:	0a054363          	bltz	a0,bf4 <main+0x1ae>
    while (*cmd == ' ' || *cmd == '\t')
     b52:	3e8ac783          	lbu	a5,1000(s5)
     b56:	fe078713          	addi	a4,a5,-32
     b5a:	cb01                	beqz	a4,b6a <main+0x124>
     b5c:	ff778713          	addi	a4,a5,-9
    char *cmd = buf;
     b60:	00002497          	auipc	s1,0x2
     b64:	8a848493          	addi	s1,s1,-1880 # 2408 <buf.0>
    while (*cmd == ' ' || *cmd == '\t')
     b68:	ef11                	bnez	a4,b84 <main+0x13e>
    char *cmd = buf;
     b6a:	00002497          	auipc	s1,0x2
     b6e:	89e48493          	addi	s1,s1,-1890 # 2408 <buf.0>
      cmd++;
     b72:	0485                	addi	s1,s1,1
    while (*cmd == ' ' || *cmd == '\t')
     b74:	0004c783          	lbu	a5,0(s1)
     b78:	fe078713          	addi	a4,a5,-32
     b7c:	db7d                	beqz	a4,b72 <main+0x12c>
     b7e:	ff778713          	addi	a4,a5,-9
     b82:	db65                	beqz	a4,b72 <main+0x12c>
    if (*cmd == '\n')
     b84:	fd4781e3          	beq	a5,s4,b46 <main+0x100>
    if (cmd[0] == '!') {
     b88:	f1678ee3          	beq	a5,s6,aa4 <main+0x5e>
    if (strcmp(cmd, "history\n") == 0) {
     b8c:	85de                	mv	a1,s7
     b8e:	8526                	mv	a0,s1
     b90:	09a000ef          	jal	c2a <strcmp>
     b94:	d145                	beqz	a0,b34 <main+0xee>
    add_history(cmd);
     b96:	8526                	mv	a0,s1
     b98:	cb2ff0ef          	jal	4a <add_history>
      if (cmd[0] == 'c' && cmd[1] == 'd' && cmd[2] == ' ') {
     b9c:	0004c783          	lbu	a5,0(s1)
     ba0:	f9879de3          	bne	a5,s8,b3a <main+0xf4>
     ba4:	0014c783          	lbu	a5,1(s1)
     ba8:	f92799e3          	bne	a5,s2,b3a <main+0xf4>
     bac:	0024c703          	lbu	a4,2(s1)
     bb0:	02000793          	li	a5,32
     bb4:	f8f713e3          	bne	a4,a5,b3a <main+0xf4>
        cmd[strlen(cmd) - 1] = 0;
     bb8:	8526                	mv	a0,s1
     bba:	0a0000ef          	jal	c5a <strlen>
     bbe:	fff5079b          	addiw	a5,a0,-1
     bc2:	1782                	slli	a5,a5,0x20
     bc4:	9381                	srli	a5,a5,0x20
     bc6:	97a6                	add	a5,a5,s1
     bc8:	00078023          	sb	zero,0(a5)
        if (chdir(cmd + 3) < 0)
     bcc:	048d                	addi	s1,s1,3
     bce:	8526                	mv	a0,s1
     bd0:	350000ef          	jal	f20 <chdir>
     bd4:	f60559e3          	bgez	a0,b46 <main+0x100>
          fprintf(2, "cannot cd %s\n", cmd + 3);
     bd8:	8626                	mv	a2,s1
     bda:	00001597          	auipc	a1,0x1
     bde:	a2e58593          	addi	a1,a1,-1490 # 1608 <malloc+0x252>
     be2:	4509                	li	a0,2
     be4:	6f0000ef          	jal	12d4 <fprintf>
     be8:	bfb9                	j	b46 <main+0x100>
          runcmd(parsecmd(cmd));
     bea:	8526                	mv	a0,s1
     bec:	de7ff0ef          	jal	9d2 <parsecmd>
     bf0:	e02ff0ef          	jal	1f2 <runcmd>
    exit(0);
     bf4:	4501                	li	a0,0
     bf6:	2ba000ef          	jal	eb0 <exit>

0000000000000bfa <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     bfa:	1141                	addi	sp,sp,-16
     bfc:	e406                	sd	ra,8(sp)
     bfe:	e022                	sd	s0,0(sp)
     c00:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     c02:	e45ff0ef          	jal	a46 <main>
  exit(r);
     c06:	2aa000ef          	jal	eb0 <exit>

0000000000000c0a <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     c0a:	1141                	addi	sp,sp,-16
     c0c:	e406                	sd	ra,8(sp)
     c0e:	e022                	sd	s0,0(sp)
     c10:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     c12:	87aa                	mv	a5,a0
     c14:	0585                	addi	a1,a1,1
     c16:	0785                	addi	a5,a5,1
     c18:	fff5c703          	lbu	a4,-1(a1)
     c1c:	fee78fa3          	sb	a4,-1(a5)
     c20:	fb75                	bnez	a4,c14 <strcpy+0xa>
    ;
  return os;
}
     c22:	60a2                	ld	ra,8(sp)
     c24:	6402                	ld	s0,0(sp)
     c26:	0141                	addi	sp,sp,16
     c28:	8082                	ret

0000000000000c2a <strcmp>:

int
strcmp(const char *p, const char *q)
{
     c2a:	1141                	addi	sp,sp,-16
     c2c:	e406                	sd	ra,8(sp)
     c2e:	e022                	sd	s0,0(sp)
     c30:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     c32:	00054783          	lbu	a5,0(a0)
     c36:	cb91                	beqz	a5,c4a <strcmp+0x20>
     c38:	0005c703          	lbu	a4,0(a1)
     c3c:	00f71763          	bne	a4,a5,c4a <strcmp+0x20>
    p++, q++;
     c40:	0505                	addi	a0,a0,1
     c42:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     c44:	00054783          	lbu	a5,0(a0)
     c48:	fbe5                	bnez	a5,c38 <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     c4a:	0005c503          	lbu	a0,0(a1)
}
     c4e:	40a7853b          	subw	a0,a5,a0
     c52:	60a2                	ld	ra,8(sp)
     c54:	6402                	ld	s0,0(sp)
     c56:	0141                	addi	sp,sp,16
     c58:	8082                	ret

0000000000000c5a <strlen>:

uint
strlen(const char *s)
{
     c5a:	1141                	addi	sp,sp,-16
     c5c:	e406                	sd	ra,8(sp)
     c5e:	e022                	sd	s0,0(sp)
     c60:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     c62:	00054783          	lbu	a5,0(a0)
     c66:	cf91                	beqz	a5,c82 <strlen+0x28>
     c68:	00150793          	addi	a5,a0,1
     c6c:	86be                	mv	a3,a5
     c6e:	0785                	addi	a5,a5,1
     c70:	fff7c703          	lbu	a4,-1(a5)
     c74:	ff65                	bnez	a4,c6c <strlen+0x12>
     c76:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     c7a:	60a2                	ld	ra,8(sp)
     c7c:	6402                	ld	s0,0(sp)
     c7e:	0141                	addi	sp,sp,16
     c80:	8082                	ret
  for (n = 0; s[n]; n++)
     c82:	4501                	li	a0,0
     c84:	bfdd                	j	c7a <strlen+0x20>

0000000000000c86 <memset>:

void *
memset(void *dst, int c, uint n)
{
     c86:	1141                	addi	sp,sp,-16
     c88:	e406                	sd	ra,8(sp)
     c8a:	e022                	sd	s0,0(sp)
     c8c:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     c8e:	ca19                	beqz	a2,ca4 <memset+0x1e>
     c90:	87aa                	mv	a5,a0
     c92:	1602                	slli	a2,a2,0x20
     c94:	9201                	srli	a2,a2,0x20
     c96:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     c9a:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     c9e:	0785                	addi	a5,a5,1
     ca0:	fee79de3          	bne	a5,a4,c9a <memset+0x14>
  }
  return dst;
}
     ca4:	60a2                	ld	ra,8(sp)
     ca6:	6402                	ld	s0,0(sp)
     ca8:	0141                	addi	sp,sp,16
     caa:	8082                	ret

0000000000000cac <strchr>:

char *
strchr(const char *s, char c)
{
     cac:	1141                	addi	sp,sp,-16
     cae:	e406                	sd	ra,8(sp)
     cb0:	e022                	sd	s0,0(sp)
     cb2:	0800                	addi	s0,sp,16
  for (; *s; s++)
     cb4:	00054783          	lbu	a5,0(a0)
     cb8:	cf81                	beqz	a5,cd0 <strchr+0x24>
    if (*s == c)
     cba:	00f58763          	beq	a1,a5,cc8 <strchr+0x1c>
  for (; *s; s++)
     cbe:	0505                	addi	a0,a0,1
     cc0:	00054783          	lbu	a5,0(a0)
     cc4:	fbfd                	bnez	a5,cba <strchr+0xe>
      return (char *)s;
  return 0;
     cc6:	4501                	li	a0,0
}
     cc8:	60a2                	ld	ra,8(sp)
     cca:	6402                	ld	s0,0(sp)
     ccc:	0141                	addi	sp,sp,16
     cce:	8082                	ret
  return 0;
     cd0:	4501                	li	a0,0
     cd2:	bfdd                	j	cc8 <strchr+0x1c>

0000000000000cd4 <gets>:

char *
gets(char *buf, int max)
{
     cd4:	711d                	addi	sp,sp,-96
     cd6:	ec86                	sd	ra,88(sp)
     cd8:	e8a2                	sd	s0,80(sp)
     cda:	e4a6                	sd	s1,72(sp)
     cdc:	e0ca                	sd	s2,64(sp)
     cde:	fc4e                	sd	s3,56(sp)
     ce0:	f852                	sd	s4,48(sp)
     ce2:	f456                	sd	s5,40(sp)
     ce4:	f05a                	sd	s6,32(sp)
     ce6:	ec5e                	sd	s7,24(sp)
     ce8:	e862                	sd	s8,16(sp)
     cea:	1080                	addi	s0,sp,96
     cec:	8baa                	mv	s7,a0
     cee:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     cf0:	892a                	mv	s2,a0
     cf2:	4481                	li	s1,0
    cc = read(0, &c, 1);
     cf4:	faf40b13          	addi	s6,s0,-81
     cf8:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     cfa:	8c26                	mv	s8,s1
     cfc:	0014899b          	addiw	s3,s1,1
     d00:	84ce                	mv	s1,s3
     d02:	0349d463          	bge	s3,s4,d2a <gets+0x56>
    cc = read(0, &c, 1);
     d06:	8656                	mv	a2,s5
     d08:	85da                	mv	a1,s6
     d0a:	4501                	li	a0,0
     d0c:	1bc000ef          	jal	ec8 <read>
    if (cc < 1)
     d10:	00a05d63          	blez	a0,d2a <gets+0x56>
      break;
    buf[i++] = c;
     d14:	faf44783          	lbu	a5,-81(s0)
     d18:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     d1c:	0905                	addi	s2,s2,1
     d1e:	ff678713          	addi	a4,a5,-10
     d22:	c319                	beqz	a4,d28 <gets+0x54>
     d24:	17cd                	addi	a5,a5,-13
     d26:	fbf1                	bnez	a5,cfa <gets+0x26>
    buf[i++] = c;
     d28:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     d2a:	9c5e                	add	s8,s8,s7
     d2c:	000c0023          	sb	zero,0(s8)
  return buf;
}
     d30:	855e                	mv	a0,s7
     d32:	60e6                	ld	ra,88(sp)
     d34:	6446                	ld	s0,80(sp)
     d36:	64a6                	ld	s1,72(sp)
     d38:	6906                	ld	s2,64(sp)
     d3a:	79e2                	ld	s3,56(sp)
     d3c:	7a42                	ld	s4,48(sp)
     d3e:	7aa2                	ld	s5,40(sp)
     d40:	7b02                	ld	s6,32(sp)
     d42:	6be2                	ld	s7,24(sp)
     d44:	6c42                	ld	s8,16(sp)
     d46:	6125                	addi	sp,sp,96
     d48:	8082                	ret

0000000000000d4a <stat>:

int
stat(const char *n, struct stat *st)
{
     d4a:	1101                	addi	sp,sp,-32
     d4c:	ec06                	sd	ra,24(sp)
     d4e:	e822                	sd	s0,16(sp)
     d50:	e04a                	sd	s2,0(sp)
     d52:	1000                	addi	s0,sp,32
     d54:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     d56:	4581                	li	a1,0
     d58:	198000ef          	jal	ef0 <open>
  if (fd < 0)
     d5c:	02054263          	bltz	a0,d80 <stat+0x36>
     d60:	e426                	sd	s1,8(sp)
     d62:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     d64:	85ca                	mv	a1,s2
     d66:	1a2000ef          	jal	f08 <fstat>
     d6a:	892a                	mv	s2,a0
  close(fd);
     d6c:	8526                	mv	a0,s1
     d6e:	16a000ef          	jal	ed8 <close>
  return r;
     d72:	64a2                	ld	s1,8(sp)
}
     d74:	854a                	mv	a0,s2
     d76:	60e2                	ld	ra,24(sp)
     d78:	6442                	ld	s0,16(sp)
     d7a:	6902                	ld	s2,0(sp)
     d7c:	6105                	addi	sp,sp,32
     d7e:	8082                	ret
    return -1;
     d80:	57fd                	li	a5,-1
     d82:	893e                	mv	s2,a5
     d84:	bfc5                	j	d74 <stat+0x2a>

0000000000000d86 <atoi>:

int
atoi(const char *s)
{
     d86:	1141                	addi	sp,sp,-16
     d88:	e406                	sd	ra,8(sp)
     d8a:	e022                	sd	s0,0(sp)
     d8c:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     d8e:	00054683          	lbu	a3,0(a0)
     d92:	fd06879b          	addiw	a5,a3,-48
     d96:	0ff7f793          	zext.b	a5,a5
     d9a:	4625                	li	a2,9
     d9c:	02f66963          	bltu	a2,a5,dce <atoi+0x48>
     da0:	872a                	mv	a4,a0
  n = 0;
     da2:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     da4:	0705                	addi	a4,a4,1
     da6:	0025179b          	slliw	a5,a0,0x2
     daa:	9fa9                	addw	a5,a5,a0
     dac:	0017979b          	slliw	a5,a5,0x1
     db0:	9fb5                	addw	a5,a5,a3
     db2:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     db6:	00074683          	lbu	a3,0(a4)
     dba:	fd06879b          	addiw	a5,a3,-48
     dbe:	0ff7f793          	zext.b	a5,a5
     dc2:	fef671e3          	bgeu	a2,a5,da4 <atoi+0x1e>
  return n;
}
     dc6:	60a2                	ld	ra,8(sp)
     dc8:	6402                	ld	s0,0(sp)
     dca:	0141                	addi	sp,sp,16
     dcc:	8082                	ret
  n = 0;
     dce:	4501                	li	a0,0
     dd0:	bfdd                	j	dc6 <atoi+0x40>

0000000000000dd2 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     dd2:	1141                	addi	sp,sp,-16
     dd4:	e406                	sd	ra,8(sp)
     dd6:	e022                	sd	s0,0(sp)
     dd8:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     dda:	02b57563          	bgeu	a0,a1,e04 <memmove+0x32>
    while (n-- > 0)
     dde:	00c05f63          	blez	a2,dfc <memmove+0x2a>
     de2:	1602                	slli	a2,a2,0x20
     de4:	9201                	srli	a2,a2,0x20
     de6:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     dea:	872a                	mv	a4,a0
      *dst++ = *src++;
     dec:	0585                	addi	a1,a1,1
     dee:	0705                	addi	a4,a4,1
     df0:	fff5c683          	lbu	a3,-1(a1)
     df4:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     df8:	fee79ae3          	bne	a5,a4,dec <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     dfc:	60a2                	ld	ra,8(sp)
     dfe:	6402                	ld	s0,0(sp)
     e00:	0141                	addi	sp,sp,16
     e02:	8082                	ret
    while (n-- > 0)
     e04:	fec05ce3          	blez	a2,dfc <memmove+0x2a>
    dst += n;
     e08:	00c50733          	add	a4,a0,a2
    src += n;
     e0c:	95b2                	add	a1,a1,a2
     e0e:	fff6079b          	addiw	a5,a2,-1
     e12:	1782                	slli	a5,a5,0x20
     e14:	9381                	srli	a5,a5,0x20
     e16:	fff7c793          	not	a5,a5
     e1a:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     e1c:	15fd                	addi	a1,a1,-1
     e1e:	177d                	addi	a4,a4,-1
     e20:	0005c683          	lbu	a3,0(a1)
     e24:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     e28:	fef71ae3          	bne	a4,a5,e1c <memmove+0x4a>
     e2c:	bfc1                	j	dfc <memmove+0x2a>

0000000000000e2e <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     e2e:	1141                	addi	sp,sp,-16
     e30:	e406                	sd	ra,8(sp)
     e32:	e022                	sd	s0,0(sp)
     e34:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     e36:	c61d                	beqz	a2,e64 <memcmp+0x36>
     e38:	1602                	slli	a2,a2,0x20
     e3a:	9201                	srli	a2,a2,0x20
     e3c:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     e40:	00054783          	lbu	a5,0(a0)
     e44:	0005c703          	lbu	a4,0(a1)
     e48:	00e79863          	bne	a5,a4,e58 <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     e4c:	0505                	addi	a0,a0,1
    p2++;
     e4e:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     e50:	fed518e3          	bne	a0,a3,e40 <memcmp+0x12>
  }
  return 0;
     e54:	4501                	li	a0,0
     e56:	a019                	j	e5c <memcmp+0x2e>
      return *p1 - *p2;
     e58:	40e7853b          	subw	a0,a5,a4
}
     e5c:	60a2                	ld	ra,8(sp)
     e5e:	6402                	ld	s0,0(sp)
     e60:	0141                	addi	sp,sp,16
     e62:	8082                	ret
  return 0;
     e64:	4501                	li	a0,0
     e66:	bfdd                	j	e5c <memcmp+0x2e>

0000000000000e68 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     e68:	1141                	addi	sp,sp,-16
     e6a:	e406                	sd	ra,8(sp)
     e6c:	e022                	sd	s0,0(sp)
     e6e:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     e70:	f63ff0ef          	jal	dd2 <memmove>
}
     e74:	60a2                	ld	ra,8(sp)
     e76:	6402                	ld	s0,0(sp)
     e78:	0141                	addi	sp,sp,16
     e7a:	8082                	ret

0000000000000e7c <sbrk>:

char *
sbrk(int n)
{
     e7c:	1141                	addi	sp,sp,-16
     e7e:	e406                	sd	ra,8(sp)
     e80:	e022                	sd	s0,0(sp)
     e82:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     e84:	4585                	li	a1,1
     e86:	0b2000ef          	jal	f38 <sys_sbrk>
}
     e8a:	60a2                	ld	ra,8(sp)
     e8c:	6402                	ld	s0,0(sp)
     e8e:	0141                	addi	sp,sp,16
     e90:	8082                	ret

0000000000000e92 <sbrklazy>:

char *
sbrklazy(int n)
{
     e92:	1141                	addi	sp,sp,-16
     e94:	e406                	sd	ra,8(sp)
     e96:	e022                	sd	s0,0(sp)
     e98:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     e9a:	4589                	li	a1,2
     e9c:	09c000ef          	jal	f38 <sys_sbrk>
}
     ea0:	60a2                	ld	ra,8(sp)
     ea2:	6402                	ld	s0,0(sp)
     ea4:	0141                	addi	sp,sp,16
     ea6:	8082                	ret

0000000000000ea8 <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     ea8:	4885                	li	a7,1
 ecall
     eaa:	00000073          	ecall
 ret
     eae:	8082                	ret

0000000000000eb0 <exit>:
.global exit
exit:
 li a7, SYS_exit
     eb0:	4889                	li	a7,2
 ecall
     eb2:	00000073          	ecall
 ret
     eb6:	8082                	ret

0000000000000eb8 <wait>:
.global wait
wait:
 li a7, SYS_wait
     eb8:	488d                	li	a7,3
 ecall
     eba:	00000073          	ecall
 ret
     ebe:	8082                	ret

0000000000000ec0 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     ec0:	4891                	li	a7,4
 ecall
     ec2:	00000073          	ecall
 ret
     ec6:	8082                	ret

0000000000000ec8 <read>:
.global read
read:
 li a7, SYS_read
     ec8:	4895                	li	a7,5
 ecall
     eca:	00000073          	ecall
 ret
     ece:	8082                	ret

0000000000000ed0 <write>:
.global write
write:
 li a7, SYS_write
     ed0:	48c1                	li	a7,16
 ecall
     ed2:	00000073          	ecall
 ret
     ed6:	8082                	ret

0000000000000ed8 <close>:
.global close
close:
 li a7, SYS_close
     ed8:	48d5                	li	a7,21
 ecall
     eda:	00000073          	ecall
 ret
     ede:	8082                	ret

0000000000000ee0 <kill>:
.global kill
kill:
 li a7, SYS_kill
     ee0:	4899                	li	a7,6
 ecall
     ee2:	00000073          	ecall
 ret
     ee6:	8082                	ret

0000000000000ee8 <exec>:
.global exec
exec:
 li a7, SYS_exec
     ee8:	489d                	li	a7,7
 ecall
     eea:	00000073          	ecall
 ret
     eee:	8082                	ret

0000000000000ef0 <open>:
.global open
open:
 li a7, SYS_open
     ef0:	48bd                	li	a7,15
 ecall
     ef2:	00000073          	ecall
 ret
     ef6:	8082                	ret

0000000000000ef8 <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     ef8:	48c5                	li	a7,17
 ecall
     efa:	00000073          	ecall
 ret
     efe:	8082                	ret

0000000000000f00 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     f00:	48c9                	li	a7,18
 ecall
     f02:	00000073          	ecall
 ret
     f06:	8082                	ret

0000000000000f08 <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     f08:	48a1                	li	a7,8
 ecall
     f0a:	00000073          	ecall
 ret
     f0e:	8082                	ret

0000000000000f10 <link>:
.global link
link:
 li a7, SYS_link
     f10:	48cd                	li	a7,19
 ecall
     f12:	00000073          	ecall
 ret
     f16:	8082                	ret

0000000000000f18 <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     f18:	48d1                	li	a7,20
 ecall
     f1a:	00000073          	ecall
 ret
     f1e:	8082                	ret

0000000000000f20 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     f20:	48a5                	li	a7,9
 ecall
     f22:	00000073          	ecall
 ret
     f26:	8082                	ret

0000000000000f28 <dup>:
.global dup
dup:
 li a7, SYS_dup
     f28:	48a9                	li	a7,10
 ecall
     f2a:	00000073          	ecall
 ret
     f2e:	8082                	ret

0000000000000f30 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     f30:	48ad                	li	a7,11
 ecall
     f32:	00000073          	ecall
 ret
     f36:	8082                	ret

0000000000000f38 <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     f38:	48b1                	li	a7,12
 ecall
     f3a:	00000073          	ecall
 ret
     f3e:	8082                	ret

0000000000000f40 <pause>:
.global pause
pause:
 li a7, SYS_pause
     f40:	48b5                	li	a7,13
 ecall
     f42:	00000073          	ecall
 ret
     f46:	8082                	ret

0000000000000f48 <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     f48:	48b9                	li	a7,14
 ecall
     f4a:	00000073          	ecall
 ret
     f4e:	8082                	ret

0000000000000f50 <sync>:
.global sync
sync:
 li a7, SYS_sync
     f50:	48d9                	li	a7,22
 ecall
     f52:	00000073          	ecall
 ret
     f56:	8082                	ret

0000000000000f58 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     f58:	1101                	addi	sp,sp,-32
     f5a:	ec06                	sd	ra,24(sp)
     f5c:	e822                	sd	s0,16(sp)
     f5e:	1000                	addi	s0,sp,32
     f60:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     f64:	4605                	li	a2,1
     f66:	fef40593          	addi	a1,s0,-17
     f6a:	f67ff0ef          	jal	ed0 <write>
}
     f6e:	60e2                	ld	ra,24(sp)
     f70:	6442                	ld	s0,16(sp)
     f72:	6105                	addi	sp,sp,32
     f74:	8082                	ret

0000000000000f76 <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     f76:	715d                	addi	sp,sp,-80
     f78:	e486                	sd	ra,72(sp)
     f7a:	e0a2                	sd	s0,64(sp)
     f7c:	f84a                	sd	s2,48(sp)
     f7e:	f44e                	sd	s3,40(sp)
     f80:	0880                	addi	s0,sp,80
     f82:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     f84:	c6d1                	beqz	a3,1010 <printint+0x9a>
     f86:	0805d563          	bgez	a1,1010 <printint+0x9a>
    neg = 1;
    x = -xx;
     f8a:	40b005b3          	neg	a1,a1
    neg = 1;
     f8e:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     f90:	fb840993          	addi	s3,s0,-72
  neg = 0;
     f94:	86ce                	mv	a3,s3
  i = 0;
     f96:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     f98:	00000817          	auipc	a6,0x0
     f9c:	6b880813          	addi	a6,a6,1720 # 1650 <digits>
     fa0:	88ba                	mv	a7,a4
     fa2:	0017051b          	addiw	a0,a4,1
     fa6:	872a                	mv	a4,a0
     fa8:	02c5f7b3          	remu	a5,a1,a2
     fac:	97c2                	add	a5,a5,a6
     fae:	0007c783          	lbu	a5,0(a5)
     fb2:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     fb6:	87ae                	mv	a5,a1
     fb8:	02c5d5b3          	divu	a1,a1,a2
     fbc:	0685                	addi	a3,a3,1
     fbe:	fec7f1e3          	bgeu	a5,a2,fa0 <printint+0x2a>
  if (neg)
     fc2:	00030c63          	beqz	t1,fda <printint+0x64>
    buf[i++] = '-';
     fc6:	fd050793          	addi	a5,a0,-48
     fca:	00878533          	add	a0,a5,s0
     fce:	02d00793          	li	a5,45
     fd2:	fef50423          	sb	a5,-24(a0)
     fd6:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     fda:	02e05563          	blez	a4,1004 <printint+0x8e>
     fde:	fc26                	sd	s1,56(sp)
     fe0:	377d                	addiw	a4,a4,-1
     fe2:	00e984b3          	add	s1,s3,a4
     fe6:	19fd                	addi	s3,s3,-1
     fe8:	99ba                	add	s3,s3,a4
     fea:	1702                	slli	a4,a4,0x20
     fec:	9301                	srli	a4,a4,0x20
     fee:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     ff2:	0004c583          	lbu	a1,0(s1)
     ff6:	854a                	mv	a0,s2
     ff8:	f61ff0ef          	jal	f58 <putc>
  while (--i >= 0)
     ffc:	14fd                	addi	s1,s1,-1
     ffe:	ff349ae3          	bne	s1,s3,ff2 <printint+0x7c>
    1002:	74e2                	ld	s1,56(sp)
}
    1004:	60a6                	ld	ra,72(sp)
    1006:	6406                	ld	s0,64(sp)
    1008:	7942                	ld	s2,48(sp)
    100a:	79a2                	ld	s3,40(sp)
    100c:	6161                	addi	sp,sp,80
    100e:	8082                	ret
  neg = 0;
    1010:	4301                	li	t1,0
    1012:	bfbd                	j	f90 <printint+0x1a>

0000000000001014 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    1014:	711d                	addi	sp,sp,-96
    1016:	ec86                	sd	ra,88(sp)
    1018:	e8a2                	sd	s0,80(sp)
    101a:	e4a6                	sd	s1,72(sp)
    101c:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    101e:	0005c483          	lbu	s1,0(a1)
    1022:	22048363          	beqz	s1,1248 <vprintf+0x234>
    1026:	e0ca                	sd	s2,64(sp)
    1028:	fc4e                	sd	s3,56(sp)
    102a:	f852                	sd	s4,48(sp)
    102c:	f456                	sd	s5,40(sp)
    102e:	f05a                	sd	s6,32(sp)
    1030:	ec5e                	sd	s7,24(sp)
    1032:	e862                	sd	s8,16(sp)
    1034:	8b2a                	mv	s6,a0
    1036:	8a2e                	mv	s4,a1
    1038:	8bb2                	mv	s7,a2
  state = 0;
    103a:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    103c:	4901                	li	s2,0
    103e:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    1040:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    1044:	06400c13          	li	s8,100
    1048:	a00d                	j	106a <vprintf+0x56>
        putc(fd, c0);
    104a:	85a6                	mv	a1,s1
    104c:	855a                	mv	a0,s6
    104e:	f0bff0ef          	jal	f58 <putc>
    1052:	a019                	j	1058 <vprintf+0x44>
    } else if (state == '%') {
    1054:	03598363          	beq	s3,s5,107a <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    1058:	0019079b          	addiw	a5,s2,1
    105c:	893e                	mv	s2,a5
    105e:	873e                	mv	a4,a5
    1060:	97d2                	add	a5,a5,s4
    1062:	0007c483          	lbu	s1,0(a5)
    1066:	1c048a63          	beqz	s1,123a <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    106a:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    106e:	fe0993e3          	bnez	s3,1054 <vprintf+0x40>
      if (c0 == '%') {
    1072:	fd579ce3          	bne	a5,s5,104a <vprintf+0x36>
        state = '%';
    1076:	89be                	mv	s3,a5
    1078:	b7c5                	j	1058 <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    107a:	00ea06b3          	add	a3,s4,a4
    107e:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1082:	1c060863          	beqz	a2,1252 <vprintf+0x23e>
      if (c0 == 'd') {
    1086:	03878763          	beq	a5,s8,10b4 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    108a:	f9478693          	addi	a3,a5,-108
    108e:	0016b693          	seqz	a3,a3
    1092:	f9c60593          	addi	a1,a2,-100
    1096:	e99d                	bnez	a1,10cc <vprintf+0xb8>
    1098:	ca95                	beqz	a3,10cc <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    109a:	008b8493          	addi	s1,s7,8
    109e:	4685                	li	a3,1
    10a0:	4629                	li	a2,10
    10a2:	000bb583          	ld	a1,0(s7)
    10a6:	855a                	mv	a0,s6
    10a8:	ecfff0ef          	jal	f76 <printint>
        i += 1;
    10ac:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    10ae:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    10b0:	4981                	li	s3,0
    10b2:	b75d                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    10b4:	008b8493          	addi	s1,s7,8
    10b8:	4685                	li	a3,1
    10ba:	4629                	li	a2,10
    10bc:	000ba583          	lw	a1,0(s7)
    10c0:	855a                	mv	a0,s6
    10c2:	eb5ff0ef          	jal	f76 <printint>
    10c6:	8ba6                	mv	s7,s1
      state = 0;
    10c8:	4981                	li	s3,0
    10ca:	b779                	j	1058 <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    10cc:	9752                	add	a4,a4,s4
    10ce:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    10d2:	f9460713          	addi	a4,a2,-108
    10d6:	00173713          	seqz	a4,a4
    10da:	8f75                	and	a4,a4,a3
    10dc:	f9c58513          	addi	a0,a1,-100
    10e0:	18051363          	bnez	a0,1266 <vprintf+0x252>
    10e4:	18070163          	beqz	a4,1266 <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    10e8:	008b8493          	addi	s1,s7,8
    10ec:	4685                	li	a3,1
    10ee:	4629                	li	a2,10
    10f0:	000bb583          	ld	a1,0(s7)
    10f4:	855a                	mv	a0,s6
    10f6:	e81ff0ef          	jal	f76 <printint>
        i += 2;
    10fa:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    10fc:	8ba6                	mv	s7,s1
      state = 0;
    10fe:	4981                	li	s3,0
        i += 2;
    1100:	bfa1                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1102:	008b8493          	addi	s1,s7,8
    1106:	4681                	li	a3,0
    1108:	4629                	li	a2,10
    110a:	000be583          	lwu	a1,0(s7)
    110e:	855a                	mv	a0,s6
    1110:	e67ff0ef          	jal	f76 <printint>
    1114:	8ba6                	mv	s7,s1
      state = 0;
    1116:	4981                	li	s3,0
    1118:	b781                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    111a:	008b8493          	addi	s1,s7,8
    111e:	4681                	li	a3,0
    1120:	4629                	li	a2,10
    1122:	000bb583          	ld	a1,0(s7)
    1126:	855a                	mv	a0,s6
    1128:	e4fff0ef          	jal	f76 <printint>
        i += 1;
    112c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    112e:	8ba6                	mv	s7,s1
      state = 0;
    1130:	4981                	li	s3,0
    1132:	b71d                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    1134:	008b8493          	addi	s1,s7,8
    1138:	4681                	li	a3,0
    113a:	4629                	li	a2,10
    113c:	000bb583          	ld	a1,0(s7)
    1140:	855a                	mv	a0,s6
    1142:	e35ff0ef          	jal	f76 <printint>
        i += 2;
    1146:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    1148:	8ba6                	mv	s7,s1
      state = 0;
    114a:	4981                	li	s3,0
        i += 2;
    114c:	b731                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    114e:	008b8493          	addi	s1,s7,8
    1152:	4681                	li	a3,0
    1154:	4641                	li	a2,16
    1156:	000be583          	lwu	a1,0(s7)
    115a:	855a                	mv	a0,s6
    115c:	e1bff0ef          	jal	f76 <printint>
    1160:	8ba6                	mv	s7,s1
      state = 0;
    1162:	4981                	li	s3,0
    1164:	bdd5                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1166:	008b8493          	addi	s1,s7,8
    116a:	4681                	li	a3,0
    116c:	4641                	li	a2,16
    116e:	000bb583          	ld	a1,0(s7)
    1172:	855a                	mv	a0,s6
    1174:	e03ff0ef          	jal	f76 <printint>
        i += 1;
    1178:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    117a:	8ba6                	mv	s7,s1
      state = 0;
    117c:	4981                	li	s3,0
    117e:	bde9                	j	1058 <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1180:	008b8493          	addi	s1,s7,8
    1184:	4681                	li	a3,0
    1186:	4641                	li	a2,16
    1188:	000bb583          	ld	a1,0(s7)
    118c:	855a                	mv	a0,s6
    118e:	de9ff0ef          	jal	f76 <printint>
        i += 2;
    1192:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1194:	8ba6                	mv	s7,s1
      state = 0;
    1196:	4981                	li	s3,0
        i += 2;
    1198:	b5c1                	j	1058 <vprintf+0x44>
    119a:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    119c:	008b8793          	addi	a5,s7,8
    11a0:	8cbe                	mv	s9,a5
    11a2:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    11a6:	03000593          	li	a1,48
    11aa:	855a                	mv	a0,s6
    11ac:	dadff0ef          	jal	f58 <putc>
  putc(fd, 'x');
    11b0:	07800593          	li	a1,120
    11b4:	855a                	mv	a0,s6
    11b6:	da3ff0ef          	jal	f58 <putc>
    11ba:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    11bc:	00000b97          	auipc	s7,0x0
    11c0:	494b8b93          	addi	s7,s7,1172 # 1650 <digits>
    11c4:	03c9d793          	srli	a5,s3,0x3c
    11c8:	97de                	add	a5,a5,s7
    11ca:	0007c583          	lbu	a1,0(a5)
    11ce:	855a                	mv	a0,s6
    11d0:	d89ff0ef          	jal	f58 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    11d4:	0992                	slli	s3,s3,0x4
    11d6:	34fd                	addiw	s1,s1,-1
    11d8:	f4f5                	bnez	s1,11c4 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    11da:	8be6                	mv	s7,s9
      state = 0;
    11dc:	4981                	li	s3,0
    11de:	6ca2                	ld	s9,8(sp)
    11e0:	bda5                	j	1058 <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    11e2:	008b8493          	addi	s1,s7,8
    11e6:	000bc583          	lbu	a1,0(s7)
    11ea:	855a                	mv	a0,s6
    11ec:	d6dff0ef          	jal	f58 <putc>
    11f0:	8ba6                	mv	s7,s1
      state = 0;
    11f2:	4981                	li	s3,0
    11f4:	b595                	j	1058 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    11f6:	008b8993          	addi	s3,s7,8
    11fa:	000bb483          	ld	s1,0(s7)
    11fe:	cc91                	beqz	s1,121a <vprintf+0x206>
        for (; *s; s++)
    1200:	0004c583          	lbu	a1,0(s1)
    1204:	c985                	beqz	a1,1234 <vprintf+0x220>
          putc(fd, *s);
    1206:	855a                	mv	a0,s6
    1208:	d51ff0ef          	jal	f58 <putc>
        for (; *s; s++)
    120c:	0485                	addi	s1,s1,1
    120e:	0004c583          	lbu	a1,0(s1)
    1212:	f9f5                	bnez	a1,1206 <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    1214:	8bce                	mv	s7,s3
      state = 0;
    1216:	4981                	li	s3,0
    1218:	b581                	j	1058 <vprintf+0x44>
          s = "(null)";
    121a:	00000497          	auipc	s1,0x0
    121e:	3fe48493          	addi	s1,s1,1022 # 1618 <malloc+0x262>
        for (; *s; s++)
    1222:	02800593          	li	a1,40
    1226:	b7c5                	j	1206 <vprintf+0x1f2>
        putc(fd, '%');
    1228:	85be                	mv	a1,a5
    122a:	855a                	mv	a0,s6
    122c:	d2dff0ef          	jal	f58 <putc>
      state = 0;
    1230:	4981                	li	s3,0
    1232:	b51d                	j	1058 <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    1234:	8bce                	mv	s7,s3
      state = 0;
    1236:	4981                	li	s3,0
    1238:	b505                	j	1058 <vprintf+0x44>
    123a:	6906                	ld	s2,64(sp)
    123c:	79e2                	ld	s3,56(sp)
    123e:	7a42                	ld	s4,48(sp)
    1240:	7aa2                	ld	s5,40(sp)
    1242:	7b02                	ld	s6,32(sp)
    1244:	6be2                	ld	s7,24(sp)
    1246:	6c42                	ld	s8,16(sp)
    }
  }
}
    1248:	60e6                	ld	ra,88(sp)
    124a:	6446                	ld	s0,80(sp)
    124c:	64a6                	ld	s1,72(sp)
    124e:	6125                	addi	sp,sp,96
    1250:	8082                	ret
      if (c0 == 'd') {
    1252:	06400713          	li	a4,100
    1256:	e4e78fe3          	beq	a5,a4,10b4 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    125a:	f9478693          	addi	a3,a5,-108
    125e:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1262:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1264:	4701                	li	a4,0
      } else if (c0 == 'u') {
    1266:	07500513          	li	a0,117
    126a:	e8a78ce3          	beq	a5,a0,1102 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    126e:	f8b60513          	addi	a0,a2,-117
    1272:	e119                	bnez	a0,1278 <vprintf+0x264>
    1274:	ea0693e3          	bnez	a3,111a <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    1278:	f8b58513          	addi	a0,a1,-117
    127c:	e119                	bnez	a0,1282 <vprintf+0x26e>
    127e:	ea071be3          	bnez	a4,1134 <vprintf+0x120>
      } else if (c0 == 'x') {
    1282:	07800513          	li	a0,120
    1286:	eca784e3          	beq	a5,a0,114e <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    128a:	f8860613          	addi	a2,a2,-120
    128e:	e219                	bnez	a2,1294 <vprintf+0x280>
    1290:	ec069be3          	bnez	a3,1166 <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1294:	f8858593          	addi	a1,a1,-120
    1298:	e199                	bnez	a1,129e <vprintf+0x28a>
    129a:	ee0713e3          	bnez	a4,1180 <vprintf+0x16c>
      } else if (c0 == 'p') {
    129e:	07000713          	li	a4,112
    12a2:	eee78ce3          	beq	a5,a4,119a <vprintf+0x186>
      } else if (c0 == 'c') {
    12a6:	06300713          	li	a4,99
    12aa:	f2e78ce3          	beq	a5,a4,11e2 <vprintf+0x1ce>
      } else if (c0 == 's') {
    12ae:	07300713          	li	a4,115
    12b2:	f4e782e3          	beq	a5,a4,11f6 <vprintf+0x1e2>
      } else if (c0 == '%') {
    12b6:	02500713          	li	a4,37
    12ba:	f6e787e3          	beq	a5,a4,1228 <vprintf+0x214>
        putc(fd, '%');
    12be:	02500593          	li	a1,37
    12c2:	855a                	mv	a0,s6
    12c4:	c95ff0ef          	jal	f58 <putc>
        putc(fd, c0);
    12c8:	85a6                	mv	a1,s1
    12ca:	855a                	mv	a0,s6
    12cc:	c8dff0ef          	jal	f58 <putc>
      state = 0;
    12d0:	4981                	li	s3,0
    12d2:	b359                	j	1058 <vprintf+0x44>

00000000000012d4 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    12d4:	715d                	addi	sp,sp,-80
    12d6:	ec06                	sd	ra,24(sp)
    12d8:	e822                	sd	s0,16(sp)
    12da:	1000                	addi	s0,sp,32
    12dc:	e010                	sd	a2,0(s0)
    12de:	e414                	sd	a3,8(s0)
    12e0:	e818                	sd	a4,16(s0)
    12e2:	ec1c                	sd	a5,24(s0)
    12e4:	03043023          	sd	a6,32(s0)
    12e8:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    12ec:	8622                	mv	a2,s0
    12ee:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    12f2:	d23ff0ef          	jal	1014 <vprintf>
}
    12f6:	60e2                	ld	ra,24(sp)
    12f8:	6442                	ld	s0,16(sp)
    12fa:	6161                	addi	sp,sp,80
    12fc:	8082                	ret

00000000000012fe <printf>:

void
printf(const char *fmt, ...)
{
    12fe:	711d                	addi	sp,sp,-96
    1300:	ec06                	sd	ra,24(sp)
    1302:	e822                	sd	s0,16(sp)
    1304:	1000                	addi	s0,sp,32
    1306:	e40c                	sd	a1,8(s0)
    1308:	e810                	sd	a2,16(s0)
    130a:	ec14                	sd	a3,24(s0)
    130c:	f018                	sd	a4,32(s0)
    130e:	f41c                	sd	a5,40(s0)
    1310:	03043823          	sd	a6,48(s0)
    1314:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    1318:	00840613          	addi	a2,s0,8
    131c:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    1320:	85aa                	mv	a1,a0
    1322:	4505                	li	a0,1
    1324:	cf1ff0ef          	jal	1014 <vprintf>
}
    1328:	60e2                	ld	ra,24(sp)
    132a:	6442                	ld	s0,16(sp)
    132c:	6125                	addi	sp,sp,96
    132e:	8082                	ret

0000000000001330 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1330:	1141                	addi	sp,sp,-16
    1332:	e406                	sd	ra,8(sp)
    1334:	e022                	sd	s0,0(sp)
    1336:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    1338:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    133c:	00001797          	auipc	a5,0x1
    1340:	cdc7b783          	ld	a5,-804(a5) # 2018 <freep>
    1344:	a039                	j	1352 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1346:	6398                	ld	a4,0(a5)
    1348:	00e7e463          	bltu	a5,a4,1350 <free+0x20>
    134c:	00e6ea63          	bltu	a3,a4,1360 <free+0x30>
{
    1350:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1352:	fed7fae3          	bgeu	a5,a3,1346 <free+0x16>
    1356:	6398                	ld	a4,0(a5)
    1358:	00e6e463          	bltu	a3,a4,1360 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    135c:	fee7eae3          	bltu	a5,a4,1350 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1360:	ff852583          	lw	a1,-8(a0)
    1364:	6390                	ld	a2,0(a5)
    1366:	02059813          	slli	a6,a1,0x20
    136a:	01c85713          	srli	a4,a6,0x1c
    136e:	9736                	add	a4,a4,a3
    1370:	02e60563          	beq	a2,a4,139a <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1374:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    1378:	4790                	lw	a2,8(a5)
    137a:	02061593          	slli	a1,a2,0x20
    137e:	01c5d713          	srli	a4,a1,0x1c
    1382:	973e                	add	a4,a4,a5
    1384:	02e68263          	beq	a3,a4,13a8 <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    1388:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    138a:	00001717          	auipc	a4,0x1
    138e:	c8f73723          	sd	a5,-882(a4) # 2018 <freep>
}
    1392:	60a2                	ld	ra,8(sp)
    1394:	6402                	ld	s0,0(sp)
    1396:	0141                	addi	sp,sp,16
    1398:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    139a:	4618                	lw	a4,8(a2)
    139c:	9f2d                	addw	a4,a4,a1
    139e:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    13a2:	6398                	ld	a4,0(a5)
    13a4:	6310                	ld	a2,0(a4)
    13a6:	b7f9                	j	1374 <free+0x44>
    p->s.size += bp->s.size;
    13a8:	ff852703          	lw	a4,-8(a0)
    13ac:	9f31                	addw	a4,a4,a2
    13ae:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    13b0:	ff053683          	ld	a3,-16(a0)
    13b4:	bfd1                	j	1388 <free+0x58>

00000000000013b6 <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    13b6:	7139                	addi	sp,sp,-64
    13b8:	fc06                	sd	ra,56(sp)
    13ba:	f822                	sd	s0,48(sp)
    13bc:	f04a                	sd	s2,32(sp)
    13be:	ec4e                	sd	s3,24(sp)
    13c0:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    13c2:	02051993          	slli	s3,a0,0x20
    13c6:	0209d993          	srli	s3,s3,0x20
    13ca:	09bd                	addi	s3,s3,15
    13cc:	0049d993          	srli	s3,s3,0x4
    13d0:	2985                	addiw	s3,s3,1
    13d2:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    13d4:	00001517          	auipc	a0,0x1
    13d8:	c4453503          	ld	a0,-956(a0) # 2018 <freep>
    13dc:	c905                	beqz	a0,140c <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    13de:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    13e0:	4798                	lw	a4,8(a5)
    13e2:	09377663          	bgeu	a4,s3,146e <malloc+0xb8>
    13e6:	f426                	sd	s1,40(sp)
    13e8:	e852                	sd	s4,16(sp)
    13ea:	e456                	sd	s5,8(sp)
    13ec:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    13ee:	8a4e                	mv	s4,s3
    13f0:	6705                	lui	a4,0x1
    13f2:	00e9f363          	bgeu	s3,a4,13f8 <malloc+0x42>
    13f6:	6a05                	lui	s4,0x1
    13f8:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    13fc:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1400:	00001497          	auipc	s1,0x1
    1404:	c1848493          	addi	s1,s1,-1000 # 2018 <freep>
  if (p == SBRK_ERROR)
    1408:	5afd                	li	s5,-1
    140a:	a83d                	j	1448 <malloc+0x92>
    140c:	f426                	sd	s1,40(sp)
    140e:	e852                	sd	s4,16(sp)
    1410:	e456                	sd	s5,8(sp)
    1412:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    1414:	00001797          	auipc	a5,0x1
    1418:	05c78793          	addi	a5,a5,92 # 2470 <base>
    141c:	00001717          	auipc	a4,0x1
    1420:	bef73e23          	sd	a5,-1028(a4) # 2018 <freep>
    1424:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    1426:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    142a:	b7d1                	j	13ee <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    142c:	6398                	ld	a4,0(a5)
    142e:	e118                	sd	a4,0(a0)
    1430:	a899                	j	1486 <malloc+0xd0>
  hp->s.size = nu;
    1432:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    1436:	0541                	addi	a0,a0,16
    1438:	ef9ff0ef          	jal	1330 <free>
  return freep;
    143c:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    143e:	c125                	beqz	a0,149e <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1440:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1442:	4798                	lw	a4,8(a5)
    1444:	03277163          	bgeu	a4,s2,1466 <malloc+0xb0>
    if (p == freep)
    1448:	6098                	ld	a4,0(s1)
    144a:	853e                	mv	a0,a5
    144c:	fef71ae3          	bne	a4,a5,1440 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1450:	8552                	mv	a0,s4
    1452:	a2bff0ef          	jal	e7c <sbrk>
  if (p == SBRK_ERROR)
    1456:	fd551ee3          	bne	a0,s5,1432 <malloc+0x7c>
        return 0;
    145a:	4501                	li	a0,0
    145c:	74a2                	ld	s1,40(sp)
    145e:	6a42                	ld	s4,16(sp)
    1460:	6aa2                	ld	s5,8(sp)
    1462:	6b02                	ld	s6,0(sp)
    1464:	a03d                	j	1492 <malloc+0xdc>
    1466:	74a2                	ld	s1,40(sp)
    1468:	6a42                	ld	s4,16(sp)
    146a:	6aa2                	ld	s5,8(sp)
    146c:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    146e:	fae90fe3          	beq	s2,a4,142c <malloc+0x76>
        p->s.size -= nunits;
    1472:	4137073b          	subw	a4,a4,s3
    1476:	c798                	sw	a4,8(a5)
        p += p->s.size;
    1478:	02071693          	slli	a3,a4,0x20
    147c:	01c6d713          	srli	a4,a3,0x1c
    1480:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1482:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    1486:	00001717          	auipc	a4,0x1
    148a:	b8a73923          	sd	a0,-1134(a4) # 2018 <freep>
      return (void *)(p + 1);
    148e:	01078513          	addi	a0,a5,16
  }
}
    1492:	70e2                	ld	ra,56(sp)
    1494:	7442                	ld	s0,48(sp)
    1496:	7902                	ld	s2,32(sp)
    1498:	69e2                	ld	s3,24(sp)
    149a:	6121                	addi	sp,sp,64
    149c:	8082                	ret
    149e:	74a2                	ld	s1,40(sp)
    14a0:	6a42                	ld	s4,16(sp)
    14a2:	6aa2                	ld	s5,8(sp)
    14a4:	6b02                	ld	s6,0(sp)
    14a6:	b7f5                	j	1492 <malloc+0xdc>
