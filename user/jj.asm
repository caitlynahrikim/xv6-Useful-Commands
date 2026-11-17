
user/_jj:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <add_alias>:

int alias_count = 0;

void
add_alias(char *name, char *command)
{
       0:	7139                	addi	sp,sp,-64
       2:	fc06                	sd	ra,56(sp)
       4:	f822                	sd	s0,48(sp)
       6:	f426                	sd	s1,40(sp)
       8:	ec4e                	sd	s3,24(sp)
       a:	e456                	sd	s5,8(sp)
       c:	0080                	addi	s0,sp,64
       e:	89aa                	mv	s3,a0
      10:	8aae                	mv	s5,a1
  int i;

  // Check whether this alias already exists.
  for (i = 0; i < alias_count; i++) {
      12:	00003797          	auipc	a5,0x3
      16:	0027a783          	lw	a5,2(a5) # 3014 <alias_count>
      1a:	02f05e63          	blez	a5,56 <add_alias+0x56>
      1e:	f04a                	sd	s2,32(sp)
      20:	e852                	sd	s4,16(sp)
      22:	00003917          	auipc	s2,0x3
      26:	ffe90913          	addi	s2,s2,-2 # 3020 <alias_names>
      2a:	4481                	li	s1,0
      2c:	00003a17          	auipc	s4,0x3
      30:	fe8a0a13          	addi	s4,s4,-24 # 3014 <alias_count>
    if (strcmp(alias_names[i], name) == 0) {
      34:	85ce                	mv	a1,s3
      36:	854a                	mv	a0,s2
      38:	086010ef          	jal	10be <strcmp>
      3c:	cd31                	beqz	a0,98 <add_alias+0x98>
  for (i = 0; i < alias_count; i++) {
      3e:	2485                	addiw	s1,s1,1
      40:	000a2783          	lw	a5,0(s4)
      44:	03290913          	addi	s2,s2,50
      48:	fef4c6e3          	blt	s1,a5,34 <add_alias+0x34>
      return;
    }
  }

  // Check whether the alias list is full.
  if (alias_count >= MAXALIASES) {
      4c:	4725                	li	a4,9
      4e:	06f74a63          	blt	a4,a5,c2 <add_alias+0xc2>
      52:	7902                	ld	s2,32(sp)
      54:	6a42                	ld	s4,16(sp)
    printf("alias: maximum number of aliases reached\n");
    return;
  }

  // Save the new alias.
  strcpy(alias_names[alias_count], name);
      56:	03200713          	li	a4,50
      5a:	02e787b3          	mul	a5,a5,a4
      5e:	85ce                	mv	a1,s3
      60:	00003517          	auipc	a0,0x3
      64:	fc050513          	addi	a0,a0,-64 # 3020 <alias_names>
      68:	953e                	add	a0,a0,a5
      6a:	034010ef          	jal	109e <strcpy>
  strcpy(alias_commands[alias_count], command);
      6e:	00003497          	auipc	s1,0x3
      72:	fa648493          	addi	s1,s1,-90 # 3014 <alias_count>
      76:	409c                	lw	a5,0(s1)
      78:	06400713          	li	a4,100
      7c:	02e787b3          	mul	a5,a5,a4
      80:	85d6                	mv	a1,s5
      82:	00003517          	auipc	a0,0x3
      86:	19650513          	addi	a0,a0,406 # 3218 <alias_commands>
      8a:	953e                	add	a0,a0,a5
      8c:	012010ef          	jal	109e <strcpy>
  alias_count++;
      90:	409c                	lw	a5,0(s1)
      92:	2785                	addiw	a5,a5,1
      94:	c09c                	sw	a5,0(s1)
      96:	a839                	j	b4 <add_alias+0xb4>
      strcpy(alias_commands[i], command);
      98:	06400793          	li	a5,100
      9c:	02f484b3          	mul	s1,s1,a5
      a0:	85d6                	mv	a1,s5
      a2:	00003517          	auipc	a0,0x3
      a6:	17650513          	addi	a0,a0,374 # 3218 <alias_commands>
      aa:	9526                	add	a0,a0,s1
      ac:	7f3000ef          	jal	109e <strcpy>
      return;
      b0:	7902                	ld	s2,32(sp)
      b2:	6a42                	ld	s4,16(sp)
}
      b4:	70e2                	ld	ra,56(sp)
      b6:	7442                	ld	s0,48(sp)
      b8:	74a2                	ld	s1,40(sp)
      ba:	69e2                	ld	s3,24(sp)
      bc:	6aa2                	ld	s5,8(sp)
      be:	6121                	addi	sp,sp,64
      c0:	8082                	ret
    printf("alias: maximum number of aliases reached\n");
      c2:	00002517          	auipc	a0,0x2
      c6:	87e50513          	addi	a0,a0,-1922 # 1940 <malloc+0xf6>
      ca:	6c8010ef          	jal	1792 <printf>
    return;
      ce:	7902                	ld	s2,32(sp)
      d0:	6a42                	ld	s4,16(sp)
      d2:	b7cd                	j	b4 <add_alias+0xb4>

00000000000000d4 <print_aliases>:
print_aliases(void)
{
  int i;

  // Display all saved aliases.
  for (i = 0; i < alias_count; i++) {
      d4:	00003797          	auipc	a5,0x3
      d8:	f407a783          	lw	a5,-192(a5) # 3014 <alias_count>
      dc:	06f05363          	blez	a5,142 <print_aliases+0x6e>
{
      e0:	7139                	addi	sp,sp,-64
      e2:	fc06                	sd	ra,56(sp)
      e4:	f822                	sd	s0,48(sp)
      e6:	f426                	sd	s1,40(sp)
      e8:	f04a                	sd	s2,32(sp)
      ea:	ec4e                	sd	s3,24(sp)
      ec:	e852                	sd	s4,16(sp)
      ee:	e456                	sd	s5,8(sp)
      f0:	0080                	addi	s0,sp,64
      f2:	00003997          	auipc	s3,0x3
      f6:	f2e98993          	addi	s3,s3,-210 # 3020 <alias_names>
      fa:	00003917          	auipc	s2,0x3
      fe:	11e90913          	addi	s2,s2,286 # 3218 <alias_commands>
  for (i = 0; i < alias_count; i++) {
     102:	4481                	li	s1,0
    printf("%s = %s\n", alias_names[i], alias_commands[i]);
     104:	00002a97          	auipc	s5,0x2
     108:	86ca8a93          	addi	s5,s5,-1940 # 1970 <malloc+0x126>
  for (i = 0; i < alias_count; i++) {
     10c:	00003a17          	auipc	s4,0x3
     110:	f08a0a13          	addi	s4,s4,-248 # 3014 <alias_count>
    printf("%s = %s\n", alias_names[i], alias_commands[i]);
     114:	864a                	mv	a2,s2
     116:	85ce                	mv	a1,s3
     118:	8556                	mv	a0,s5
     11a:	678010ef          	jal	1792 <printf>
  for (i = 0; i < alias_count; i++) {
     11e:	2485                	addiw	s1,s1,1
     120:	03298993          	addi	s3,s3,50
     124:	06490913          	addi	s2,s2,100
     128:	000a2783          	lw	a5,0(s4)
     12c:	fef4c4e3          	blt	s1,a5,114 <print_aliases+0x40>
  }
}
     130:	70e2                	ld	ra,56(sp)
     132:	7442                	ld	s0,48(sp)
     134:	74a2                	ld	s1,40(sp)
     136:	7902                	ld	s2,32(sp)
     138:	69e2                	ld	s3,24(sp)
     13a:	6a42                	ld	s4,16(sp)
     13c:	6aa2                	ld	s5,8(sp)
     13e:	6121                	addi	sp,sp,64
     140:	8082                	ret
     142:	8082                	ret

0000000000000144 <getcmd>:
  exit(0);
}

int
getcmd(char *buf, int nbuf)
{
     144:	1101                	addi	sp,sp,-32
     146:	ec06                	sd	ra,24(sp)
     148:	e822                	sd	s0,16(sp)
     14a:	e426                	sd	s1,8(sp)
     14c:	e04a                	sd	s2,0(sp)
     14e:	1000                	addi	s0,sp,32
     150:	84aa                	mv	s1,a0
     152:	892e                	mv	s2,a1
  write(2, "$ ", 2);
     154:	4609                	li	a2,2
     156:	00002597          	auipc	a1,0x2
     15a:	82a58593          	addi	a1,a1,-2006 # 1980 <malloc+0x136>
     15e:	8532                	mv	a0,a2
     160:	204010ef          	jal	1364 <write>
  memset(buf, 0, nbuf);
     164:	864a                	mv	a2,s2
     166:	4581                	li	a1,0
     168:	8526                	mv	a0,s1
     16a:	7b1000ef          	jal	111a <memset>
  gets(buf, nbuf);
     16e:	85ca                	mv	a1,s2
     170:	8526                	mv	a0,s1
     172:	7f7000ef          	jal	1168 <gets>
  if (buf[0] == 0) // EOF
     176:	0004c503          	lbu	a0,0(s1)
     17a:	00153513          	seqz	a0,a0
    return -1;
  return 0;
}
     17e:	40a0053b          	negw	a0,a0
     182:	60e2                	ld	ra,24(sp)
     184:	6442                	ld	s0,16(sp)
     186:	64a2                	ld	s1,8(sp)
     188:	6902                	ld	s2,0(sp)
     18a:	6105                	addi	sp,sp,32
     18c:	8082                	ret

000000000000018e <add_history>:
int history_count = 0;

// Save a command in the history.
void
add_history(char *cmd)
{
     18e:	1141                	addi	sp,sp,-16
     190:	e406                	sd	ra,8(sp)
     192:	e022                	sd	s0,0(sp)
     194:	0800                	addi	s0,sp,16
  int i = 0;

  // If history is full, remove the oldest command.
  if (history_count == HISTORY_SIZE) {
     196:	00003717          	auipc	a4,0x3
     19a:	e7a72703          	lw	a4,-390(a4) # 3010 <history_count>
     19e:	47a9                	li	a5,10
     1a0:	06f70463          	beq	a4,a5,208 <add_history+0x7a>
    history_count--;
  }

  i = 0;
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
    history[history_count][i] = cmd[i];
     1a4:	00003817          	auipc	a6,0x3
     1a8:	e6c82803          	lw	a6,-404(a6) # 3010 <history_count>
     1ac:	06400713          	li	a4,100
     1b0:	02e80733          	mul	a4,a6,a4
     1b4:	00003797          	auipc	a5,0x3
     1b8:	44c78793          	addi	a5,a5,1100 # 3600 <history>
     1bc:	973e                	add	a4,a4,a5
     1be:	4681                	li	a3,0
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
     1c0:	06300593          	li	a1,99
     1c4:	00054783          	lbu	a5,0(a0)
     1c8:	ff678613          	addi	a2,a5,-10
     1cc:	ca09                	beqz	a2,1de <add_history+0x50>
     1ce:	cb81                	beqz	a5,1de <add_history+0x50>
    history[history_count][i] = cmd[i];
     1d0:	00f70023          	sb	a5,0(a4)
    i++;
     1d4:	2685                	addiw	a3,a3,1
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
     1d6:	0505                	addi	a0,a0,1
     1d8:	0705                	addi	a4,a4,1
     1da:	feb695e3          	bne	a3,a1,1c4 <add_history+0x36>
  }

  history[history_count][i] = 0;
     1de:	06400713          	li	a4,100
     1e2:	02e80733          	mul	a4,a6,a4
     1e6:	00003797          	auipc	a5,0x3
     1ea:	e3a78793          	addi	a5,a5,-454 # 3020 <alias_names>
     1ee:	97ba                	add	a5,a5,a4
     1f0:	97b6                	add	a5,a5,a3
     1f2:	5e078023          	sb	zero,1504(a5)
  history_count++;
     1f6:	2805                	addiw	a6,a6,1
     1f8:	00003797          	auipc	a5,0x3
     1fc:	e107ac23          	sw	a6,-488(a5) # 3010 <history_count>
}
     200:	60a2                	ld	ra,8(sp)
     202:	6402                	ld	s0,0(sp)
     204:	0141                	addi	sp,sp,16
     206:	8082                	ret
     208:	00003817          	auipc	a6,0x3
     20c:	45d80813          	addi	a6,a6,1117 # 3665 <history+0x65>
  if (history_count == HISTORY_SIZE) {
     210:	4601                	li	a2,0
     212:	f9c00593          	li	a1,-100
    for (i = 1; i < HISTORY_SIZE; i++) {
     216:	38400893          	li	a7,900
      while ((history[i - 1][j] = history[i][j]) != 0)
     21a:	fff84703          	lbu	a4,-1(a6)
     21e:	f8e80da3          	sb	a4,-101(a6)
     222:	87c2                	mv	a5,a6
     224:	cb11                	beqz	a4,238 <add_history+0xaa>
     226:	0007c683          	lbu	a3,0(a5)
     22a:	00b78733          	add	a4,a5,a1
     22e:	9732                	add	a4,a4,a2
     230:	00d70023          	sb	a3,0(a4)
     234:	0785                	addi	a5,a5,1
     236:	fae5                	bnez	a3,226 <add_history+0x98>
    for (i = 1; i < HISTORY_SIZE; i++) {
     238:	06480813          	addi	a6,a6,100
     23c:	f9c58593          	addi	a1,a1,-100
     240:	06460613          	addi	a2,a2,100
     244:	fd161be3          	bne	a2,a7,21a <add_history+0x8c>
    history_count--;
     248:	47a5                	li	a5,9
     24a:	00003717          	auipc	a4,0x3
     24e:	dcf72323          	sw	a5,-570(a4) # 3010 <history_count>
     252:	bf89                	j	1a4 <add_history+0x16>

0000000000000254 <print_history>:
void
print_history(void)
{
  int i;

  for (i = 0; i < history_count; i++) {
     254:	00003797          	auipc	a5,0x3
     258:	dbc7a783          	lw	a5,-580(a5) # 3010 <history_count>
     25c:	04f05c63          	blez	a5,2b4 <print_history+0x60>
{
     260:	7179                	addi	sp,sp,-48
     262:	f406                	sd	ra,40(sp)
     264:	f022                	sd	s0,32(sp)
     266:	ec26                	sd	s1,24(sp)
     268:	e84a                	sd	s2,16(sp)
     26a:	e44e                	sd	s3,8(sp)
     26c:	e052                	sd	s4,0(sp)
     26e:	1800                	addi	s0,sp,48
     270:	00003917          	auipc	s2,0x3
     274:	39090913          	addi	s2,s2,912 # 3600 <history>
  for (i = 0; i < history_count; i++) {
     278:	4481                	li	s1,0
    printf("%d %s\n", i + 1, history[i]);
     27a:	00001a17          	auipc	s4,0x1
     27e:	70ea0a13          	addi	s4,s4,1806 # 1988 <malloc+0x13e>
  for (i = 0; i < history_count; i++) {
     282:	00003997          	auipc	s3,0x3
     286:	d8e98993          	addi	s3,s3,-626 # 3010 <history_count>
    printf("%d %s\n", i + 1, history[i]);
     28a:	0014859b          	addiw	a1,s1,1
     28e:	84ae                	mv	s1,a1
     290:	864a                	mv	a2,s2
     292:	8552                	mv	a0,s4
     294:	4fe010ef          	jal	1792 <printf>
  for (i = 0; i < history_count; i++) {
     298:	06490913          	addi	s2,s2,100
     29c:	0009a783          	lw	a5,0(s3)
     2a0:	fef4c5e3          	blt	s1,a5,28a <print_history+0x36>
  }
}
     2a4:	70a2                	ld	ra,40(sp)
     2a6:	7402                	ld	s0,32(sp)
     2a8:	64e2                	ld	s1,24(sp)
     2aa:	6942                	ld	s2,16(sp)
     2ac:	69a2                	ld	s3,8(sp)
     2ae:	6a02                	ld	s4,0(sp)
     2b0:	6145                	addi	sp,sp,48
     2b2:	8082                	ret
     2b4:	8082                	ret

00000000000002b6 <get_history>:

char *
get_history(int number)
{
     2b6:	1141                	addi	sp,sp,-16
     2b8:	e406                	sd	ra,8(sp)
     2ba:	e022                	sd	s0,0(sp)
     2bc:	0800                	addi	s0,sp,16
  if (number < 1 || number > history_count)
     2be:	02a05663          	blez	a0,2ea <get_history+0x34>
     2c2:	00003797          	auipc	a5,0x3
     2c6:	d4e7a783          	lw	a5,-690(a5) # 3010 <history_count>
     2ca:	02a7c263          	blt	a5,a0,2ee <get_history+0x38>
    return 0;

  return history[number - 1];
     2ce:	357d                	addiw	a0,a0,-1
     2d0:	06400793          	li	a5,100
     2d4:	02f50533          	mul	a0,a0,a5
     2d8:	00003797          	auipc	a5,0x3
     2dc:	32878793          	addi	a5,a5,808 # 3600 <history>
     2e0:	953e                	add	a0,a0,a5
}
     2e2:	60a2                	ld	ra,8(sp)
     2e4:	6402                	ld	s0,0(sp)
     2e6:	0141                	addi	sp,sp,16
     2e8:	8082                	ret
    return 0;
     2ea:	4501                	li	a0,0
     2ec:	bfdd                	j	2e2 <get_history+0x2c>
     2ee:	4501                	li	a0,0
     2f0:	bfcd                	j	2e2 <get_history+0x2c>

00000000000002f2 <panic>:



void
panic(char *s)
{
     2f2:	1141                	addi	sp,sp,-16
     2f4:	e406                	sd	ra,8(sp)
     2f6:	e022                	sd	s0,0(sp)
     2f8:	0800                	addi	s0,sp,16
     2fa:	862a                	mv	a2,a0
  fprintf(2, "%s\n", s);
     2fc:	00001597          	auipc	a1,0x1
     300:	69458593          	addi	a1,a1,1684 # 1990 <malloc+0x146>
     304:	4509                	li	a0,2
     306:	462010ef          	jal	1768 <fprintf>
  exit(1);
     30a:	4505                	li	a0,1
     30c:	038010ef          	jal	1344 <exit>

0000000000000310 <fork1>:
}

int
fork1(void)
{
     310:	1141                	addi	sp,sp,-16
     312:	e406                	sd	ra,8(sp)
     314:	e022                	sd	s0,0(sp)
     316:	0800                	addi	s0,sp,16
  int pid;

  pid = fork();
     318:	024010ef          	jal	133c <fork>
  if (pid == -1)
     31c:	57fd                	li	a5,-1
     31e:	00f50663          	beq	a0,a5,32a <fork1+0x1a>
    panic("fork");
  return pid;
}
     322:	60a2                	ld	ra,8(sp)
     324:	6402                	ld	s0,0(sp)
     326:	0141                	addi	sp,sp,16
     328:	8082                	ret
    panic("fork");
     32a:	00001517          	auipc	a0,0x1
     32e:	66e50513          	addi	a0,a0,1646 # 1998 <malloc+0x14e>
     332:	fc1ff0ef          	jal	2f2 <panic>

0000000000000336 <runcmd>:
{
     336:	7179                	addi	sp,sp,-48
     338:	f406                	sd	ra,40(sp)
     33a:	f022                	sd	s0,32(sp)
     33c:	1800                	addi	s0,sp,48
  if (cmd == 0)
     33e:	c115                	beqz	a0,362 <runcmd+0x2c>
     340:	ec26                	sd	s1,24(sp)
     342:	84aa                	mv	s1,a0
  switch (cmd->type) {
     344:	4118                	lw	a4,0(a0)
     346:	4795                	li	a5,5
     348:	02e7e163          	bltu	a5,a4,36a <runcmd+0x34>
     34c:	00056783          	lwu	a5,0(a0)
     350:	078a                	slli	a5,a5,0x2
     352:	00001717          	auipc	a4,0x1
     356:	7be70713          	addi	a4,a4,1982 # 1b10 <malloc+0x2c6>
     35a:	97ba                	add	a5,a5,a4
     35c:	439c                	lw	a5,0(a5)
     35e:	97ba                	add	a5,a5,a4
     360:	8782                	jr	a5
     362:	ec26                	sd	s1,24(sp)
    exit(1);
     364:	4505                	li	a0,1
     366:	7df000ef          	jal	1344 <exit>
    panic("runcmd");
     36a:	00001517          	auipc	a0,0x1
     36e:	63650513          	addi	a0,a0,1590 # 19a0 <malloc+0x156>
     372:	f81ff0ef          	jal	2f2 <panic>
    if (ecmd->argv[0] == 0)
     376:	6508                	ld	a0,8(a0)
     378:	c105                	beqz	a0,398 <runcmd+0x62>
    exec(ecmd->argv[0], ecmd->argv);
     37a:	00848593          	addi	a1,s1,8
     37e:	7ff000ef          	jal	137c <exec>
    fprintf(2, "exec %s failed\n", ecmd->argv[0]);
     382:	6490                	ld	a2,8(s1)
     384:	00001597          	auipc	a1,0x1
     388:	62458593          	addi	a1,a1,1572 # 19a8 <malloc+0x15e>
     38c:	4509                	li	a0,2
     38e:	3da010ef          	jal	1768 <fprintf>
  exit(0);
     392:	4501                	li	a0,0
     394:	7b1000ef          	jal	1344 <exit>
      exit(1);
     398:	4505                	li	a0,1
     39a:	7ab000ef          	jal	1344 <exit>
    close(rcmd->fd);
     39e:	5148                	lw	a0,36(a0)
     3a0:	7cd000ef          	jal	136c <close>
    if (open(rcmd->file, rcmd->mode) < 0) {
     3a4:	508c                	lw	a1,32(s1)
     3a6:	6888                	ld	a0,16(s1)
     3a8:	7dd000ef          	jal	1384 <open>
     3ac:	00054563          	bltz	a0,3b6 <runcmd+0x80>
    runcmd(rcmd->cmd);
     3b0:	6488                	ld	a0,8(s1)
     3b2:	f85ff0ef          	jal	336 <runcmd>
      fprintf(2, "open %s failed\n", rcmd->file);
     3b6:	6890                	ld	a2,16(s1)
     3b8:	00001597          	auipc	a1,0x1
     3bc:	60058593          	addi	a1,a1,1536 # 19b8 <malloc+0x16e>
     3c0:	4509                	li	a0,2
     3c2:	3a6010ef          	jal	1768 <fprintf>
      exit(1);
     3c6:	4505                	li	a0,1
     3c8:	77d000ef          	jal	1344 <exit>
    if (fork1() == 0)
     3cc:	f45ff0ef          	jal	310 <fork1>
     3d0:	e501                	bnez	a0,3d8 <runcmd+0xa2>
      runcmd(lcmd->left);
     3d2:	6488                	ld	a0,8(s1)
     3d4:	f63ff0ef          	jal	336 <runcmd>
    wait(0);
     3d8:	4501                	li	a0,0
     3da:	773000ef          	jal	134c <wait>
    runcmd(lcmd->right);
     3de:	6888                	ld	a0,16(s1)
     3e0:	f57ff0ef          	jal	336 <runcmd>
    if (pipe(p) < 0)
     3e4:	fd840513          	addi	a0,s0,-40
     3e8:	76d000ef          	jal	1354 <pipe>
     3ec:	02054763          	bltz	a0,41a <runcmd+0xe4>
    if (fork1() == 0) {
     3f0:	f21ff0ef          	jal	310 <fork1>
     3f4:	e90d                	bnez	a0,426 <runcmd+0xf0>
      close(1);
     3f6:	4505                	li	a0,1
     3f8:	775000ef          	jal	136c <close>
      dup(p[1]);
     3fc:	fdc42503          	lw	a0,-36(s0)
     400:	7bd000ef          	jal	13bc <dup>
      close(p[0]);
     404:	fd842503          	lw	a0,-40(s0)
     408:	765000ef          	jal	136c <close>
      close(p[1]);
     40c:	fdc42503          	lw	a0,-36(s0)
     410:	75d000ef          	jal	136c <close>
      runcmd(pcmd->left);
     414:	6488                	ld	a0,8(s1)
     416:	f21ff0ef          	jal	336 <runcmd>
      panic("pipe");
     41a:	00001517          	auipc	a0,0x1
     41e:	5ae50513          	addi	a0,a0,1454 # 19c8 <malloc+0x17e>
     422:	ed1ff0ef          	jal	2f2 <panic>
    if (fork1() == 0) {
     426:	eebff0ef          	jal	310 <fork1>
     42a:	e115                	bnez	a0,44e <runcmd+0x118>
      close(0);
     42c:	741000ef          	jal	136c <close>
      dup(p[0]);
     430:	fd842503          	lw	a0,-40(s0)
     434:	789000ef          	jal	13bc <dup>
      close(p[0]);
     438:	fd842503          	lw	a0,-40(s0)
     43c:	731000ef          	jal	136c <close>
      close(p[1]);
     440:	fdc42503          	lw	a0,-36(s0)
     444:	729000ef          	jal	136c <close>
      runcmd(pcmd->right);
     448:	6888                	ld	a0,16(s1)
     44a:	eedff0ef          	jal	336 <runcmd>
    close(p[0]);
     44e:	fd842503          	lw	a0,-40(s0)
     452:	71b000ef          	jal	136c <close>
    close(p[1]);
     456:	fdc42503          	lw	a0,-36(s0)
     45a:	713000ef          	jal	136c <close>
    wait(0);
     45e:	4501                	li	a0,0
     460:	6ed000ef          	jal	134c <wait>
    wait(0);
     464:	4501                	li	a0,0
     466:	6e7000ef          	jal	134c <wait>
    break;
     46a:	b725                	j	392 <runcmd+0x5c>
    if (fork1() == 0)
     46c:	ea5ff0ef          	jal	310 <fork1>
     470:	f20511e3          	bnez	a0,392 <runcmd+0x5c>
      runcmd(bcmd->cmd);
     474:	6488                	ld	a0,8(s1)
     476:	ec1ff0ef          	jal	336 <runcmd>

000000000000047a <execcmd>:
//PAGEBREAK!
// Constructors

struct cmd *
execcmd(void)
{
     47a:	1101                	addi	sp,sp,-32
     47c:	ec06                	sd	ra,24(sp)
     47e:	e822                	sd	s0,16(sp)
     480:	e426                	sd	s1,8(sp)
     482:	1000                	addi	s0,sp,32
  struct execcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     484:	0a800513          	li	a0,168
     488:	3c2010ef          	jal	184a <malloc>
     48c:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     48e:	0a800613          	li	a2,168
     492:	4581                	li	a1,0
     494:	487000ef          	jal	111a <memset>
  cmd->type = EXEC;
     498:	4785                	li	a5,1
     49a:	c09c                	sw	a5,0(s1)
  return (struct cmd *)cmd;
}
     49c:	8526                	mv	a0,s1
     49e:	60e2                	ld	ra,24(sp)
     4a0:	6442                	ld	s0,16(sp)
     4a2:	64a2                	ld	s1,8(sp)
     4a4:	6105                	addi	sp,sp,32
     4a6:	8082                	ret

00000000000004a8 <redircmd>:

struct cmd *
redircmd(struct cmd *subcmd, char *file, char *efile, int mode, int fd)
{
     4a8:	7139                	addi	sp,sp,-64
     4aa:	fc06                	sd	ra,56(sp)
     4ac:	f822                	sd	s0,48(sp)
     4ae:	f426                	sd	s1,40(sp)
     4b0:	f04a                	sd	s2,32(sp)
     4b2:	ec4e                	sd	s3,24(sp)
     4b4:	e852                	sd	s4,16(sp)
     4b6:	e456                	sd	s5,8(sp)
     4b8:	e05a                	sd	s6,0(sp)
     4ba:	0080                	addi	s0,sp,64
     4bc:	892a                	mv	s2,a0
     4be:	89ae                	mv	s3,a1
     4c0:	8a32                	mv	s4,a2
     4c2:	8ab6                	mv	s5,a3
     4c4:	8b3a                	mv	s6,a4
  struct redircmd *cmd;

  cmd = malloc(sizeof(*cmd));
     4c6:	02800513          	li	a0,40
     4ca:	380010ef          	jal	184a <malloc>
     4ce:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     4d0:	02800613          	li	a2,40
     4d4:	4581                	li	a1,0
     4d6:	445000ef          	jal	111a <memset>
  cmd->type = REDIR;
     4da:	4789                	li	a5,2
     4dc:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     4de:	0124b423          	sd	s2,8(s1)
  cmd->file = file;
     4e2:	0134b823          	sd	s3,16(s1)
  cmd->efile = efile;
     4e6:	0144bc23          	sd	s4,24(s1)
  cmd->mode = mode;
     4ea:	0354a023          	sw	s5,32(s1)
  cmd->fd = fd;
     4ee:	0364a223          	sw	s6,36(s1)
  return (struct cmd *)cmd;
}
     4f2:	8526                	mv	a0,s1
     4f4:	70e2                	ld	ra,56(sp)
     4f6:	7442                	ld	s0,48(sp)
     4f8:	74a2                	ld	s1,40(sp)
     4fa:	7902                	ld	s2,32(sp)
     4fc:	69e2                	ld	s3,24(sp)
     4fe:	6a42                	ld	s4,16(sp)
     500:	6aa2                	ld	s5,8(sp)
     502:	6b02                	ld	s6,0(sp)
     504:	6121                	addi	sp,sp,64
     506:	8082                	ret

0000000000000508 <pipecmd>:

struct cmd *
pipecmd(struct cmd *left, struct cmd *right)
{
     508:	7179                	addi	sp,sp,-48
     50a:	f406                	sd	ra,40(sp)
     50c:	f022                	sd	s0,32(sp)
     50e:	ec26                	sd	s1,24(sp)
     510:	e84a                	sd	s2,16(sp)
     512:	e44e                	sd	s3,8(sp)
     514:	1800                	addi	s0,sp,48
     516:	892a                	mv	s2,a0
     518:	89ae                	mv	s3,a1
  struct pipecmd *cmd;

  cmd = malloc(sizeof(*cmd));
     51a:	4561                	li	a0,24
     51c:	32e010ef          	jal	184a <malloc>
     520:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     522:	4661                	li	a2,24
     524:	4581                	li	a1,0
     526:	3f5000ef          	jal	111a <memset>
  cmd->type = PIPE;
     52a:	478d                	li	a5,3
     52c:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     52e:	0124b423          	sd	s2,8(s1)
  cmd->right = right;
     532:	0134b823          	sd	s3,16(s1)
  return (struct cmd *)cmd;
}
     536:	8526                	mv	a0,s1
     538:	70a2                	ld	ra,40(sp)
     53a:	7402                	ld	s0,32(sp)
     53c:	64e2                	ld	s1,24(sp)
     53e:	6942                	ld	s2,16(sp)
     540:	69a2                	ld	s3,8(sp)
     542:	6145                	addi	sp,sp,48
     544:	8082                	ret

0000000000000546 <listcmd>:

struct cmd *
listcmd(struct cmd *left, struct cmd *right)
{
     546:	7179                	addi	sp,sp,-48
     548:	f406                	sd	ra,40(sp)
     54a:	f022                	sd	s0,32(sp)
     54c:	ec26                	sd	s1,24(sp)
     54e:	e84a                	sd	s2,16(sp)
     550:	e44e                	sd	s3,8(sp)
     552:	1800                	addi	s0,sp,48
     554:	892a                	mv	s2,a0
     556:	89ae                	mv	s3,a1
  struct listcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     558:	4561                	li	a0,24
     55a:	2f0010ef          	jal	184a <malloc>
     55e:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     560:	4661                	li	a2,24
     562:	4581                	li	a1,0
     564:	3b7000ef          	jal	111a <memset>
  cmd->type = LIST;
     568:	4791                	li	a5,4
     56a:	c09c                	sw	a5,0(s1)
  cmd->left = left;
     56c:	0124b423          	sd	s2,8(s1)
  cmd->right = right;
     570:	0134b823          	sd	s3,16(s1)
  return (struct cmd *)cmd;
}
     574:	8526                	mv	a0,s1
     576:	70a2                	ld	ra,40(sp)
     578:	7402                	ld	s0,32(sp)
     57a:	64e2                	ld	s1,24(sp)
     57c:	6942                	ld	s2,16(sp)
     57e:	69a2                	ld	s3,8(sp)
     580:	6145                	addi	sp,sp,48
     582:	8082                	ret

0000000000000584 <backcmd>:


struct cmd *
backcmd(struct cmd *subcmd)
{
     584:	1101                	addi	sp,sp,-32
     586:	ec06                	sd	ra,24(sp)
     588:	e822                	sd	s0,16(sp)
     58a:	e426                	sd	s1,8(sp)
     58c:	e04a                	sd	s2,0(sp)
     58e:	1000                	addi	s0,sp,32
     590:	892a                	mv	s2,a0
  struct backcmd *cmd;

  cmd = malloc(sizeof(*cmd));
     592:	4541                	li	a0,16
     594:	2b6010ef          	jal	184a <malloc>
     598:	84aa                	mv	s1,a0
  memset(cmd, 0, sizeof(*cmd));
     59a:	4641                	li	a2,16
     59c:	4581                	li	a1,0
     59e:	37d000ef          	jal	111a <memset>
  cmd->type = BACK;
     5a2:	4795                	li	a5,5
     5a4:	c09c                	sw	a5,0(s1)
  cmd->cmd = subcmd;
     5a6:	0124b423          	sd	s2,8(s1)
  return (struct cmd *)cmd;
}
     5aa:	8526                	mv	a0,s1
     5ac:	60e2                	ld	ra,24(sp)
     5ae:	6442                	ld	s0,16(sp)
     5b0:	64a2                	ld	s1,8(sp)
     5b2:	6902                	ld	s2,0(sp)
     5b4:	6105                	addi	sp,sp,32
     5b6:	8082                	ret

00000000000005b8 <gettoken>:
char whitespace[] = " \t\r\n\v";
char symbols[] = "<|>&;()";

int
gettoken(char **ps, char *es, char **q, char **eq)
{
     5b8:	7139                	addi	sp,sp,-64
     5ba:	fc06                	sd	ra,56(sp)
     5bc:	f822                	sd	s0,48(sp)
     5be:	f426                	sd	s1,40(sp)
     5c0:	f04a                	sd	s2,32(sp)
     5c2:	ec4e                	sd	s3,24(sp)
     5c4:	e852                	sd	s4,16(sp)
     5c6:	e456                	sd	s5,8(sp)
     5c8:	e05a                	sd	s6,0(sp)
     5ca:	0080                	addi	s0,sp,64
     5cc:	8a2a                	mv	s4,a0
     5ce:	892e                	mv	s2,a1
     5d0:	8ab2                	mv	s5,a2
     5d2:	8b36                	mv	s6,a3
  char *s;
  int ret;

  s = *ps;
     5d4:	6104                	ld	s1,0(a0)
  while (s < es && strchr(whitespace, *s))
     5d6:	00003997          	auipc	s3,0x3
     5da:	a3298993          	addi	s3,s3,-1486 # 3008 <whitespace>
     5de:	00b4fc63          	bgeu	s1,a1,5f6 <gettoken+0x3e>
     5e2:	0004c583          	lbu	a1,0(s1)
     5e6:	854e                	mv	a0,s3
     5e8:	359000ef          	jal	1140 <strchr>
     5ec:	c509                	beqz	a0,5f6 <gettoken+0x3e>
    s++;
     5ee:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     5f0:	fe9919e3          	bne	s2,s1,5e2 <gettoken+0x2a>
     5f4:	84ca                	mv	s1,s2
  if (q)
     5f6:	000a8463          	beqz	s5,5fe <gettoken+0x46>
    *q = s;
     5fa:	009ab023          	sd	s1,0(s5)
  ret = *s;
     5fe:	0004c783          	lbu	a5,0(s1)
     602:	00078a9b          	sext.w	s5,a5
  switch (*s) {
     606:	03c00713          	li	a4,60
     60a:	06f76463          	bltu	a4,a5,672 <gettoken+0xba>
     60e:	03a00713          	li	a4,58
     612:	00f76e63          	bltu	a4,a5,62e <gettoken+0x76>
     616:	cf89                	beqz	a5,630 <gettoken+0x78>
     618:	02600713          	li	a4,38
     61c:	00e78963          	beq	a5,a4,62e <gettoken+0x76>
     620:	fd87879b          	addiw	a5,a5,-40
     624:	0ff7f793          	zext.b	a5,a5
     628:	4705                	li	a4,1
     62a:	06f76563          	bltu	a4,a5,694 <gettoken+0xdc>
  case '(':
  case ')':
  case ';':
  case '&':
  case '<':
    s++;
     62e:	0485                	addi	s1,s1,1
    ret = 'a';
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
      s++;
    break;
  }
  if (eq)
     630:	000b0463          	beqz	s6,638 <gettoken+0x80>
    *eq = s;
     634:	009b3023          	sd	s1,0(s6)

  while (s < es && strchr(whitespace, *s))
     638:	00003997          	auipc	s3,0x3
     63c:	9d098993          	addi	s3,s3,-1584 # 3008 <whitespace>
     640:	0124fc63          	bgeu	s1,s2,658 <gettoken+0xa0>
     644:	0004c583          	lbu	a1,0(s1)
     648:	854e                	mv	a0,s3
     64a:	2f7000ef          	jal	1140 <strchr>
     64e:	c509                	beqz	a0,658 <gettoken+0xa0>
    s++;
     650:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     652:	fe9919e3          	bne	s2,s1,644 <gettoken+0x8c>
     656:	84ca                	mv	s1,s2
  *ps = s;
     658:	009a3023          	sd	s1,0(s4)
  return ret;
}
     65c:	8556                	mv	a0,s5
     65e:	70e2                	ld	ra,56(sp)
     660:	7442                	ld	s0,48(sp)
     662:	74a2                	ld	s1,40(sp)
     664:	7902                	ld	s2,32(sp)
     666:	69e2                	ld	s3,24(sp)
     668:	6a42                	ld	s4,16(sp)
     66a:	6aa2                	ld	s5,8(sp)
     66c:	6b02                	ld	s6,0(sp)
     66e:	6121                	addi	sp,sp,64
     670:	8082                	ret
  switch (*s) {
     672:	03e00713          	li	a4,62
     676:	00e79b63          	bne	a5,a4,68c <gettoken+0xd4>
    if (*s == '>') {
     67a:	0014c703          	lbu	a4,1(s1)
     67e:	03e00793          	li	a5,62
     682:	04f70863          	beq	a4,a5,6d2 <gettoken+0x11a>
    s++;
     686:	0485                	addi	s1,s1,1
  ret = *s;
     688:	8abe                	mv	s5,a5
     68a:	b75d                	j	630 <gettoken+0x78>
  switch (*s) {
     68c:	07c00713          	li	a4,124
     690:	f8e78fe3          	beq	a5,a4,62e <gettoken+0x76>
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     694:	00003997          	auipc	s3,0x3
     698:	97498993          	addi	s3,s3,-1676 # 3008 <whitespace>
     69c:	00003a97          	auipc	s5,0x3
     6a0:	964a8a93          	addi	s5,s5,-1692 # 3000 <symbols>
     6a4:	0524f163          	bgeu	s1,s2,6e6 <gettoken+0x12e>
     6a8:	0004c583          	lbu	a1,0(s1)
     6ac:	854e                	mv	a0,s3
     6ae:	293000ef          	jal	1140 <strchr>
     6b2:	e51d                	bnez	a0,6e0 <gettoken+0x128>
     6b4:	0004c583          	lbu	a1,0(s1)
     6b8:	8556                	mv	a0,s5
     6ba:	287000ef          	jal	1140 <strchr>
     6be:	ed11                	bnez	a0,6da <gettoken+0x122>
      s++;
     6c0:	0485                	addi	s1,s1,1
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
     6c2:	fe9913e3          	bne	s2,s1,6a8 <gettoken+0xf0>
  if (eq)
     6c6:	84ca                	mv	s1,s2
    ret = 'a';
     6c8:	06100a93          	li	s5,97
  if (eq)
     6cc:	f60b14e3          	bnez	s6,634 <gettoken+0x7c>
     6d0:	b761                	j	658 <gettoken+0xa0>
      s++;
     6d2:	0489                	addi	s1,s1,2
      ret = '+';
     6d4:	02b00a93          	li	s5,43
     6d8:	bfa1                	j	630 <gettoken+0x78>
    ret = 'a';
     6da:	06100a93          	li	s5,97
     6de:	bf89                	j	630 <gettoken+0x78>
     6e0:	06100a93          	li	s5,97
     6e4:	b7b1                	j	630 <gettoken+0x78>
     6e6:	06100a93          	li	s5,97
  if (eq)
     6ea:	f40b15e3          	bnez	s6,634 <gettoken+0x7c>
     6ee:	b7ad                	j	658 <gettoken+0xa0>

00000000000006f0 <peek>:

int
peek(char **ps, char *es, char *toks)
{
     6f0:	7139                	addi	sp,sp,-64
     6f2:	fc06                	sd	ra,56(sp)
     6f4:	f822                	sd	s0,48(sp)
     6f6:	f426                	sd	s1,40(sp)
     6f8:	f04a                	sd	s2,32(sp)
     6fa:	ec4e                	sd	s3,24(sp)
     6fc:	e852                	sd	s4,16(sp)
     6fe:	e456                	sd	s5,8(sp)
     700:	0080                	addi	s0,sp,64
     702:	8a2a                	mv	s4,a0
     704:	892e                	mv	s2,a1
     706:	8ab2                	mv	s5,a2
  char *s;

  s = *ps;
     708:	6104                	ld	s1,0(a0)
  while (s < es && strchr(whitespace, *s))
     70a:	00003997          	auipc	s3,0x3
     70e:	8fe98993          	addi	s3,s3,-1794 # 3008 <whitespace>
     712:	00b4fc63          	bgeu	s1,a1,72a <peek+0x3a>
     716:	0004c583          	lbu	a1,0(s1)
     71a:	854e                	mv	a0,s3
     71c:	225000ef          	jal	1140 <strchr>
     720:	c509                	beqz	a0,72a <peek+0x3a>
    s++;
     722:	0485                	addi	s1,s1,1
  while (s < es && strchr(whitespace, *s))
     724:	fe9919e3          	bne	s2,s1,716 <peek+0x26>
     728:	84ca                	mv	s1,s2
  *ps = s;
     72a:	009a3023          	sd	s1,0(s4)
  return *s && strchr(toks, *s);
     72e:	0004c583          	lbu	a1,0(s1)
     732:	4501                	li	a0,0
     734:	e991                	bnez	a1,748 <peek+0x58>
}
     736:	70e2                	ld	ra,56(sp)
     738:	7442                	ld	s0,48(sp)
     73a:	74a2                	ld	s1,40(sp)
     73c:	7902                	ld	s2,32(sp)
     73e:	69e2                	ld	s3,24(sp)
     740:	6a42                	ld	s4,16(sp)
     742:	6aa2                	ld	s5,8(sp)
     744:	6121                	addi	sp,sp,64
     746:	8082                	ret
  return *s && strchr(toks, *s);
     748:	8556                	mv	a0,s5
     74a:	1f7000ef          	jal	1140 <strchr>
     74e:	00a03533          	snez	a0,a0
     752:	b7d5                	j	736 <peek+0x46>

0000000000000754 <parseredirs>:
  return cmd;
}

struct cmd *
parseredirs(struct cmd *cmd, char **ps, char *es)
{
     754:	7159                	addi	sp,sp,-112
     756:	f486                	sd	ra,104(sp)
     758:	f0a2                	sd	s0,96(sp)
     75a:	eca6                	sd	s1,88(sp)
     75c:	e8ca                	sd	s2,80(sp)
     75e:	e4ce                	sd	s3,72(sp)
     760:	e0d2                	sd	s4,64(sp)
     762:	fc56                	sd	s5,56(sp)
     764:	f85a                	sd	s6,48(sp)
     766:	f45e                	sd	s7,40(sp)
     768:	f062                	sd	s8,32(sp)
     76a:	ec66                	sd	s9,24(sp)
     76c:	1880                	addi	s0,sp,112
     76e:	8a2a                	mv	s4,a0
     770:	89ae                	mv	s3,a1
     772:	8932                	mv	s2,a2
  int tok;
  char *q, *eq;

  while (peek(ps, es, "<>")) {
     774:	00001b17          	auipc	s6,0x1
     778:	27cb0b13          	addi	s6,s6,636 # 19f0 <malloc+0x1a6>
    tok = gettoken(ps, es, 0, 0);
    if (gettoken(ps, es, &q, &eq) != 'a')
     77c:	f9040c93          	addi	s9,s0,-112
     780:	f9840c13          	addi	s8,s0,-104
     784:	06100b93          	li	s7,97
  while (peek(ps, es, "<>")) {
     788:	a00d                	j	7aa <parseredirs+0x56>
      panic("missing file for redirection");
     78a:	00001517          	auipc	a0,0x1
     78e:	24650513          	addi	a0,a0,582 # 19d0 <malloc+0x186>
     792:	b61ff0ef          	jal	2f2 <panic>
    switch (tok) {
    case '<':
      cmd = redircmd(cmd, q, eq, O_RDONLY, 0);
     796:	4701                	li	a4,0
     798:	4681                	li	a3,0
     79a:	f9043603          	ld	a2,-112(s0)
     79e:	f9843583          	ld	a1,-104(s0)
     7a2:	8552                	mv	a0,s4
     7a4:	d05ff0ef          	jal	4a8 <redircmd>
     7a8:	8a2a                	mv	s4,a0
    switch (tok) {
     7aa:	03c00a93          	li	s5,60
  while (peek(ps, es, "<>")) {
     7ae:	865a                	mv	a2,s6
     7b0:	85ca                	mv	a1,s2
     7b2:	854e                	mv	a0,s3
     7b4:	f3dff0ef          	jal	6f0 <peek>
     7b8:	c135                	beqz	a0,81c <parseredirs+0xc8>
    tok = gettoken(ps, es, 0, 0);
     7ba:	4681                	li	a3,0
     7bc:	4601                	li	a2,0
     7be:	85ca                	mv	a1,s2
     7c0:	854e                	mv	a0,s3
     7c2:	df7ff0ef          	jal	5b8 <gettoken>
     7c6:	84aa                	mv	s1,a0
    if (gettoken(ps, es, &q, &eq) != 'a')
     7c8:	86e6                	mv	a3,s9
     7ca:	8662                	mv	a2,s8
     7cc:	85ca                	mv	a1,s2
     7ce:	854e                	mv	a0,s3
     7d0:	de9ff0ef          	jal	5b8 <gettoken>
     7d4:	fb751be3          	bne	a0,s7,78a <parseredirs+0x36>
    switch (tok) {
     7d8:	fb548fe3          	beq	s1,s5,796 <parseredirs+0x42>
     7dc:	03e00793          	li	a5,62
     7e0:	02f48263          	beq	s1,a5,804 <parseredirs+0xb0>
     7e4:	02b00793          	li	a5,43
     7e8:	fcf493e3          	bne	s1,a5,7ae <parseredirs+0x5a>
      break;
    case '>':
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE | O_TRUNC, 1);
      break;
    case '+': // >>
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE, 1);
     7ec:	4705                	li	a4,1
     7ee:	20100693          	li	a3,513
     7f2:	f9043603          	ld	a2,-112(s0)
     7f6:	f9843583          	ld	a1,-104(s0)
     7fa:	8552                	mv	a0,s4
     7fc:	cadff0ef          	jal	4a8 <redircmd>
     800:	8a2a                	mv	s4,a0
      break;
     802:	b765                	j	7aa <parseredirs+0x56>
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE | O_TRUNC, 1);
     804:	4705                	li	a4,1
     806:	60100693          	li	a3,1537
     80a:	f9043603          	ld	a2,-112(s0)
     80e:	f9843583          	ld	a1,-104(s0)
     812:	8552                	mv	a0,s4
     814:	c95ff0ef          	jal	4a8 <redircmd>
     818:	8a2a                	mv	s4,a0
      break;
     81a:	bf41                	j	7aa <parseredirs+0x56>
    }
  }
  return cmd;
}
     81c:	8552                	mv	a0,s4
     81e:	70a6                	ld	ra,104(sp)
     820:	7406                	ld	s0,96(sp)
     822:	64e6                	ld	s1,88(sp)
     824:	6946                	ld	s2,80(sp)
     826:	69a6                	ld	s3,72(sp)
     828:	6a06                	ld	s4,64(sp)
     82a:	7ae2                	ld	s5,56(sp)
     82c:	7b42                	ld	s6,48(sp)
     82e:	7ba2                	ld	s7,40(sp)
     830:	7c02                	ld	s8,32(sp)
     832:	6ce2                	ld	s9,24(sp)
     834:	6165                	addi	sp,sp,112
     836:	8082                	ret

0000000000000838 <parseexec>:
  return cmd;
}

struct cmd *
parseexec(char **ps, char *es)
{
     838:	7119                	addi	sp,sp,-128
     83a:	fc86                	sd	ra,120(sp)
     83c:	f8a2                	sd	s0,112(sp)
     83e:	f4a6                	sd	s1,104(sp)
     840:	e8d2                	sd	s4,80(sp)
     842:	e4d6                	sd	s5,72(sp)
     844:	0100                	addi	s0,sp,128
     846:	8a2a                	mv	s4,a0
     848:	8aae                	mv	s5,a1
  char *q, *eq;
  int tok, argc;
  struct execcmd *cmd;
  struct cmd *ret;

  if (peek(ps, es, "("))
     84a:	00001617          	auipc	a2,0x1
     84e:	1ae60613          	addi	a2,a2,430 # 19f8 <malloc+0x1ae>
     852:	e9fff0ef          	jal	6f0 <peek>
     856:	e121                	bnez	a0,896 <parseexec+0x5e>
     858:	f0ca                	sd	s2,96(sp)
     85a:	ecce                	sd	s3,88(sp)
     85c:	e0da                	sd	s6,64(sp)
     85e:	fc5e                	sd	s7,56(sp)
     860:	f862                	sd	s8,48(sp)
     862:	f466                	sd	s9,40(sp)
     864:	f06a                	sd	s10,32(sp)
     866:	ec6e                	sd	s11,24(sp)
     868:	892a                	mv	s2,a0
    return parseblock(ps, es);

  ret = execcmd();
     86a:	c11ff0ef          	jal	47a <execcmd>
     86e:	89aa                	mv	s3,a0
     870:	8daa                	mv	s11,a0
  cmd = (struct execcmd *)ret;

  argc = 0;
  ret = parseredirs(ret, ps, es);
     872:	8656                	mv	a2,s5
     874:	85d2                	mv	a1,s4
     876:	edfff0ef          	jal	754 <parseredirs>
     87a:	84aa                	mv	s1,a0
  while (!peek(ps, es, "|)&;")) {
     87c:	09a1                	addi	s3,s3,8
     87e:	00001b17          	auipc	s6,0x1
     882:	19ab0b13          	addi	s6,s6,410 # 1a18 <malloc+0x1ce>
    if ((tok = gettoken(ps, es, &q, &eq)) == 0)
     886:	f8040c13          	addi	s8,s0,-128
     88a:	f8840b93          	addi	s7,s0,-120
      break;
    if (tok != 'a')
     88e:	06100d13          	li	s10,97
      panic("syntax");
    cmd->argv[argc] = q;
    cmd->eargv[argc] = eq;
    argc++;
    if (argc >= MAXARGS)
     892:	4ca9                	li	s9,10
  while (!peek(ps, es, "|)&;")) {
     894:	a81d                	j	8ca <parseexec+0x92>
    return parseblock(ps, es);
     896:	85d6                	mv	a1,s5
     898:	8552                	mv	a0,s4
     89a:	178000ef          	jal	a12 <parseblock>
     89e:	84aa                	mv	s1,a0
    ret = parseredirs(ret, ps, es);
  }
  cmd->argv[argc] = 0;
  cmd->eargv[argc] = 0;
  return ret;
}
     8a0:	8526                	mv	a0,s1
     8a2:	70e6                	ld	ra,120(sp)
     8a4:	7446                	ld	s0,112(sp)
     8a6:	74a6                	ld	s1,104(sp)
     8a8:	6a46                	ld	s4,80(sp)
     8aa:	6aa6                	ld	s5,72(sp)
     8ac:	6109                	addi	sp,sp,128
     8ae:	8082                	ret
      panic("syntax");
     8b0:	00001517          	auipc	a0,0x1
     8b4:	15050513          	addi	a0,a0,336 # 1a00 <malloc+0x1b6>
     8b8:	a3bff0ef          	jal	2f2 <panic>
    if (argc >= MAXARGS)
     8bc:	09a1                	addi	s3,s3,8
    ret = parseredirs(ret, ps, es);
     8be:	8656                	mv	a2,s5
     8c0:	85d2                	mv	a1,s4
     8c2:	8526                	mv	a0,s1
     8c4:	e91ff0ef          	jal	754 <parseredirs>
     8c8:	84aa                	mv	s1,a0
  while (!peek(ps, es, "|)&;")) {
     8ca:	865a                	mv	a2,s6
     8cc:	85d6                	mv	a1,s5
     8ce:	8552                	mv	a0,s4
     8d0:	e21ff0ef          	jal	6f0 <peek>
     8d4:	e91d                	bnez	a0,90a <parseexec+0xd2>
    if ((tok = gettoken(ps, es, &q, &eq)) == 0)
     8d6:	86e2                	mv	a3,s8
     8d8:	865e                	mv	a2,s7
     8da:	85d6                	mv	a1,s5
     8dc:	8552                	mv	a0,s4
     8de:	cdbff0ef          	jal	5b8 <gettoken>
     8e2:	c505                	beqz	a0,90a <parseexec+0xd2>
    if (tok != 'a')
     8e4:	fda516e3          	bne	a0,s10,8b0 <parseexec+0x78>
    cmd->argv[argc] = q;
     8e8:	f8843783          	ld	a5,-120(s0)
     8ec:	00f9b023          	sd	a5,0(s3)
    cmd->eargv[argc] = eq;
     8f0:	f8043783          	ld	a5,-128(s0)
     8f4:	04f9b823          	sd	a5,80(s3)
    argc++;
     8f8:	2905                	addiw	s2,s2,1
    if (argc >= MAXARGS)
     8fa:	fd9911e3          	bne	s2,s9,8bc <parseexec+0x84>
      panic("too many args");
     8fe:	00001517          	auipc	a0,0x1
     902:	10a50513          	addi	a0,a0,266 # 1a08 <malloc+0x1be>
     906:	9edff0ef          	jal	2f2 <panic>
  cmd->argv[argc] = 0;
     90a:	090e                	slli	s2,s2,0x3
     90c:	012d87b3          	add	a5,s11,s2
     910:	0007b423          	sd	zero,8(a5)
  cmd->eargv[argc] = 0;
     914:	0407bc23          	sd	zero,88(a5)
     918:	7906                	ld	s2,96(sp)
     91a:	69e6                	ld	s3,88(sp)
     91c:	6b06                	ld	s6,64(sp)
     91e:	7be2                	ld	s7,56(sp)
     920:	7c42                	ld	s8,48(sp)
     922:	7ca2                	ld	s9,40(sp)
     924:	7d02                	ld	s10,32(sp)
     926:	6de2                	ld	s11,24(sp)
  return ret;
     928:	bfa5                	j	8a0 <parseexec+0x68>

000000000000092a <parsepipe>:
{
     92a:	7179                	addi	sp,sp,-48
     92c:	f406                	sd	ra,40(sp)
     92e:	f022                	sd	s0,32(sp)
     930:	ec26                	sd	s1,24(sp)
     932:	e84a                	sd	s2,16(sp)
     934:	e44e                	sd	s3,8(sp)
     936:	e052                	sd	s4,0(sp)
     938:	1800                	addi	s0,sp,48
     93a:	892a                	mv	s2,a0
     93c:	8a2a                	mv	s4,a0
     93e:	84ae                	mv	s1,a1
  cmd = parseexec(ps, es);
     940:	ef9ff0ef          	jal	838 <parseexec>
     944:	89aa                	mv	s3,a0
  if (peek(ps, es, "|")) {
     946:	00001617          	auipc	a2,0x1
     94a:	0da60613          	addi	a2,a2,218 # 1a20 <malloc+0x1d6>
     94e:	85a6                	mv	a1,s1
     950:	854a                	mv	a0,s2
     952:	d9fff0ef          	jal	6f0 <peek>
     956:	e911                	bnez	a0,96a <parsepipe+0x40>
}
     958:	854e                	mv	a0,s3
     95a:	70a2                	ld	ra,40(sp)
     95c:	7402                	ld	s0,32(sp)
     95e:	64e2                	ld	s1,24(sp)
     960:	6942                	ld	s2,16(sp)
     962:	69a2                	ld	s3,8(sp)
     964:	6a02                	ld	s4,0(sp)
     966:	6145                	addi	sp,sp,48
     968:	8082                	ret
    gettoken(ps, es, 0, 0);
     96a:	4681                	li	a3,0
     96c:	4601                	li	a2,0
     96e:	85a6                	mv	a1,s1
     970:	8552                	mv	a0,s4
     972:	c47ff0ef          	jal	5b8 <gettoken>
    cmd = pipecmd(cmd, parsepipe(ps, es));
     976:	85a6                	mv	a1,s1
     978:	8552                	mv	a0,s4
     97a:	fb1ff0ef          	jal	92a <parsepipe>
     97e:	85aa                	mv	a1,a0
     980:	854e                	mv	a0,s3
     982:	b87ff0ef          	jal	508 <pipecmd>
     986:	89aa                	mv	s3,a0
  return cmd;
     988:	bfc1                	j	958 <parsepipe+0x2e>

000000000000098a <parseline>:
{
     98a:	7179                	addi	sp,sp,-48
     98c:	f406                	sd	ra,40(sp)
     98e:	f022                	sd	s0,32(sp)
     990:	ec26                	sd	s1,24(sp)
     992:	e84a                	sd	s2,16(sp)
     994:	e44e                	sd	s3,8(sp)
     996:	e052                	sd	s4,0(sp)
     998:	1800                	addi	s0,sp,48
     99a:	892a                	mv	s2,a0
     99c:	89ae                	mv	s3,a1
  cmd = parsepipe(ps, es);
     99e:	f8dff0ef          	jal	92a <parsepipe>
     9a2:	84aa                	mv	s1,a0
  while (peek(ps, es, "&")) {
     9a4:	00001a17          	auipc	s4,0x1
     9a8:	084a0a13          	addi	s4,s4,132 # 1a28 <malloc+0x1de>
     9ac:	a819                	j	9c2 <parseline+0x38>
    gettoken(ps, es, 0, 0);
     9ae:	4681                	li	a3,0
     9b0:	4601                	li	a2,0
     9b2:	85ce                	mv	a1,s3
     9b4:	854a                	mv	a0,s2
     9b6:	c03ff0ef          	jal	5b8 <gettoken>
    cmd = backcmd(cmd);
     9ba:	8526                	mv	a0,s1
     9bc:	bc9ff0ef          	jal	584 <backcmd>
     9c0:	84aa                	mv	s1,a0
  while (peek(ps, es, "&")) {
     9c2:	8652                	mv	a2,s4
     9c4:	85ce                	mv	a1,s3
     9c6:	854a                	mv	a0,s2
     9c8:	d29ff0ef          	jal	6f0 <peek>
     9cc:	f16d                	bnez	a0,9ae <parseline+0x24>
  if (peek(ps, es, ";")) {
     9ce:	00001617          	auipc	a2,0x1
     9d2:	06260613          	addi	a2,a2,98 # 1a30 <malloc+0x1e6>
     9d6:	85ce                	mv	a1,s3
     9d8:	854a                	mv	a0,s2
     9da:	d17ff0ef          	jal	6f0 <peek>
     9de:	e911                	bnez	a0,9f2 <parseline+0x68>
}
     9e0:	8526                	mv	a0,s1
     9e2:	70a2                	ld	ra,40(sp)
     9e4:	7402                	ld	s0,32(sp)
     9e6:	64e2                	ld	s1,24(sp)
     9e8:	6942                	ld	s2,16(sp)
     9ea:	69a2                	ld	s3,8(sp)
     9ec:	6a02                	ld	s4,0(sp)
     9ee:	6145                	addi	sp,sp,48
     9f0:	8082                	ret
    gettoken(ps, es, 0, 0);
     9f2:	4681                	li	a3,0
     9f4:	4601                	li	a2,0
     9f6:	85ce                	mv	a1,s3
     9f8:	854a                	mv	a0,s2
     9fa:	bbfff0ef          	jal	5b8 <gettoken>
    cmd = listcmd(cmd, parseline(ps, es));
     9fe:	85ce                	mv	a1,s3
     a00:	854a                	mv	a0,s2
     a02:	f89ff0ef          	jal	98a <parseline>
     a06:	85aa                	mv	a1,a0
     a08:	8526                	mv	a0,s1
     a0a:	b3dff0ef          	jal	546 <listcmd>
     a0e:	84aa                	mv	s1,a0
  return cmd;
     a10:	bfc1                	j	9e0 <parseline+0x56>

0000000000000a12 <parseblock>:
{
     a12:	7179                	addi	sp,sp,-48
     a14:	f406                	sd	ra,40(sp)
     a16:	f022                	sd	s0,32(sp)
     a18:	ec26                	sd	s1,24(sp)
     a1a:	e84a                	sd	s2,16(sp)
     a1c:	e44e                	sd	s3,8(sp)
     a1e:	1800                	addi	s0,sp,48
     a20:	84aa                	mv	s1,a0
     a22:	892e                	mv	s2,a1
  if (!peek(ps, es, "("))
     a24:	00001617          	auipc	a2,0x1
     a28:	fd460613          	addi	a2,a2,-44 # 19f8 <malloc+0x1ae>
     a2c:	cc5ff0ef          	jal	6f0 <peek>
     a30:	c539                	beqz	a0,a7e <parseblock+0x6c>
  gettoken(ps, es, 0, 0);
     a32:	4681                	li	a3,0
     a34:	4601                	li	a2,0
     a36:	85ca                	mv	a1,s2
     a38:	8526                	mv	a0,s1
     a3a:	b7fff0ef          	jal	5b8 <gettoken>
  cmd = parseline(ps, es);
     a3e:	85ca                	mv	a1,s2
     a40:	8526                	mv	a0,s1
     a42:	f49ff0ef          	jal	98a <parseline>
     a46:	89aa                	mv	s3,a0
  if (!peek(ps, es, ")"))
     a48:	00001617          	auipc	a2,0x1
     a4c:	00060613          	mv	a2,a2
     a50:	85ca                	mv	a1,s2
     a52:	8526                	mv	a0,s1
     a54:	c9dff0ef          	jal	6f0 <peek>
     a58:	c90d                	beqz	a0,a8a <parseblock+0x78>
  gettoken(ps, es, 0, 0);
     a5a:	4681                	li	a3,0
     a5c:	4601                	li	a2,0
     a5e:	85ca                	mv	a1,s2
     a60:	8526                	mv	a0,s1
     a62:	b57ff0ef          	jal	5b8 <gettoken>
  cmd = parseredirs(cmd, ps, es);
     a66:	864a                	mv	a2,s2
     a68:	85a6                	mv	a1,s1
     a6a:	854e                	mv	a0,s3
     a6c:	ce9ff0ef          	jal	754 <parseredirs>
}
     a70:	70a2                	ld	ra,40(sp)
     a72:	7402                	ld	s0,32(sp)
     a74:	64e2                	ld	s1,24(sp)
     a76:	6942                	ld	s2,16(sp)
     a78:	69a2                	ld	s3,8(sp)
     a7a:	6145                	addi	sp,sp,48
     a7c:	8082                	ret
    panic("parseblock");
     a7e:	00001517          	auipc	a0,0x1
     a82:	fba50513          	addi	a0,a0,-70 # 1a38 <malloc+0x1ee>
     a86:	86dff0ef          	jal	2f2 <panic>
    panic("syntax - missing )");
     a8a:	00001517          	auipc	a0,0x1
     a8e:	fc650513          	addi	a0,a0,-58 # 1a50 <malloc+0x206>
     a92:	861ff0ef          	jal	2f2 <panic>

0000000000000a96 <nulterminate>:

// NUL-terminate all the counted strings.
struct cmd *
nulterminate(struct cmd *cmd)
{
     a96:	1101                	addi	sp,sp,-32
     a98:	ec06                	sd	ra,24(sp)
     a9a:	e822                	sd	s0,16(sp)
     a9c:	e426                	sd	s1,8(sp)
     a9e:	1000                	addi	s0,sp,32
     aa0:	84aa                	mv	s1,a0
  struct execcmd *ecmd;
  struct listcmd *lcmd;
  struct pipecmd *pcmd;
  struct redircmd *rcmd;

  if (cmd == 0)
     aa2:	c131                	beqz	a0,ae6 <nulterminate+0x50>
    return 0;

  switch (cmd->type) {
     aa4:	4118                	lw	a4,0(a0)
     aa6:	4795                	li	a5,5
     aa8:	02e7ef63          	bltu	a5,a4,ae6 <nulterminate+0x50>
     aac:	00056783          	lwu	a5,0(a0)
     ab0:	078a                	slli	a5,a5,0x2
     ab2:	00001717          	auipc	a4,0x1
     ab6:	07670713          	addi	a4,a4,118 # 1b28 <malloc+0x2de>
     aba:	97ba                	add	a5,a5,a4
     abc:	439c                	lw	a5,0(a5)
     abe:	97ba                	add	a5,a5,a4
     ac0:	8782                	jr	a5
  case EXEC:
    ecmd = (struct execcmd *)cmd;
    for (i = 0; ecmd->argv[i]; i++)
     ac2:	651c                	ld	a5,8(a0)
     ac4:	c38d                	beqz	a5,ae6 <nulterminate+0x50>
     ac6:	01050793          	addi	a5,a0,16
      *ecmd->eargv[i] = 0;
     aca:	67b8                	ld	a4,72(a5)
     acc:	00070023          	sb	zero,0(a4)
    for (i = 0; ecmd->argv[i]; i++)
     ad0:	07a1                	addi	a5,a5,8
     ad2:	ff87b703          	ld	a4,-8(a5)
     ad6:	fb75                	bnez	a4,aca <nulterminate+0x34>
     ad8:	a039                	j	ae6 <nulterminate+0x50>
    break;

  case REDIR:
    rcmd = (struct redircmd *)cmd;
    nulterminate(rcmd->cmd);
     ada:	6508                	ld	a0,8(a0)
     adc:	fbbff0ef          	jal	a96 <nulterminate>
    *rcmd->efile = 0;
     ae0:	6c9c                	ld	a5,24(s1)
     ae2:	00078023          	sb	zero,0(a5)
    bcmd = (struct backcmd *)cmd;
    nulterminate(bcmd->cmd);
    break;
  }
  return cmd;
}
     ae6:	8526                	mv	a0,s1
     ae8:	60e2                	ld	ra,24(sp)
     aea:	6442                	ld	s0,16(sp)
     aec:	64a2                	ld	s1,8(sp)
     aee:	6105                	addi	sp,sp,32
     af0:	8082                	ret
    nulterminate(pcmd->left);
     af2:	6508                	ld	a0,8(a0)
     af4:	fa3ff0ef          	jal	a96 <nulterminate>
    nulterminate(pcmd->right);
     af8:	6888                	ld	a0,16(s1)
     afa:	f9dff0ef          	jal	a96 <nulterminate>
    break;
     afe:	b7e5                	j	ae6 <nulterminate+0x50>
    nulterminate(lcmd->left);
     b00:	6508                	ld	a0,8(a0)
     b02:	f95ff0ef          	jal	a96 <nulterminate>
    nulterminate(lcmd->right);
     b06:	6888                	ld	a0,16(s1)
     b08:	f8fff0ef          	jal	a96 <nulterminate>
    break;
     b0c:	bfe9                	j	ae6 <nulterminate+0x50>
    nulterminate(bcmd->cmd);
     b0e:	6508                	ld	a0,8(a0)
     b10:	f87ff0ef          	jal	a96 <nulterminate>
    break;
     b14:	bfc9                	j	ae6 <nulterminate+0x50>

0000000000000b16 <parsecmd>:
{
     b16:	7139                	addi	sp,sp,-64
     b18:	fc06                	sd	ra,56(sp)
     b1a:	f822                	sd	s0,48(sp)
     b1c:	f426                	sd	s1,40(sp)
     b1e:	f04a                	sd	s2,32(sp)
     b20:	ec4e                	sd	s3,24(sp)
     b22:	0080                	addi	s0,sp,64
     b24:	fca43423          	sd	a0,-56(s0)
  es = s + strlen(s);
     b28:	84aa                	mv	s1,a0
     b2a:	5c4000ef          	jal	10ee <strlen>
     b2e:	1502                	slli	a0,a0,0x20
     b30:	9101                	srli	a0,a0,0x20
     b32:	94aa                	add	s1,s1,a0
  cmd = parseline(&s, es);
     b34:	fc840913          	addi	s2,s0,-56
     b38:	85a6                	mv	a1,s1
     b3a:	854a                	mv	a0,s2
     b3c:	e4fff0ef          	jal	98a <parseline>
     b40:	89aa                	mv	s3,a0
  peek(&s, es, "");
     b42:	00001617          	auipc	a2,0x1
     b46:	f5e60613          	addi	a2,a2,-162 # 1aa0 <malloc+0x256>
     b4a:	85a6                	mv	a1,s1
     b4c:	854a                	mv	a0,s2
     b4e:	ba3ff0ef          	jal	6f0 <peek>
  if (s != es) {
     b52:	fc843603          	ld	a2,-56(s0)
     b56:	00961d63          	bne	a2,s1,b70 <parsecmd+0x5a>
  nulterminate(cmd);
     b5a:	854e                	mv	a0,s3
     b5c:	f3bff0ef          	jal	a96 <nulterminate>
}
     b60:	854e                	mv	a0,s3
     b62:	70e2                	ld	ra,56(sp)
     b64:	7442                	ld	s0,48(sp)
     b66:	74a2                	ld	s1,40(sp)
     b68:	7902                	ld	s2,32(sp)
     b6a:	69e2                	ld	s3,24(sp)
     b6c:	6121                	addi	sp,sp,64
     b6e:	8082                	ret
    fprintf(2, "leftovers: %s\n", s);
     b70:	00001597          	auipc	a1,0x1
     b74:	ef858593          	addi	a1,a1,-264 # 1a68 <malloc+0x21e>
     b78:	4509                	li	a0,2
     b7a:	3ef000ef          	jal	1768 <fprintf>
    panic("syntax");
     b7e:	00001517          	auipc	a0,0x1
     b82:	e8250513          	addi	a0,a0,-382 # 1a00 <malloc+0x1b6>
     b86:	f6cff0ef          	jal	2f2 <panic>

0000000000000b8a <main>:
{
     b8a:	7149                	addi	sp,sp,-368
     b8c:	f686                	sd	ra,360(sp)
     b8e:	f2a2                	sd	s0,352(sp)
     b90:	eea6                	sd	s1,344(sp)
     b92:	eaca                	sd	s2,336(sp)
     b94:	e6ce                	sd	s3,328(sp)
     b96:	e2d2                	sd	s4,320(sp)
     b98:	fe56                	sd	s5,312(sp)
     b9a:	fa5a                	sd	s6,304(sp)
     b9c:	f65e                	sd	s7,296(sp)
     b9e:	f262                	sd	s8,288(sp)
     ba0:	ee66                	sd	s9,280(sp)
     ba2:	ea6a                	sd	s10,272(sp)
     ba4:	1a80                	addi	s0,sp,368
  while ((fd = open("console", O_RDWR)) >= 0) {
     ba6:	4489                	li	s1,2
     ba8:	00001917          	auipc	s2,0x1
     bac:	ed090913          	addi	s2,s2,-304 # 1a78 <malloc+0x22e>
     bb0:	85a6                	mv	a1,s1
     bb2:	854a                	mv	a0,s2
     bb4:	7d0000ef          	jal	1384 <open>
     bb8:	00054663          	bltz	a0,bc4 <main+0x3a>
    if (fd >= 3) {
     bbc:	fea4dae3          	bge	s1,a0,bb0 <main+0x26>
      close(fd);
     bc0:	7ac000ef          	jal	136c <close>
  while (getcmd(buf, sizeof(buf)) >= 0) {
     bc4:	06400993          	li	s3,100
     bc8:	00003a17          	auipc	s4,0x3
     bcc:	e20a0a13          	addi	s4,s4,-480 # 39e8 <buf.0>
    while (*cmd == ' ' || *cmd == '\t')
     bd0:	00003a97          	auipc	s5,0x3
     bd4:	450a8a93          	addi	s5,s5,1104 # 4020 <base+0x5d0>
    if (cmd[0] == 'a' &&
     bd8:	06100b13          	li	s6,97
      for (i = 0; i < alias_count; i++) {
     bdc:	00002917          	auipc	s2,0x2
     be0:	43890913          	addi	s2,s2,1080 # 3014 <alias_count>
     be4:	aa95                	j	d58 <main+0x1ce>
      while (cmd[i] >= '0' && cmd[i] <= '9') {
     be6:	0014c783          	lbu	a5,1(s1)
     bea:	fd07871b          	addiw	a4,a5,-48
     bee:	0ff77713          	zext.b	a4,a4
     bf2:	46a5                	li	a3,9
     bf4:	06e6e363          	bltu	a3,a4,c5a <main+0xd0>
     bf8:	8826                	mv	a6,s1
     bfa:	0489                	addi	s1,s1,2
    int number = 0;
     bfc:	4681                	li	a3,0
      while (cmd[i] >= '0' && cmd[i] <= '9') {
     bfe:	45a5                	li	a1,9
        number = number * 10 + (cmd[i] - '0');
     c00:	0026951b          	slliw	a0,a3,0x2
     c04:	9d35                	addw	a0,a0,a3
     c06:	0015151b          	slliw	a0,a0,0x1
     c0a:	fd07879b          	addiw	a5,a5,-48
     c0e:	9d3d                	addw	a0,a0,a5
     c10:	86aa                	mv	a3,a0
      while (cmd[i] >= '0' && cmd[i] <= '9') {
     c12:	0004c783          	lbu	a5,0(s1)
     c16:	8626                	mv	a2,s1
     c18:	0485                	addi	s1,s1,1
     c1a:	fd07871b          	addiw	a4,a5,-48
     c1e:	0ff77713          	zext.b	a4,a4
     c22:	fce5ffe3          	bgeu	a1,a4,c00 <main+0x76>
      if (i == 1 || (cmd[i] != '\n' && cmd[i] != 0)) {
     c26:	4106063b          	subw	a2,a2,a6
     c2a:	4705                	li	a4,1
     c2c:	02e60763          	beq	a2,a4,c5a <main+0xd0>
     c30:	ff678713          	addi	a4,a5,-10
     c34:	c311                	beqz	a4,c38 <main+0xae>
     c36:	e395                	bnez	a5,c5a <main+0xd0>
      oldcmd = get_history(number);
     c38:	e7eff0ef          	jal	2b6 <get_history>
     c3c:	85aa                	mv	a1,a0
      if (oldcmd == 0) {
     c3e:	c50d                	beqz	a0,c68 <main+0xde>
      strcpy(recall, oldcmd);
     c40:	ed040493          	addi	s1,s0,-304
     c44:	8526                	mv	a0,s1
     c46:	458000ef          	jal	109e <strcpy>
      printf("%s\n", cmd);
     c4a:	85a6                	mv	a1,s1
     c4c:	00001517          	auipc	a0,0x1
     c50:	d4450513          	addi	a0,a0,-700 # 1990 <malloc+0x146>
     c54:	33f000ef          	jal	1792 <printf>
     c58:	a2b1                	j	da4 <main+0x21a>
        printf("history: invalid command number\n");
     c5a:	00001517          	auipc	a0,0x1
     c5e:	e2650513          	addi	a0,a0,-474 # 1a80 <malloc+0x236>
     c62:	331000ef          	jal	1792 <printf>
        continue;
     c66:	a8cd                	j	d58 <main+0x1ce>
        printf("history: no such command\n");
     c68:	00001517          	auipc	a0,0x1
     c6c:	e4050513          	addi	a0,a0,-448 # 1aa8 <malloc+0x25e>
     c70:	323000ef          	jal	1792 <printf>
        continue;
     c74:	a0d5                	j	d58 <main+0x1ce>
      print_history();
     c76:	ddeff0ef          	jal	254 <print_history>
      continue;
     c7a:	a8f9                	j	d58 <main+0x1ce>
      while (cmd[pos] == ' ')
     c7c:	4595                	li	a1,5
     c7e:	a265                	j	e26 <main+0x29c>
      int j = 0;
     c80:	4601                	li	a2,0
     c82:	a411                	j	e86 <main+0x2fc>
        print_aliases();
     c84:	c50ff0ef          	jal	d4 <print_aliases>
        continue;
     c88:	a8c1                	j	d58 <main+0x1ce>
      int k = 0;
     c8a:	4681                	li	a3,0
     c8c:	ac85                	j	efc <main+0x372>
      add_alias(name, command);
     c8e:	f3840593          	addi	a1,s0,-200
     c92:	e9840513          	addi	a0,s0,-360
     c96:	b6aff0ef          	jal	0 <add_alias>
      continue;
     c9a:	a87d                	j	d58 <main+0x1ce>
    add_history(cmd);
     c9c:	8526                	mv	a0,s1
     c9e:	cf0ff0ef          	jal	18e <add_history>
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
     ca2:	0004c603          	lbu	a2,0(s1)
             cmd[pos] != '\n' && cmd[pos] != 0 && j < 49) {
     ca6:	0df67793          	andi	a5,a2,223
     caa:	26078d63          	beqz	a5,f24 <main+0x39a>
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
     cae:	ff76079b          	addiw	a5,a2,-9
     cb2:	0ff7f793          	zext.b	a5,a5
     cb6:	4705                	li	a4,1
             cmd[pos] != '\n' && cmd[pos] != 0 && j < 49) {
     cb8:	26f77663          	bgeu	a4,a5,f24 <main+0x39a>
     cbc:	87ba                	mv	a5,a4
        first[j++] = cmd[pos++];
     cbe:	e9840513          	addi	a0,s0,-360
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
     cc2:	85ba                	mv	a1,a4
        first[j++] = cmd[pos++];
     cc4:	00f50733          	add	a4,a0,a5
     cc8:	fec70fa3          	sb	a2,-1(a4)
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
     ccc:	00f48733          	add	a4,s1,a5
     cd0:	00074603          	lbu	a2,0(a4)
             cmd[pos] != '\n' && cmd[pos] != 0 && j < 49) {
     cd4:	0df67693          	andi	a3,a2,223
     cd8:	00d036b3          	snez	a3,a3
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
     cdc:	ff76071b          	addiw	a4,a2,-9
     ce0:	0ff77713          	zext.b	a4,a4
     ce4:	00e5b733          	sltu	a4,a1,a4
             cmd[pos] != '\n' && cmd[pos] != 0 && j < 49) {
     ce8:	8ef9                	and	a3,a3,a4
     cea:	0007871b          	sext.w	a4,a5
     cee:	03172713          	slti	a4,a4,49
     cf2:	8f75                	and	a4,a4,a3
     cf4:	8bbe                	mv	s7,a5
     cf6:	0785                	addi	a5,a5,1
     cf8:	f771                	bnez	a4,cc4 <main+0x13a>
        first[j++] = cmd[pos++];
     cfa:	2b81                	sext.w	s7,s7
      first[j] = 0;
     cfc:	fa0b8793          	addi	a5,s7,-96
     d00:	97a2                	add	a5,a5,s0
     d02:	ee078c23          	sb	zero,-264(a5)
      for (i = 0; i < alias_count; i++) {
     d06:	00092783          	lw	a5,0(s2)
     d0a:	02f05663          	blez	a5,d36 <main+0x1ac>
     d0e:	00002c97          	auipc	s9,0x2
     d12:	312c8c93          	addi	s9,s9,786 # 3020 <alias_names>
     d16:	4c01                	li	s8,0
        if (strcmp(first, alias_names[i]) == 0) {
     d18:	e9840d13          	addi	s10,s0,-360
     d1c:	85e6                	mv	a1,s9
     d1e:	856a                	mv	a0,s10
     d20:	39e000ef          	jal	10be <strcmp>
     d24:	20050263          	beqz	a0,f28 <main+0x39e>
      for (i = 0; i < alias_count; i++) {
     d28:	2c05                	addiw	s8,s8,1
     d2a:	032c8c93          	addi	s9,s9,50
     d2e:	00092783          	lw	a5,0(s2)
     d32:	fefc45e3          	blt	s8,a5,d1c <main+0x192>
    if (cmd[0] == 'c' && cmd[1] == 'd' && cmd[2] == ' ') {
     d36:	0004c703          	lbu	a4,0(s1)
     d3a:	06300793          	li	a5,99
     d3e:	00f71663          	bne	a4,a5,d4a <main+0x1c0>
     d42:	0014c783          	lbu	a5,1(s1)
     d46:	2f378d63          	beq	a5,s3,1040 <main+0x4b6>
      if (fork1() == 0)
     d4a:	dc6ff0ef          	jal	310 <fork1>
     d4e:	32050863          	beqz	a0,107e <main+0x4f4>
      wait(0);
     d52:	4501                	li	a0,0
     d54:	5f8000ef          	jal	134c <wait>
  while (getcmd(buf, sizeof(buf)) >= 0) {
     d58:	85ce                	mv	a1,s3
     d5a:	8552                	mv	a0,s4
     d5c:	be8ff0ef          	jal	144 <getcmd>
     d60:	32054463          	bltz	a0,1088 <main+0x4fe>
    while (*cmd == ' ' || *cmd == '\t')
     d64:	9c8ac783          	lbu	a5,-1592(s5)
     d68:	fe078713          	addi	a4,a5,-32
     d6c:	cb01                	beqz	a4,d7c <main+0x1f2>
     d6e:	ff778713          	addi	a4,a5,-9
    char *cmd = buf;
     d72:	00003497          	auipc	s1,0x3
     d76:	c7648493          	addi	s1,s1,-906 # 39e8 <buf.0>
    while (*cmd == ' ' || *cmd == '\t')
     d7a:	ef11                	bnez	a4,d96 <main+0x20c>
    char *cmd = buf;
     d7c:	00003497          	auipc	s1,0x3
     d80:	c6c48493          	addi	s1,s1,-916 # 39e8 <buf.0>
      cmd++;
     d84:	0485                	addi	s1,s1,1
    while (*cmd == ' ' || *cmd == '\t')
     d86:	0004c783          	lbu	a5,0(s1)
     d8a:	fe078713          	addi	a4,a5,-32
     d8e:	db7d                	beqz	a4,d84 <main+0x1fa>
     d90:	ff778713          	addi	a4,a5,-9
     d94:	db65                	beqz	a4,d84 <main+0x1fa>
    if (*cmd == '\n')
     d96:	4729                	li	a4,10
     d98:	fce780e3          	beq	a5,a4,d58 <main+0x1ce>
    if (cmd[0] == '!') {
     d9c:	02100713          	li	a4,33
     da0:	e4e783e3          	beq	a5,a4,be6 <main+0x5c>
    if (strcmp(cmd, "history\n") == 0) {
     da4:	00001597          	auipc	a1,0x1
     da8:	d2458593          	addi	a1,a1,-732 # 1ac8 <malloc+0x27e>
     dac:	8526                	mv	a0,s1
     dae:	310000ef          	jal	10be <strcmp>
     db2:	ec0502e3          	beqz	a0,c76 <main+0xec>
    if (cmd[0] == 'a' &&
     db6:	0004c783          	lbu	a5,0(s1)
     dba:	ef6791e3          	bne	a5,s6,c9c <main+0x112>
     dbe:	0014c703          	lbu	a4,1(s1)
     dc2:	06c00793          	li	a5,108
     dc6:	ecf71be3          	bne	a4,a5,c9c <main+0x112>
    cmd[1] == 'l' &&
     dca:	0024c703          	lbu	a4,2(s1)
     dce:	06900793          	li	a5,105
     dd2:	ecf715e3          	bne	a4,a5,c9c <main+0x112>
    cmd[2] == 'i' &&
     dd6:	0034c783          	lbu	a5,3(s1)
     dda:	ed6791e3          	bne	a5,s6,c9c <main+0x112>
    cmd[3] == 'a' &&
     dde:	0044c703          	lbu	a4,4(s1)
     de2:	07300793          	li	a5,115
     de6:	eaf71be3          	bne	a4,a5,c9c <main+0x112>
    (cmd[5] == ' ' || cmd[5] == '\n' || cmd[5] == 0)){
     dea:	0054c683          	lbu	a3,5(s1)
     dee:	02000793          	li	a5,32
     df2:	ead7e5e3          	bltu	a5,a3,c9c <main+0x112>
     df6:	4785                	li	a5,1
     df8:	1782                	slli	a5,a5,0x20
     dfa:	40178793          	addi	a5,a5,1025
     dfe:	00d7d7b3          	srl	a5,a5,a3
     e02:	8b85                	andi	a5,a5,1
     e04:	e8078ce3          	beqz	a5,c9c <main+0x112>
      while (cmd[pos] == ' ')
     e08:	02000713          	li	a4,32
     e0c:	e6e698e3          	bne	a3,a4,c7c <main+0xf2>
     e10:	8526                	mv	a0,s1
     e12:	00648713          	addi	a4,s1,6
     e16:	8636                	mv	a2,a3
     e18:	85ba                	mv	a1,a4
     e1a:	0705                	addi	a4,a4,1
     e1c:	fff74683          	lbu	a3,-1(a4)
     e20:	fec68ce3          	beq	a3,a2,e18 <main+0x28e>
        pos++;
     e24:	9d89                	subw	a1,a1,a0
      if (cmd[pos] == '\n' || cmd[pos] == 0) {
     e26:	ff668713          	addi	a4,a3,-10
     e2a:	e4070de3          	beqz	a4,c84 <main+0xfa>
     e2e:	e4068be3          	beqz	a3,c84 <main+0xfa>
      while (cmd[pos] != ' ' && cmd[pos] != '\n' &&
     e32:	00b48833          	add	a6,s1,a1
     e36:	00084503          	lbu	a0,0(a6)
     e3a:	0df57713          	andi	a4,a0,223
             cmd[pos] != 0 && j < 49) {
     e3e:	e40701e3          	beqz	a4,c80 <main+0xf6>
      while (cmd[pos] != ' ' && cmd[pos] != '\n' &&
     e42:	ff650693          	addi	a3,a0,-10
             cmd[pos] != 0 && j < 49) {
     e46:	873e                	mv	a4,a5
        name[j++] = cmd[pos++];
     e48:	e9840893          	addi	a7,s0,-360
             cmd[pos] != 0 && j < 49) {
     e4c:	e2068ae3          	beqz	a3,c80 <main+0xf6>
        name[j++] = cmd[pos++];
     e50:	00e886b3          	add	a3,a7,a4
     e54:	fea68fa3          	sb	a0,-1(a3)
      while (cmd[pos] != ' ' && cmd[pos] != '\n' &&
     e58:	00e806b3          	add	a3,a6,a4
     e5c:	0006c503          	lbu	a0,0(a3)
     e60:	ff650613          	addi	a2,a0,-10
     e64:	00c03633          	snez	a2,a2
             cmd[pos] != 0 && j < 49) {
     e68:	0007069b          	sext.w	a3,a4
     e6c:	0316a693          	slti	a3,a3,49
     e70:	8e75                	and	a2,a2,a3
      while (cmd[pos] != ' ' && cmd[pos] != '\n' &&
     e72:	0df57693          	andi	a3,a0,223
     e76:	00d036b3          	snez	a3,a3
             cmd[pos] != 0 && j < 49) {
     e7a:	8ef1                	and	a3,a3,a2
     e7c:	863a                	mv	a2,a4
     e7e:	0705                	addi	a4,a4,1
     e80:	fae1                	bnez	a3,e50 <main+0x2c6>
     e82:	9db1                	addw	a1,a1,a2
        name[j++] = cmd[pos++];
     e84:	2601                	sext.w	a2,a2
      name[j] = 0;
     e86:	fa060713          	addi	a4,a2,-96
     e8a:	00870633          	add	a2,a4,s0
     e8e:	ee060c23          	sb	zero,-264(a2)
      while (cmd[pos] == ' ')
     e92:	00b48733          	add	a4,s1,a1
     e96:	00074683          	lbu	a3,0(a4)
     e9a:	02000713          	li	a4,32
     e9e:	00e69c63          	bne	a3,a4,eb6 <main+0x32c>
     ea2:	00148713          	addi	a4,s1,1
     ea6:	972e                	add	a4,a4,a1
     ea8:	8636                	mv	a2,a3
        pos++;
     eaa:	2585                	addiw	a1,a1,1
      while (cmd[pos] == ' ')
     eac:	0705                	addi	a4,a4,1
     eae:	fff74683          	lbu	a3,-1(a4)
     eb2:	fec68ce3          	beq	a3,a2,eaa <main+0x320>
      while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 99) {
     eb6:	95a6                	add	a1,a1,s1
     eb8:	0005c603          	lbu	a2,0(a1)
     ebc:	ff660713          	addi	a4,a2,-10
     ec0:	dc0705e3          	beqz	a4,c8a <main+0x100>
     ec4:	dc0603e3          	beqz	a2,c8a <main+0x100>
        command[k++] = cmd[pos++];
     ec8:	f3840513          	addi	a0,s0,-200
     ecc:	00f50733          	add	a4,a0,a5
     ed0:	fec70fa3          	sb	a2,-1(a4)
      while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 99) {
     ed4:	00f58733          	add	a4,a1,a5
     ed8:	00074603          	lbu	a2,0(a4)
     edc:	ff660693          	addi	a3,a2,-10
     ee0:	00d036b3          	snez	a3,a3
     ee4:	00c03733          	snez	a4,a2
     ee8:	8ef9                	and	a3,a3,a4
     eea:	0007871b          	sext.w	a4,a5
     eee:	06372713          	slti	a4,a4,99
     ef2:	8f75                	and	a4,a4,a3
     ef4:	86be                	mv	a3,a5
     ef6:	0785                	addi	a5,a5,1
     ef8:	fb71                	bnez	a4,ecc <main+0x342>
        command[k++] = cmd[pos++];
     efa:	2681                	sext.w	a3,a3
      command[k] = 0;
     efc:	fa068793          	addi	a5,a3,-96
     f00:	008786b3          	add	a3,a5,s0
     f04:	f8068c23          	sb	zero,-104(a3)
      if (name[0] == 0 || command[0] == 0) {
     f08:	e9844783          	lbu	a5,-360(s0)
     f0c:	c789                	beqz	a5,f16 <main+0x38c>
     f0e:	f3844783          	lbu	a5,-200(s0)
     f12:	d6079ee3          	bnez	a5,c8e <main+0x104>
        printf("usage: alias name command\n");
     f16:	00001517          	auipc	a0,0x1
     f1a:	bc250513          	addi	a0,a0,-1086 # 1ad8 <malloc+0x28e>
     f1e:	075000ef          	jal	1792 <printf>
        continue;
     f22:	bd1d                	j	d58 <main+0x1ce>
      int pos = 0;
     f24:	4b81                	li	s7,0
     f26:	bbd9                	j	cfc <main+0x172>
      if (found >= 0) {
     f28:	e00c47e3          	bltz	s8,d36 <main+0x1ac>
        while (alias_commands[found][j] != 0 && k < 98) {
     f2c:	033c0733          	mul	a4,s8,s3
     f30:	00002797          	auipc	a5,0x2
     f34:	0f078793          	addi	a5,a5,240 # 3020 <alias_names>
     f38:	97ba                	add	a5,a5,a4
     f3a:	1f87c603          	lbu	a2,504(a5)
     f3e:	ce0d                	beqz	a2,f78 <main+0x3ee>
     f40:	87ba                	mv	a5,a4
     f42:	4705                	li	a4,1
          expanded[k++] = alias_commands[found][j++];
     f44:	f3840893          	addi	a7,s0,-200
        while (alias_commands[found][j] != 0 && k < 98) {
     f48:	00002817          	auipc	a6,0x2
     f4c:	2d080813          	addi	a6,a6,720 # 3218 <alias_commands>
          expanded[k++] = alias_commands[found][j++];
     f50:	00e886b3          	add	a3,a7,a4
     f54:	fec68fa3          	sb	a2,-1(a3)
        while (alias_commands[found][j] != 0 && k < 98) {
     f58:	00f706b3          	add	a3,a4,a5
     f5c:	96c2                	add	a3,a3,a6
     f5e:	0006c603          	lbu	a2,0(a3)
     f62:	0007069b          	sext.w	a3,a4
     f66:	0626a693          	slti	a3,a3,98
     f6a:	00c035b3          	snez	a1,a2
     f6e:	8eed                	and	a3,a3,a1
     f70:	853a                	mv	a0,a4
     f72:	0705                	addi	a4,a4,1
     f74:	fef1                	bnez	a3,f50 <main+0x3c6>
          expanded[k++] = alias_commands[found][j++];
     f76:	2501                	sext.w	a0,a0
        while (cmd[pos] == ' ' || cmd[pos] == '\t')
     f78:	86de                	mv	a3,s7
     f7a:	017487b3          	add	a5,s1,s7
     f7e:	0007c783          	lbu	a5,0(a5)
     f82:	fe078713          	addi	a4,a5,-32
     f86:	c701                	beqz	a4,f8e <main+0x404>
     f88:	ff778713          	addi	a4,a5,-9
     f8c:	ef11                	bnez	a4,fa8 <main+0x41e>
     f8e:	00148713          	addi	a4,s1,1
     f92:	9736                	add	a4,a4,a3
          pos++;
     f94:	2b85                	addiw	s7,s7,1
        while (cmd[pos] == ' ' || cmd[pos] == '\t')
     f96:	00074783          	lbu	a5,0(a4)
     f9a:	0705                	addi	a4,a4,1
     f9c:	fe078693          	addi	a3,a5,-32
     fa0:	daf5                	beqz	a3,f94 <main+0x40a>
     fa2:	ff778693          	addi	a3,a5,-9
     fa6:	d6fd                	beqz	a3,f94 <main+0x40a>
        if (cmd[pos] != '\n' && cmd[pos] != 0 && k < 98)
     fa8:	ff678713          	addi	a4,a5,-10
     fac:	00e03733          	snez	a4,a4
     fb0:	00f037b3          	snez	a5,a5
     fb4:	8ff9                	and	a5,a5,a4
     fb6:	c781                	beqz	a5,fbe <main+0x434>
     fb8:	06252793          	slti	a5,a0,98
     fbc:	ebad                	bnez	a5,102e <main+0x4a4>
        while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 98) {
     fbe:	017487b3          	add	a5,s1,s7
     fc2:	0007c683          	lbu	a3,0(a5)
     fc6:	ff668793          	addi	a5,a3,-10
     fca:	00f037b3          	snez	a5,a5
     fce:	00d03733          	snez	a4,a3
     fd2:	8ff9                	and	a5,a5,a4
     fd4:	cf8d                	beqz	a5,100e <main+0x484>
     fd6:	06252793          	slti	a5,a0,98
     fda:	cb95                	beqz	a5,100e <main+0x484>
     fdc:	f3840613          	addi	a2,s0,-200
     fe0:	962a                	add	a2,a2,a0
     fe2:	0485                	addi	s1,s1,1
     fe4:	94de                	add	s1,s1,s7
          expanded[k++] = cmd[pos++];
     fe6:	0015071b          	addiw	a4,a0,1
     fea:	853a                	mv	a0,a4
     fec:	00d60023          	sb	a3,0(a2)
        while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 98) {
     ff0:	0004c683          	lbu	a3,0(s1)
     ff4:	0605                	addi	a2,a2,1
     ff6:	0485                	addi	s1,s1,1
     ff8:	ff668793          	addi	a5,a3,-10
     ffc:	00f037b3          	snez	a5,a5
    1000:	00d035b3          	snez	a1,a3
    1004:	8fed                	and	a5,a5,a1
    1006:	c781                	beqz	a5,100e <main+0x484>
    1008:	06272713          	slti	a4,a4,98
    100c:	ff69                	bnez	a4,fe6 <main+0x45c>
        expanded[k++] = '\n';
    100e:	fa050793          	addi	a5,a0,-96
    1012:	97a2                	add	a5,a5,s0
    1014:	4729                	li	a4,10
    1016:	f8e78c23          	sb	a4,-104(a5)
    101a:	2505                	addiw	a0,a0,1
        expanded[k] = 0;
    101c:	fa050793          	addi	a5,a0,-96
    1020:	00878533          	add	a0,a5,s0
    1024:	f8050c23          	sb	zero,-104(a0)
        cmd = expanded;
    1028:	f3840493          	addi	s1,s0,-200
    102c:	b329                	j	d36 <main+0x1ac>
          expanded[k++] = ' ';
    102e:	fa050793          	addi	a5,a0,-96
    1032:	97a2                	add	a5,a5,s0
    1034:	02000713          	li	a4,32
    1038:	f8e78c23          	sb	a4,-104(a5)
    103c:	2505                	addiw	a0,a0,1
    103e:	b741                	j	fbe <main+0x434>
    if (cmd[0] == 'c' && cmd[1] == 'd' && cmd[2] == ' ') {
    1040:	0024c703          	lbu	a4,2(s1)
    1044:	02000793          	li	a5,32
    1048:	d0f711e3          	bne	a4,a5,d4a <main+0x1c0>
      cmd[strlen(cmd) - 1] = 0;
    104c:	8526                	mv	a0,s1
    104e:	0a0000ef          	jal	10ee <strlen>
    1052:	fff5079b          	addiw	a5,a0,-1
    1056:	1782                	slli	a5,a5,0x20
    1058:	9381                	srli	a5,a5,0x20
    105a:	97a6                	add	a5,a5,s1
    105c:	00078023          	sb	zero,0(a5)
      if (chdir(cmd + 3) < 0)
    1060:	048d                	addi	s1,s1,3
    1062:	8526                	mv	a0,s1
    1064:	350000ef          	jal	13b4 <chdir>
    1068:	ce0558e3          	bgez	a0,d58 <main+0x1ce>
        fprintf(2, "cannot cd %s\n", cmd + 3);
    106c:	8626                	mv	a2,s1
    106e:	00001597          	auipc	a1,0x1
    1072:	a8a58593          	addi	a1,a1,-1398 # 1af8 <malloc+0x2ae>
    1076:	4509                	li	a0,2
    1078:	6f0000ef          	jal	1768 <fprintf>
    107c:	b9f1                	j	d58 <main+0x1ce>
        runcmd(parsecmd(cmd));
    107e:	8526                	mv	a0,s1
    1080:	a97ff0ef          	jal	b16 <parsecmd>
    1084:	ab2ff0ef          	jal	336 <runcmd>
  exit(0);
    1088:	4501                	li	a0,0
    108a:	2ba000ef          	jal	1344 <exit>

000000000000108e <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
    108e:	1141                	addi	sp,sp,-16
    1090:	e406                	sd	ra,8(sp)
    1092:	e022                	sd	s0,0(sp)
    1094:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
    1096:	af5ff0ef          	jal	b8a <main>
  exit(r);
    109a:	2aa000ef          	jal	1344 <exit>

000000000000109e <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
    109e:	1141                	addi	sp,sp,-16
    10a0:	e406                	sd	ra,8(sp)
    10a2:	e022                	sd	s0,0(sp)
    10a4:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
    10a6:	87aa                	mv	a5,a0
    10a8:	0585                	addi	a1,a1,1
    10aa:	0785                	addi	a5,a5,1
    10ac:	fff5c703          	lbu	a4,-1(a1)
    10b0:	fee78fa3          	sb	a4,-1(a5)
    10b4:	fb75                	bnez	a4,10a8 <strcpy+0xa>
    ;
  return os;
}
    10b6:	60a2                	ld	ra,8(sp)
    10b8:	6402                	ld	s0,0(sp)
    10ba:	0141                	addi	sp,sp,16
    10bc:	8082                	ret

00000000000010be <strcmp>:

int
strcmp(const char *p, const char *q)
{
    10be:	1141                	addi	sp,sp,-16
    10c0:	e406                	sd	ra,8(sp)
    10c2:	e022                	sd	s0,0(sp)
    10c4:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
    10c6:	00054783          	lbu	a5,0(a0)
    10ca:	cb91                	beqz	a5,10de <strcmp+0x20>
    10cc:	0005c703          	lbu	a4,0(a1)
    10d0:	00f71763          	bne	a4,a5,10de <strcmp+0x20>
    p++, q++;
    10d4:	0505                	addi	a0,a0,1
    10d6:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
    10d8:	00054783          	lbu	a5,0(a0)
    10dc:	fbe5                	bnez	a5,10cc <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
    10de:	0005c503          	lbu	a0,0(a1)
}
    10e2:	40a7853b          	subw	a0,a5,a0
    10e6:	60a2                	ld	ra,8(sp)
    10e8:	6402                	ld	s0,0(sp)
    10ea:	0141                	addi	sp,sp,16
    10ec:	8082                	ret

00000000000010ee <strlen>:

uint
strlen(const char *s)
{
    10ee:	1141                	addi	sp,sp,-16
    10f0:	e406                	sd	ra,8(sp)
    10f2:	e022                	sd	s0,0(sp)
    10f4:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    10f6:	00054783          	lbu	a5,0(a0)
    10fa:	cf91                	beqz	a5,1116 <strlen+0x28>
    10fc:	00150793          	addi	a5,a0,1
    1100:	86be                	mv	a3,a5
    1102:	0785                	addi	a5,a5,1
    1104:	fff7c703          	lbu	a4,-1(a5)
    1108:	ff65                	bnez	a4,1100 <strlen+0x12>
    110a:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    110e:	60a2                	ld	ra,8(sp)
    1110:	6402                	ld	s0,0(sp)
    1112:	0141                	addi	sp,sp,16
    1114:	8082                	ret
  for (n = 0; s[n]; n++)
    1116:	4501                	li	a0,0
    1118:	bfdd                	j	110e <strlen+0x20>

000000000000111a <memset>:

void *
memset(void *dst, int c, uint n)
{
    111a:	1141                	addi	sp,sp,-16
    111c:	e406                	sd	ra,8(sp)
    111e:	e022                	sd	s0,0(sp)
    1120:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    1122:	ca19                	beqz	a2,1138 <memset+0x1e>
    1124:	87aa                	mv	a5,a0
    1126:	1602                	slli	a2,a2,0x20
    1128:	9201                	srli	a2,a2,0x20
    112a:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    112e:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    1132:	0785                	addi	a5,a5,1
    1134:	fee79de3          	bne	a5,a4,112e <memset+0x14>
  }
  return dst;
}
    1138:	60a2                	ld	ra,8(sp)
    113a:	6402                	ld	s0,0(sp)
    113c:	0141                	addi	sp,sp,16
    113e:	8082                	ret

0000000000001140 <strchr>:

char *
strchr(const char *s, char c)
{
    1140:	1141                	addi	sp,sp,-16
    1142:	e406                	sd	ra,8(sp)
    1144:	e022                	sd	s0,0(sp)
    1146:	0800                	addi	s0,sp,16
  for (; *s; s++)
    1148:	00054783          	lbu	a5,0(a0)
    114c:	cf81                	beqz	a5,1164 <strchr+0x24>
    if (*s == c)
    114e:	00f58763          	beq	a1,a5,115c <strchr+0x1c>
  for (; *s; s++)
    1152:	0505                	addi	a0,a0,1
    1154:	00054783          	lbu	a5,0(a0)
    1158:	fbfd                	bnez	a5,114e <strchr+0xe>
      return (char *)s;
  return 0;
    115a:	4501                	li	a0,0
}
    115c:	60a2                	ld	ra,8(sp)
    115e:	6402                	ld	s0,0(sp)
    1160:	0141                	addi	sp,sp,16
    1162:	8082                	ret
  return 0;
    1164:	4501                	li	a0,0
    1166:	bfdd                	j	115c <strchr+0x1c>

0000000000001168 <gets>:

char *
gets(char *buf, int max)
{
    1168:	711d                	addi	sp,sp,-96
    116a:	ec86                	sd	ra,88(sp)
    116c:	e8a2                	sd	s0,80(sp)
    116e:	e4a6                	sd	s1,72(sp)
    1170:	e0ca                	sd	s2,64(sp)
    1172:	fc4e                	sd	s3,56(sp)
    1174:	f852                	sd	s4,48(sp)
    1176:	f456                	sd	s5,40(sp)
    1178:	f05a                	sd	s6,32(sp)
    117a:	ec5e                	sd	s7,24(sp)
    117c:	e862                	sd	s8,16(sp)
    117e:	1080                	addi	s0,sp,96
    1180:	8baa                	mv	s7,a0
    1182:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
    1184:	892a                	mv	s2,a0
    1186:	4481                	li	s1,0
    cc = read(0, &c, 1);
    1188:	faf40b13          	addi	s6,s0,-81
    118c:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
    118e:	8c26                	mv	s8,s1
    1190:	0014899b          	addiw	s3,s1,1
    1194:	84ce                	mv	s1,s3
    1196:	0349d463          	bge	s3,s4,11be <gets+0x56>
    cc = read(0, &c, 1);
    119a:	8656                	mv	a2,s5
    119c:	85da                	mv	a1,s6
    119e:	4501                	li	a0,0
    11a0:	1bc000ef          	jal	135c <read>
    if (cc < 1)
    11a4:	00a05d63          	blez	a0,11be <gets+0x56>
      break;
    buf[i++] = c;
    11a8:	faf44783          	lbu	a5,-81(s0)
    11ac:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
    11b0:	0905                	addi	s2,s2,1
    11b2:	ff678713          	addi	a4,a5,-10
    11b6:	c319                	beqz	a4,11bc <gets+0x54>
    11b8:	17cd                	addi	a5,a5,-13
    11ba:	fbf1                	bnez	a5,118e <gets+0x26>
    buf[i++] = c;
    11bc:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
    11be:	9c5e                	add	s8,s8,s7
    11c0:	000c0023          	sb	zero,0(s8)
  return buf;
}
    11c4:	855e                	mv	a0,s7
    11c6:	60e6                	ld	ra,88(sp)
    11c8:	6446                	ld	s0,80(sp)
    11ca:	64a6                	ld	s1,72(sp)
    11cc:	6906                	ld	s2,64(sp)
    11ce:	79e2                	ld	s3,56(sp)
    11d0:	7a42                	ld	s4,48(sp)
    11d2:	7aa2                	ld	s5,40(sp)
    11d4:	7b02                	ld	s6,32(sp)
    11d6:	6be2                	ld	s7,24(sp)
    11d8:	6c42                	ld	s8,16(sp)
    11da:	6125                	addi	sp,sp,96
    11dc:	8082                	ret

00000000000011de <stat>:

int
stat(const char *n, struct stat *st)
{
    11de:	1101                	addi	sp,sp,-32
    11e0:	ec06                	sd	ra,24(sp)
    11e2:	e822                	sd	s0,16(sp)
    11e4:	e04a                	sd	s2,0(sp)
    11e6:	1000                	addi	s0,sp,32
    11e8:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
    11ea:	4581                	li	a1,0
    11ec:	198000ef          	jal	1384 <open>
  if (fd < 0)
    11f0:	02054263          	bltz	a0,1214 <stat+0x36>
    11f4:	e426                	sd	s1,8(sp)
    11f6:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
    11f8:	85ca                	mv	a1,s2
    11fa:	1a2000ef          	jal	139c <fstat>
    11fe:	892a                	mv	s2,a0
  close(fd);
    1200:	8526                	mv	a0,s1
    1202:	16a000ef          	jal	136c <close>
  return r;
    1206:	64a2                	ld	s1,8(sp)
}
    1208:	854a                	mv	a0,s2
    120a:	60e2                	ld	ra,24(sp)
    120c:	6442                	ld	s0,16(sp)
    120e:	6902                	ld	s2,0(sp)
    1210:	6105                	addi	sp,sp,32
    1212:	8082                	ret
    return -1;
    1214:	57fd                	li	a5,-1
    1216:	893e                	mv	s2,a5
    1218:	bfc5                	j	1208 <stat+0x2a>

000000000000121a <atoi>:

int
atoi(const char *s)
{
    121a:	1141                	addi	sp,sp,-16
    121c:	e406                	sd	ra,8(sp)
    121e:	e022                	sd	s0,0(sp)
    1220:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
    1222:	00054683          	lbu	a3,0(a0)
    1226:	fd06879b          	addiw	a5,a3,-48
    122a:	0ff7f793          	zext.b	a5,a5
    122e:	4625                	li	a2,9
    1230:	02f66963          	bltu	a2,a5,1262 <atoi+0x48>
    1234:	872a                	mv	a4,a0
  n = 0;
    1236:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
    1238:	0705                	addi	a4,a4,1
    123a:	0025179b          	slliw	a5,a0,0x2
    123e:	9fa9                	addw	a5,a5,a0
    1240:	0017979b          	slliw	a5,a5,0x1
    1244:	9fb5                	addw	a5,a5,a3
    1246:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
    124a:	00074683          	lbu	a3,0(a4)
    124e:	fd06879b          	addiw	a5,a3,-48
    1252:	0ff7f793          	zext.b	a5,a5
    1256:	fef671e3          	bgeu	a2,a5,1238 <atoi+0x1e>
  return n;
}
    125a:	60a2                	ld	ra,8(sp)
    125c:	6402                	ld	s0,0(sp)
    125e:	0141                	addi	sp,sp,16
    1260:	8082                	ret
  n = 0;
    1262:	4501                	li	a0,0
    1264:	bfdd                	j	125a <atoi+0x40>

0000000000001266 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
    1266:	1141                	addi	sp,sp,-16
    1268:	e406                	sd	ra,8(sp)
    126a:	e022                	sd	s0,0(sp)
    126c:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
    126e:	02b57563          	bgeu	a0,a1,1298 <memmove+0x32>
    while (n-- > 0)
    1272:	00c05f63          	blez	a2,1290 <memmove+0x2a>
    1276:	1602                	slli	a2,a2,0x20
    1278:	9201                	srli	a2,a2,0x20
    127a:	00c507b3          	add	a5,a0,a2
  dst = vdst;
    127e:	872a                	mv	a4,a0
      *dst++ = *src++;
    1280:	0585                	addi	a1,a1,1
    1282:	0705                	addi	a4,a4,1
    1284:	fff5c683          	lbu	a3,-1(a1)
    1288:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    128c:	fee79ae3          	bne	a5,a4,1280 <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
    1290:	60a2                	ld	ra,8(sp)
    1292:	6402                	ld	s0,0(sp)
    1294:	0141                	addi	sp,sp,16
    1296:	8082                	ret
    while (n-- > 0)
    1298:	fec05ce3          	blez	a2,1290 <memmove+0x2a>
    dst += n;
    129c:	00c50733          	add	a4,a0,a2
    src += n;
    12a0:	95b2                	add	a1,a1,a2
    12a2:	fff6079b          	addiw	a5,a2,-1
    12a6:	1782                	slli	a5,a5,0x20
    12a8:	9381                	srli	a5,a5,0x20
    12aa:	fff7c793          	not	a5,a5
    12ae:	97ba                	add	a5,a5,a4
      *--dst = *--src;
    12b0:	15fd                	addi	a1,a1,-1
    12b2:	177d                	addi	a4,a4,-1
    12b4:	0005c683          	lbu	a3,0(a1)
    12b8:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
    12bc:	fef71ae3          	bne	a4,a5,12b0 <memmove+0x4a>
    12c0:	bfc1                	j	1290 <memmove+0x2a>

00000000000012c2 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
    12c2:	1141                	addi	sp,sp,-16
    12c4:	e406                	sd	ra,8(sp)
    12c6:	e022                	sd	s0,0(sp)
    12c8:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
    12ca:	c61d                	beqz	a2,12f8 <memcmp+0x36>
    12cc:	1602                	slli	a2,a2,0x20
    12ce:	9201                	srli	a2,a2,0x20
    12d0:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
    12d4:	00054783          	lbu	a5,0(a0)
    12d8:	0005c703          	lbu	a4,0(a1)
    12dc:	00e79863          	bne	a5,a4,12ec <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
    12e0:	0505                	addi	a0,a0,1
    p2++;
    12e2:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    12e4:	fed518e3          	bne	a0,a3,12d4 <memcmp+0x12>
  }
  return 0;
    12e8:	4501                	li	a0,0
    12ea:	a019                	j	12f0 <memcmp+0x2e>
      return *p1 - *p2;
    12ec:	40e7853b          	subw	a0,a5,a4
}
    12f0:	60a2                	ld	ra,8(sp)
    12f2:	6402                	ld	s0,0(sp)
    12f4:	0141                	addi	sp,sp,16
    12f6:	8082                	ret
  return 0;
    12f8:	4501                	li	a0,0
    12fa:	bfdd                	j	12f0 <memcmp+0x2e>

00000000000012fc <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
    12fc:	1141                	addi	sp,sp,-16
    12fe:	e406                	sd	ra,8(sp)
    1300:	e022                	sd	s0,0(sp)
    1302:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    1304:	f63ff0ef          	jal	1266 <memmove>
}
    1308:	60a2                	ld	ra,8(sp)
    130a:	6402                	ld	s0,0(sp)
    130c:	0141                	addi	sp,sp,16
    130e:	8082                	ret

0000000000001310 <sbrk>:

char *
sbrk(int n)
{
    1310:	1141                	addi	sp,sp,-16
    1312:	e406                	sd	ra,8(sp)
    1314:	e022                	sd	s0,0(sp)
    1316:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
    1318:	4585                	li	a1,1
    131a:	0b2000ef          	jal	13cc <sys_sbrk>
}
    131e:	60a2                	ld	ra,8(sp)
    1320:	6402                	ld	s0,0(sp)
    1322:	0141                	addi	sp,sp,16
    1324:	8082                	ret

0000000000001326 <sbrklazy>:

char *
sbrklazy(int n)
{
    1326:	1141                	addi	sp,sp,-16
    1328:	e406                	sd	ra,8(sp)
    132a:	e022                	sd	s0,0(sp)
    132c:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
    132e:	4589                	li	a1,2
    1330:	09c000ef          	jal	13cc <sys_sbrk>
}
    1334:	60a2                	ld	ra,8(sp)
    1336:	6402                	ld	s0,0(sp)
    1338:	0141                	addi	sp,sp,16
    133a:	8082                	ret

000000000000133c <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
    133c:	4885                	li	a7,1
 ecall
    133e:	00000073          	ecall
 ret
    1342:	8082                	ret

0000000000001344 <exit>:
.global exit
exit:
 li a7, SYS_exit
    1344:	4889                	li	a7,2
 ecall
    1346:	00000073          	ecall
 ret
    134a:	8082                	ret

000000000000134c <wait>:
.global wait
wait:
 li a7, SYS_wait
    134c:	488d                	li	a7,3
 ecall
    134e:	00000073          	ecall
 ret
    1352:	8082                	ret

0000000000001354 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
    1354:	4891                	li	a7,4
 ecall
    1356:	00000073          	ecall
 ret
    135a:	8082                	ret

000000000000135c <read>:
.global read
read:
 li a7, SYS_read
    135c:	4895                	li	a7,5
 ecall
    135e:	00000073          	ecall
 ret
    1362:	8082                	ret

0000000000001364 <write>:
.global write
write:
 li a7, SYS_write
    1364:	48c1                	li	a7,16
 ecall
    1366:	00000073          	ecall
 ret
    136a:	8082                	ret

000000000000136c <close>:
.global close
close:
 li a7, SYS_close
    136c:	48d5                	li	a7,21
 ecall
    136e:	00000073          	ecall
 ret
    1372:	8082                	ret

0000000000001374 <kill>:
.global kill
kill:
 li a7, SYS_kill
    1374:	4899                	li	a7,6
 ecall
    1376:	00000073          	ecall
 ret
    137a:	8082                	ret

000000000000137c <exec>:
.global exec
exec:
 li a7, SYS_exec
    137c:	489d                	li	a7,7
 ecall
    137e:	00000073          	ecall
 ret
    1382:	8082                	ret

0000000000001384 <open>:
.global open
open:
 li a7, SYS_open
    1384:	48bd                	li	a7,15
 ecall
    1386:	00000073          	ecall
 ret
    138a:	8082                	ret

000000000000138c <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
    138c:	48c5                	li	a7,17
 ecall
    138e:	00000073          	ecall
 ret
    1392:	8082                	ret

0000000000001394 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
    1394:	48c9                	li	a7,18
 ecall
    1396:	00000073          	ecall
 ret
    139a:	8082                	ret

000000000000139c <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
    139c:	48a1                	li	a7,8
 ecall
    139e:	00000073          	ecall
 ret
    13a2:	8082                	ret

00000000000013a4 <link>:
.global link
link:
 li a7, SYS_link
    13a4:	48cd                	li	a7,19
 ecall
    13a6:	00000073          	ecall
 ret
    13aa:	8082                	ret

00000000000013ac <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
    13ac:	48d1                	li	a7,20
 ecall
    13ae:	00000073          	ecall
 ret
    13b2:	8082                	ret

00000000000013b4 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
    13b4:	48a5                	li	a7,9
 ecall
    13b6:	00000073          	ecall
 ret
    13ba:	8082                	ret

00000000000013bc <dup>:
.global dup
dup:
 li a7, SYS_dup
    13bc:	48a9                	li	a7,10
 ecall
    13be:	00000073          	ecall
 ret
    13c2:	8082                	ret

00000000000013c4 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
    13c4:	48ad                	li	a7,11
 ecall
    13c6:	00000073          	ecall
 ret
    13ca:	8082                	ret

00000000000013cc <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
    13cc:	48b1                	li	a7,12
 ecall
    13ce:	00000073          	ecall
 ret
    13d2:	8082                	ret

00000000000013d4 <pause>:
.global pause
pause:
 li a7, SYS_pause
    13d4:	48b5                	li	a7,13
 ecall
    13d6:	00000073          	ecall
 ret
    13da:	8082                	ret

00000000000013dc <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
    13dc:	48b9                	li	a7,14
 ecall
    13de:	00000073          	ecall
 ret
    13e2:	8082                	ret

00000000000013e4 <sync>:
.global sync
sync:
 li a7, SYS_sync
    13e4:	48d9                	li	a7,22
 ecall
    13e6:	00000073          	ecall
 ret
    13ea:	8082                	ret

00000000000013ec <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
    13ec:	1101                	addi	sp,sp,-32
    13ee:	ec06                	sd	ra,24(sp)
    13f0:	e822                	sd	s0,16(sp)
    13f2:	1000                	addi	s0,sp,32
    13f4:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
    13f8:	4605                	li	a2,1
    13fa:	fef40593          	addi	a1,s0,-17
    13fe:	f67ff0ef          	jal	1364 <write>
}
    1402:	60e2                	ld	ra,24(sp)
    1404:	6442                	ld	s0,16(sp)
    1406:	6105                	addi	sp,sp,32
    1408:	8082                	ret

000000000000140a <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
    140a:	715d                	addi	sp,sp,-80
    140c:	e486                	sd	ra,72(sp)
    140e:	e0a2                	sd	s0,64(sp)
    1410:	f84a                	sd	s2,48(sp)
    1412:	f44e                	sd	s3,40(sp)
    1414:	0880                	addi	s0,sp,80
    1416:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
    1418:	c6d1                	beqz	a3,14a4 <printint+0x9a>
    141a:	0805d563          	bgez	a1,14a4 <printint+0x9a>
    neg = 1;
    x = -xx;
    141e:	40b005b3          	neg	a1,a1
    neg = 1;
    1422:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
    1424:	fb840993          	addi	s3,s0,-72
  neg = 0;
    1428:	86ce                	mv	a3,s3
  i = 0;
    142a:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    142c:	00000817          	auipc	a6,0x0
    1430:	71480813          	addi	a6,a6,1812 # 1b40 <digits>
    1434:	88ba                	mv	a7,a4
    1436:	0017051b          	addiw	a0,a4,1
    143a:	872a                	mv	a4,a0
    143c:	02c5f7b3          	remu	a5,a1,a2
    1440:	97c2                	add	a5,a5,a6
    1442:	0007c783          	lbu	a5,0(a5)
    1446:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    144a:	87ae                	mv	a5,a1
    144c:	02c5d5b3          	divu	a1,a1,a2
    1450:	0685                	addi	a3,a3,1
    1452:	fec7f1e3          	bgeu	a5,a2,1434 <printint+0x2a>
  if (neg)
    1456:	00030c63          	beqz	t1,146e <printint+0x64>
    buf[i++] = '-';
    145a:	fd050793          	addi	a5,a0,-48
    145e:	00878533          	add	a0,a5,s0
    1462:	02d00793          	li	a5,45
    1466:	fef50423          	sb	a5,-24(a0)
    146a:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    146e:	02e05563          	blez	a4,1498 <printint+0x8e>
    1472:	fc26                	sd	s1,56(sp)
    1474:	377d                	addiw	a4,a4,-1
    1476:	00e984b3          	add	s1,s3,a4
    147a:	19fd                	addi	s3,s3,-1
    147c:	99ba                	add	s3,s3,a4
    147e:	1702                	slli	a4,a4,0x20
    1480:	9301                	srli	a4,a4,0x20
    1482:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
    1486:	0004c583          	lbu	a1,0(s1)
    148a:	854a                	mv	a0,s2
    148c:	f61ff0ef          	jal	13ec <putc>
  while (--i >= 0)
    1490:	14fd                	addi	s1,s1,-1
    1492:	ff349ae3          	bne	s1,s3,1486 <printint+0x7c>
    1496:	74e2                	ld	s1,56(sp)
}
    1498:	60a6                	ld	ra,72(sp)
    149a:	6406                	ld	s0,64(sp)
    149c:	7942                	ld	s2,48(sp)
    149e:	79a2                	ld	s3,40(sp)
    14a0:	6161                	addi	sp,sp,80
    14a2:	8082                	ret
  neg = 0;
    14a4:	4301                	li	t1,0
    14a6:	bfbd                	j	1424 <printint+0x1a>

00000000000014a8 <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
    14a8:	711d                	addi	sp,sp,-96
    14aa:	ec86                	sd	ra,88(sp)
    14ac:	e8a2                	sd	s0,80(sp)
    14ae:	e4a6                	sd	s1,72(sp)
    14b0:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
    14b2:	0005c483          	lbu	s1,0(a1)
    14b6:	22048363          	beqz	s1,16dc <vprintf+0x234>
    14ba:	e0ca                	sd	s2,64(sp)
    14bc:	fc4e                	sd	s3,56(sp)
    14be:	f852                	sd	s4,48(sp)
    14c0:	f456                	sd	s5,40(sp)
    14c2:	f05a                	sd	s6,32(sp)
    14c4:	ec5e                	sd	s7,24(sp)
    14c6:	e862                	sd	s8,16(sp)
    14c8:	8b2a                	mv	s6,a0
    14ca:	8a2e                	mv	s4,a1
    14cc:	8bb2                	mv	s7,a2
  state = 0;
    14ce:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
    14d0:	4901                	li	s2,0
    14d2:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
    14d4:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
    14d8:	06400c13          	li	s8,100
    14dc:	a00d                	j	14fe <vprintf+0x56>
        putc(fd, c0);
    14de:	85a6                	mv	a1,s1
    14e0:	855a                	mv	a0,s6
    14e2:	f0bff0ef          	jal	13ec <putc>
    14e6:	a019                	j	14ec <vprintf+0x44>
    } else if (state == '%') {
    14e8:	03598363          	beq	s3,s5,150e <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
    14ec:	0019079b          	addiw	a5,s2,1
    14f0:	893e                	mv	s2,a5
    14f2:	873e                	mv	a4,a5
    14f4:	97d2                	add	a5,a5,s4
    14f6:	0007c483          	lbu	s1,0(a5)
    14fa:	1c048a63          	beqz	s1,16ce <vprintf+0x226>
    c0 = fmt[i] & 0xff;
    14fe:	0004879b          	sext.w	a5,s1
    if (state == 0) {
    1502:	fe0993e3          	bnez	s3,14e8 <vprintf+0x40>
      if (c0 == '%') {
    1506:	fd579ce3          	bne	a5,s5,14de <vprintf+0x36>
        state = '%';
    150a:	89be                	mv	s3,a5
    150c:	b7c5                	j	14ec <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
    150e:	00ea06b3          	add	a3,s4,a4
    1512:	0016c603          	lbu	a2,1(a3)
      if (c1)
    1516:	1c060863          	beqz	a2,16e6 <vprintf+0x23e>
      if (c0 == 'd') {
    151a:	03878763          	beq	a5,s8,1548 <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
    151e:	f9478693          	addi	a3,a5,-108
    1522:	0016b693          	seqz	a3,a3
    1526:	f9c60593          	addi	a1,a2,-100
    152a:	e99d                	bnez	a1,1560 <vprintf+0xb8>
    152c:	ca95                	beqz	a3,1560 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
    152e:	008b8493          	addi	s1,s7,8
    1532:	4685                	li	a3,1
    1534:	4629                	li	a2,10
    1536:	000bb583          	ld	a1,0(s7)
    153a:	855a                	mv	a0,s6
    153c:	ecfff0ef          	jal	140a <printint>
        i += 1;
    1540:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
    1542:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
    1544:	4981                	li	s3,0
    1546:	b75d                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
    1548:	008b8493          	addi	s1,s7,8
    154c:	4685                	li	a3,1
    154e:	4629                	li	a2,10
    1550:	000ba583          	lw	a1,0(s7)
    1554:	855a                	mv	a0,s6
    1556:	eb5ff0ef          	jal	140a <printint>
    155a:	8ba6                	mv	s7,s1
      state = 0;
    155c:	4981                	li	s3,0
    155e:	b779                	j	14ec <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
    1560:	9752                	add	a4,a4,s4
    1562:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    1566:	f9460713          	addi	a4,a2,-108
    156a:	00173713          	seqz	a4,a4
    156e:	8f75                	and	a4,a4,a3
    1570:	f9c58513          	addi	a0,a1,-100
    1574:	18051363          	bnez	a0,16fa <vprintf+0x252>
    1578:	18070163          	beqz	a4,16fa <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
    157c:	008b8493          	addi	s1,s7,8
    1580:	4685                	li	a3,1
    1582:	4629                	li	a2,10
    1584:	000bb583          	ld	a1,0(s7)
    1588:	855a                	mv	a0,s6
    158a:	e81ff0ef          	jal	140a <printint>
        i += 2;
    158e:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
    1590:	8ba6                	mv	s7,s1
      state = 0;
    1592:	4981                	li	s3,0
        i += 2;
    1594:	bfa1                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
    1596:	008b8493          	addi	s1,s7,8
    159a:	4681                	li	a3,0
    159c:	4629                	li	a2,10
    159e:	000be583          	lwu	a1,0(s7)
    15a2:	855a                	mv	a0,s6
    15a4:	e67ff0ef          	jal	140a <printint>
    15a8:	8ba6                	mv	s7,s1
      state = 0;
    15aa:	4981                	li	s3,0
    15ac:	b781                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    15ae:	008b8493          	addi	s1,s7,8
    15b2:	4681                	li	a3,0
    15b4:	4629                	li	a2,10
    15b6:	000bb583          	ld	a1,0(s7)
    15ba:	855a                	mv	a0,s6
    15bc:	e4fff0ef          	jal	140a <printint>
        i += 1;
    15c0:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    15c2:	8ba6                	mv	s7,s1
      state = 0;
    15c4:	4981                	li	s3,0
    15c6:	b71d                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    15c8:	008b8493          	addi	s1,s7,8
    15cc:	4681                	li	a3,0
    15ce:	4629                	li	a2,10
    15d0:	000bb583          	ld	a1,0(s7)
    15d4:	855a                	mv	a0,s6
    15d6:	e35ff0ef          	jal	140a <printint>
        i += 2;
    15da:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    15dc:	8ba6                	mv	s7,s1
      state = 0;
    15de:	4981                	li	s3,0
        i += 2;
    15e0:	b731                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    15e2:	008b8493          	addi	s1,s7,8
    15e6:	4681                	li	a3,0
    15e8:	4641                	li	a2,16
    15ea:	000be583          	lwu	a1,0(s7)
    15ee:	855a                	mv	a0,s6
    15f0:	e1bff0ef          	jal	140a <printint>
    15f4:	8ba6                	mv	s7,s1
      state = 0;
    15f6:	4981                	li	s3,0
    15f8:	bdd5                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    15fa:	008b8493          	addi	s1,s7,8
    15fe:	4681                	li	a3,0
    1600:	4641                	li	a2,16
    1602:	000bb583          	ld	a1,0(s7)
    1606:	855a                	mv	a0,s6
    1608:	e03ff0ef          	jal	140a <printint>
        i += 1;
    160c:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    160e:	8ba6                	mv	s7,s1
      state = 0;
    1610:	4981                	li	s3,0
    1612:	bde9                	j	14ec <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1614:	008b8493          	addi	s1,s7,8
    1618:	4681                	li	a3,0
    161a:	4641                	li	a2,16
    161c:	000bb583          	ld	a1,0(s7)
    1620:	855a                	mv	a0,s6
    1622:	de9ff0ef          	jal	140a <printint>
        i += 2;
    1626:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    1628:	8ba6                	mv	s7,s1
      state = 0;
    162a:	4981                	li	s3,0
        i += 2;
    162c:	b5c1                	j	14ec <vprintf+0x44>
    162e:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1630:	008b8793          	addi	a5,s7,8
    1634:	8cbe                	mv	s9,a5
    1636:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    163a:	03000593          	li	a1,48
    163e:	855a                	mv	a0,s6
    1640:	dadff0ef          	jal	13ec <putc>
  putc(fd, 'x');
    1644:	07800593          	li	a1,120
    1648:	855a                	mv	a0,s6
    164a:	da3ff0ef          	jal	13ec <putc>
    164e:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1650:	00000b97          	auipc	s7,0x0
    1654:	4f0b8b93          	addi	s7,s7,1264 # 1b40 <digits>
    1658:	03c9d793          	srli	a5,s3,0x3c
    165c:	97de                	add	a5,a5,s7
    165e:	0007c583          	lbu	a1,0(a5)
    1662:	855a                	mv	a0,s6
    1664:	d89ff0ef          	jal	13ec <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    1668:	0992                	slli	s3,s3,0x4
    166a:	34fd                	addiw	s1,s1,-1
    166c:	f4f5                	bnez	s1,1658 <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    166e:	8be6                	mv	s7,s9
      state = 0;
    1670:	4981                	li	s3,0
    1672:	6ca2                	ld	s9,8(sp)
    1674:	bda5                	j	14ec <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    1676:	008b8493          	addi	s1,s7,8
    167a:	000bc583          	lbu	a1,0(s7)
    167e:	855a                	mv	a0,s6
    1680:	d6dff0ef          	jal	13ec <putc>
    1684:	8ba6                	mv	s7,s1
      state = 0;
    1686:	4981                	li	s3,0
    1688:	b595                	j	14ec <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    168a:	008b8993          	addi	s3,s7,8
    168e:	000bb483          	ld	s1,0(s7)
    1692:	cc91                	beqz	s1,16ae <vprintf+0x206>
        for (; *s; s++)
    1694:	0004c583          	lbu	a1,0(s1)
    1698:	c985                	beqz	a1,16c8 <vprintf+0x220>
          putc(fd, *s);
    169a:	855a                	mv	a0,s6
    169c:	d51ff0ef          	jal	13ec <putc>
        for (; *s; s++)
    16a0:	0485                	addi	s1,s1,1
    16a2:	0004c583          	lbu	a1,0(s1)
    16a6:	f9f5                	bnez	a1,169a <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    16a8:	8bce                	mv	s7,s3
      state = 0;
    16aa:	4981                	li	s3,0
    16ac:	b581                	j	14ec <vprintf+0x44>
          s = "(null)";
    16ae:	00000497          	auipc	s1,0x0
    16b2:	45a48493          	addi	s1,s1,1114 # 1b08 <malloc+0x2be>
        for (; *s; s++)
    16b6:	02800593          	li	a1,40
    16ba:	b7c5                	j	169a <vprintf+0x1f2>
        putc(fd, '%');
    16bc:	85be                	mv	a1,a5
    16be:	855a                	mv	a0,s6
    16c0:	d2dff0ef          	jal	13ec <putc>
      state = 0;
    16c4:	4981                	li	s3,0
    16c6:	b51d                	j	14ec <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    16c8:	8bce                	mv	s7,s3
      state = 0;
    16ca:	4981                	li	s3,0
    16cc:	b505                	j	14ec <vprintf+0x44>
    16ce:	6906                	ld	s2,64(sp)
    16d0:	79e2                	ld	s3,56(sp)
    16d2:	7a42                	ld	s4,48(sp)
    16d4:	7aa2                	ld	s5,40(sp)
    16d6:	7b02                	ld	s6,32(sp)
    16d8:	6be2                	ld	s7,24(sp)
    16da:	6c42                	ld	s8,16(sp)
    }
  }
}
    16dc:	60e6                	ld	ra,88(sp)
    16de:	6446                	ld	s0,80(sp)
    16e0:	64a6                	ld	s1,72(sp)
    16e2:	6125                	addi	sp,sp,96
    16e4:	8082                	ret
      if (c0 == 'd') {
    16e6:	06400713          	li	a4,100
    16ea:	e4e78fe3          	beq	a5,a4,1548 <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    16ee:	f9478693          	addi	a3,a5,-108
    16f2:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    16f6:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    16f8:	4701                	li	a4,0
      } else if (c0 == 'u') {
    16fa:	07500513          	li	a0,117
    16fe:	e8a78ce3          	beq	a5,a0,1596 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1702:	f8b60513          	addi	a0,a2,-117
    1706:	e119                	bnez	a0,170c <vprintf+0x264>
    1708:	ea0693e3          	bnez	a3,15ae <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    170c:	f8b58513          	addi	a0,a1,-117
    1710:	e119                	bnez	a0,1716 <vprintf+0x26e>
    1712:	ea071be3          	bnez	a4,15c8 <vprintf+0x120>
      } else if (c0 == 'x') {
    1716:	07800513          	li	a0,120
    171a:	eca784e3          	beq	a5,a0,15e2 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    171e:	f8860613          	addi	a2,a2,-120
    1722:	e219                	bnez	a2,1728 <vprintf+0x280>
    1724:	ec069be3          	bnez	a3,15fa <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    1728:	f8858593          	addi	a1,a1,-120
    172c:	e199                	bnez	a1,1732 <vprintf+0x28a>
    172e:	ee0713e3          	bnez	a4,1614 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1732:	07000713          	li	a4,112
    1736:	eee78ce3          	beq	a5,a4,162e <vprintf+0x186>
      } else if (c0 == 'c') {
    173a:	06300713          	li	a4,99
    173e:	f2e78ce3          	beq	a5,a4,1676 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1742:	07300713          	li	a4,115
    1746:	f4e782e3          	beq	a5,a4,168a <vprintf+0x1e2>
      } else if (c0 == '%') {
    174a:	02500713          	li	a4,37
    174e:	f6e787e3          	beq	a5,a4,16bc <vprintf+0x214>
        putc(fd, '%');
    1752:	02500593          	li	a1,37
    1756:	855a                	mv	a0,s6
    1758:	c95ff0ef          	jal	13ec <putc>
        putc(fd, c0);
    175c:	85a6                	mv	a1,s1
    175e:	855a                	mv	a0,s6
    1760:	c8dff0ef          	jal	13ec <putc>
      state = 0;
    1764:	4981                	li	s3,0
    1766:	b359                	j	14ec <vprintf+0x44>

0000000000001768 <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    1768:	715d                	addi	sp,sp,-80
    176a:	ec06                	sd	ra,24(sp)
    176c:	e822                	sd	s0,16(sp)
    176e:	1000                	addi	s0,sp,32
    1770:	e010                	sd	a2,0(s0)
    1772:	e414                	sd	a3,8(s0)
    1774:	e818                	sd	a4,16(s0)
    1776:	ec1c                	sd	a5,24(s0)
    1778:	03043023          	sd	a6,32(s0)
    177c:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    1780:	8622                	mv	a2,s0
    1782:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    1786:	d23ff0ef          	jal	14a8 <vprintf>
}
    178a:	60e2                	ld	ra,24(sp)
    178c:	6442                	ld	s0,16(sp)
    178e:	6161                	addi	sp,sp,80
    1790:	8082                	ret

0000000000001792 <printf>:

void
printf(const char *fmt, ...)
{
    1792:	711d                	addi	sp,sp,-96
    1794:	ec06                	sd	ra,24(sp)
    1796:	e822                	sd	s0,16(sp)
    1798:	1000                	addi	s0,sp,32
    179a:	e40c                	sd	a1,8(s0)
    179c:	e810                	sd	a2,16(s0)
    179e:	ec14                	sd	a3,24(s0)
    17a0:	f018                	sd	a4,32(s0)
    17a2:	f41c                	sd	a5,40(s0)
    17a4:	03043823          	sd	a6,48(s0)
    17a8:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    17ac:	00840613          	addi	a2,s0,8
    17b0:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    17b4:	85aa                	mv	a1,a0
    17b6:	4505                	li	a0,1
    17b8:	cf1ff0ef          	jal	14a8 <vprintf>
}
    17bc:	60e2                	ld	ra,24(sp)
    17be:	6442                	ld	s0,16(sp)
    17c0:	6125                	addi	sp,sp,96
    17c2:	8082                	ret

00000000000017c4 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    17c4:	1141                	addi	sp,sp,-16
    17c6:	e406                	sd	ra,8(sp)
    17c8:	e022                	sd	s0,0(sp)
    17ca:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    17cc:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    17d0:	00002797          	auipc	a5,0x2
    17d4:	8487b783          	ld	a5,-1976(a5) # 3018 <freep>
    17d8:	a039                	j	17e6 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    17da:	6398                	ld	a4,0(a5)
    17dc:	00e7e463          	bltu	a5,a4,17e4 <free+0x20>
    17e0:	00e6ea63          	bltu	a3,a4,17f4 <free+0x30>
{
    17e4:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    17e6:	fed7fae3          	bgeu	a5,a3,17da <free+0x16>
    17ea:	6398                	ld	a4,0(a5)
    17ec:	00e6e463          	bltu	a3,a4,17f4 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    17f0:	fee7eae3          	bltu	a5,a4,17e4 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    17f4:	ff852583          	lw	a1,-8(a0)
    17f8:	6390                	ld	a2,0(a5)
    17fa:	02059813          	slli	a6,a1,0x20
    17fe:	01c85713          	srli	a4,a6,0x1c
    1802:	9736                	add	a4,a4,a3
    1804:	02e60563          	beq	a2,a4,182e <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    1808:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    180c:	4790                	lw	a2,8(a5)
    180e:	02061593          	slli	a1,a2,0x20
    1812:	01c5d713          	srli	a4,a1,0x1c
    1816:	973e                	add	a4,a4,a5
    1818:	02e68263          	beq	a3,a4,183c <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    181c:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    181e:	00001717          	auipc	a4,0x1
    1822:	7ef73d23          	sd	a5,2042(a4) # 3018 <freep>
}
    1826:	60a2                	ld	ra,8(sp)
    1828:	6402                	ld	s0,0(sp)
    182a:	0141                	addi	sp,sp,16
    182c:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    182e:	4618                	lw	a4,8(a2)
    1830:	9f2d                	addw	a4,a4,a1
    1832:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1836:	6398                	ld	a4,0(a5)
    1838:	6310                	ld	a2,0(a4)
    183a:	b7f9                	j	1808 <free+0x44>
    p->s.size += bp->s.size;
    183c:	ff852703          	lw	a4,-8(a0)
    1840:	9f31                	addw	a4,a4,a2
    1842:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1844:	ff053683          	ld	a3,-16(a0)
    1848:	bfd1                	j	181c <free+0x58>

000000000000184a <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    184a:	7139                	addi	sp,sp,-64
    184c:	fc06                	sd	ra,56(sp)
    184e:	f822                	sd	s0,48(sp)
    1850:	f04a                	sd	s2,32(sp)
    1852:	ec4e                	sd	s3,24(sp)
    1854:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1856:	02051993          	slli	s3,a0,0x20
    185a:	0209d993          	srli	s3,s3,0x20
    185e:	09bd                	addi	s3,s3,15
    1860:	0049d993          	srli	s3,s3,0x4
    1864:	2985                	addiw	s3,s3,1
    1866:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    1868:	00001517          	auipc	a0,0x1
    186c:	7b053503          	ld	a0,1968(a0) # 3018 <freep>
    1870:	c905                	beqz	a0,18a0 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1872:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1874:	4798                	lw	a4,8(a5)
    1876:	09377663          	bgeu	a4,s3,1902 <malloc+0xb8>
    187a:	f426                	sd	s1,40(sp)
    187c:	e852                	sd	s4,16(sp)
    187e:	e456                	sd	s5,8(sp)
    1880:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    1882:	8a4e                	mv	s4,s3
    1884:	6705                	lui	a4,0x1
    1886:	00e9f363          	bgeu	s3,a4,188c <malloc+0x42>
    188a:	6a05                	lui	s4,0x1
    188c:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    1890:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    1894:	00001497          	auipc	s1,0x1
    1898:	78448493          	addi	s1,s1,1924 # 3018 <freep>
  if (p == SBRK_ERROR)
    189c:	5afd                	li	s5,-1
    189e:	a83d                	j	18dc <malloc+0x92>
    18a0:	f426                	sd	s1,40(sp)
    18a2:	e852                	sd	s4,16(sp)
    18a4:	e456                	sd	s5,8(sp)
    18a6:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    18a8:	00002797          	auipc	a5,0x2
    18ac:	1a878793          	addi	a5,a5,424 # 3a50 <base>
    18b0:	00001717          	auipc	a4,0x1
    18b4:	76f73423          	sd	a5,1896(a4) # 3018 <freep>
    18b8:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    18ba:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    18be:	b7d1                	j	1882 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    18c0:	6398                	ld	a4,0(a5)
    18c2:	e118                	sd	a4,0(a0)
    18c4:	a899                	j	191a <malloc+0xd0>
  hp->s.size = nu;
    18c6:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    18ca:	0541                	addi	a0,a0,16
    18cc:	ef9ff0ef          	jal	17c4 <free>
  return freep;
    18d0:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    18d2:	c125                	beqz	a0,1932 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    18d4:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    18d6:	4798                	lw	a4,8(a5)
    18d8:	03277163          	bgeu	a4,s2,18fa <malloc+0xb0>
    if (p == freep)
    18dc:	6098                	ld	a4,0(s1)
    18de:	853e                	mv	a0,a5
    18e0:	fef71ae3          	bne	a4,a5,18d4 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    18e4:	8552                	mv	a0,s4
    18e6:	a2bff0ef          	jal	1310 <sbrk>
  if (p == SBRK_ERROR)
    18ea:	fd551ee3          	bne	a0,s5,18c6 <malloc+0x7c>
        return 0;
    18ee:	4501                	li	a0,0
    18f0:	74a2                	ld	s1,40(sp)
    18f2:	6a42                	ld	s4,16(sp)
    18f4:	6aa2                	ld	s5,8(sp)
    18f6:	6b02                	ld	s6,0(sp)
    18f8:	a03d                	j	1926 <malloc+0xdc>
    18fa:	74a2                	ld	s1,40(sp)
    18fc:	6a42                	ld	s4,16(sp)
    18fe:	6aa2                	ld	s5,8(sp)
    1900:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1902:	fae90fe3          	beq	s2,a4,18c0 <malloc+0x76>
        p->s.size -= nunits;
    1906:	4137073b          	subw	a4,a4,s3
    190a:	c798                	sw	a4,8(a5)
        p += p->s.size;
    190c:	02071693          	slli	a3,a4,0x20
    1910:	01c6d713          	srli	a4,a3,0x1c
    1914:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1916:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    191a:	00001717          	auipc	a4,0x1
    191e:	6ea73f23          	sd	a0,1790(a4) # 3018 <freep>
      return (void *)(p + 1);
    1922:	01078513          	addi	a0,a5,16
  }
}
    1926:	70e2                	ld	ra,56(sp)
    1928:	7442                	ld	s0,48(sp)
    192a:	7902                	ld	s2,32(sp)
    192c:	69e2                	ld	s3,24(sp)
    192e:	6121                	addi	sp,sp,64
    1930:	8082                	ret
    1932:	74a2                	ld	s1,40(sp)
    1934:	6a42                	ld	s4,16(sp)
    1936:	6aa2                	ld	s5,8(sp)
    1938:	6b02                	ld	s6,0(sp)
    193a:	b7f5                	j	1926 <malloc+0xdc>
