
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	28813103          	ld	sp,648(sp) # 8000a288 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	0a6050ef          	jal	800050bc <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    8000001c:	1101                	addi	sp,sp,-32
    8000001e:	ec06                	sd	ra,24(sp)
    80000020:	e822                	sd	s0,16(sp)
    80000022:	e426                	sd	s1,8(sp)
    80000024:	e04a                	sd	s2,0(sp)
    80000026:	1000                	addi	s0,sp,32
  struct run *r;

  if (((uint64)pa % PGSIZE) != 0 || (char *)pa < end || (uint64)pa >= PHYSTOP)
    80000028:	00023797          	auipc	a5,0x23
    8000002c:	5c878793          	addi	a5,a5,1480 # 800235f0 <end>
    80000030:	00f53733          	sltu	a4,a0,a5
    80000034:	47c5                	li	a5,17
    80000036:	07ee                	slli	a5,a5,0x1b
    80000038:	17fd                	addi	a5,a5,-1
    8000003a:	00a7b7b3          	sltu	a5,a5,a0
    8000003e:	8fd9                	or	a5,a5,a4
    80000040:	ef95                	bnez	a5,8000007c <kfree+0x60>
    80000042:	84aa                	mv	s1,a0
    80000044:	03451793          	slli	a5,a0,0x34
    80000048:	eb95                	bnez	a5,8000007c <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    8000004a:	6605                	lui	a2,0x1
    8000004c:	4585                	li	a1,1
    8000004e:	110000ef          	jal	8000015e <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000052:	0000a917          	auipc	s2,0xa
    80000056:	27e90913          	addi	s2,s2,638 # 8000a2d0 <kmem>
    8000005a:	854a                	mv	a0,s2
    8000005c:	2af050ef          	jal	80005b0a <acquire>
  r->next = kmem.freelist;
    80000060:	01893783          	ld	a5,24(s2)
    80000064:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000066:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    8000006a:	854a                	mv	a0,s2
    8000006c:	327050ef          	jal	80005b92 <release>
}
    80000070:	60e2                	ld	ra,24(sp)
    80000072:	6442                	ld	s0,16(sp)
    80000074:	64a2                	ld	s1,8(sp)
    80000076:	6902                	ld	s2,0(sp)
    80000078:	6105                	addi	sp,sp,32
    8000007a:	8082                	ret
    panic("kfree");
    8000007c:	00007517          	auipc	a0,0x7
    80000080:	f8450513          	addi	a0,a0,-124 # 80007000 <etext>
    80000084:	015050ef          	jal	80005898 <panic>

0000000080000088 <freerange>:
{
    80000088:	7179                	addi	sp,sp,-48
    8000008a:	f406                	sd	ra,40(sp)
    8000008c:	f022                	sd	s0,32(sp)
    8000008e:	ec26                	sd	s1,24(sp)
    80000090:	1800                	addi	s0,sp,48
  p = (char *)PGROUNDUP((uint64)pa_start);
    80000092:	6785                	lui	a5,0x1
    80000094:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000098:	00e504b3          	add	s1,a0,a4
    8000009c:	777d                	lui	a4,0xfffff
    8000009e:	8cf9                	and	s1,s1,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    800000a0:	94be                	add	s1,s1,a5
    800000a2:	0295e263          	bltu	a1,s1,800000c6 <freerange+0x3e>
    800000a6:	e84a                	sd	s2,16(sp)
    800000a8:	e44e                	sd	s3,8(sp)
    800000aa:	e052                	sd	s4,0(sp)
    800000ac:	892e                	mv	s2,a1
    kfree(p);
    800000ae:	8a3a                	mv	s4,a4
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    800000b0:	89be                	mv	s3,a5
    kfree(p);
    800000b2:	01448533          	add	a0,s1,s4
    800000b6:	f67ff0ef          	jal	8000001c <kfree>
  for (; p + PGSIZE <= (char *)pa_end; p += PGSIZE)
    800000ba:	94ce                	add	s1,s1,s3
    800000bc:	fe997be3          	bgeu	s2,s1,800000b2 <freerange+0x2a>
    800000c0:	6942                	ld	s2,16(sp)
    800000c2:	69a2                	ld	s3,8(sp)
    800000c4:	6a02                	ld	s4,0(sp)
}
    800000c6:	70a2                	ld	ra,40(sp)
    800000c8:	7402                	ld	s0,32(sp)
    800000ca:	64e2                	ld	s1,24(sp)
    800000cc:	6145                	addi	sp,sp,48
    800000ce:	8082                	ret

00000000800000d0 <kinit>:
{
    800000d0:	1141                	addi	sp,sp,-16
    800000d2:	e406                	sd	ra,8(sp)
    800000d4:	e022                	sd	s0,0(sp)
    800000d6:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    800000d8:	00007597          	auipc	a1,0x7
    800000dc:	f3858593          	addi	a1,a1,-200 # 80007010 <etext+0x10>
    800000e0:	0000a517          	auipc	a0,0xa
    800000e4:	1f050513          	addi	a0,a0,496 # 8000a2d0 <kmem>
    800000e8:	1a3050ef          	jal	80005a8a <initlock>
  freerange(end, (void *)PHYSTOP);
    800000ec:	45c5                	li	a1,17
    800000ee:	05ee                	slli	a1,a1,0x1b
    800000f0:	00023517          	auipc	a0,0x23
    800000f4:	50050513          	addi	a0,a0,1280 # 800235f0 <end>
    800000f8:	f91ff0ef          	jal	80000088 <freerange>
}
    800000fc:	60a2                	ld	ra,8(sp)
    800000fe:	6402                	ld	s0,0(sp)
    80000100:	0141                	addi	sp,sp,16
    80000102:	8082                	ret

0000000080000104 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000104:	1101                	addi	sp,sp,-32
    80000106:	ec06                	sd	ra,24(sp)
    80000108:	e822                	sd	s0,16(sp)
    8000010a:	e426                	sd	s1,8(sp)
    8000010c:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    8000010e:	0000a517          	auipc	a0,0xa
    80000112:	1c250513          	addi	a0,a0,450 # 8000a2d0 <kmem>
    80000116:	1f5050ef          	jal	80005b0a <acquire>
  r = kmem.freelist;
    8000011a:	0000a497          	auipc	s1,0xa
    8000011e:	1ce4b483          	ld	s1,462(s1) # 8000a2e8 <kmem+0x18>
  if (r)
    80000122:	c49d                	beqz	s1,80000150 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000124:	609c                	ld	a5,0(s1)
    80000126:	0000a717          	auipc	a4,0xa
    8000012a:	1cf73123          	sd	a5,450(a4) # 8000a2e8 <kmem+0x18>
  release(&kmem.lock);
    8000012e:	0000a517          	auipc	a0,0xa
    80000132:	1a250513          	addi	a0,a0,418 # 8000a2d0 <kmem>
    80000136:	25d050ef          	jal	80005b92 <release>

  if (r)
    memset((char *)r, 5, PGSIZE); // fill with junk
    8000013a:	6605                	lui	a2,0x1
    8000013c:	4595                	li	a1,5
    8000013e:	8526                	mv	a0,s1
    80000140:	01e000ef          	jal	8000015e <memset>
  return (void *)r;
}
    80000144:	8526                	mv	a0,s1
    80000146:	60e2                	ld	ra,24(sp)
    80000148:	6442                	ld	s0,16(sp)
    8000014a:	64a2                	ld	s1,8(sp)
    8000014c:	6105                	addi	sp,sp,32
    8000014e:	8082                	ret
  release(&kmem.lock);
    80000150:	0000a517          	auipc	a0,0xa
    80000154:	18050513          	addi	a0,a0,384 # 8000a2d0 <kmem>
    80000158:	23b050ef          	jal	80005b92 <release>
  if (r)
    8000015c:	b7e5                	j	80000144 <kalloc+0x40>

000000008000015e <memset>:
#include "types.h"

void *
memset(void *dst, int c, uint n)
{
    8000015e:	1141                	addi	sp,sp,-16
    80000160:	e406                	sd	ra,8(sp)
    80000162:	e022                	sd	s0,0(sp)
    80000164:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
    80000166:	ca19                	beqz	a2,8000017c <memset+0x1e>
    80000168:	87aa                	mv	a5,a0
    8000016a:	1602                	slli	a2,a2,0x20
    8000016c:	9201                	srli	a2,a2,0x20
    8000016e:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000172:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
    80000176:	0785                	addi	a5,a5,1
    80000178:	fee79de3          	bne	a5,a4,80000172 <memset+0x14>
  }
  return dst;
}
    8000017c:	60a2                	ld	ra,8(sp)
    8000017e:	6402                	ld	s0,0(sp)
    80000180:	0141                	addi	sp,sp,16
    80000182:	8082                	ret

0000000080000184 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000184:	1141                	addi	sp,sp,-16
    80000186:	e406                	sd	ra,8(sp)
    80000188:	e022                	sd	s0,0(sp)
    8000018a:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while (n-- > 0) {
    8000018c:	c61d                	beqz	a2,800001ba <memcmp+0x36>
    8000018e:	1602                	slli	a2,a2,0x20
    80000190:	9201                	srli	a2,a2,0x20
    80000192:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000196:	00054783          	lbu	a5,0(a0)
    8000019a:	0005c703          	lbu	a4,0(a1)
    8000019e:	00e79863          	bne	a5,a4,800001ae <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    800001a2:	0505                	addi	a0,a0,1
    800001a4:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    800001a6:	fed518e3          	bne	a0,a3,80000196 <memcmp+0x12>
  }

  return 0;
    800001aa:	4501                	li	a0,0
    800001ac:	a019                	j	800001b2 <memcmp+0x2e>
      return *s1 - *s2;
    800001ae:	40e7853b          	subw	a0,a5,a4
}
    800001b2:	60a2                	ld	ra,8(sp)
    800001b4:	6402                	ld	s0,0(sp)
    800001b6:	0141                	addi	sp,sp,16
    800001b8:	8082                	ret
  return 0;
    800001ba:	4501                	li	a0,0
    800001bc:	bfdd                	j	800001b2 <memcmp+0x2e>

00000000800001be <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    800001be:	1141                	addi	sp,sp,-16
    800001c0:	e406                	sd	ra,8(sp)
    800001c2:	e022                	sd	s0,0(sp)
    800001c4:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    800001c6:	c205                	beqz	a2,800001e6 <memmove+0x28>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    800001c8:	02a5e363          	bltu	a1,a0,800001ee <memmove+0x30>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    800001cc:	1602                	slli	a2,a2,0x20
    800001ce:	9201                	srli	a2,a2,0x20
    800001d0:	00c587b3          	add	a5,a1,a2
{
    800001d4:	872a                	mv	a4,a0
      *d++ = *s++;
    800001d6:	0585                	addi	a1,a1,1
    800001d8:	0705                	addi	a4,a4,1
    800001da:	fff5c683          	lbu	a3,-1(a1)
    800001de:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    800001e2:	feb79ae3          	bne	a5,a1,800001d6 <memmove+0x18>

  return dst;
}
    800001e6:	60a2                	ld	ra,8(sp)
    800001e8:	6402                	ld	s0,0(sp)
    800001ea:	0141                	addi	sp,sp,16
    800001ec:	8082                	ret
  if (s < d && s + n > d) {
    800001ee:	02061693          	slli	a3,a2,0x20
    800001f2:	9281                	srli	a3,a3,0x20
    800001f4:	00d58733          	add	a4,a1,a3
    800001f8:	fce57ae3          	bgeu	a0,a4,800001cc <memmove+0xe>
    d += n;
    800001fc:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    800001fe:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000202:	1782                	slli	a5,a5,0x20
    80000204:	9381                	srli	a5,a5,0x20
    80000206:	fff7c793          	not	a5,a5
    8000020a:	97ba                	add	a5,a5,a4
      *--d = *--s;
    8000020c:	177d                	addi	a4,a4,-1
    8000020e:	16fd                	addi	a3,a3,-1
    80000210:	00074603          	lbu	a2,0(a4)
    80000214:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000218:	fee79ae3          	bne	a5,a4,8000020c <memmove+0x4e>
    8000021c:	b7e9                	j	800001e6 <memmove+0x28>

000000008000021e <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    8000021e:	1141                	addi	sp,sp,-16
    80000220:	e406                	sd	ra,8(sp)
    80000222:	e022                	sd	s0,0(sp)
    80000224:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000226:	f99ff0ef          	jal	800001be <memmove>
}
    8000022a:	60a2                	ld	ra,8(sp)
    8000022c:	6402                	ld	s0,0(sp)
    8000022e:	0141                	addi	sp,sp,16
    80000230:	8082                	ret

0000000080000232 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000232:	1141                	addi	sp,sp,-16
    80000234:	e406                	sd	ra,8(sp)
    80000236:	e022                	sd	s0,0(sp)
    80000238:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    8000023a:	ce11                	beqz	a2,80000256 <strncmp+0x24>
    8000023c:	00054783          	lbu	a5,0(a0)
    80000240:	cf89                	beqz	a5,8000025a <strncmp+0x28>
    80000242:	0005c703          	lbu	a4,0(a1)
    80000246:	00f71a63          	bne	a4,a5,8000025a <strncmp+0x28>
    n--, p++, q++;
    8000024a:	367d                	addiw	a2,a2,-1
    8000024c:	0505                	addi	a0,a0,1
    8000024e:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    80000250:	f675                	bnez	a2,8000023c <strncmp+0xa>
  if (n == 0)
    return 0;
    80000252:	4501                	li	a0,0
    80000254:	a801                	j	80000264 <strncmp+0x32>
    80000256:	4501                	li	a0,0
    80000258:	a031                	j	80000264 <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    8000025a:	00054503          	lbu	a0,0(a0)
    8000025e:	0005c783          	lbu	a5,0(a1)
    80000262:	9d1d                	subw	a0,a0,a5
}
    80000264:	60a2                	ld	ra,8(sp)
    80000266:	6402                	ld	s0,0(sp)
    80000268:	0141                	addi	sp,sp,16
    8000026a:	8082                	ret

000000008000026c <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    8000026c:	1141                	addi	sp,sp,-16
    8000026e:	e406                	sd	ra,8(sp)
    80000270:	e022                	sd	s0,0(sp)
    80000272:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    80000274:	87aa                	mv	a5,a0
    80000276:	a011                	j	8000027a <strncpy+0xe>
    80000278:	8636                	mv	a2,a3
    8000027a:	02c05863          	blez	a2,800002aa <strncpy+0x3e>
    8000027e:	fff6069b          	addiw	a3,a2,-1
    80000282:	8836                	mv	a6,a3
    80000284:	0785                	addi	a5,a5,1
    80000286:	0005c703          	lbu	a4,0(a1)
    8000028a:	fee78fa3          	sb	a4,-1(a5)
    8000028e:	0585                	addi	a1,a1,1
    80000290:	f765                	bnez	a4,80000278 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000292:	873e                	mv	a4,a5
    80000294:	01005b63          	blez	a6,800002aa <strncpy+0x3e>
    80000298:	9fb1                	addw	a5,a5,a2
    8000029a:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    8000029c:	0705                	addi	a4,a4,1
    8000029e:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    800002a2:	40e786bb          	subw	a3,a5,a4
    800002a6:	fed04be3          	bgtz	a3,8000029c <strncpy+0x30>
  return os;
}
    800002aa:	60a2                	ld	ra,8(sp)
    800002ac:	6402                	ld	s0,0(sp)
    800002ae:	0141                	addi	sp,sp,16
    800002b0:	8082                	ret

00000000800002b2 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    800002b2:	1141                	addi	sp,sp,-16
    800002b4:	e406                	sd	ra,8(sp)
    800002b6:	e022                	sd	s0,0(sp)
    800002b8:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    800002ba:	02c05363          	blez	a2,800002e0 <safestrcpy+0x2e>
    800002be:	fff6069b          	addiw	a3,a2,-1
    800002c2:	1682                	slli	a3,a3,0x20
    800002c4:	9281                	srli	a3,a3,0x20
    800002c6:	96ae                	add	a3,a3,a1
    800002c8:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    800002ca:	00d58963          	beq	a1,a3,800002dc <safestrcpy+0x2a>
    800002ce:	0585                	addi	a1,a1,1
    800002d0:	0785                	addi	a5,a5,1
    800002d2:	fff5c703          	lbu	a4,-1(a1)
    800002d6:	fee78fa3          	sb	a4,-1(a5)
    800002da:	fb65                	bnez	a4,800002ca <safestrcpy+0x18>
    ;
  *s = 0;
    800002dc:	00078023          	sb	zero,0(a5)
  return os;
}
    800002e0:	60a2                	ld	ra,8(sp)
    800002e2:	6402                	ld	s0,0(sp)
    800002e4:	0141                	addi	sp,sp,16
    800002e6:	8082                	ret

00000000800002e8 <strlen>:

int
strlen(const char *s)
{
    800002e8:	1141                	addi	sp,sp,-16
    800002ea:	e406                	sd	ra,8(sp)
    800002ec:	e022                	sd	s0,0(sp)
    800002ee:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    800002f0:	00054783          	lbu	a5,0(a0)
    800002f4:	cf91                	beqz	a5,80000310 <strlen+0x28>
    800002f6:	00150793          	addi	a5,a0,1
    800002fa:	86be                	mv	a3,a5
    800002fc:	0785                	addi	a5,a5,1
    800002fe:	fff7c703          	lbu	a4,-1(a5)
    80000302:	ff65                	bnez	a4,800002fa <strlen+0x12>
    80000304:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000308:	60a2                	ld	ra,8(sp)
    8000030a:	6402                	ld	s0,0(sp)
    8000030c:	0141                	addi	sp,sp,16
    8000030e:	8082                	ret
  for (n = 0; s[n]; n++)
    80000310:	4501                	li	a0,0
    80000312:	bfdd                	j	80000308 <strlen+0x20>

0000000080000314 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000314:	1141                	addi	sp,sp,-16
    80000316:	e406                	sd	ra,8(sp)
    80000318:	e022                	sd	s0,0(sp)
    8000031a:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    8000031c:	26f000ef          	jal	80000d8a <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000320:	0000a717          	auipc	a4,0xa
    80000324:	f8070713          	addi	a4,a4,-128 # 8000a2a0 <started>
  if (cpuid() == 0) {
    80000328:	c51d                	beqz	a0,80000356 <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    8000032a:	431c                	lw	a5,0(a4)
    8000032c:	0230000f          	fence	r,rw
    80000330:	2781                	sext.w	a5,a5
    80000332:	dfe5                	beqz	a5,8000032a <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    80000334:	257000ef          	jal	80000d8a <cpuid>
    80000338:	85aa                	mv	a1,a0
    8000033a:	00007517          	auipc	a0,0x7
    8000033e:	cfe50513          	addi	a0,a0,-770 # 80007038 <etext+0x38>
    80000342:	22c050ef          	jal	8000556e <printk>
    kvminithart();  // turn on paging
    80000346:	082000ef          	jal	800003c8 <kvminithart>
    trapinithart(); // install kernel trap vector
    8000034a:	5e4010ef          	jal	8000192e <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    8000034e:	79a040ef          	jal	80004ae8 <plicinithart>
  }

  scheduler();
    80000352:	6eb000ef          	jal	8000123c <scheduler>
    consoleinit();
    80000356:	13e050ef          	jal	80005494 <consoleinit>
    printkinit();
    8000035a:	57a050ef          	jal	800058d4 <printkinit>
    printk("\n");
    8000035e:	00007517          	auipc	a0,0x7
    80000362:	cba50513          	addi	a0,a0,-838 # 80007018 <etext+0x18>
    80000366:	208050ef          	jal	8000556e <printk>
    printk("xv6 kernel is booting\n");
    8000036a:	00007517          	auipc	a0,0x7
    8000036e:	cb650513          	addi	a0,a0,-842 # 80007020 <etext+0x20>
    80000372:	1fc050ef          	jal	8000556e <printk>
    printk("\n");
    80000376:	00007517          	auipc	a0,0x7
    8000037a:	ca250513          	addi	a0,a0,-862 # 80007018 <etext+0x18>
    8000037e:	1f0050ef          	jal	8000556e <printk>
    kinit();            // physical page allocator
    80000382:	d4fff0ef          	jal	800000d0 <kinit>
    kvminit();          // create kernel page table
    80000386:	2ce000ef          	jal	80000654 <kvminit>
    kvminithart();      // turn on paging
    8000038a:	03e000ef          	jal	800003c8 <kvminithart>
    procinit();         // process table
    8000038e:	147000ef          	jal	80000cd4 <procinit>
    trapinit();         // trap vectors
    80000392:	578010ef          	jal	8000190a <trapinit>
    trapinithart();     // install kernel trap vector
    80000396:	598010ef          	jal	8000192e <trapinithart>
    plicinit();         // set up interrupt controller
    8000039a:	734040ef          	jal	80004ace <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    8000039e:	74a040ef          	jal	80004ae8 <plicinithart>
    binit();            // buffer cache
    800003a2:	42b010ef          	jal	80001fcc <binit>
    iinit();            // inode table
    800003a6:	17c020ef          	jal	80002522 <iinit>
    fileinit();         // file table
    800003aa:	19c030ef          	jal	80003546 <fileinit>
    virtio_disk_init(); // emulated hard disk
    800003ae:	02b040ef          	jal	80004bd8 <virtio_disk_init>
    userinit();         // first user process
    800003b2:	4df000ef          	jal	80001090 <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    800003b6:	0000a797          	auipc	a5,0xa
    800003ba:	eea78793          	addi	a5,a5,-278 # 8000a2a0 <started>
    800003be:	4705                	li	a4,1
    800003c0:	0310000f          	fence	rw,w
    800003c4:	c398                	sw	a4,0(a5)
    800003c6:	b771                	j	80000352 <main+0x3e>

00000000800003c8 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    800003c8:	1141                	addi	sp,sp,-16
    800003ca:	e406                	sd	ra,8(sp)
    800003cc:	e022                	sd	s0,0(sp)
    800003ce:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800003d0:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    800003d4:	0000a797          	auipc	a5,0xa
    800003d8:	ed47b783          	ld	a5,-300(a5) # 8000a2a8 <kernel_pagetable>
    800003dc:	83b1                	srli	a5,a5,0xc
    800003de:	577d                	li	a4,-1
    800003e0:	177e                	slli	a4,a4,0x3f
    800003e2:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    800003e4:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800003e8:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    800003ec:	60a2                	ld	ra,8(sp)
    800003ee:	6402                	ld	s0,0(sp)
    800003f0:	0141                	addi	sp,sp,16
    800003f2:	8082                	ret

00000000800003f4 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    800003f4:	7139                	addi	sp,sp,-64
    800003f6:	fc06                	sd	ra,56(sp)
    800003f8:	f822                	sd	s0,48(sp)
    800003fa:	f426                	sd	s1,40(sp)
    800003fc:	f04a                	sd	s2,32(sp)
    800003fe:	ec4e                	sd	s3,24(sp)
    80000400:	e852                	sd	s4,16(sp)
    80000402:	e456                	sd	s5,8(sp)
    80000404:	e05a                	sd	s6,0(sp)
    80000406:	0080                	addi	s0,sp,64
    80000408:	84aa                	mv	s1,a0
    8000040a:	89ae                	mv	s3,a1
    8000040c:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    8000040e:	57fd                	li	a5,-1
    80000410:	83e9                	srli	a5,a5,0x1a
    80000412:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    80000414:	4ab1                	li	s5,12
  if (va >= MAXVA)
    80000416:	04b7e263          	bltu	a5,a1,8000045a <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    8000041a:	0149d933          	srl	s2,s3,s4
    8000041e:	1ff97913          	andi	s2,s2,511
    80000422:	090e                	slli	s2,s2,0x3
    80000424:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    80000426:	00093483          	ld	s1,0(s2)
    8000042a:	0014f793          	andi	a5,s1,1
    8000042e:	cf85                	beqz	a5,80000466 <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000430:	80a9                	srli	s1,s1,0xa
    80000432:	04b2                	slli	s1,s1,0xc
  for (int level = 2; level > 0; level--) {
    80000434:	3a5d                	addiw	s4,s4,-9
    80000436:	ff5a12e3          	bne	s4,s5,8000041a <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    8000043a:	00c9d513          	srli	a0,s3,0xc
    8000043e:	1ff57513          	andi	a0,a0,511
    80000442:	050e                	slli	a0,a0,0x3
    80000444:	9526                	add	a0,a0,s1
}
    80000446:	70e2                	ld	ra,56(sp)
    80000448:	7442                	ld	s0,48(sp)
    8000044a:	74a2                	ld	s1,40(sp)
    8000044c:	7902                	ld	s2,32(sp)
    8000044e:	69e2                	ld	s3,24(sp)
    80000450:	6a42                	ld	s4,16(sp)
    80000452:	6aa2                	ld	s5,8(sp)
    80000454:	6b02                	ld	s6,0(sp)
    80000456:	6121                	addi	sp,sp,64
    80000458:	8082                	ret
    panic("walk");
    8000045a:	00007517          	auipc	a0,0x7
    8000045e:	bf650513          	addi	a0,a0,-1034 # 80007050 <etext+0x50>
    80000462:	436050ef          	jal	80005898 <panic>
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    80000466:	020b0263          	beqz	s6,8000048a <walk+0x96>
    8000046a:	c9bff0ef          	jal	80000104 <kalloc>
    8000046e:	84aa                	mv	s1,a0
    80000470:	d979                	beqz	a0,80000446 <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    80000472:	6605                	lui	a2,0x1
    80000474:	4581                	li	a1,0
    80000476:	ce9ff0ef          	jal	8000015e <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000047a:	00c4d793          	srli	a5,s1,0xc
    8000047e:	07aa                	slli	a5,a5,0xa
    80000480:	0017e793          	ori	a5,a5,1
    80000484:	00f93023          	sd	a5,0(s2)
    80000488:	b775                	j	80000434 <walk+0x40>
        return 0;
    8000048a:	4501                	li	a0,0
    8000048c:	bf6d                	j	80000446 <walk+0x52>

000000008000048e <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    8000048e:	57fd                	li	a5,-1
    80000490:	83e9                	srli	a5,a5,0x1a
    80000492:	00b7f463          	bgeu	a5,a1,8000049a <walkaddr+0xc>
    return 0;
    80000496:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000498:	8082                	ret
{
    8000049a:	1141                	addi	sp,sp,-16
    8000049c:	e406                	sd	ra,8(sp)
    8000049e:	e022                	sd	s0,0(sp)
    800004a0:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    800004a2:	4601                	li	a2,0
    800004a4:	f51ff0ef          	jal	800003f4 <walk>
  if (pte == 0)
    800004a8:	c901                	beqz	a0,800004b8 <walkaddr+0x2a>
  if ((*pte & PTE_V) == 0)
    800004aa:	611c                	ld	a5,0(a0)
  if ((*pte & PTE_U) == 0)
    800004ac:	0117f693          	andi	a3,a5,17
    800004b0:	4745                	li	a4,17
    return 0;
    800004b2:	4501                	li	a0,0
  if ((*pte & PTE_U) == 0)
    800004b4:	00e68663          	beq	a3,a4,800004c0 <walkaddr+0x32>
}
    800004b8:	60a2                	ld	ra,8(sp)
    800004ba:	6402                	ld	s0,0(sp)
    800004bc:	0141                	addi	sp,sp,16
    800004be:	8082                	ret
  pa = PTE2PA(*pte);
    800004c0:	83a9                	srli	a5,a5,0xa
    800004c2:	00c79513          	slli	a0,a5,0xc
  return pa;
    800004c6:	bfcd                	j	800004b8 <walkaddr+0x2a>

00000000800004c8 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800004c8:	715d                	addi	sp,sp,-80
    800004ca:	e486                	sd	ra,72(sp)
    800004cc:	e0a2                	sd	s0,64(sp)
    800004ce:	fc26                	sd	s1,56(sp)
    800004d0:	f84a                	sd	s2,48(sp)
    800004d2:	f44e                	sd	s3,40(sp)
    800004d4:	f052                	sd	s4,32(sp)
    800004d6:	ec56                	sd	s5,24(sp)
    800004d8:	e85a                	sd	s6,16(sp)
    800004da:	e45e                	sd	s7,8(sp)
    800004dc:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800004de:	03459793          	slli	a5,a1,0x34
    800004e2:	eba1                	bnez	a5,80000532 <mappages+0x6a>
    800004e4:	8a2a                	mv	s4,a0
    800004e6:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    800004e8:	03461793          	slli	a5,a2,0x34
    800004ec:	eba9                	bnez	a5,8000053e <mappages+0x76>
    panic("mappages: size not aligned");

  if (size == 0)
    800004ee:	ce31                	beqz	a2,8000054a <mappages+0x82>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    800004f0:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    800004f4:	80060613          	addi	a2,a2,-2048
    800004f8:	00b60933          	add	s2,a2,a1
  a = va;
    800004fc:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    800004fe:	4b05                	li	s6,1
    80000500:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    80000504:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    80000506:	865a                	mv	a2,s6
    80000508:	85a6                	mv	a1,s1
    8000050a:	8552                	mv	a0,s4
    8000050c:	ee9ff0ef          	jal	800003f4 <walk>
    80000510:	c929                	beqz	a0,80000562 <mappages+0x9a>
    if (*pte & PTE_V)
    80000512:	611c                	ld	a5,0(a0)
    80000514:	8b85                	andi	a5,a5,1
    80000516:	e3a1                	bnez	a5,80000556 <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80000518:	013487b3          	add	a5,s1,s3
    8000051c:	83b1                	srli	a5,a5,0xc
    8000051e:	07aa                	slli	a5,a5,0xa
    80000520:	0157e7b3          	or	a5,a5,s5
    80000524:	0017e793          	ori	a5,a5,1
    80000528:	e11c                	sd	a5,0(a0)
    if (a == last)
    8000052a:	05248863          	beq	s1,s2,8000057a <mappages+0xb2>
    a += PGSIZE;
    8000052e:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    80000530:	bfd9                	j	80000506 <mappages+0x3e>
    panic("mappages: va not aligned");
    80000532:	00007517          	auipc	a0,0x7
    80000536:	b2650513          	addi	a0,a0,-1242 # 80007058 <etext+0x58>
    8000053a:	35e050ef          	jal	80005898 <panic>
    panic("mappages: size not aligned");
    8000053e:	00007517          	auipc	a0,0x7
    80000542:	b3a50513          	addi	a0,a0,-1222 # 80007078 <etext+0x78>
    80000546:	352050ef          	jal	80005898 <panic>
    panic("mappages: size");
    8000054a:	00007517          	auipc	a0,0x7
    8000054e:	b4e50513          	addi	a0,a0,-1202 # 80007098 <etext+0x98>
    80000552:	346050ef          	jal	80005898 <panic>
      panic("mappages: remap");
    80000556:	00007517          	auipc	a0,0x7
    8000055a:	b5250513          	addi	a0,a0,-1198 # 800070a8 <etext+0xa8>
    8000055e:	33a050ef          	jal	80005898 <panic>
      return -1;
    80000562:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80000564:	60a6                	ld	ra,72(sp)
    80000566:	6406                	ld	s0,64(sp)
    80000568:	74e2                	ld	s1,56(sp)
    8000056a:	7942                	ld	s2,48(sp)
    8000056c:	79a2                	ld	s3,40(sp)
    8000056e:	7a02                	ld	s4,32(sp)
    80000570:	6ae2                	ld	s5,24(sp)
    80000572:	6b42                	ld	s6,16(sp)
    80000574:	6ba2                	ld	s7,8(sp)
    80000576:	6161                	addi	sp,sp,80
    80000578:	8082                	ret
  return 0;
    8000057a:	4501                	li	a0,0
    8000057c:	b7e5                	j	80000564 <mappages+0x9c>

000000008000057e <kvmmap>:
{
    8000057e:	1141                	addi	sp,sp,-16
    80000580:	e406                	sd	ra,8(sp)
    80000582:	e022                	sd	s0,0(sp)
    80000584:	0800                	addi	s0,sp,16
    80000586:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80000588:	86b2                	mv	a3,a2
    8000058a:	863e                	mv	a2,a5
    8000058c:	f3dff0ef          	jal	800004c8 <mappages>
    80000590:	e509                	bnez	a0,8000059a <kvmmap+0x1c>
}
    80000592:	60a2                	ld	ra,8(sp)
    80000594:	6402                	ld	s0,0(sp)
    80000596:	0141                	addi	sp,sp,16
    80000598:	8082                	ret
    panic("kvmmap");
    8000059a:	00007517          	auipc	a0,0x7
    8000059e:	b1e50513          	addi	a0,a0,-1250 # 800070b8 <etext+0xb8>
    800005a2:	2f6050ef          	jal	80005898 <panic>

00000000800005a6 <kvmmake>:
{
    800005a6:	1101                	addi	sp,sp,-32
    800005a8:	ec06                	sd	ra,24(sp)
    800005aa:	e822                	sd	s0,16(sp)
    800005ac:	e426                	sd	s1,8(sp)
    800005ae:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800005b0:	b55ff0ef          	jal	80000104 <kalloc>
    800005b4:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800005b6:	6605                	lui	a2,0x1
    800005b8:	4581                	li	a1,0
    800005ba:	ba5ff0ef          	jal	8000015e <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800005be:	4719                	li	a4,6
    800005c0:	6685                	lui	a3,0x1
    800005c2:	10000637          	lui	a2,0x10000
    800005c6:	85b2                	mv	a1,a2
    800005c8:	8526                	mv	a0,s1
    800005ca:	fb5ff0ef          	jal	8000057e <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800005ce:	4719                	li	a4,6
    800005d0:	6685                	lui	a3,0x1
    800005d2:	10001637          	lui	a2,0x10001
    800005d6:	85b2                	mv	a1,a2
    800005d8:	8526                	mv	a0,s1
    800005da:	fa5ff0ef          	jal	8000057e <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800005de:	4719                	li	a4,6
    800005e0:	040006b7          	lui	a3,0x4000
    800005e4:	0c000637          	lui	a2,0xc000
    800005e8:	85b2                	mv	a1,a2
    800005ea:	8526                	mv	a0,s1
    800005ec:	f93ff0ef          	jal	8000057e <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800005f0:	4729                	li	a4,10
    800005f2:	80007697          	auipc	a3,0x80007
    800005f6:	a0e68693          	addi	a3,a3,-1522 # 7000 <_entry-0x7fff9000>
    800005fa:	4605                	li	a2,1
    800005fc:	067e                	slli	a2,a2,0x1f
    800005fe:	85b2                	mv	a1,a2
    80000600:	8526                	mv	a0,s1
    80000602:	f7dff0ef          	jal	8000057e <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    80000606:	4719                	li	a4,6
    80000608:	00007697          	auipc	a3,0x7
    8000060c:	9f868693          	addi	a3,a3,-1544 # 80007000 <etext>
    80000610:	47c5                	li	a5,17
    80000612:	07ee                	slli	a5,a5,0x1b
    80000614:	40d786b3          	sub	a3,a5,a3
    80000618:	00007617          	auipc	a2,0x7
    8000061c:	9e860613          	addi	a2,a2,-1560 # 80007000 <etext>
    80000620:	85b2                	mv	a1,a2
    80000622:	8526                	mv	a0,s1
    80000624:	f5bff0ef          	jal	8000057e <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80000628:	4729                	li	a4,10
    8000062a:	6685                	lui	a3,0x1
    8000062c:	00006617          	auipc	a2,0x6
    80000630:	9d460613          	addi	a2,a2,-1580 # 80006000 <_trampoline>
    80000634:	040005b7          	lui	a1,0x4000
    80000638:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    8000063a:	05b2                	slli	a1,a1,0xc
    8000063c:	8526                	mv	a0,s1
    8000063e:	f41ff0ef          	jal	8000057e <kvmmap>
  proc_mapstacks(kpgtbl);
    80000642:	8526                	mv	a0,s1
    80000644:	5ec000ef          	jal	80000c30 <proc_mapstacks>
}
    80000648:	8526                	mv	a0,s1
    8000064a:	60e2                	ld	ra,24(sp)
    8000064c:	6442                	ld	s0,16(sp)
    8000064e:	64a2                	ld	s1,8(sp)
    80000650:	6105                	addi	sp,sp,32
    80000652:	8082                	ret

0000000080000654 <kvminit>:
{
    80000654:	1141                	addi	sp,sp,-16
    80000656:	e406                	sd	ra,8(sp)
    80000658:	e022                	sd	s0,0(sp)
    8000065a:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    8000065c:	f4bff0ef          	jal	800005a6 <kvmmake>
    80000660:	0000a797          	auipc	a5,0xa
    80000664:	c4a7b423          	sd	a0,-952(a5) # 8000a2a8 <kernel_pagetable>
}
    80000668:	60a2                	ld	ra,8(sp)
    8000066a:	6402                	ld	s0,0(sp)
    8000066c:	0141                	addi	sp,sp,16
    8000066e:	8082                	ret

0000000080000670 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80000670:	1101                	addi	sp,sp,-32
    80000672:	ec06                	sd	ra,24(sp)
    80000674:	e822                	sd	s0,16(sp)
    80000676:	e426                	sd	s1,8(sp)
    80000678:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    8000067a:	a8bff0ef          	jal	80000104 <kalloc>
    8000067e:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80000680:	c509                	beqz	a0,8000068a <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80000682:	6605                	lui	a2,0x1
    80000684:	4581                	li	a1,0
    80000686:	ad9ff0ef          	jal	8000015e <memset>
  return pagetable;
}
    8000068a:	8526                	mv	a0,s1
    8000068c:	60e2                	ld	ra,24(sp)
    8000068e:	6442                	ld	s0,16(sp)
    80000690:	64a2                	ld	s1,8(sp)
    80000692:	6105                	addi	sp,sp,32
    80000694:	8082                	ret

0000000080000696 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80000696:	7139                	addi	sp,sp,-64
    80000698:	fc06                	sd	ra,56(sp)
    8000069a:	f822                	sd	s0,48(sp)
    8000069c:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    8000069e:	03459793          	slli	a5,a1,0x34
    800006a2:	e38d                	bnez	a5,800006c4 <uvmunmap+0x2e>
    800006a4:	f04a                	sd	s2,32(sp)
    800006a6:	ec4e                	sd	s3,24(sp)
    800006a8:	e852                	sd	s4,16(sp)
    800006aa:	e456                	sd	s5,8(sp)
    800006ac:	e05a                	sd	s6,0(sp)
    800006ae:	8a2a                	mv	s4,a0
    800006b0:	892e                	mv	s2,a1
    800006b2:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800006b4:	0632                	slli	a2,a2,0xc
    800006b6:	00b609b3          	add	s3,a2,a1
    800006ba:	6b05                	lui	s6,0x1
    800006bc:	0535f963          	bgeu	a1,s3,8000070e <uvmunmap+0x78>
    800006c0:	f426                	sd	s1,40(sp)
    800006c2:	a015                	j	800006e6 <uvmunmap+0x50>
    800006c4:	f426                	sd	s1,40(sp)
    800006c6:	f04a                	sd	s2,32(sp)
    800006c8:	ec4e                	sd	s3,24(sp)
    800006ca:	e852                	sd	s4,16(sp)
    800006cc:	e456                	sd	s5,8(sp)
    800006ce:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800006d0:	00007517          	auipc	a0,0x7
    800006d4:	9f050513          	addi	a0,a0,-1552 # 800070c0 <etext+0xc0>
    800006d8:	1c0050ef          	jal	80005898 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800006dc:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800006e0:	995a                	add	s2,s2,s6
    800006e2:	03397563          	bgeu	s2,s3,8000070c <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800006e6:	4601                	li	a2,0
    800006e8:	85ca                	mv	a1,s2
    800006ea:	8552                	mv	a0,s4
    800006ec:	d09ff0ef          	jal	800003f4 <walk>
    800006f0:	84aa                	mv	s1,a0
    800006f2:	d57d                	beqz	a0,800006e0 <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800006f4:	611c                	ld	a5,0(a0)
    800006f6:	0017f713          	andi	a4,a5,1
    800006fa:	d37d                	beqz	a4,800006e0 <uvmunmap+0x4a>
    if (do_free) {
    800006fc:	fe0a80e3          	beqz	s5,800006dc <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80000700:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    80000702:	00c79513          	slli	a0,a5,0xc
    80000706:	917ff0ef          	jal	8000001c <kfree>
    8000070a:	bfc9                	j	800006dc <uvmunmap+0x46>
    8000070c:	74a2                	ld	s1,40(sp)
    8000070e:	7902                	ld	s2,32(sp)
    80000710:	69e2                	ld	s3,24(sp)
    80000712:	6a42                	ld	s4,16(sp)
    80000714:	6aa2                	ld	s5,8(sp)
    80000716:	6b02                	ld	s6,0(sp)
  }
}
    80000718:	70e2                	ld	ra,56(sp)
    8000071a:	7442                	ld	s0,48(sp)
    8000071c:	6121                	addi	sp,sp,64
    8000071e:	8082                	ret

0000000080000720 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    80000720:	1101                	addi	sp,sp,-32
    80000722:	ec06                	sd	ra,24(sp)
    80000724:	e822                	sd	s0,16(sp)
    80000726:	e426                	sd	s1,8(sp)
    80000728:	1000                	addi	s0,sp,32
  if (newsz >= oldsz)
    return oldsz;
    8000072a:	84ae                	mv	s1,a1
  if (newsz >= oldsz)
    8000072c:	00b67d63          	bgeu	a2,a1,80000746 <uvmdealloc+0x26>
    80000730:	84b2                	mv	s1,a2

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    80000732:	6785                	lui	a5,0x1
    80000734:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000736:	00f60733          	add	a4,a2,a5
    8000073a:	76fd                	lui	a3,0xfffff
    8000073c:	8f75                	and	a4,a4,a3
    8000073e:	97ae                	add	a5,a5,a1
    80000740:	8ff5                	and	a5,a5,a3
    80000742:	00f76863          	bltu	a4,a5,80000752 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80000746:	8526                	mv	a0,s1
    80000748:	60e2                	ld	ra,24(sp)
    8000074a:	6442                	ld	s0,16(sp)
    8000074c:	64a2                	ld	s1,8(sp)
    8000074e:	6105                	addi	sp,sp,32
    80000750:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80000752:	8f99                	sub	a5,a5,a4
    80000754:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80000756:	4685                	li	a3,1
    80000758:	0007861b          	sext.w	a2,a5
    8000075c:	85ba                	mv	a1,a4
    8000075e:	f39ff0ef          	jal	80000696 <uvmunmap>
    80000762:	b7d5                	j	80000746 <uvmdealloc+0x26>

0000000080000764 <uvmalloc>:
  if (newsz < oldsz)
    80000764:	0ab66163          	bltu	a2,a1,80000806 <uvmalloc+0xa2>
{
    80000768:	715d                	addi	sp,sp,-80
    8000076a:	e486                	sd	ra,72(sp)
    8000076c:	e0a2                	sd	s0,64(sp)
    8000076e:	f84a                	sd	s2,48(sp)
    80000770:	f052                	sd	s4,32(sp)
    80000772:	ec56                	sd	s5,24(sp)
    80000774:	e45e                	sd	s7,8(sp)
    80000776:	0880                	addi	s0,sp,80
    80000778:	8aaa                	mv	s5,a0
    8000077a:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000077c:	6785                	lui	a5,0x1
    8000077e:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000780:	95be                	add	a1,a1,a5
    80000782:	77fd                	lui	a5,0xfffff
    80000784:	00f5f933          	and	s2,a1,a5
    80000788:	8bca                	mv	s7,s2
  for (a = oldsz; a < newsz; a += PGSIZE) {
    8000078a:	08c97063          	bgeu	s2,a2,8000080a <uvmalloc+0xa6>
    8000078e:	fc26                	sd	s1,56(sp)
    80000790:	f44e                	sd	s3,40(sp)
    80000792:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    80000794:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80000796:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    8000079a:	96bff0ef          	jal	80000104 <kalloc>
    8000079e:	84aa                	mv	s1,a0
    if (mem == 0) {
    800007a0:	c50d                	beqz	a0,800007ca <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    800007a2:	864e                	mv	a2,s3
    800007a4:	4581                	li	a1,0
    800007a6:	9b9ff0ef          	jal	8000015e <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    800007aa:	875a                	mv	a4,s6
    800007ac:	86a6                	mv	a3,s1
    800007ae:	864e                	mv	a2,s3
    800007b0:	85ca                	mv	a1,s2
    800007b2:	8556                	mv	a0,s5
    800007b4:	d15ff0ef          	jal	800004c8 <mappages>
    800007b8:	e915                	bnez	a0,800007ec <uvmalloc+0x88>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800007ba:	994e                	add	s2,s2,s3
    800007bc:	fd496fe3          	bltu	s2,s4,8000079a <uvmalloc+0x36>
  return newsz;
    800007c0:	8552                	mv	a0,s4
    800007c2:	74e2                	ld	s1,56(sp)
    800007c4:	79a2                	ld	s3,40(sp)
    800007c6:	6b42                	ld	s6,16(sp)
    800007c8:	a811                	j	800007dc <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    800007ca:	865e                	mv	a2,s7
    800007cc:	85ca                	mv	a1,s2
    800007ce:	8556                	mv	a0,s5
    800007d0:	f51ff0ef          	jal	80000720 <uvmdealloc>
      return 0;
    800007d4:	4501                	li	a0,0
    800007d6:	74e2                	ld	s1,56(sp)
    800007d8:	79a2                	ld	s3,40(sp)
    800007da:	6b42                	ld	s6,16(sp)
}
    800007dc:	60a6                	ld	ra,72(sp)
    800007de:	6406                	ld	s0,64(sp)
    800007e0:	7942                	ld	s2,48(sp)
    800007e2:	7a02                	ld	s4,32(sp)
    800007e4:	6ae2                	ld	s5,24(sp)
    800007e6:	6ba2                	ld	s7,8(sp)
    800007e8:	6161                	addi	sp,sp,80
    800007ea:	8082                	ret
      kfree(mem);
    800007ec:	8526                	mv	a0,s1
    800007ee:	82fff0ef          	jal	8000001c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800007f2:	865e                	mv	a2,s7
    800007f4:	85ca                	mv	a1,s2
    800007f6:	8556                	mv	a0,s5
    800007f8:	f29ff0ef          	jal	80000720 <uvmdealloc>
      return 0;
    800007fc:	4501                	li	a0,0
    800007fe:	74e2                	ld	s1,56(sp)
    80000800:	79a2                	ld	s3,40(sp)
    80000802:	6b42                	ld	s6,16(sp)
    80000804:	bfe1                	j	800007dc <uvmalloc+0x78>
    return oldsz;
    80000806:	852e                	mv	a0,a1
}
    80000808:	8082                	ret
  return newsz;
    8000080a:	8532                	mv	a0,a2
    8000080c:	bfc1                	j	800007dc <uvmalloc+0x78>

000000008000080e <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    8000080e:	7179                	addi	sp,sp,-48
    80000810:	f406                	sd	ra,40(sp)
    80000812:	f022                	sd	s0,32(sp)
    80000814:	ec26                	sd	s1,24(sp)
    80000816:	e84a                	sd	s2,16(sp)
    80000818:	e44e                	sd	s3,8(sp)
    8000081a:	1800                	addi	s0,sp,48
    8000081c:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    8000081e:	84aa                	mv	s1,a0
    80000820:	6905                	lui	s2,0x1
    80000822:	992a                	add	s2,s2,a0
    80000824:	a811                	j	80000838 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    80000826:	00007517          	auipc	a0,0x7
    8000082a:	8b250513          	addi	a0,a0,-1870 # 800070d8 <etext+0xd8>
    8000082e:	06a050ef          	jal	80005898 <panic>
  for (int i = 0; i < 512; i++) {
    80000832:	04a1                	addi	s1,s1,8
    80000834:	03248163          	beq	s1,s2,80000856 <freewalk+0x48>
    pte_t pte = pagetable[i];
    80000838:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000083a:	0017f713          	andi	a4,a5,1
    8000083e:	db75                	beqz	a4,80000832 <freewalk+0x24>
    80000840:	00e7f713          	andi	a4,a5,14
    80000844:	f36d                	bnez	a4,80000826 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    80000846:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    80000848:	00c79513          	slli	a0,a5,0xc
    8000084c:	fc3ff0ef          	jal	8000080e <freewalk>
      pagetable[i] = 0;
    80000850:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80000854:	bff9                	j	80000832 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    80000856:	854e                	mv	a0,s3
    80000858:	fc4ff0ef          	jal	8000001c <kfree>
}
    8000085c:	70a2                	ld	ra,40(sp)
    8000085e:	7402                	ld	s0,32(sp)
    80000860:	64e2                	ld	s1,24(sp)
    80000862:	6942                	ld	s2,16(sp)
    80000864:	69a2                	ld	s3,8(sp)
    80000866:	6145                	addi	sp,sp,48
    80000868:	8082                	ret

000000008000086a <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000086a:	1101                	addi	sp,sp,-32
    8000086c:	ec06                	sd	ra,24(sp)
    8000086e:	e822                	sd	s0,16(sp)
    80000870:	e426                	sd	s1,8(sp)
    80000872:	1000                	addi	s0,sp,32
    80000874:	84aa                	mv	s1,a0
  if (sz > 0)
    80000876:	e989                	bnez	a1,80000888 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    80000878:	8526                	mv	a0,s1
    8000087a:	f95ff0ef          	jal	8000080e <freewalk>
}
    8000087e:	60e2                	ld	ra,24(sp)
    80000880:	6442                	ld	s0,16(sp)
    80000882:	64a2                	ld	s1,8(sp)
    80000884:	6105                	addi	sp,sp,32
    80000886:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    80000888:	6785                	lui	a5,0x1
    8000088a:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000088c:	95be                	add	a1,a1,a5
    8000088e:	4685                	li	a3,1
    80000890:	00c5d613          	srli	a2,a1,0xc
    80000894:	4581                	li	a1,0
    80000896:	e01ff0ef          	jal	80000696 <uvmunmap>
    8000089a:	bff9                	j	80000878 <uvmfree+0xe>

000000008000089c <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    8000089c:	ca59                	beqz	a2,80000932 <uvmcopy+0x96>
{
    8000089e:	715d                	addi	sp,sp,-80
    800008a0:	e486                	sd	ra,72(sp)
    800008a2:	e0a2                	sd	s0,64(sp)
    800008a4:	fc26                	sd	s1,56(sp)
    800008a6:	f84a                	sd	s2,48(sp)
    800008a8:	f44e                	sd	s3,40(sp)
    800008aa:	f052                	sd	s4,32(sp)
    800008ac:	ec56                	sd	s5,24(sp)
    800008ae:	e85a                	sd	s6,16(sp)
    800008b0:	e45e                	sd	s7,8(sp)
    800008b2:	0880                	addi	s0,sp,80
    800008b4:	8b2a                	mv	s6,a0
    800008b6:	8bae                	mv	s7,a1
    800008b8:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    800008ba:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    800008bc:	6a05                	lui	s4,0x1
    800008be:	a021                	j	800008c6 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    800008c0:	94d2                	add	s1,s1,s4
    800008c2:	0554fc63          	bgeu	s1,s5,8000091a <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    800008c6:	4601                	li	a2,0
    800008c8:	85a6                	mv	a1,s1
    800008ca:	855a                	mv	a0,s6
    800008cc:	b29ff0ef          	jal	800003f4 <walk>
    800008d0:	d965                	beqz	a0,800008c0 <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    800008d2:	00053983          	ld	s3,0(a0)
    800008d6:	0019f793          	andi	a5,s3,1
    800008da:	d3fd                	beqz	a5,800008c0 <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    800008dc:	829ff0ef          	jal	80000104 <kalloc>
    800008e0:	892a                	mv	s2,a0
    800008e2:	c11d                	beqz	a0,80000908 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    800008e4:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    800008e8:	8652                	mv	a2,s4
    800008ea:	05b2                	slli	a1,a1,0xc
    800008ec:	8d3ff0ef          	jal	800001be <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800008f0:	3ff9f713          	andi	a4,s3,1023
    800008f4:	86ca                	mv	a3,s2
    800008f6:	8652                	mv	a2,s4
    800008f8:	85a6                	mv	a1,s1
    800008fa:	855e                	mv	a0,s7
    800008fc:	bcdff0ef          	jal	800004c8 <mappages>
    80000900:	d161                	beqz	a0,800008c0 <uvmcopy+0x24>
      kfree(mem);
    80000902:	854a                	mv	a0,s2
    80000904:	f18ff0ef          	jal	8000001c <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    80000908:	4685                	li	a3,1
    8000090a:	00c4d613          	srli	a2,s1,0xc
    8000090e:	4581                	li	a1,0
    80000910:	855e                	mv	a0,s7
    80000912:	d85ff0ef          	jal	80000696 <uvmunmap>
  return -1;
    80000916:	557d                	li	a0,-1
    80000918:	a011                	j	8000091c <uvmcopy+0x80>
  return 0;
    8000091a:	4501                	li	a0,0
}
    8000091c:	60a6                	ld	ra,72(sp)
    8000091e:	6406                	ld	s0,64(sp)
    80000920:	74e2                	ld	s1,56(sp)
    80000922:	7942                	ld	s2,48(sp)
    80000924:	79a2                	ld	s3,40(sp)
    80000926:	7a02                	ld	s4,32(sp)
    80000928:	6ae2                	ld	s5,24(sp)
    8000092a:	6b42                	ld	s6,16(sp)
    8000092c:	6ba2                	ld	s7,8(sp)
    8000092e:	6161                	addi	sp,sp,80
    80000930:	8082                	ret
  return 0;
    80000932:	4501                	li	a0,0
}
    80000934:	8082                	ret

0000000080000936 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80000936:	1141                	addi	sp,sp,-16
    80000938:	e406                	sd	ra,8(sp)
    8000093a:	e022                	sd	s0,0(sp)
    8000093c:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    8000093e:	4601                	li	a2,0
    80000940:	ab5ff0ef          	jal	800003f4 <walk>
  if (pte == 0)
    80000944:	c901                	beqz	a0,80000954 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80000946:	611c                	ld	a5,0(a0)
    80000948:	9bbd                	andi	a5,a5,-17
    8000094a:	e11c                	sd	a5,0(a0)
}
    8000094c:	60a2                	ld	ra,8(sp)
    8000094e:	6402                	ld	s0,0(sp)
    80000950:	0141                	addi	sp,sp,16
    80000952:	8082                	ret
    panic("uvmclear");
    80000954:	00006517          	auipc	a0,0x6
    80000958:	79450513          	addi	a0,a0,1940 # 800070e8 <etext+0xe8>
    8000095c:	73d040ef          	jal	80005898 <panic>

0000000080000960 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80000960:	1141                	addi	sp,sp,-16
    80000962:	e406                	sd	ra,8(sp)
    80000964:	e022                	sd	s0,0(sp)
    80000966:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    80000968:	4601                	li	a2,0
    8000096a:	a8bff0ef          	jal	800003f4 <walk>
  if (pte == 0) {
    8000096e:	c119                	beqz	a0,80000974 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    80000970:	6108                	ld	a0,0(a0)
    80000972:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80000974:	60a2                	ld	ra,8(sp)
    80000976:	6402                	ld	s0,0(sp)
    80000978:	0141                	addi	sp,sp,16
    8000097a:	8082                	ret

000000008000097c <vmfault>:
{
    8000097c:	7179                	addi	sp,sp,-48
    8000097e:	f406                	sd	ra,40(sp)
    80000980:	f022                	sd	s0,32(sp)
    80000982:	e052                	sd	s4,0(sp)
    80000984:	1800                	addi	s0,sp,48
    return 0;
    80000986:	4a01                	li	s4,0
  if (va >= psz)
    80000988:	00b66863          	bltu	a2,a1,80000998 <vmfault+0x1c>
}
    8000098c:	8552                	mv	a0,s4
    8000098e:	70a2                	ld	ra,40(sp)
    80000990:	7402                	ld	s0,32(sp)
    80000992:	6a02                	ld	s4,0(sp)
    80000994:	6145                	addi	sp,sp,48
    80000996:	8082                	ret
    80000998:	ec26                	sd	s1,24(sp)
    8000099a:	e44e                	sd	s3,8(sp)
    8000099c:	84aa                	mv	s1,a0
  va = PGROUNDDOWN(va);
    8000099e:	77fd                	lui	a5,0xfffff
    800009a0:	00f679b3          	and	s3,a2,a5
  if (ismapped(pagetable, va)) {
    800009a4:	85ce                	mv	a1,s3
    800009a6:	fbbff0ef          	jal	80000960 <ismapped>
    return 0;
    800009aa:	4a01                	li	s4,0
  if (ismapped(pagetable, va)) {
    800009ac:	c501                	beqz	a0,800009b4 <vmfault+0x38>
    800009ae:	64e2                	ld	s1,24(sp)
    800009b0:	69a2                	ld	s3,8(sp)
    800009b2:	bfe9                	j	8000098c <vmfault+0x10>
    800009b4:	e84a                	sd	s2,16(sp)
  mem = (uint64)kalloc();
    800009b6:	f4eff0ef          	jal	80000104 <kalloc>
    800009ba:	892a                	mv	s2,a0
  if (mem == 0)
    800009bc:	c915                	beqz	a0,800009f0 <vmfault+0x74>
  mem = (uint64)kalloc();
    800009be:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    800009c0:	6605                	lui	a2,0x1
    800009c2:	4581                	li	a1,0
    800009c4:	f9aff0ef          	jal	8000015e <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    800009c8:	4759                	li	a4,22
    800009ca:	86ca                	mv	a3,s2
    800009cc:	6605                	lui	a2,0x1
    800009ce:	85ce                	mv	a1,s3
    800009d0:	8526                	mv	a0,s1
    800009d2:	af7ff0ef          	jal	800004c8 <mappages>
    800009d6:	e509                	bnez	a0,800009e0 <vmfault+0x64>
    800009d8:	64e2                	ld	s1,24(sp)
    800009da:	6942                	ld	s2,16(sp)
    800009dc:	69a2                	ld	s3,8(sp)
    800009de:	b77d                	j	8000098c <vmfault+0x10>
    kfree((void *)mem);
    800009e0:	854a                	mv	a0,s2
    800009e2:	e3aff0ef          	jal	8000001c <kfree>
    return 0;
    800009e6:	4a01                	li	s4,0
    800009e8:	64e2                	ld	s1,24(sp)
    800009ea:	6942                	ld	s2,16(sp)
    800009ec:	69a2                	ld	s3,8(sp)
    800009ee:	bf79                	j	8000098c <vmfault+0x10>
    800009f0:	64e2                	ld	s1,24(sp)
    800009f2:	6942                	ld	s2,16(sp)
    800009f4:	69a2                	ld	s3,8(sp)
    800009f6:	bf59                	j	8000098c <vmfault+0x10>

00000000800009f8 <copyout>:
  while (len > 0) {
    800009f8:	cf49                	beqz	a4,80000a92 <copyout+0x9a>
{
    800009fa:	7159                	addi	sp,sp,-112
    800009fc:	f486                	sd	ra,104(sp)
    800009fe:	f0a2                	sd	s0,96(sp)
    80000a00:	eca6                	sd	s1,88(sp)
    80000a02:	e8ca                	sd	s2,80(sp)
    80000a04:	e4ce                	sd	s3,72(sp)
    80000a06:	e0d2                	sd	s4,64(sp)
    80000a08:	fc56                	sd	s5,56(sp)
    80000a0a:	f85a                	sd	s6,48(sp)
    80000a0c:	f45e                	sd	s7,40(sp)
    80000a0e:	f062                	sd	s8,32(sp)
    80000a10:	ec66                	sd	s9,24(sp)
    80000a12:	e86a                	sd	s10,16(sp)
    80000a14:	e46e                	sd	s11,8(sp)
    80000a16:	1880                	addi	s0,sp,112
    80000a18:	8baa                	mv	s7,a0
    80000a1a:	8dae                	mv	s11,a1
    80000a1c:	8a32                	mv	s4,a2
    80000a1e:	8b36                	mv	s6,a3
    80000a20:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    80000a22:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    80000a24:	5cfd                	li	s9,-1
    80000a26:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    80000a2a:	6c05                	lui	s8,0x1
    80000a2c:	a005                	j	80000a4c <copyout+0x54>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80000a2e:	409a0533          	sub	a0,s4,s1
    80000a32:	0009061b          	sext.w	a2,s2
    80000a36:	85da                	mv	a1,s6
    80000a38:	954e                	add	a0,a0,s3
    80000a3a:	f84ff0ef          	jal	800001be <memmove>
    len -= n;
    80000a3e:	412a8ab3          	sub	s5,s5,s2
    src += n;
    80000a42:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    80000a44:	01848a33          	add	s4,s1,s8
  while (len > 0) {
    80000a48:	040a8363          	beqz	s5,80000a8e <copyout+0x96>
    va0 = PGROUNDDOWN(dstva);
    80000a4c:	01aa74b3          	and	s1,s4,s10
    if (va0 >= MAXVA)
    80000a50:	049ce363          	bltu	s9,s1,80000a96 <copyout+0x9e>
    pa0 = walkaddr(pagetable, va0);
    80000a54:	85a6                	mv	a1,s1
    80000a56:	855e                	mv	a0,s7
    80000a58:	a37ff0ef          	jal	8000048e <walkaddr>
    80000a5c:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    80000a5e:	e909                	bnez	a0,80000a70 <copyout+0x78>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80000a60:	4681                	li	a3,0
    80000a62:	8626                	mv	a2,s1
    80000a64:	85ee                	mv	a1,s11
    80000a66:	855e                	mv	a0,s7
    80000a68:	f15ff0ef          	jal	8000097c <vmfault>
    80000a6c:	89aa                	mv	s3,a0
    80000a6e:	c521                	beqz	a0,80000ab6 <copyout+0xbe>
    pte = walk(pagetable, va0, 0);
    80000a70:	4601                	li	a2,0
    80000a72:	85a6                	mv	a1,s1
    80000a74:	855e                	mv	a0,s7
    80000a76:	97fff0ef          	jal	800003f4 <walk>
    if ((*pte & PTE_W) == 0)
    80000a7a:	611c                	ld	a5,0(a0)
    80000a7c:	8b91                	andi	a5,a5,4
    80000a7e:	cf95                	beqz	a5,80000aba <copyout+0xc2>
    n = PGSIZE - (dstva - va0);
    80000a80:	41448933          	sub	s2,s1,s4
    80000a84:	9962                	add	s2,s2,s8
    if (n > len)
    80000a86:	fb2af4e3          	bgeu	s5,s2,80000a2e <copyout+0x36>
    80000a8a:	8956                	mv	s2,s5
    80000a8c:	b74d                	j	80000a2e <copyout+0x36>
  return 0;
    80000a8e:	4501                	li	a0,0
    80000a90:	a021                	j	80000a98 <copyout+0xa0>
    80000a92:	4501                	li	a0,0
}
    80000a94:	8082                	ret
      return -1;
    80000a96:	557d                	li	a0,-1
}
    80000a98:	70a6                	ld	ra,104(sp)
    80000a9a:	7406                	ld	s0,96(sp)
    80000a9c:	64e6                	ld	s1,88(sp)
    80000a9e:	6946                	ld	s2,80(sp)
    80000aa0:	69a6                	ld	s3,72(sp)
    80000aa2:	6a06                	ld	s4,64(sp)
    80000aa4:	7ae2                	ld	s5,56(sp)
    80000aa6:	7b42                	ld	s6,48(sp)
    80000aa8:	7ba2                	ld	s7,40(sp)
    80000aaa:	7c02                	ld	s8,32(sp)
    80000aac:	6ce2                	ld	s9,24(sp)
    80000aae:	6d42                	ld	s10,16(sp)
    80000ab0:	6da2                	ld	s11,8(sp)
    80000ab2:	6165                	addi	sp,sp,112
    80000ab4:	8082                	ret
        return -1;
    80000ab6:	557d                	li	a0,-1
    80000ab8:	b7c5                	j	80000a98 <copyout+0xa0>
      return -1;
    80000aba:	557d                	li	a0,-1
    80000abc:	bff1                	j	80000a98 <copyout+0xa0>

0000000080000abe <copyin>:
  while (len > 0) {
    80000abe:	cf41                	beqz	a4,80000b56 <copyin+0x98>
{
    80000ac0:	711d                	addi	sp,sp,-96
    80000ac2:	ec86                	sd	ra,88(sp)
    80000ac4:	e8a2                	sd	s0,80(sp)
    80000ac6:	e4a6                	sd	s1,72(sp)
    80000ac8:	e0ca                	sd	s2,64(sp)
    80000aca:	fc4e                	sd	s3,56(sp)
    80000acc:	f852                	sd	s4,48(sp)
    80000ace:	f456                	sd	s5,40(sp)
    80000ad0:	f05a                	sd	s6,32(sp)
    80000ad2:	ec5e                	sd	s7,24(sp)
    80000ad4:	e862                	sd	s8,16(sp)
    80000ad6:	e466                	sd	s9,8(sp)
    80000ad8:	e06a                	sd	s10,0(sp)
    80000ada:	1080                	addi	s0,sp,96
    80000adc:	8baa                	mv	s7,a0
    80000ade:	8cae                	mv	s9,a1
    80000ae0:	8ab2                	mv	s5,a2
    80000ae2:	8936                	mv	s2,a3
    80000ae4:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80000ae6:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000ae8:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80000aea:	6b05                	lui	s6,0x1
    80000aec:	a035                	j	80000b18 <copyin+0x5a>
    80000aee:	412984b3          	sub	s1,s3,s2
    80000af2:	94da                	add	s1,s1,s6
    if (n > len)
    80000af4:	009a7363          	bgeu	s4,s1,80000afa <copyin+0x3c>
    80000af8:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80000afa:	413905b3          	sub	a1,s2,s3
    80000afe:	0004861b          	sext.w	a2,s1
    80000b02:	95aa                	add	a1,a1,a0
    80000b04:	8556                	mv	a0,s5
    80000b06:	eb8ff0ef          	jal	800001be <memmove>
    len -= n;
    80000b0a:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80000b0e:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80000b10:	01698933          	add	s2,s3,s6
  while (len > 0) {
    80000b14:	020a0263          	beqz	s4,80000b38 <copyin+0x7a>
    va0 = PGROUNDDOWN(srcva);
    80000b18:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80000b1c:	85ce                	mv	a1,s3
    80000b1e:	855e                	mv	a0,s7
    80000b20:	96fff0ef          	jal	8000048e <walkaddr>
    if (pa0 == 0) {
    80000b24:	f569                	bnez	a0,80000aee <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b26:	86ea                	mv	a3,s10
    80000b28:	864e                	mv	a2,s3
    80000b2a:	85e6                	mv	a1,s9
    80000b2c:	855e                	mv	a0,s7
    80000b2e:	e4fff0ef          	jal	8000097c <vmfault>
    80000b32:	fd55                	bnez	a0,80000aee <copyin+0x30>
        return -1;
    80000b34:	557d                	li	a0,-1
    80000b36:	a011                	j	80000b3a <copyin+0x7c>
  return 0;
    80000b38:	4501                	li	a0,0
}
    80000b3a:	60e6                	ld	ra,88(sp)
    80000b3c:	6446                	ld	s0,80(sp)
    80000b3e:	64a6                	ld	s1,72(sp)
    80000b40:	6906                	ld	s2,64(sp)
    80000b42:	79e2                	ld	s3,56(sp)
    80000b44:	7a42                	ld	s4,48(sp)
    80000b46:	7aa2                	ld	s5,40(sp)
    80000b48:	7b02                	ld	s6,32(sp)
    80000b4a:	6be2                	ld	s7,24(sp)
    80000b4c:	6c42                	ld	s8,16(sp)
    80000b4e:	6ca2                	ld	s9,8(sp)
    80000b50:	6d02                	ld	s10,0(sp)
    80000b52:	6125                	addi	sp,sp,96
    80000b54:	8082                	ret
  return 0;
    80000b56:	4501                	li	a0,0
}
    80000b58:	8082                	ret

0000000080000b5a <copyinstr>:
  while (got_null == 0 && max > 0) {
    80000b5a:	c769                	beqz	a4,80000c24 <copyinstr+0xca>
{
    80000b5c:	711d                	addi	sp,sp,-96
    80000b5e:	ec86                	sd	ra,88(sp)
    80000b60:	e8a2                	sd	s0,80(sp)
    80000b62:	e4a6                	sd	s1,72(sp)
    80000b64:	e0ca                	sd	s2,64(sp)
    80000b66:	fc4e                	sd	s3,56(sp)
    80000b68:	f852                	sd	s4,48(sp)
    80000b6a:	f456                	sd	s5,40(sp)
    80000b6c:	f05a                	sd	s6,32(sp)
    80000b6e:	ec5e                	sd	s7,24(sp)
    80000b70:	e862                	sd	s8,16(sp)
    80000b72:	e466                	sd	s9,8(sp)
    80000b74:	1080                	addi	s0,sp,96
    80000b76:	8b2a                	mv	s6,a0
    80000b78:	8c2e                	mv	s8,a1
    80000b7a:	89b2                	mv	s3,a2
    80000b7c:	84b6                	mv	s1,a3
    80000b7e:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80000b80:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b82:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80000b84:	6a85                	lui	s5,0x1
    80000b86:	a881                	j	80000bd6 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b88:	86e6                	mv	a3,s9
    80000b8a:	864a                	mv	a2,s2
    80000b8c:	85e2                	mv	a1,s8
    80000b8e:	855a                	mv	a0,s6
    80000b90:	dedff0ef          	jal	8000097c <vmfault>
    80000b94:	e921                	bnez	a0,80000be4 <copyinstr+0x8a>
        return -1;
    80000b96:	557d                	li	a0,-1
    80000b98:	a801                	j	80000ba8 <copyinstr+0x4e>
        *dst = '\0';
    80000b9a:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffdba10>
        got_null = 1;
    80000b9e:	4785                	li	a5,1
  if (got_null) {
    80000ba0:	0017c793          	xori	a5,a5,1
    80000ba4:	40f0053b          	negw	a0,a5
}
    80000ba8:	60e6                	ld	ra,88(sp)
    80000baa:	6446                	ld	s0,80(sp)
    80000bac:	64a6                	ld	s1,72(sp)
    80000bae:	6906                	ld	s2,64(sp)
    80000bb0:	79e2                	ld	s3,56(sp)
    80000bb2:	7a42                	ld	s4,48(sp)
    80000bb4:	7aa2                	ld	s5,40(sp)
    80000bb6:	7b02                	ld	s6,32(sp)
    80000bb8:	6be2                	ld	s7,24(sp)
    80000bba:	6c42                	ld	s8,16(sp)
    80000bbc:	6ca2                	ld	s9,8(sp)
    80000bbe:	6125                	addi	sp,sp,96
    80000bc0:	8082                	ret
    80000bc2:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80000bc6:	974e                	add	a4,a4,s3
      --max;
    80000bc8:	40b70a33          	sub	s4,a4,a1
    srcva = va0 + PGSIZE;
    80000bcc:	015904b3          	add	s1,s2,s5
  while (got_null == 0 && max > 0) {
    80000bd0:	04e58463          	beq	a1,a4,80000c18 <copyinstr+0xbe>
{
    80000bd4:	89be                	mv	s3,a5
    va0 = PGROUNDDOWN(srcva);
    80000bd6:	0174f933          	and	s2,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80000bda:	85ca                	mv	a1,s2
    80000bdc:	855a                	mv	a0,s6
    80000bde:	8b1ff0ef          	jal	8000048e <walkaddr>
    if (pa0 == 0) {
    80000be2:	d15d                	beqz	a0,80000b88 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80000be4:	40990633          	sub	a2,s2,s1
    80000be8:	9656                	add	a2,a2,s5
    if (n > max)
    80000bea:	00ca7363          	bgeu	s4,a2,80000bf0 <copyinstr+0x96>
    80000bee:	8652                	mv	a2,s4
    while (n > 0) {
    80000bf0:	c615                	beqz	a2,80000c1c <copyinstr+0xc2>
    char *p = (char *)(pa0 + (srcva - va0));
    80000bf2:	412484b3          	sub	s1,s1,s2
    80000bf6:	94aa                	add	s1,s1,a0
    80000bf8:	87ce                	mv	a5,s3
      if (*p == '\0') {
    80000bfa:	413484b3          	sub	s1,s1,s3
    while (n > 0) {
    80000bfe:	964e                	add	a2,a2,s3
    80000c00:	85be                	mv	a1,a5
      if (*p == '\0') {
    80000c02:	00f48733          	add	a4,s1,a5
    80000c06:	00074683          	lbu	a3,0(a4)
    80000c0a:	dac1                	beqz	a3,80000b9a <copyinstr+0x40>
        *dst = *p;
    80000c0c:	00d78023          	sb	a3,0(a5)
      dst++;
    80000c10:	0785                	addi	a5,a5,1
    while (n > 0) {
    80000c12:	fec797e3          	bne	a5,a2,80000c00 <copyinstr+0xa6>
    80000c16:	b775                	j	80000bc2 <copyinstr+0x68>
    80000c18:	4781                	li	a5,0
    80000c1a:	b759                	j	80000ba0 <copyinstr+0x46>
    srcva = va0 + PGSIZE;
    80000c1c:	6485                	lui	s1,0x1
    80000c1e:	94ca                	add	s1,s1,s2
    80000c20:	87ce                	mv	a5,s3
    80000c22:	bf4d                	j	80000bd4 <copyinstr+0x7a>
  int got_null = 0;
    80000c24:	4781                	li	a5,0
  if (got_null) {
    80000c26:	0017c793          	xori	a5,a5,1
    80000c2a:	40f0053b          	negw	a0,a5
}
    80000c2e:	8082                	ret

0000000080000c30 <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80000c30:	715d                	addi	sp,sp,-80
    80000c32:	e486                	sd	ra,72(sp)
    80000c34:	e0a2                	sd	s0,64(sp)
    80000c36:	fc26                	sd	s1,56(sp)
    80000c38:	f84a                	sd	s2,48(sp)
    80000c3a:	f44e                	sd	s3,40(sp)
    80000c3c:	f052                	sd	s4,32(sp)
    80000c3e:	ec56                	sd	s5,24(sp)
    80000c40:	e85a                	sd	s6,16(sp)
    80000c42:	e45e                	sd	s7,8(sp)
    80000c44:	e062                	sd	s8,0(sp)
    80000c46:	0880                	addi	s0,sp,80
    80000c48:	8a2a                	mv	s4,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80000c4a:	0000a497          	auipc	s1,0xa
    80000c4e:	ad648493          	addi	s1,s1,-1322 # 8000a720 <proc>
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80000c52:	8c26                	mv	s8,s1
    80000c54:	000a57b7          	lui	a5,0xa5
    80000c58:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    80000c5c:	07b2                	slli	a5,a5,0xc
    80000c5e:	fa578793          	addi	a5,a5,-91
    80000c62:	4fa50937          	lui	s2,0x4fa50
    80000c66:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80000c6a:	1902                	slli	s2,s2,0x20
    80000c6c:	993e                	add	s2,s2,a5
    80000c6e:	040009b7          	lui	s3,0x4000
    80000c72:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80000c74:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000c76:	4b99                	li	s7,6
    80000c78:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80000c7a:	0000fa97          	auipc	s5,0xf
    80000c7e:	4a6a8a93          	addi	s5,s5,1190 # 80010120 <tickslock>
    char *pa = kalloc();
    80000c82:	c82ff0ef          	jal	80000104 <kalloc>
    80000c86:	862a                	mv	a2,a0
    if (pa == 0)
    80000c88:	c121                	beqz	a0,80000cc8 <proc_mapstacks+0x98>
    uint64 va = KSTACK((int)(p - proc));
    80000c8a:	418485b3          	sub	a1,s1,s8
    80000c8e:	858d                	srai	a1,a1,0x3
    80000c90:	032585b3          	mul	a1,a1,s2
    80000c94:	05b6                	slli	a1,a1,0xd
    80000c96:	6789                	lui	a5,0x2
    80000c98:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000c9a:	875e                	mv	a4,s7
    80000c9c:	86da                	mv	a3,s6
    80000c9e:	40b985b3          	sub	a1,s3,a1
    80000ca2:	8552                	mv	a0,s4
    80000ca4:	8dbff0ef          	jal	8000057e <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80000ca8:	16848493          	addi	s1,s1,360
    80000cac:	fd549be3          	bne	s1,s5,80000c82 <proc_mapstacks+0x52>
  }
}
    80000cb0:	60a6                	ld	ra,72(sp)
    80000cb2:	6406                	ld	s0,64(sp)
    80000cb4:	74e2                	ld	s1,56(sp)
    80000cb6:	7942                	ld	s2,48(sp)
    80000cb8:	79a2                	ld	s3,40(sp)
    80000cba:	7a02                	ld	s4,32(sp)
    80000cbc:	6ae2                	ld	s5,24(sp)
    80000cbe:	6b42                	ld	s6,16(sp)
    80000cc0:	6ba2                	ld	s7,8(sp)
    80000cc2:	6c02                	ld	s8,0(sp)
    80000cc4:	6161                	addi	sp,sp,80
    80000cc6:	8082                	ret
      panic("kalloc");
    80000cc8:	00006517          	auipc	a0,0x6
    80000ccc:	43050513          	addi	a0,a0,1072 # 800070f8 <etext+0xf8>
    80000cd0:	3c9040ef          	jal	80005898 <panic>

0000000080000cd4 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80000cd4:	7139                	addi	sp,sp,-64
    80000cd6:	fc06                	sd	ra,56(sp)
    80000cd8:	f822                	sd	s0,48(sp)
    80000cda:	f426                	sd	s1,40(sp)
    80000cdc:	f04a                	sd	s2,32(sp)
    80000cde:	ec4e                	sd	s3,24(sp)
    80000ce0:	e852                	sd	s4,16(sp)
    80000ce2:	e456                	sd	s5,8(sp)
    80000ce4:	e05a                	sd	s6,0(sp)
    80000ce6:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80000ce8:	00006597          	auipc	a1,0x6
    80000cec:	41858593          	addi	a1,a1,1048 # 80007100 <etext+0x100>
    80000cf0:	00009517          	auipc	a0,0x9
    80000cf4:	60050513          	addi	a0,a0,1536 # 8000a2f0 <pid_lock>
    80000cf8:	593040ef          	jal	80005a8a <initlock>
  initlock(&wait_lock, "wait_lock");
    80000cfc:	00006597          	auipc	a1,0x6
    80000d00:	40c58593          	addi	a1,a1,1036 # 80007108 <etext+0x108>
    80000d04:	00009517          	auipc	a0,0x9
    80000d08:	60450513          	addi	a0,a0,1540 # 8000a308 <wait_lock>
    80000d0c:	57f040ef          	jal	80005a8a <initlock>
  for (p = proc; p < &proc[NPROC]; p++) {
    80000d10:	0000a497          	auipc	s1,0xa
    80000d14:	a1048493          	addi	s1,s1,-1520 # 8000a720 <proc>
    initlock(&p->lock, "proc");
    80000d18:	00006b17          	auipc	s6,0x6
    80000d1c:	400b0b13          	addi	s6,s6,1024 # 80007118 <etext+0x118>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80000d20:	8aa6                	mv	s5,s1
    80000d22:	000a57b7          	lui	a5,0xa5
    80000d26:	fa578793          	addi	a5,a5,-91 # a4fa5 <_entry-0x7ff5b05b>
    80000d2a:	07b2                	slli	a5,a5,0xc
    80000d2c:	fa578793          	addi	a5,a5,-91
    80000d30:	4fa50937          	lui	s2,0x4fa50
    80000d34:	a4f90913          	addi	s2,s2,-1457 # 4fa4fa4f <_entry-0x305b05b1>
    80000d38:	1902                	slli	s2,s2,0x20
    80000d3a:	993e                	add	s2,s2,a5
    80000d3c:	040009b7          	lui	s3,0x4000
    80000d40:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80000d42:	09b2                	slli	s3,s3,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80000d44:	0000fa17          	auipc	s4,0xf
    80000d48:	3dca0a13          	addi	s4,s4,988 # 80010120 <tickslock>
    initlock(&p->lock, "proc");
    80000d4c:	85da                	mv	a1,s6
    80000d4e:	8526                	mv	a0,s1
    80000d50:	53b040ef          	jal	80005a8a <initlock>
    p->state = UNUSED;
    80000d54:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80000d58:	415487b3          	sub	a5,s1,s5
    80000d5c:	878d                	srai	a5,a5,0x3
    80000d5e:	032787b3          	mul	a5,a5,s2
    80000d62:	07b6                	slli	a5,a5,0xd
    80000d64:	6709                	lui	a4,0x2
    80000d66:	9fb9                	addw	a5,a5,a4
    80000d68:	40f987b3          	sub	a5,s3,a5
    80000d6c:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80000d6e:	16848493          	addi	s1,s1,360
    80000d72:	fd449de3          	bne	s1,s4,80000d4c <procinit+0x78>
  }
}
    80000d76:	70e2                	ld	ra,56(sp)
    80000d78:	7442                	ld	s0,48(sp)
    80000d7a:	74a2                	ld	s1,40(sp)
    80000d7c:	7902                	ld	s2,32(sp)
    80000d7e:	69e2                	ld	s3,24(sp)
    80000d80:	6a42                	ld	s4,16(sp)
    80000d82:	6aa2                	ld	s5,8(sp)
    80000d84:	6b02                	ld	s6,0(sp)
    80000d86:	6121                	addi	sp,sp,64
    80000d88:	8082                	ret

0000000080000d8a <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80000d8a:	1141                	addi	sp,sp,-16
    80000d8c:	e406                	sd	ra,8(sp)
    80000d8e:	e022                	sd	s0,0(sp)
    80000d90:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80000d92:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80000d94:	2501                	sext.w	a0,a0
    80000d96:	60a2                	ld	ra,8(sp)
    80000d98:	6402                	ld	s0,0(sp)
    80000d9a:	0141                	addi	sp,sp,16
    80000d9c:	8082                	ret

0000000080000d9e <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80000d9e:	1141                	addi	sp,sp,-16
    80000da0:	e406                	sd	ra,8(sp)
    80000da2:	e022                	sd	s0,0(sp)
    80000da4:	0800                	addi	s0,sp,16
    80000da6:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80000da8:	2781                	sext.w	a5,a5
    80000daa:	079e                	slli	a5,a5,0x7
  return c;
}
    80000dac:	00009517          	auipc	a0,0x9
    80000db0:	57450513          	addi	a0,a0,1396 # 8000a320 <cpus>
    80000db4:	953e                	add	a0,a0,a5
    80000db6:	60a2                	ld	ra,8(sp)
    80000db8:	6402                	ld	s0,0(sp)
    80000dba:	0141                	addi	sp,sp,16
    80000dbc:	8082                	ret

0000000080000dbe <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80000dbe:	1101                	addi	sp,sp,-32
    80000dc0:	ec06                	sd	ra,24(sp)
    80000dc2:	e822                	sd	s0,16(sp)
    80000dc4:	e426                	sd	s1,8(sp)
    80000dc6:	1000                	addi	s0,sp,32
  push_off();
    80000dc8:	509040ef          	jal	80005ad0 <push_off>
    80000dcc:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80000dce:	2781                	sext.w	a5,a5
    80000dd0:	079e                	slli	a5,a5,0x7
    80000dd2:	00009717          	auipc	a4,0x9
    80000dd6:	51e70713          	addi	a4,a4,1310 # 8000a2f0 <pid_lock>
    80000dda:	97ba                	add	a5,a5,a4
    80000ddc:	7b9c                	ld	a5,48(a5)
    80000dde:	84be                	mv	s1,a5
  pop_off();
    80000de0:	56b040ef          	jal	80005b4a <pop_off>
  return p;
}
    80000de4:	8526                	mv	a0,s1
    80000de6:	60e2                	ld	ra,24(sp)
    80000de8:	6442                	ld	s0,16(sp)
    80000dea:	64a2                	ld	s1,8(sp)
    80000dec:	6105                	addi	sp,sp,32
    80000dee:	8082                	ret

0000000080000df0 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80000df0:	7179                	addi	sp,sp,-48
    80000df2:	f406                	sd	ra,40(sp)
    80000df4:	f022                	sd	s0,32(sp)
    80000df6:	ec26                	sd	s1,24(sp)
    80000df8:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80000dfa:	fc5ff0ef          	jal	80000dbe <myproc>
    80000dfe:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80000e00:	593040ef          	jal	80005b92 <release>

  if (__atomic_load_n(&first, __ATOMIC_ACQUIRE)) {
    80000e04:	00009797          	auipc	a5,0x9
    80000e08:	46c78793          	addi	a5,a5,1132 # 8000a270 <first.1>
    80000e0c:	439c                	lw	a5,0(a5)
    80000e0e:	0230000f          	fence	r,rw
    80000e12:	2781                	sext.w	a5,a5
    80000e14:	c3a1                	beqz	a5,80000e54 <forkret+0x64>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80000e16:	4505                	li	a0,1
    80000e18:	40f010ef          	jal	80002a26 <fsinit>

    // ensure other cores see first=0.
    __atomic_store_n(&first, 0, __ATOMIC_RELEASE);
    80000e1c:	00009797          	auipc	a5,0x9
    80000e20:	45478793          	addi	a5,a5,1108 # 8000a270 <first.1>
    80000e24:	0310000f          	fence	rw,w
    80000e28:	0007a023          	sw	zero,0(a5)

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80000e2c:	00006797          	auipc	a5,0x6
    80000e30:	2f478793          	addi	a5,a5,756 # 80007120 <etext+0x120>
    80000e34:	fcf43823          	sd	a5,-48(s0)
    80000e38:	fc043c23          	sd	zero,-40(s0)
    80000e3c:	fd040593          	addi	a1,s0,-48
    80000e40:	853e                	mv	a0,a5
    80000e42:	667020ef          	jal	80003ca8 <kexec>
    80000e46:	6cbc                	ld	a5,88(s1)
    80000e48:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80000e4a:	6cbc                	ld	a5,88(s1)
    80000e4c:	7bb8                	ld	a4,112(a5)
    80000e4e:	57fd                	li	a5,-1
    80000e50:	02f70d63          	beq	a4,a5,80000e8a <forkret+0x9a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80000e54:	2f7000ef          	jal	8000194a <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80000e58:	68a8                	ld	a0,80(s1)
    80000e5a:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80000e5c:	04000737          	lui	a4,0x4000
    80000e60:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80000e62:	0732                	slli	a4,a4,0xc
    80000e64:	00005797          	auipc	a5,0x5
    80000e68:	23878793          	addi	a5,a5,568 # 8000609c <userret>
    80000e6c:	00005697          	auipc	a3,0x5
    80000e70:	19468693          	addi	a3,a3,404 # 80006000 <_trampoline>
    80000e74:	8f95                	sub	a5,a5,a3
    80000e76:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80000e78:	577d                	li	a4,-1
    80000e7a:	177e                	slli	a4,a4,0x3f
    80000e7c:	8d59                	or	a0,a0,a4
    80000e7e:	9782                	jalr	a5
}
    80000e80:	70a2                	ld	ra,40(sp)
    80000e82:	7402                	ld	s0,32(sp)
    80000e84:	64e2                	ld	s1,24(sp)
    80000e86:	6145                	addi	sp,sp,48
    80000e88:	8082                	ret
      panic("exec");
    80000e8a:	00006517          	auipc	a0,0x6
    80000e8e:	29e50513          	addi	a0,a0,670 # 80007128 <etext+0x128>
    80000e92:	207040ef          	jal	80005898 <panic>

0000000080000e96 <allocpid>:
{
    80000e96:	1101                	addi	sp,sp,-32
    80000e98:	ec06                	sd	ra,24(sp)
    80000e9a:	e822                	sd	s0,16(sp)
    80000e9c:	e426                	sd	s1,8(sp)
    80000e9e:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80000ea0:	00009517          	auipc	a0,0x9
    80000ea4:	45050513          	addi	a0,a0,1104 # 8000a2f0 <pid_lock>
    80000ea8:	463040ef          	jal	80005b0a <acquire>
  pid = nextpid;
    80000eac:	00009797          	auipc	a5,0x9
    80000eb0:	3c878793          	addi	a5,a5,968 # 8000a274 <nextpid>
    80000eb4:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80000eb6:	0014871b          	addiw	a4,s1,1
    80000eba:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80000ebc:	00009517          	auipc	a0,0x9
    80000ec0:	43450513          	addi	a0,a0,1076 # 8000a2f0 <pid_lock>
    80000ec4:	4cf040ef          	jal	80005b92 <release>
}
    80000ec8:	8526                	mv	a0,s1
    80000eca:	60e2                	ld	ra,24(sp)
    80000ecc:	6442                	ld	s0,16(sp)
    80000ece:	64a2                	ld	s1,8(sp)
    80000ed0:	6105                	addi	sp,sp,32
    80000ed2:	8082                	ret

0000000080000ed4 <proc_pagetable>:
{
    80000ed4:	1101                	addi	sp,sp,-32
    80000ed6:	ec06                	sd	ra,24(sp)
    80000ed8:	e822                	sd	s0,16(sp)
    80000eda:	e426                	sd	s1,8(sp)
    80000edc:	e04a                	sd	s2,0(sp)
    80000ede:	1000                	addi	s0,sp,32
    80000ee0:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80000ee2:	f8eff0ef          	jal	80000670 <uvmcreate>
    80000ee6:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80000ee8:	cd05                	beqz	a0,80000f20 <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80000eea:	4729                	li	a4,10
    80000eec:	00005697          	auipc	a3,0x5
    80000ef0:	11468693          	addi	a3,a3,276 # 80006000 <_trampoline>
    80000ef4:	6605                	lui	a2,0x1
    80000ef6:	040005b7          	lui	a1,0x4000
    80000efa:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000efc:	05b2                	slli	a1,a1,0xc
    80000efe:	dcaff0ef          	jal	800004c8 <mappages>
    80000f02:	02054663          	bltz	a0,80000f2e <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80000f06:	4719                	li	a4,6
    80000f08:	05893683          	ld	a3,88(s2)
    80000f0c:	6605                	lui	a2,0x1
    80000f0e:	020005b7          	lui	a1,0x2000
    80000f12:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000f14:	05b6                	slli	a1,a1,0xd
    80000f16:	8526                	mv	a0,s1
    80000f18:	db0ff0ef          	jal	800004c8 <mappages>
    80000f1c:	00054f63          	bltz	a0,80000f3a <proc_pagetable+0x66>
}
    80000f20:	8526                	mv	a0,s1
    80000f22:	60e2                	ld	ra,24(sp)
    80000f24:	6442                	ld	s0,16(sp)
    80000f26:	64a2                	ld	s1,8(sp)
    80000f28:	6902                	ld	s2,0(sp)
    80000f2a:	6105                	addi	sp,sp,32
    80000f2c:	8082                	ret
    uvmfree(pagetable, 0);
    80000f2e:	4581                	li	a1,0
    80000f30:	8526                	mv	a0,s1
    80000f32:	939ff0ef          	jal	8000086a <uvmfree>
    return 0;
    80000f36:	4481                	li	s1,0
    80000f38:	b7e5                	j	80000f20 <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80000f3a:	4681                	li	a3,0
    80000f3c:	4605                	li	a2,1
    80000f3e:	040005b7          	lui	a1,0x4000
    80000f42:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f44:	05b2                	slli	a1,a1,0xc
    80000f46:	8526                	mv	a0,s1
    80000f48:	f4eff0ef          	jal	80000696 <uvmunmap>
    uvmfree(pagetable, 0);
    80000f4c:	4581                	li	a1,0
    80000f4e:	8526                	mv	a0,s1
    80000f50:	91bff0ef          	jal	8000086a <uvmfree>
    return 0;
    80000f54:	4481                	li	s1,0
    80000f56:	b7e9                	j	80000f20 <proc_pagetable+0x4c>

0000000080000f58 <proc_freepagetable>:
{
    80000f58:	1101                	addi	sp,sp,-32
    80000f5a:	ec06                	sd	ra,24(sp)
    80000f5c:	e822                	sd	s0,16(sp)
    80000f5e:	e426                	sd	s1,8(sp)
    80000f60:	e04a                	sd	s2,0(sp)
    80000f62:	1000                	addi	s0,sp,32
    80000f64:	84aa                	mv	s1,a0
    80000f66:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80000f68:	4681                	li	a3,0
    80000f6a:	4605                	li	a2,1
    80000f6c:	040005b7          	lui	a1,0x4000
    80000f70:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f72:	05b2                	slli	a1,a1,0xc
    80000f74:	f22ff0ef          	jal	80000696 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80000f78:	4681                	li	a3,0
    80000f7a:	4605                	li	a2,1
    80000f7c:	020005b7          	lui	a1,0x2000
    80000f80:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000f82:	05b6                	slli	a1,a1,0xd
    80000f84:	8526                	mv	a0,s1
    80000f86:	f10ff0ef          	jal	80000696 <uvmunmap>
  uvmfree(pagetable, sz);
    80000f8a:	85ca                	mv	a1,s2
    80000f8c:	8526                	mv	a0,s1
    80000f8e:	8ddff0ef          	jal	8000086a <uvmfree>
}
    80000f92:	60e2                	ld	ra,24(sp)
    80000f94:	6442                	ld	s0,16(sp)
    80000f96:	64a2                	ld	s1,8(sp)
    80000f98:	6902                	ld	s2,0(sp)
    80000f9a:	6105                	addi	sp,sp,32
    80000f9c:	8082                	ret

0000000080000f9e <freeproc>:
{
    80000f9e:	1101                	addi	sp,sp,-32
    80000fa0:	ec06                	sd	ra,24(sp)
    80000fa2:	e822                	sd	s0,16(sp)
    80000fa4:	e426                	sd	s1,8(sp)
    80000fa6:	1000                	addi	s0,sp,32
    80000fa8:	84aa                	mv	s1,a0
  if (p->trapframe)
    80000faa:	6d28                	ld	a0,88(a0)
    80000fac:	c119                	beqz	a0,80000fb2 <freeproc+0x14>
    kfree((void *)p->trapframe);
    80000fae:	86eff0ef          	jal	8000001c <kfree>
  p->trapframe = 0;
    80000fb2:	0404bc23          	sd	zero,88(s1)
  if (p->pagetable)
    80000fb6:	68a8                	ld	a0,80(s1)
    80000fb8:	c501                	beqz	a0,80000fc0 <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80000fba:	64ac                	ld	a1,72(s1)
    80000fbc:	f9dff0ef          	jal	80000f58 <proc_freepagetable>
  p->pagetable = 0;
    80000fc0:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80000fc4:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80000fc8:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80000fcc:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80000fd0:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80000fd4:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80000fd8:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80000fdc:	0004ac23          	sw	zero,24(s1)
}
    80000fe0:	60e2                	ld	ra,24(sp)
    80000fe2:	6442                	ld	s0,16(sp)
    80000fe4:	64a2                	ld	s1,8(sp)
    80000fe6:	6105                	addi	sp,sp,32
    80000fe8:	8082                	ret

0000000080000fea <allocproc>:
{
    80000fea:	1101                	addi	sp,sp,-32
    80000fec:	ec06                	sd	ra,24(sp)
    80000fee:	e822                	sd	s0,16(sp)
    80000ff0:	e426                	sd	s1,8(sp)
    80000ff2:	e04a                	sd	s2,0(sp)
    80000ff4:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80000ff6:	00009497          	auipc	s1,0x9
    80000ffa:	72a48493          	addi	s1,s1,1834 # 8000a720 <proc>
    80000ffe:	0000f917          	auipc	s2,0xf
    80001002:	12290913          	addi	s2,s2,290 # 80010120 <tickslock>
    acquire(&p->lock);
    80001006:	8526                	mv	a0,s1
    80001008:	303040ef          	jal	80005b0a <acquire>
    if (p->state == UNUSED) {
    8000100c:	4c9c                	lw	a5,24(s1)
    8000100e:	cb91                	beqz	a5,80001022 <allocproc+0x38>
      release(&p->lock);
    80001010:	8526                	mv	a0,s1
    80001012:	381040ef          	jal	80005b92 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001016:	16848493          	addi	s1,s1,360
    8000101a:	ff2496e3          	bne	s1,s2,80001006 <allocproc+0x1c>
  return 0;
    8000101e:	4481                	li	s1,0
    80001020:	a089                	j	80001062 <allocproc+0x78>
  p->pid = allocpid();
    80001022:	e75ff0ef          	jal	80000e96 <allocpid>
    80001026:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001028:	4785                	li	a5,1
    8000102a:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    8000102c:	8d8ff0ef          	jal	80000104 <kalloc>
    80001030:	892a                	mv	s2,a0
    80001032:	eca8                	sd	a0,88(s1)
    80001034:	cd15                	beqz	a0,80001070 <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001036:	8526                	mv	a0,s1
    80001038:	e9dff0ef          	jal	80000ed4 <proc_pagetable>
    8000103c:	892a                	mv	s2,a0
    8000103e:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    80001040:	c121                	beqz	a0,80001080 <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    80001042:	07000613          	li	a2,112
    80001046:	4581                	li	a1,0
    80001048:	06048513          	addi	a0,s1,96
    8000104c:	912ff0ef          	jal	8000015e <memset>
  p->context.ra = (uint64)forkret;
    80001050:	00000797          	auipc	a5,0x0
    80001054:	da078793          	addi	a5,a5,-608 # 80000df0 <forkret>
    80001058:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    8000105a:	60bc                	ld	a5,64(s1)
    8000105c:	6705                	lui	a4,0x1
    8000105e:	97ba                	add	a5,a5,a4
    80001060:	f4bc                	sd	a5,104(s1)
}
    80001062:	8526                	mv	a0,s1
    80001064:	60e2                	ld	ra,24(sp)
    80001066:	6442                	ld	s0,16(sp)
    80001068:	64a2                	ld	s1,8(sp)
    8000106a:	6902                	ld	s2,0(sp)
    8000106c:	6105                	addi	sp,sp,32
    8000106e:	8082                	ret
    freeproc(p);
    80001070:	8526                	mv	a0,s1
    80001072:	f2dff0ef          	jal	80000f9e <freeproc>
    release(&p->lock);
    80001076:	8526                	mv	a0,s1
    80001078:	31b040ef          	jal	80005b92 <release>
    return 0;
    8000107c:	84ca                	mv	s1,s2
    8000107e:	b7d5                	j	80001062 <allocproc+0x78>
    freeproc(p);
    80001080:	8526                	mv	a0,s1
    80001082:	f1dff0ef          	jal	80000f9e <freeproc>
    release(&p->lock);
    80001086:	8526                	mv	a0,s1
    80001088:	30b040ef          	jal	80005b92 <release>
    return 0;
    8000108c:	84ca                	mv	s1,s2
    8000108e:	bfd1                	j	80001062 <allocproc+0x78>

0000000080001090 <userinit>:
{
    80001090:	1101                	addi	sp,sp,-32
    80001092:	ec06                	sd	ra,24(sp)
    80001094:	e822                	sd	s0,16(sp)
    80001096:	e426                	sd	s1,8(sp)
    80001098:	1000                	addi	s0,sp,32
  p = allocproc();
    8000109a:	f51ff0ef          	jal	80000fea <allocproc>
    8000109e:	84aa                	mv	s1,a0
  initproc = p;
    800010a0:	00009797          	auipc	a5,0x9
    800010a4:	20a7b823          	sd	a0,528(a5) # 8000a2b0 <initproc>
  p->cwd = namei("/");
    800010a8:	00006517          	auipc	a0,0x6
    800010ac:	08850513          	addi	a0,a0,136 # 80007130 <etext+0x130>
    800010b0:	6c7010ef          	jal	80002f76 <namei>
    800010b4:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    800010b8:	478d                	li	a5,3
    800010ba:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    800010bc:	8526                	mv	a0,s1
    800010be:	2d5040ef          	jal	80005b92 <release>
}
    800010c2:	60e2                	ld	ra,24(sp)
    800010c4:	6442                	ld	s0,16(sp)
    800010c6:	64a2                	ld	s1,8(sp)
    800010c8:	6105                	addi	sp,sp,32
    800010ca:	8082                	ret

00000000800010cc <growproc>:
{
    800010cc:	1101                	addi	sp,sp,-32
    800010ce:	ec06                	sd	ra,24(sp)
    800010d0:	e822                	sd	s0,16(sp)
    800010d2:	e426                	sd	s1,8(sp)
    800010d4:	e04a                	sd	s2,0(sp)
    800010d6:	1000                	addi	s0,sp,32
    800010d8:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800010da:	ce5ff0ef          	jal	80000dbe <myproc>
    800010de:	892a                	mv	s2,a0
  sz = p->sz;
    800010e0:	652c                	ld	a1,72(a0)
  if (n > 0) {
    800010e2:	02905963          	blez	s1,80001114 <growproc+0x48>
    if (sz + n > TRAPFRAME) {
    800010e6:	00b48633          	add	a2,s1,a1
    800010ea:	020007b7          	lui	a5,0x2000
    800010ee:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    800010f0:	07b6                	slli	a5,a5,0xd
    800010f2:	02c7ea63          	bltu	a5,a2,80001126 <growproc+0x5a>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    800010f6:	4691                	li	a3,4
    800010f8:	6928                	ld	a0,80(a0)
    800010fa:	e6aff0ef          	jal	80000764 <uvmalloc>
    800010fe:	85aa                	mv	a1,a0
    80001100:	c50d                	beqz	a0,8000112a <growproc+0x5e>
  p->sz = sz;
    80001102:	04b93423          	sd	a1,72(s2)
  return 0;
    80001106:	4501                	li	a0,0
}
    80001108:	60e2                	ld	ra,24(sp)
    8000110a:	6442                	ld	s0,16(sp)
    8000110c:	64a2                	ld	s1,8(sp)
    8000110e:	6902                	ld	s2,0(sp)
    80001110:	6105                	addi	sp,sp,32
    80001112:	8082                	ret
  } else if (n < 0) {
    80001114:	fe04d7e3          	bgez	s1,80001102 <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001118:	00b48633          	add	a2,s1,a1
    8000111c:	6928                	ld	a0,80(a0)
    8000111e:	e02ff0ef          	jal	80000720 <uvmdealloc>
    80001122:	85aa                	mv	a1,a0
    80001124:	bff9                	j	80001102 <growproc+0x36>
      return -1;
    80001126:	557d                	li	a0,-1
    80001128:	b7c5                	j	80001108 <growproc+0x3c>
      return -1;
    8000112a:	557d                	li	a0,-1
    8000112c:	bff1                	j	80001108 <growproc+0x3c>

000000008000112e <kfork>:
{
    8000112e:	7139                	addi	sp,sp,-64
    80001130:	fc06                	sd	ra,56(sp)
    80001132:	f822                	sd	s0,48(sp)
    80001134:	f426                	sd	s1,40(sp)
    80001136:	e456                	sd	s5,8(sp)
    80001138:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    8000113a:	c85ff0ef          	jal	80000dbe <myproc>
    8000113e:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001140:	eabff0ef          	jal	80000fea <allocproc>
    80001144:	0e050a63          	beqz	a0,80001238 <kfork+0x10a>
    80001148:	e852                	sd	s4,16(sp)
    8000114a:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    8000114c:	048ab603          	ld	a2,72(s5)
    80001150:	692c                	ld	a1,80(a0)
    80001152:	050ab503          	ld	a0,80(s5)
    80001156:	f46ff0ef          	jal	8000089c <uvmcopy>
    8000115a:	04054863          	bltz	a0,800011aa <kfork+0x7c>
    8000115e:	f04a                	sd	s2,32(sp)
    80001160:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001162:	048ab783          	ld	a5,72(s5)
    80001166:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    8000116a:	058ab683          	ld	a3,88(s5)
    8000116e:	87b6                	mv	a5,a3
    80001170:	058a3703          	ld	a4,88(s4)
    80001174:	12068693          	addi	a3,a3,288
    80001178:	6388                	ld	a0,0(a5)
    8000117a:	678c                	ld	a1,8(a5)
    8000117c:	6b90                	ld	a2,16(a5)
    8000117e:	e308                	sd	a0,0(a4)
    80001180:	e70c                	sd	a1,8(a4)
    80001182:	eb10                	sd	a2,16(a4)
    80001184:	6f90                	ld	a2,24(a5)
    80001186:	ef10                	sd	a2,24(a4)
    80001188:	02078793          	addi	a5,a5,32
    8000118c:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001190:	fed794e3          	bne	a5,a3,80001178 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001194:	058a3783          	ld	a5,88(s4)
    80001198:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    8000119c:	0d0a8493          	addi	s1,s5,208
    800011a0:	0d0a0913          	addi	s2,s4,208
    800011a4:	150a8993          	addi	s3,s5,336
    800011a8:	a831                	j	800011c4 <kfork+0x96>
    freeproc(np);
    800011aa:	8552                	mv	a0,s4
    800011ac:	df3ff0ef          	jal	80000f9e <freeproc>
    release(&np->lock);
    800011b0:	8552                	mv	a0,s4
    800011b2:	1e1040ef          	jal	80005b92 <release>
    return -1;
    800011b6:	54fd                	li	s1,-1
    800011b8:	6a42                	ld	s4,16(sp)
    800011ba:	a885                	j	8000122a <kfork+0xfc>
  for (i = 0; i < NOFILE; i++)
    800011bc:	04a1                	addi	s1,s1,8
    800011be:	0921                	addi	s2,s2,8
    800011c0:	01348963          	beq	s1,s3,800011d2 <kfork+0xa4>
    if (p->ofile[i])
    800011c4:	6088                	ld	a0,0(s1)
    800011c6:	d97d                	beqz	a0,800011bc <kfork+0x8e>
      np->ofile[i] = filedup(p->ofile[i]);
    800011c8:	400020ef          	jal	800035c8 <filedup>
    800011cc:	00a93023          	sd	a0,0(s2)
    800011d0:	b7f5                	j	800011bc <kfork+0x8e>
  np->cwd = idup(p->cwd);
    800011d2:	150ab503          	ld	a0,336(s5)
    800011d6:	4de010ef          	jal	800026b4 <idup>
    800011da:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    800011de:	4641                	li	a2,16
    800011e0:	158a8593          	addi	a1,s5,344
    800011e4:	158a0513          	addi	a0,s4,344
    800011e8:	8caff0ef          	jal	800002b2 <safestrcpy>
  pid = np->pid;
    800011ec:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    800011f0:	8552                	mv	a0,s4
    800011f2:	1a1040ef          	jal	80005b92 <release>
  acquire(&wait_lock);
    800011f6:	00009517          	auipc	a0,0x9
    800011fa:	11250513          	addi	a0,a0,274 # 8000a308 <wait_lock>
    800011fe:	10d040ef          	jal	80005b0a <acquire>
  np->parent = p;
    80001202:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    80001206:	00009517          	auipc	a0,0x9
    8000120a:	10250513          	addi	a0,a0,258 # 8000a308 <wait_lock>
    8000120e:	185040ef          	jal	80005b92 <release>
  acquire(&np->lock);
    80001212:	8552                	mv	a0,s4
    80001214:	0f7040ef          	jal	80005b0a <acquire>
  np->state = RUNNABLE;
    80001218:	478d                	li	a5,3
    8000121a:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    8000121e:	8552                	mv	a0,s4
    80001220:	173040ef          	jal	80005b92 <release>
  return pid;
    80001224:	7902                	ld	s2,32(sp)
    80001226:	69e2                	ld	s3,24(sp)
    80001228:	6a42                	ld	s4,16(sp)
}
    8000122a:	8526                	mv	a0,s1
    8000122c:	70e2                	ld	ra,56(sp)
    8000122e:	7442                	ld	s0,48(sp)
    80001230:	74a2                	ld	s1,40(sp)
    80001232:	6aa2                	ld	s5,8(sp)
    80001234:	6121                	addi	sp,sp,64
    80001236:	8082                	ret
    return -1;
    80001238:	54fd                	li	s1,-1
    8000123a:	bfc5                	j	8000122a <kfork+0xfc>

000000008000123c <scheduler>:
{
    8000123c:	711d                	addi	sp,sp,-96
    8000123e:	ec86                	sd	ra,88(sp)
    80001240:	e8a2                	sd	s0,80(sp)
    80001242:	e4a6                	sd	s1,72(sp)
    80001244:	e0ca                	sd	s2,64(sp)
    80001246:	fc4e                	sd	s3,56(sp)
    80001248:	f852                	sd	s4,48(sp)
    8000124a:	f456                	sd	s5,40(sp)
    8000124c:	f05a                	sd	s6,32(sp)
    8000124e:	ec5e                	sd	s7,24(sp)
    80001250:	e862                	sd	s8,16(sp)
    80001252:	e466                	sd	s9,8(sp)
    80001254:	1080                	addi	s0,sp,96
    80001256:	8792                	mv	a5,tp
  int id = r_tp();
    80001258:	2781                	sext.w	a5,a5
  c->proc = 0;
    8000125a:	00779a93          	slli	s5,a5,0x7
    8000125e:	00009717          	auipc	a4,0x9
    80001262:	09270713          	addi	a4,a4,146 # 8000a2f0 <pid_lock>
    80001266:	9756                	add	a4,a4,s5
    80001268:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    8000126c:	00009717          	auipc	a4,0x9
    80001270:	0bc70713          	addi	a4,a4,188 # 8000a328 <cpus+0x8>
    80001274:	9aba                	add	s5,s5,a4
        p->state = RUNNING;
    80001276:	4c11                	li	s8,4
        c->proc = p;
    80001278:	00009b17          	auipc	s6,0x9
    8000127c:	078b0b13          	addi	s6,s6,120 # 8000a2f0 <pid_lock>
    80001280:	079e                	slli	a5,a5,0x7
    80001282:	00fb0a33          	add	s4,s6,a5
        found = 1;
    80001286:	4b85                	li	s7,1
    80001288:	a0a9                	j	800012d2 <scheduler+0x96>
      release(&p->lock);
    8000128a:	8526                	mv	a0,s1
    8000128c:	107040ef          	jal	80005b92 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    80001290:	16848493          	addi	s1,s1,360
    80001294:	03248b63          	beq	s1,s2,800012ca <scheduler+0x8e>
      acquire(&p->lock);
    80001298:	8526                	mv	a0,s1
    8000129a:	071040ef          	jal	80005b0a <acquire>
      if (p->state == RUNNABLE) {
    8000129e:	4c9c                	lw	a5,24(s1)
    800012a0:	ff3795e3          	bne	a5,s3,8000128a <scheduler+0x4e>
        p->state = RUNNING;
    800012a4:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    800012a8:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    800012ac:	06048593          	addi	a1,s1,96
    800012b0:	8556                	mv	a0,s5
    800012b2:	5ee000ef          	jal	800018a0 <swtch>
    800012b6:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    800012b8:	2781                	sext.w	a5,a5
    800012ba:	079e                	slli	a5,a5,0x7
    800012bc:	97da                	add	a5,a5,s6
    800012be:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    800012c2:	020a3823          	sd	zero,48(s4)
        found = 1;
    800012c6:	8cde                	mv	s9,s7
    800012c8:	b7c9                	j	8000128a <scheduler+0x4e>
    if (found == 0) {
    800012ca:	000c9463          	bnez	s9,800012d2 <scheduler+0x96>
      asm volatile("wfi");
    800012ce:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    800012d2:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    800012d6:	10017073          	csrci	sstatus,2
    int found = 0;
    800012da:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    800012dc:	00009497          	auipc	s1,0x9
    800012e0:	44448493          	addi	s1,s1,1092 # 8000a720 <proc>
      if (p->state == RUNNABLE) {
    800012e4:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    800012e6:	0000f917          	auipc	s2,0xf
    800012ea:	e3a90913          	addi	s2,s2,-454 # 80010120 <tickslock>
    800012ee:	b76d                	j	80001298 <scheduler+0x5c>

00000000800012f0 <sched>:
{
    800012f0:	7179                	addi	sp,sp,-48
    800012f2:	f406                	sd	ra,40(sp)
    800012f4:	f022                	sd	s0,32(sp)
    800012f6:	ec26                	sd	s1,24(sp)
    800012f8:	e84a                	sd	s2,16(sp)
    800012fa:	e44e                	sd	s3,8(sp)
    800012fc:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800012fe:	ac1ff0ef          	jal	80000dbe <myproc>
    80001302:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    80001304:	7a0040ef          	jal	80005aa4 <holding>
    80001308:	c935                	beqz	a0,8000137c <sched+0x8c>
  asm volatile("mv %0, tp" : "=r"(x));
    8000130a:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    8000130c:	2781                	sext.w	a5,a5
    8000130e:	079e                	slli	a5,a5,0x7
    80001310:	00009717          	auipc	a4,0x9
    80001314:	fe070713          	addi	a4,a4,-32 # 8000a2f0 <pid_lock>
    80001318:	97ba                	add	a5,a5,a4
    8000131a:	0a87a703          	lw	a4,168(a5)
    8000131e:	4785                	li	a5,1
    80001320:	06f71463          	bne	a4,a5,80001388 <sched+0x98>
  if (p->state == RUNNING)
    80001324:	4c98                	lw	a4,24(s1)
    80001326:	4791                	li	a5,4
    80001328:	06f70663          	beq	a4,a5,80001394 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000132c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001330:	8b89                	andi	a5,a5,2
  if (intr_get())
    80001332:	e7bd                	bnez	a5,800013a0 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r"(x));
    80001334:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001336:	00009917          	auipc	s2,0x9
    8000133a:	fba90913          	addi	s2,s2,-70 # 8000a2f0 <pid_lock>
    8000133e:	2781                	sext.w	a5,a5
    80001340:	079e                	slli	a5,a5,0x7
    80001342:	97ca                	add	a5,a5,s2
    80001344:	0ac7a983          	lw	s3,172(a5)
    80001348:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    8000134a:	2781                	sext.w	a5,a5
    8000134c:	079e                	slli	a5,a5,0x7
    8000134e:	07a1                	addi	a5,a5,8
    80001350:	00009597          	auipc	a1,0x9
    80001354:	fd058593          	addi	a1,a1,-48 # 8000a320 <cpus>
    80001358:	95be                	add	a1,a1,a5
    8000135a:	06048513          	addi	a0,s1,96
    8000135e:	542000ef          	jal	800018a0 <swtch>
    80001362:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001364:	2781                	sext.w	a5,a5
    80001366:	079e                	slli	a5,a5,0x7
    80001368:	993e                	add	s2,s2,a5
    8000136a:	0b392623          	sw	s3,172(s2)
}
    8000136e:	70a2                	ld	ra,40(sp)
    80001370:	7402                	ld	s0,32(sp)
    80001372:	64e2                	ld	s1,24(sp)
    80001374:	6942                	ld	s2,16(sp)
    80001376:	69a2                	ld	s3,8(sp)
    80001378:	6145                	addi	sp,sp,48
    8000137a:	8082                	ret
    panic("sched p->lock");
    8000137c:	00006517          	auipc	a0,0x6
    80001380:	dbc50513          	addi	a0,a0,-580 # 80007138 <etext+0x138>
    80001384:	514040ef          	jal	80005898 <panic>
    panic("sched locks");
    80001388:	00006517          	auipc	a0,0x6
    8000138c:	dc050513          	addi	a0,a0,-576 # 80007148 <etext+0x148>
    80001390:	508040ef          	jal	80005898 <panic>
    panic("sched RUNNING");
    80001394:	00006517          	auipc	a0,0x6
    80001398:	dc450513          	addi	a0,a0,-572 # 80007158 <etext+0x158>
    8000139c:	4fc040ef          	jal	80005898 <panic>
    panic("sched interruptible");
    800013a0:	00006517          	auipc	a0,0x6
    800013a4:	dc850513          	addi	a0,a0,-568 # 80007168 <etext+0x168>
    800013a8:	4f0040ef          	jal	80005898 <panic>

00000000800013ac <yield>:
{
    800013ac:	1101                	addi	sp,sp,-32
    800013ae:	ec06                	sd	ra,24(sp)
    800013b0:	e822                	sd	s0,16(sp)
    800013b2:	e426                	sd	s1,8(sp)
    800013b4:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800013b6:	a09ff0ef          	jal	80000dbe <myproc>
    800013ba:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800013bc:	74e040ef          	jal	80005b0a <acquire>
  p->state = RUNNABLE;
    800013c0:	478d                	li	a5,3
    800013c2:	cc9c                	sw	a5,24(s1)
  sched();
    800013c4:	f2dff0ef          	jal	800012f0 <sched>
  release(&p->lock);
    800013c8:	8526                	mv	a0,s1
    800013ca:	7c8040ef          	jal	80005b92 <release>
}
    800013ce:	60e2                	ld	ra,24(sp)
    800013d0:	6442                	ld	s0,16(sp)
    800013d2:	64a2                	ld	s1,8(sp)
    800013d4:	6105                	addi	sp,sp,32
    800013d6:	8082                	ret

00000000800013d8 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    800013d8:	1101                	addi	sp,sp,-32
    800013da:	ec06                	sd	ra,24(sp)
    800013dc:	e822                	sd	s0,16(sp)
    800013de:	e426                	sd	s1,8(sp)
    800013e0:	e04a                	sd	s2,0(sp)
    800013e2:	1000                	addi	s0,sp,32
    800013e4:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800013e6:	9d9ff0ef          	jal	80000dbe <myproc>
    800013ea:	892a                	mv	s2,a0

  acquire(&p->lock);
    800013ec:	71e040ef          	jal	80005b0a <acquire>
  if (chan == 0)
    800013f0:	cc81                	beqz	s1,80001408 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    800013f2:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    800013f6:	854a                	mv	a0,s2
    800013f8:	79a040ef          	jal	80005b92 <release>
}
    800013fc:	60e2                	ld	ra,24(sp)
    800013fe:	6442                	ld	s0,16(sp)
    80001400:	64a2                	ld	s1,8(sp)
    80001402:	6902                	ld	s2,0(sp)
    80001404:	6105                	addi	sp,sp,32
    80001406:	8082                	ret
    panic("sleep_prepare: zero chan");
    80001408:	00006517          	auipc	a0,0x6
    8000140c:	d7850513          	addi	a0,a0,-648 # 80007180 <etext+0x180>
    80001410:	488040ef          	jal	80005898 <panic>

0000000080001414 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    80001414:	1101                	addi	sp,sp,-32
    80001416:	ec06                	sd	ra,24(sp)
    80001418:	e822                	sd	s0,16(sp)
    8000141a:	e426                	sd	s1,8(sp)
    8000141c:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    8000141e:	9a1ff0ef          	jal	80000dbe <myproc>
    80001422:	84aa                	mv	s1,a0

  acquire(&p->lock);
    80001424:	6e6040ef          	jal	80005b0a <acquire>
  if (p->chan != 0) {
    80001428:	709c                	ld	a5,32(s1)
    8000142a:	c789                	beqz	a5,80001434 <sleep+0x20>
    p->state = SLEEPING;
    8000142c:	4789                	li	a5,2
    8000142e:	cc9c                	sw	a5,24(s1)
    sched();
    80001430:	ec1ff0ef          	jal	800012f0 <sched>
  }
  release(&p->lock);
    80001434:	8526                	mv	a0,s1
    80001436:	75c040ef          	jal	80005b92 <release>
}
    8000143a:	60e2                	ld	ra,24(sp)
    8000143c:	6442                	ld	s0,16(sp)
    8000143e:	64a2                	ld	s1,8(sp)
    80001440:	6105                	addi	sp,sp,32
    80001442:	8082                	ret

0000000080001444 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80001444:	7139                	addi	sp,sp,-64
    80001446:	fc06                	sd	ra,56(sp)
    80001448:	f822                	sd	s0,48(sp)
    8000144a:	f426                	sd	s1,40(sp)
    8000144c:	f04a                	sd	s2,32(sp)
    8000144e:	ec4e                	sd	s3,24(sp)
    80001450:	e852                	sd	s4,16(sp)
    80001452:	e456                	sd	s5,8(sp)
    80001454:	0080                	addi	s0,sp,64
    80001456:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001458:	00009497          	auipc	s1,0x9
    8000145c:	2c848493          	addi	s1,s1,712 # 8000a720 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    80001460:	4a09                	li	s4,2
        p->state = RUNNABLE;
    80001462:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80001464:	0000f997          	auipc	s3,0xf
    80001468:	cbc98993          	addi	s3,s3,-836 # 80010120 <tickslock>
    8000146c:	a801                	j	8000147c <wakeup+0x38>
      }
    }
    release(&p->lock);
    8000146e:	8526                	mv	a0,s1
    80001470:	722040ef          	jal	80005b92 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001474:	16848493          	addi	s1,s1,360
    80001478:	03348063          	beq	s1,s3,80001498 <wakeup+0x54>
    acquire(&p->lock);
    8000147c:	8526                	mv	a0,s1
    8000147e:	68c040ef          	jal	80005b0a <acquire>
    if (p->chan == chan) {
    80001482:	709c                	ld	a5,32(s1)
    80001484:	ff2795e3          	bne	a5,s2,8000146e <wakeup+0x2a>
      p->chan = 0;
    80001488:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    8000148c:	4c9c                	lw	a5,24(s1)
    8000148e:	ff4790e3          	bne	a5,s4,8000146e <wakeup+0x2a>
        p->state = RUNNABLE;
    80001492:	0154ac23          	sw	s5,24(s1)
    80001496:	bfe1                	j	8000146e <wakeup+0x2a>
  }
}
    80001498:	70e2                	ld	ra,56(sp)
    8000149a:	7442                	ld	s0,48(sp)
    8000149c:	74a2                	ld	s1,40(sp)
    8000149e:	7902                	ld	s2,32(sp)
    800014a0:	69e2                	ld	s3,24(sp)
    800014a2:	6a42                	ld	s4,16(sp)
    800014a4:	6aa2                	ld	s5,8(sp)
    800014a6:	6121                	addi	sp,sp,64
    800014a8:	8082                	ret

00000000800014aa <reparent>:
{
    800014aa:	7179                	addi	sp,sp,-48
    800014ac:	f406                	sd	ra,40(sp)
    800014ae:	f022                	sd	s0,32(sp)
    800014b0:	ec26                	sd	s1,24(sp)
    800014b2:	e84a                	sd	s2,16(sp)
    800014b4:	e44e                	sd	s3,8(sp)
    800014b6:	e052                	sd	s4,0(sp)
    800014b8:	1800                	addi	s0,sp,48
    800014ba:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800014bc:	00009497          	auipc	s1,0x9
    800014c0:	26448493          	addi	s1,s1,612 # 8000a720 <proc>
      pp->parent = initproc;
    800014c4:	00009a17          	auipc	s4,0x9
    800014c8:	deca0a13          	addi	s4,s4,-532 # 8000a2b0 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    800014cc:	0000f997          	auipc	s3,0xf
    800014d0:	c5498993          	addi	s3,s3,-940 # 80010120 <tickslock>
    800014d4:	a029                	j	800014de <reparent+0x34>
    800014d6:	16848493          	addi	s1,s1,360
    800014da:	01348b63          	beq	s1,s3,800014f0 <reparent+0x46>
    if (pp->parent == p) {
    800014de:	7c9c                	ld	a5,56(s1)
    800014e0:	ff279be3          	bne	a5,s2,800014d6 <reparent+0x2c>
      pp->parent = initproc;
    800014e4:	000a3503          	ld	a0,0(s4)
    800014e8:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800014ea:	f5bff0ef          	jal	80001444 <wakeup>
    800014ee:	b7e5                	j	800014d6 <reparent+0x2c>
}
    800014f0:	70a2                	ld	ra,40(sp)
    800014f2:	7402                	ld	s0,32(sp)
    800014f4:	64e2                	ld	s1,24(sp)
    800014f6:	6942                	ld	s2,16(sp)
    800014f8:	69a2                	ld	s3,8(sp)
    800014fa:	6a02                	ld	s4,0(sp)
    800014fc:	6145                	addi	sp,sp,48
    800014fe:	8082                	ret

0000000080001500 <kexit>:
{
    80001500:	7179                	addi	sp,sp,-48
    80001502:	f406                	sd	ra,40(sp)
    80001504:	f022                	sd	s0,32(sp)
    80001506:	ec26                	sd	s1,24(sp)
    80001508:	e84a                	sd	s2,16(sp)
    8000150a:	e44e                	sd	s3,8(sp)
    8000150c:	e052                	sd	s4,0(sp)
    8000150e:	1800                	addi	s0,sp,48
    80001510:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80001512:	8adff0ef          	jal	80000dbe <myproc>
    80001516:	89aa                	mv	s3,a0
  if (p == initproc)
    80001518:	00009797          	auipc	a5,0x9
    8000151c:	d987b783          	ld	a5,-616(a5) # 8000a2b0 <initproc>
    80001520:	0d050493          	addi	s1,a0,208
    80001524:	15050913          	addi	s2,a0,336
    80001528:	00a79b63          	bne	a5,a0,8000153e <kexit+0x3e>
    panic("init exiting");
    8000152c:	00006517          	auipc	a0,0x6
    80001530:	c7450513          	addi	a0,a0,-908 # 800071a0 <etext+0x1a0>
    80001534:	364040ef          	jal	80005898 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    80001538:	04a1                	addi	s1,s1,8
    8000153a:	01248963          	beq	s1,s2,8000154c <kexit+0x4c>
    if (p->ofile[fd]) {
    8000153e:	6088                	ld	a0,0(s1)
    80001540:	dd65                	beqz	a0,80001538 <kexit+0x38>
      fileclose(f);
    80001542:	0cc020ef          	jal	8000360e <fileclose>
      p->ofile[fd] = 0;
    80001546:	0004b023          	sd	zero,0(s1)
    8000154a:	b7fd                	j	80001538 <kexit+0x38>
  begin_op();
    8000154c:	409010ef          	jal	80003154 <begin_op>
  iput(p->cwd);
    80001550:	1509b503          	ld	a0,336(s3)
    80001554:	318010ef          	jal	8000286c <iput>
  end_op();
    80001558:	489010ef          	jal	800031e0 <end_op>
  p->cwd = 0;
    8000155c:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80001560:	00009517          	auipc	a0,0x9
    80001564:	da850513          	addi	a0,a0,-600 # 8000a308 <wait_lock>
    80001568:	5a2040ef          	jal	80005b0a <acquire>
  reparent(p);
    8000156c:	854e                	mv	a0,s3
    8000156e:	f3dff0ef          	jal	800014aa <reparent>
  wakeup(p->parent);
    80001572:	0389b503          	ld	a0,56(s3)
    80001576:	ecfff0ef          	jal	80001444 <wakeup>
  acquire(&p->lock);
    8000157a:	854e                	mv	a0,s3
    8000157c:	58e040ef          	jal	80005b0a <acquire>
  p->xstate = status;
    80001580:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80001584:	4795                	li	a5,5
    80001586:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    8000158a:	00009517          	auipc	a0,0x9
    8000158e:	d7e50513          	addi	a0,a0,-642 # 8000a308 <wait_lock>
    80001592:	600040ef          	jal	80005b92 <release>
  sched();
    80001596:	d5bff0ef          	jal	800012f0 <sched>
  panic("zombie exit");
    8000159a:	00006517          	auipc	a0,0x6
    8000159e:	c1650513          	addi	a0,a0,-1002 # 800071b0 <etext+0x1b0>
    800015a2:	2f6040ef          	jal	80005898 <panic>

00000000800015a6 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    800015a6:	7179                	addi	sp,sp,-48
    800015a8:	f406                	sd	ra,40(sp)
    800015aa:	f022                	sd	s0,32(sp)
    800015ac:	ec26                	sd	s1,24(sp)
    800015ae:	e84a                	sd	s2,16(sp)
    800015b0:	e44e                	sd	s3,8(sp)
    800015b2:	1800                	addi	s0,sp,48
    800015b4:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    800015b6:	00009497          	auipc	s1,0x9
    800015ba:	16a48493          	addi	s1,s1,362 # 8000a720 <proc>
    800015be:	0000f997          	auipc	s3,0xf
    800015c2:	b6298993          	addi	s3,s3,-1182 # 80010120 <tickslock>
    acquire(&p->lock);
    800015c6:	8526                	mv	a0,s1
    800015c8:	542040ef          	jal	80005b0a <acquire>
    if (p->pid == pid) {
    800015cc:	589c                	lw	a5,48(s1)
    800015ce:	01278b63          	beq	a5,s2,800015e4 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800015d2:	8526                	mv	a0,s1
    800015d4:	5be040ef          	jal	80005b92 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    800015d8:	16848493          	addi	s1,s1,360
    800015dc:	ff3495e3          	bne	s1,s3,800015c6 <kkill+0x20>
  }
  return -1;
    800015e0:	557d                	li	a0,-1
    800015e2:	a819                	j	800015f8 <kkill+0x52>
      p->killed = 1;
    800015e4:	4785                	li	a5,1
    800015e6:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    800015e8:	4c98                	lw	a4,24(s1)
    800015ea:	4789                	li	a5,2
    800015ec:	00f70d63          	beq	a4,a5,80001606 <kkill+0x60>
      release(&p->lock);
    800015f0:	8526                	mv	a0,s1
    800015f2:	5a0040ef          	jal	80005b92 <release>
      return 0;
    800015f6:	4501                	li	a0,0
}
    800015f8:	70a2                	ld	ra,40(sp)
    800015fa:	7402                	ld	s0,32(sp)
    800015fc:	64e2                	ld	s1,24(sp)
    800015fe:	6942                	ld	s2,16(sp)
    80001600:	69a2                	ld	s3,8(sp)
    80001602:	6145                	addi	sp,sp,48
    80001604:	8082                	ret
        p->state = RUNNABLE;
    80001606:	478d                	li	a5,3
    80001608:	cc9c                	sw	a5,24(s1)
    8000160a:	b7dd                	j	800015f0 <kkill+0x4a>

000000008000160c <setkilled>:

void
setkilled(struct proc *p)
{
    8000160c:	1101                	addi	sp,sp,-32
    8000160e:	ec06                	sd	ra,24(sp)
    80001610:	e822                	sd	s0,16(sp)
    80001612:	e426                	sd	s1,8(sp)
    80001614:	1000                	addi	s0,sp,32
    80001616:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001618:	4f2040ef          	jal	80005b0a <acquire>
  p->killed = 1;
    8000161c:	4785                	li	a5,1
    8000161e:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80001620:	8526                	mv	a0,s1
    80001622:	570040ef          	jal	80005b92 <release>
}
    80001626:	60e2                	ld	ra,24(sp)
    80001628:	6442                	ld	s0,16(sp)
    8000162a:	64a2                	ld	s1,8(sp)
    8000162c:	6105                	addi	sp,sp,32
    8000162e:	8082                	ret

0000000080001630 <killed>:

int
killed(struct proc *p)
{
    80001630:	1101                	addi	sp,sp,-32
    80001632:	ec06                	sd	ra,24(sp)
    80001634:	e822                	sd	s0,16(sp)
    80001636:	e426                	sd	s1,8(sp)
    80001638:	e04a                	sd	s2,0(sp)
    8000163a:	1000                	addi	s0,sp,32
    8000163c:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    8000163e:	4cc040ef          	jal	80005b0a <acquire>
  k = p->killed;
    80001642:	549c                	lw	a5,40(s1)
    80001644:	893e                	mv	s2,a5
  release(&p->lock);
    80001646:	8526                	mv	a0,s1
    80001648:	54a040ef          	jal	80005b92 <release>
  return k;
}
    8000164c:	854a                	mv	a0,s2
    8000164e:	60e2                	ld	ra,24(sp)
    80001650:	6442                	ld	s0,16(sp)
    80001652:	64a2                	ld	s1,8(sp)
    80001654:	6902                	ld	s2,0(sp)
    80001656:	6105                	addi	sp,sp,32
    80001658:	8082                	ret

000000008000165a <kwait>:
{
    8000165a:	715d                	addi	sp,sp,-80
    8000165c:	e486                	sd	ra,72(sp)
    8000165e:	e0a2                	sd	s0,64(sp)
    80001660:	fc26                	sd	s1,56(sp)
    80001662:	f84a                	sd	s2,48(sp)
    80001664:	f44e                	sd	s3,40(sp)
    80001666:	f052                	sd	s4,32(sp)
    80001668:	ec56                	sd	s5,24(sp)
    8000166a:	e85a                	sd	s6,16(sp)
    8000166c:	e45e                	sd	s7,8(sp)
    8000166e:	0880                	addi	s0,sp,80
    80001670:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80001672:	f4cff0ef          	jal	80000dbe <myproc>
    80001676:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80001678:	00009517          	auipc	a0,0x9
    8000167c:	c9050513          	addi	a0,a0,-880 # 8000a308 <wait_lock>
    80001680:	48a040ef          	jal	80005b0a <acquire>
        if (pp->state == ZOMBIE) {
    80001684:	4a15                	li	s4,5
        havekids = 1;
    80001686:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001688:	0000f997          	auipc	s3,0xf
    8000168c:	a9898993          	addi	s3,s3,-1384 # 80010120 <tickslock>
    release(&wait_lock);
    80001690:	00009b17          	auipc	s6,0x9
    80001694:	c78b0b13          	addi	s6,s6,-904 # 8000a308 <wait_lock>
    80001698:	a845                	j	80001748 <kwait+0xee>
          pid = pp->pid;
    8000169a:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    8000169e:	000b8e63          	beqz	s7,800016ba <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    800016a2:	4711                	li	a4,4
    800016a4:	02c48693          	addi	a3,s1,44
    800016a8:	865e                	mv	a2,s7
    800016aa:	04893583          	ld	a1,72(s2)
    800016ae:	05093503          	ld	a0,80(s2)
    800016b2:	b46ff0ef          	jal	800009f8 <copyout>
          if (addr != 0 &&
    800016b6:	02054c63          	bltz	a0,800016ee <kwait+0x94>
          pp->parent = 0;
    800016ba:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    800016be:	8526                	mv	a0,s1
    800016c0:	8dfff0ef          	jal	80000f9e <freeproc>
          release(&pp->lock);
    800016c4:	8526                	mv	a0,s1
    800016c6:	4cc040ef          	jal	80005b92 <release>
          release(&wait_lock);
    800016ca:	00009517          	auipc	a0,0x9
    800016ce:	c3e50513          	addi	a0,a0,-962 # 8000a308 <wait_lock>
    800016d2:	4c0040ef          	jal	80005b92 <release>
}
    800016d6:	854e                	mv	a0,s3
    800016d8:	60a6                	ld	ra,72(sp)
    800016da:	6406                	ld	s0,64(sp)
    800016dc:	74e2                	ld	s1,56(sp)
    800016de:	7942                	ld	s2,48(sp)
    800016e0:	79a2                	ld	s3,40(sp)
    800016e2:	7a02                	ld	s4,32(sp)
    800016e4:	6ae2                	ld	s5,24(sp)
    800016e6:	6b42                	ld	s6,16(sp)
    800016e8:	6ba2                	ld	s7,8(sp)
    800016ea:	6161                	addi	sp,sp,80
    800016ec:	8082                	ret
            release(&pp->lock);
    800016ee:	8526                	mv	a0,s1
    800016f0:	4a2040ef          	jal	80005b92 <release>
            release(&wait_lock);
    800016f4:	00009517          	auipc	a0,0x9
    800016f8:	c1450513          	addi	a0,a0,-1004 # 8000a308 <wait_lock>
    800016fc:	496040ef          	jal	80005b92 <release>
            return -1;
    80001700:	59fd                	li	s3,-1
    80001702:	bfd1                	j	800016d6 <kwait+0x7c>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001704:	16848493          	addi	s1,s1,360
    80001708:	03348063          	beq	s1,s3,80001728 <kwait+0xce>
      if (pp->parent == p) {
    8000170c:	7c9c                	ld	a5,56(s1)
    8000170e:	ff279be3          	bne	a5,s2,80001704 <kwait+0xaa>
        acquire(&pp->lock);
    80001712:	8526                	mv	a0,s1
    80001714:	3f6040ef          	jal	80005b0a <acquire>
        if (pp->state == ZOMBIE) {
    80001718:	4c9c                	lw	a5,24(s1)
    8000171a:	f94780e3          	beq	a5,s4,8000169a <kwait+0x40>
        release(&pp->lock);
    8000171e:	8526                	mv	a0,s1
    80001720:	472040ef          	jal	80005b92 <release>
        havekids = 1;
    80001724:	8756                	mv	a4,s5
    80001726:	bff9                	j	80001704 <kwait+0xaa>
    if (!havekids || killed(p)) {
    80001728:	c715                	beqz	a4,80001754 <kwait+0xfa>
    8000172a:	854a                	mv	a0,s2
    8000172c:	f05ff0ef          	jal	80001630 <killed>
    80001730:	e115                	bnez	a0,80001754 <kwait+0xfa>
    sleep_prepare(p); //DOC: wait-sleep
    80001732:	854a                	mv	a0,s2
    80001734:	ca5ff0ef          	jal	800013d8 <sleep_prepare>
    release(&wait_lock);
    80001738:	855a                	mv	a0,s6
    8000173a:	458040ef          	jal	80005b92 <release>
    sleep();
    8000173e:	cd7ff0ef          	jal	80001414 <sleep>
    acquire(&wait_lock);
    80001742:	855a                	mv	a0,s6
    80001744:	3c6040ef          	jal	80005b0a <acquire>
    havekids = 0;
    80001748:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    8000174a:	00009497          	auipc	s1,0x9
    8000174e:	fd648493          	addi	s1,s1,-42 # 8000a720 <proc>
    80001752:	bf6d                	j	8000170c <kwait+0xb2>
      release(&wait_lock);
    80001754:	00009517          	auipc	a0,0x9
    80001758:	bb450513          	addi	a0,a0,-1100 # 8000a308 <wait_lock>
    8000175c:	436040ef          	jal	80005b92 <release>
      return -1;
    80001760:	59fd                	li	s3,-1
    80001762:	bf95                	j	800016d6 <kwait+0x7c>

0000000080001764 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80001764:	7179                	addi	sp,sp,-48
    80001766:	f406                	sd	ra,40(sp)
    80001768:	f022                	sd	s0,32(sp)
    8000176a:	ec26                	sd	s1,24(sp)
    8000176c:	e84a                	sd	s2,16(sp)
    8000176e:	e44e                	sd	s3,8(sp)
    80001770:	e052                	sd	s4,0(sp)
    80001772:	1800                	addi	s0,sp,48
    80001774:	84aa                	mv	s1,a0
    80001776:	8a2e                	mv	s4,a1
    80001778:	89b2                	mv	s3,a2
    8000177a:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000177c:	e42ff0ef          	jal	80000dbe <myproc>
  if (user_dst) {
    80001780:	c085                	beqz	s1,800017a0 <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    80001782:	874a                	mv	a4,s2
    80001784:	86ce                	mv	a3,s3
    80001786:	8652                	mv	a2,s4
    80001788:	652c                	ld	a1,72(a0)
    8000178a:	6928                	ld	a0,80(a0)
    8000178c:	a6cff0ef          	jal	800009f8 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80001790:	70a2                	ld	ra,40(sp)
    80001792:	7402                	ld	s0,32(sp)
    80001794:	64e2                	ld	s1,24(sp)
    80001796:	6942                	ld	s2,16(sp)
    80001798:	69a2                	ld	s3,8(sp)
    8000179a:	6a02                	ld	s4,0(sp)
    8000179c:	6145                	addi	sp,sp,48
    8000179e:	8082                	ret
    memmove((char *)dst, src, len);
    800017a0:	0009061b          	sext.w	a2,s2
    800017a4:	85ce                	mv	a1,s3
    800017a6:	8552                	mv	a0,s4
    800017a8:	a17fe0ef          	jal	800001be <memmove>
    return 0;
    800017ac:	8526                	mv	a0,s1
    800017ae:	b7cd                	j	80001790 <either_copyout+0x2c>

00000000800017b0 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800017b0:	7179                	addi	sp,sp,-48
    800017b2:	f406                	sd	ra,40(sp)
    800017b4:	f022                	sd	s0,32(sp)
    800017b6:	ec26                	sd	s1,24(sp)
    800017b8:	e84a                	sd	s2,16(sp)
    800017ba:	e44e                	sd	s3,8(sp)
    800017bc:	e052                	sd	s4,0(sp)
    800017be:	1800                	addi	s0,sp,48
    800017c0:	8a2a                	mv	s4,a0
    800017c2:	84ae                	mv	s1,a1
    800017c4:	89b2                	mv	s3,a2
    800017c6:	8936                	mv	s2,a3
  struct proc *p = myproc();
    800017c8:	df6ff0ef          	jal	80000dbe <myproc>
  if (user_src) {
    800017cc:	c085                	beqz	s1,800017ec <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    800017ce:	874a                	mv	a4,s2
    800017d0:	86ce                	mv	a3,s3
    800017d2:	8652                	mv	a2,s4
    800017d4:	652c                	ld	a1,72(a0)
    800017d6:	6928                	ld	a0,80(a0)
    800017d8:	ae6ff0ef          	jal	80000abe <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    800017dc:	70a2                	ld	ra,40(sp)
    800017de:	7402                	ld	s0,32(sp)
    800017e0:	64e2                	ld	s1,24(sp)
    800017e2:	6942                	ld	s2,16(sp)
    800017e4:	69a2                	ld	s3,8(sp)
    800017e6:	6a02                	ld	s4,0(sp)
    800017e8:	6145                	addi	sp,sp,48
    800017ea:	8082                	ret
    memmove(dst, (char *)src, len);
    800017ec:	0009061b          	sext.w	a2,s2
    800017f0:	85ce                	mv	a1,s3
    800017f2:	8552                	mv	a0,s4
    800017f4:	9cbfe0ef          	jal	800001be <memmove>
    return 0;
    800017f8:	8526                	mv	a0,s1
    800017fa:	b7cd                	j	800017dc <either_copyin+0x2c>

00000000800017fc <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800017fc:	715d                	addi	sp,sp,-80
    800017fe:	e486                	sd	ra,72(sp)
    80001800:	e0a2                	sd	s0,64(sp)
    80001802:	fc26                	sd	s1,56(sp)
    80001804:	f84a                	sd	s2,48(sp)
    80001806:	f44e                	sd	s3,40(sp)
    80001808:	f052                	sd	s4,32(sp)
    8000180a:	ec56                	sd	s5,24(sp)
    8000180c:	e85a                	sd	s6,16(sp)
    8000180e:	e45e                	sd	s7,8(sp)
    80001810:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    80001812:	00006517          	auipc	a0,0x6
    80001816:	80650513          	addi	a0,a0,-2042 # 80007018 <etext+0x18>
    8000181a:	555030ef          	jal	8000556e <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000181e:	00009497          	auipc	s1,0x9
    80001822:	05a48493          	addi	s1,s1,90 # 8000a878 <proc+0x158>
    80001826:	0000f917          	auipc	s2,0xf
    8000182a:	a5290913          	addi	s2,s2,-1454 # 80010278 <bcache+0x140>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000182e:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80001830:	00006997          	auipc	s3,0x6
    80001834:	99098993          	addi	s3,s3,-1648 # 800071c0 <etext+0x1c0>
    printk("%d %s %s", p->pid, state, p->name);
    80001838:	00006a97          	auipc	s5,0x6
    8000183c:	990a8a93          	addi	s5,s5,-1648 # 800071c8 <etext+0x1c8>
    printk("\n");
    80001840:	00005a17          	auipc	s4,0x5
    80001844:	7d8a0a13          	addi	s4,s4,2008 # 80007018 <etext+0x18>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001848:	00006b97          	auipc	s7,0x6
    8000184c:	ee8b8b93          	addi	s7,s7,-280 # 80007730 <states.0>
    80001850:	a829                	j	8000186a <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    80001852:	ed86a583          	lw	a1,-296(a3)
    80001856:	8556                	mv	a0,s5
    80001858:	517030ef          	jal	8000556e <printk>
    printk("\n");
    8000185c:	8552                	mv	a0,s4
    8000185e:	511030ef          	jal	8000556e <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001862:	16848493          	addi	s1,s1,360
    80001866:	03248263          	beq	s1,s2,8000188a <procdump+0x8e>
    if (p->state == UNUSED)
    8000186a:	86a6                	mv	a3,s1
    8000186c:	ec04a783          	lw	a5,-320(s1)
    80001870:	dbed                	beqz	a5,80001862 <procdump+0x66>
      state = "???";
    80001872:	864e                	mv	a2,s3
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001874:	fcfb6fe3          	bltu	s6,a5,80001852 <procdump+0x56>
    80001878:	02079713          	slli	a4,a5,0x20
    8000187c:	01d75793          	srli	a5,a4,0x1d
    80001880:	97de                	add	a5,a5,s7
    80001882:	6390                	ld	a2,0(a5)
    80001884:	f679                	bnez	a2,80001852 <procdump+0x56>
      state = "???";
    80001886:	864e                	mv	a2,s3
    80001888:	b7e9                	j	80001852 <procdump+0x56>
  }
}
    8000188a:	60a6                	ld	ra,72(sp)
    8000188c:	6406                	ld	s0,64(sp)
    8000188e:	74e2                	ld	s1,56(sp)
    80001890:	7942                	ld	s2,48(sp)
    80001892:	79a2                	ld	s3,40(sp)
    80001894:	7a02                	ld	s4,32(sp)
    80001896:	6ae2                	ld	s5,24(sp)
    80001898:	6b42                	ld	s6,16(sp)
    8000189a:	6ba2                	ld	s7,8(sp)
    8000189c:	6161                	addi	sp,sp,80
    8000189e:	8082                	ret

00000000800018a0 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800018a0:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800018a4:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800018a8:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800018aa:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800018ac:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800018b0:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800018b4:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800018b8:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800018bc:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800018c0:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800018c4:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800018c8:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800018cc:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800018d0:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800018d4:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800018d8:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800018dc:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800018de:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800018e0:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800018e4:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800018e8:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800018ec:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800018f0:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800018f4:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800018f8:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800018fc:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80001900:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80001904:	0685bd83          	ld	s11,104(a1)
        
        ret
    80001908:	8082                	ret

000000008000190a <trapinit>:

extern int devintr();

void
trapinit(void)
{
    8000190a:	1141                	addi	sp,sp,-16
    8000190c:	e406                	sd	ra,8(sp)
    8000190e:	e022                	sd	s0,0(sp)
    80001910:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80001912:	00006597          	auipc	a1,0x6
    80001916:	8f658593          	addi	a1,a1,-1802 # 80007208 <etext+0x208>
    8000191a:	0000f517          	auipc	a0,0xf
    8000191e:	80650513          	addi	a0,a0,-2042 # 80010120 <tickslock>
    80001922:	168040ef          	jal	80005a8a <initlock>
}
    80001926:	60a2                	ld	ra,8(sp)
    80001928:	6402                	ld	s0,0(sp)
    8000192a:	0141                	addi	sp,sp,16
    8000192c:	8082                	ret

000000008000192e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    8000192e:	1141                	addi	sp,sp,-16
    80001930:	e406                	sd	ra,8(sp)
    80001932:	e022                	sd	s0,0(sp)
    80001934:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    80001936:	00003797          	auipc	a5,0x3
    8000193a:	13a78793          	addi	a5,a5,314 # 80004a70 <kernelvec>
    8000193e:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80001942:	60a2                	ld	ra,8(sp)
    80001944:	6402                	ld	s0,0(sp)
    80001946:	0141                	addi	sp,sp,16
    80001948:	8082                	ret

000000008000194a <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    8000194a:	1141                	addi	sp,sp,-16
    8000194c:	e406                	sd	ra,8(sp)
    8000194e:	e022                	sd	s0,0(sp)
    80001950:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80001952:	c6cff0ef          	jal	80000dbe <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001956:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000195a:	04000737          	lui	a4,0x4000
    8000195e:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001960:	0732                	slli	a4,a4,0xc
    80001962:	00004797          	auipc	a5,0x4
    80001966:	69e78793          	addi	a5,a5,1694 # 80006000 <_trampoline>
    8000196a:	00004697          	auipc	a3,0x4
    8000196e:	69668693          	addi	a3,a3,1686 # 80006000 <_trampoline>
    80001972:	8f95                	sub	a5,a5,a3
    80001974:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    80001976:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000197a:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    8000197c:	18002773          	csrr	a4,satp
    80001980:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80001982:	6d38                	ld	a4,88(a0)
    80001984:	613c                	ld	a5,64(a0)
    80001986:	6685                	lui	a3,0x1
    80001988:	97b6                	add	a5,a5,a3
    8000198a:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000198c:	6d3c                	ld	a5,88(a0)
    8000198e:	00000717          	auipc	a4,0x0
    80001992:	0fc70713          	addi	a4,a4,252 # 80001a8a <usertrap>
    80001996:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    80001998:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    8000199a:	8712                	mv	a4,tp
    8000199c:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    8000199e:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    800019a2:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    800019a6:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    800019aa:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    800019ae:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    800019b0:	6f9c                	ld	a5,24(a5)
    800019b2:	14179073          	csrw	sepc,a5
}
    800019b6:	60a2                	ld	ra,8(sp)
    800019b8:	6402                	ld	s0,0(sp)
    800019ba:	0141                	addi	sp,sp,16
    800019bc:	8082                	ret

00000000800019be <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    800019be:	1141                	addi	sp,sp,-16
    800019c0:	e406                	sd	ra,8(sp)
    800019c2:	e022                	sd	s0,0(sp)
    800019c4:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    800019c6:	bc4ff0ef          	jal	80000d8a <cpuid>
    800019ca:	cd11                	beqz	a0,800019e6 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    800019cc:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    800019d0:	000f4737          	lui	a4,0xf4
    800019d4:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800019d8:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800019da:	14d79073          	csrw	stimecmp,a5
}
    800019de:	60a2                	ld	ra,8(sp)
    800019e0:	6402                	ld	s0,0(sp)
    800019e2:	0141                	addi	sp,sp,16
    800019e4:	8082                	ret
    acquire(&tickslock);
    800019e6:	0000e517          	auipc	a0,0xe
    800019ea:	73a50513          	addi	a0,a0,1850 # 80010120 <tickslock>
    800019ee:	11c040ef          	jal	80005b0a <acquire>
    ticks++;
    800019f2:	00009717          	auipc	a4,0x9
    800019f6:	8c670713          	addi	a4,a4,-1850 # 8000a2b8 <ticks>
    800019fa:	431c                	lw	a5,0(a4)
    800019fc:	2785                	addiw	a5,a5,1
    800019fe:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    80001a00:	853a                	mv	a0,a4
    80001a02:	a43ff0ef          	jal	80001444 <wakeup>
    release(&tickslock);
    80001a06:	0000e517          	auipc	a0,0xe
    80001a0a:	71a50513          	addi	a0,a0,1818 # 80010120 <tickslock>
    80001a0e:	184040ef          	jal	80005b92 <release>
    80001a12:	bf6d                	j	800019cc <clockintr+0xe>

0000000080001a14 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80001a14:	1101                	addi	sp,sp,-32
    80001a16:	ec06                	sd	ra,24(sp)
    80001a18:	e822                	sd	s0,16(sp)
    80001a1a:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    80001a1c:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    80001a20:	57fd                	li	a5,-1
    80001a22:	17fe                	slli	a5,a5,0x3f
    80001a24:	07a5                	addi	a5,a5,9
    80001a26:	00f70c63          	beq	a4,a5,80001a3e <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    80001a2a:	57fd                	li	a5,-1
    80001a2c:	17fe                	slli	a5,a5,0x3f
    80001a2e:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80001a30:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    80001a32:	04f70863          	beq	a4,a5,80001a82 <devintr+0x6e>
  }
}
    80001a36:	60e2                	ld	ra,24(sp)
    80001a38:	6442                	ld	s0,16(sp)
    80001a3a:	6105                	addi	sp,sp,32
    80001a3c:	8082                	ret
    80001a3e:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80001a40:	0dc030ef          	jal	80004b1c <plic_claim>
    80001a44:	872a                	mv	a4,a0
    80001a46:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    80001a48:	47a9                	li	a5,10
    80001a4a:	00f50963          	beq	a0,a5,80001a5c <devintr+0x48>
    } else if (irq == VIRTIO0_IRQ) {
    80001a4e:	4785                	li	a5,1
    80001a50:	00f50963          	beq	a0,a5,80001a62 <devintr+0x4e>
    return 1;
    80001a54:	4505                	li	a0,1
    } else if (irq) {
    80001a56:	eb09                	bnez	a4,80001a68 <devintr+0x54>
    80001a58:	64a2                	ld	s1,8(sp)
    80001a5a:	bff1                	j	80001a36 <devintr+0x22>
      uartintr();
    80001a5c:	7d7030ef          	jal	80005a32 <uartintr>
    if (irq)
    80001a60:	a819                	j	80001a76 <devintr+0x62>
      virtio_disk_intr();
    80001a62:	572030ef          	jal	80004fd4 <virtio_disk_intr>
    if (irq)
    80001a66:	a801                	j	80001a76 <devintr+0x62>
      printk("unexpected interrupt irq=%d\n", irq);
    80001a68:	85ba                	mv	a1,a4
    80001a6a:	00005517          	auipc	a0,0x5
    80001a6e:	7a650513          	addi	a0,a0,1958 # 80007210 <etext+0x210>
    80001a72:	2fd030ef          	jal	8000556e <printk>
      plic_complete(irq);
    80001a76:	8526                	mv	a0,s1
    80001a78:	0c4030ef          	jal	80004b3c <plic_complete>
    return 1;
    80001a7c:	4505                	li	a0,1
    80001a7e:	64a2                	ld	s1,8(sp)
    80001a80:	bf5d                	j	80001a36 <devintr+0x22>
    clockintr();
    80001a82:	f3dff0ef          	jal	800019be <clockintr>
    return 2;
    80001a86:	4509                	li	a0,2
    80001a88:	b77d                	j	80001a36 <devintr+0x22>

0000000080001a8a <usertrap>:
{
    80001a8a:	1101                	addi	sp,sp,-32
    80001a8c:	ec06                	sd	ra,24(sp)
    80001a8e:	e822                	sd	s0,16(sp)
    80001a90:	e426                	sd	s1,8(sp)
    80001a92:	e04a                	sd	s2,0(sp)
    80001a94:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001a96:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80001a9a:	1007f793          	andi	a5,a5,256
    80001a9e:	eba5                	bnez	a5,80001b0e <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80001aa0:	00003797          	auipc	a5,0x3
    80001aa4:	fd078793          	addi	a5,a5,-48 # 80004a70 <kernelvec>
    80001aa8:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80001aac:	b12ff0ef          	jal	80000dbe <myproc>
    80001ab0:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80001ab2:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001ab4:	14102773          	csrr	a4,sepc
    80001ab8:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80001aba:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80001abe:	47a1                	li	a5,8
    80001ac0:	04f70d63          	beq	a4,a5,80001b1a <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    80001ac4:	f51ff0ef          	jal	80001a14 <devintr>
    80001ac8:	892a                	mv	s2,a0
    80001aca:	e54d                	bnez	a0,80001b74 <usertrap+0xea>
    80001acc:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80001ad0:	47bd                	li	a5,15
    80001ad2:	08f70463          	beq	a4,a5,80001b5a <usertrap+0xd0>
    80001ad6:	14202773          	csrr	a4,scause
    80001ada:	47b5                	li	a5,13
    80001adc:	06f70f63          	beq	a4,a5,80001b5a <usertrap+0xd0>
    80001ae0:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80001ae4:	5890                	lw	a2,48(s1)
    80001ae6:	00005517          	auipc	a0,0x5
    80001aea:	76a50513          	addi	a0,a0,1898 # 80007250 <etext+0x250>
    80001aee:	281030ef          	jal	8000556e <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001af2:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80001af6:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80001afa:	00005517          	auipc	a0,0x5
    80001afe:	78650513          	addi	a0,a0,1926 # 80007280 <etext+0x280>
    80001b02:	26d030ef          	jal	8000556e <printk>
    setkilled(p);
    80001b06:	8526                	mv	a0,s1
    80001b08:	b05ff0ef          	jal	8000160c <setkilled>
    80001b0c:	a015                	j	80001b30 <usertrap+0xa6>
    panic("usertrap: not from user mode");
    80001b0e:	00005517          	auipc	a0,0x5
    80001b12:	72250513          	addi	a0,a0,1826 # 80007230 <etext+0x230>
    80001b16:	583030ef          	jal	80005898 <panic>
    if (killed(p))
    80001b1a:	b17ff0ef          	jal	80001630 <killed>
    80001b1e:	e915                	bnez	a0,80001b52 <usertrap+0xc8>
    p->trapframe->epc += 4;
    80001b20:	6cb8                	ld	a4,88(s1)
    80001b22:	6f1c                	ld	a5,24(a4)
    80001b24:	0791                	addi	a5,a5,4
    80001b26:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001b28:	10016073          	csrsi	sstatus,2
    syscall();
    80001b2c:	244000ef          	jal	80001d70 <syscall>
  if (killed(p))
    80001b30:	8526                	mv	a0,s1
    80001b32:	affff0ef          	jal	80001630 <killed>
    80001b36:	e521                	bnez	a0,80001b7e <usertrap+0xf4>
  prepare_return();
    80001b38:	e13ff0ef          	jal	8000194a <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001b3c:	68a8                	ld	a0,80(s1)
    80001b3e:	8131                	srli	a0,a0,0xc
    80001b40:	57fd                	li	a5,-1
    80001b42:	17fe                	slli	a5,a5,0x3f
    80001b44:	8d5d                	or	a0,a0,a5
}
    80001b46:	60e2                	ld	ra,24(sp)
    80001b48:	6442                	ld	s0,16(sp)
    80001b4a:	64a2                	ld	s1,8(sp)
    80001b4c:	6902                	ld	s2,0(sp)
    80001b4e:	6105                	addi	sp,sp,32
    80001b50:	8082                	ret
      kexit(-1);
    80001b52:	557d                	li	a0,-1
    80001b54:	9adff0ef          	jal	80001500 <kexit>
    80001b58:	b7e1                	j	80001b20 <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80001b5a:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80001b5e:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80001b62:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80001b64:	0016b693          	seqz	a3,a3
    80001b68:	64ac                	ld	a1,72(s1)
    80001b6a:	68a8                	ld	a0,80(s1)
    80001b6c:	e11fe0ef          	jal	8000097c <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80001b70:	f161                	bnez	a0,80001b30 <usertrap+0xa6>
    80001b72:	b7bd                	j	80001ae0 <usertrap+0x56>
  if (killed(p))
    80001b74:	8526                	mv	a0,s1
    80001b76:	abbff0ef          	jal	80001630 <killed>
    80001b7a:	c511                	beqz	a0,80001b86 <usertrap+0xfc>
    80001b7c:	a011                	j	80001b80 <usertrap+0xf6>
    80001b7e:	4901                	li	s2,0
    kexit(-1);
    80001b80:	557d                	li	a0,-1
    80001b82:	97fff0ef          	jal	80001500 <kexit>
  if (which_dev == 2)
    80001b86:	4789                	li	a5,2
    80001b88:	faf918e3          	bne	s2,a5,80001b38 <usertrap+0xae>
    yield();
    80001b8c:	821ff0ef          	jal	800013ac <yield>
    80001b90:	b765                	j	80001b38 <usertrap+0xae>

0000000080001b92 <kerneltrap>:
{
    80001b92:	7179                	addi	sp,sp,-48
    80001b94:	f406                	sd	ra,40(sp)
    80001b96:	f022                	sd	s0,32(sp)
    80001b98:	ec26                	sd	s1,24(sp)
    80001b9a:	e84a                	sd	s2,16(sp)
    80001b9c:	e44e                	sd	s3,8(sp)
    80001b9e:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001ba0:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001ba4:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80001ba8:	142027f3          	csrr	a5,scause
    80001bac:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80001bae:	1004f793          	andi	a5,s1,256
    80001bb2:	c795                	beqz	a5,80001bde <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001bb4:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001bb8:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80001bba:	eb85                	bnez	a5,80001bea <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80001bbc:	e59ff0ef          	jal	80001a14 <devintr>
    80001bc0:	c91d                	beqz	a0,80001bf6 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    80001bc2:	4789                	li	a5,2
    80001bc4:	04f50a63          	beq	a0,a5,80001c18 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80001bc8:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80001bcc:	10049073          	csrw	sstatus,s1
}
    80001bd0:	70a2                	ld	ra,40(sp)
    80001bd2:	7402                	ld	s0,32(sp)
    80001bd4:	64e2                	ld	s1,24(sp)
    80001bd6:	6942                	ld	s2,16(sp)
    80001bd8:	69a2                	ld	s3,8(sp)
    80001bda:	6145                	addi	sp,sp,48
    80001bdc:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80001bde:	00005517          	auipc	a0,0x5
    80001be2:	6ca50513          	addi	a0,a0,1738 # 800072a8 <etext+0x2a8>
    80001be6:	4b3030ef          	jal	80005898 <panic>
    panic("kerneltrap: interrupts enabled");
    80001bea:	00005517          	auipc	a0,0x5
    80001bee:	6e650513          	addi	a0,a0,1766 # 800072d0 <etext+0x2d0>
    80001bf2:	4a7030ef          	jal	80005898 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001bf6:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80001bfa:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80001bfe:	85ce                	mv	a1,s3
    80001c00:	00005517          	auipc	a0,0x5
    80001c04:	6f050513          	addi	a0,a0,1776 # 800072f0 <etext+0x2f0>
    80001c08:	167030ef          	jal	8000556e <printk>
    panic("kerneltrap");
    80001c0c:	00005517          	auipc	a0,0x5
    80001c10:	70c50513          	addi	a0,a0,1804 # 80007318 <etext+0x318>
    80001c14:	485030ef          	jal	80005898 <panic>
  if (which_dev == 2 && myproc() != 0)
    80001c18:	9a6ff0ef          	jal	80000dbe <myproc>
    80001c1c:	d555                	beqz	a0,80001bc8 <kerneltrap+0x36>
    yield();
    80001c1e:	f8eff0ef          	jal	800013ac <yield>
    80001c22:	b75d                	j	80001bc8 <kerneltrap+0x36>

0000000080001c24 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80001c24:	1101                	addi	sp,sp,-32
    80001c26:	ec06                	sd	ra,24(sp)
    80001c28:	e822                	sd	s0,16(sp)
    80001c2a:	e426                	sd	s1,8(sp)
    80001c2c:	1000                	addi	s0,sp,32
    80001c2e:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001c30:	98eff0ef          	jal	80000dbe <myproc>
  switch (n) {
    80001c34:	4795                	li	a5,5
    80001c36:	0497e163          	bltu	a5,s1,80001c78 <argraw+0x54>
    80001c3a:	048a                	slli	s1,s1,0x2
    80001c3c:	00006717          	auipc	a4,0x6
    80001c40:	b2470713          	addi	a4,a4,-1244 # 80007760 <states.0+0x30>
    80001c44:	94ba                	add	s1,s1,a4
    80001c46:	409c                	lw	a5,0(s1)
    80001c48:	97ba                	add	a5,a5,a4
    80001c4a:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80001c4c:	6d3c                	ld	a5,88(a0)
    80001c4e:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80001c50:	60e2                	ld	ra,24(sp)
    80001c52:	6442                	ld	s0,16(sp)
    80001c54:	64a2                	ld	s1,8(sp)
    80001c56:	6105                	addi	sp,sp,32
    80001c58:	8082                	ret
    return p->trapframe->a1;
    80001c5a:	6d3c                	ld	a5,88(a0)
    80001c5c:	7fa8                	ld	a0,120(a5)
    80001c5e:	bfcd                	j	80001c50 <argraw+0x2c>
    return p->trapframe->a2;
    80001c60:	6d3c                	ld	a5,88(a0)
    80001c62:	63c8                	ld	a0,128(a5)
    80001c64:	b7f5                	j	80001c50 <argraw+0x2c>
    return p->trapframe->a3;
    80001c66:	6d3c                	ld	a5,88(a0)
    80001c68:	67c8                	ld	a0,136(a5)
    80001c6a:	b7dd                	j	80001c50 <argraw+0x2c>
    return p->trapframe->a4;
    80001c6c:	6d3c                	ld	a5,88(a0)
    80001c6e:	6bc8                	ld	a0,144(a5)
    80001c70:	b7c5                	j	80001c50 <argraw+0x2c>
    return p->trapframe->a5;
    80001c72:	6d3c                	ld	a5,88(a0)
    80001c74:	6fc8                	ld	a0,152(a5)
    80001c76:	bfe9                	j	80001c50 <argraw+0x2c>
  panic("argraw");
    80001c78:	00005517          	auipc	a0,0x5
    80001c7c:	6b050513          	addi	a0,a0,1712 # 80007328 <etext+0x328>
    80001c80:	419030ef          	jal	80005898 <panic>

0000000080001c84 <fetchaddr>:
{
    80001c84:	1101                	addi	sp,sp,-32
    80001c86:	ec06                	sd	ra,24(sp)
    80001c88:	e822                	sd	s0,16(sp)
    80001c8a:	e426                	sd	s1,8(sp)
    80001c8c:	e04a                	sd	s2,0(sp)
    80001c8e:	1000                	addi	s0,sp,32
    80001c90:	84aa                	mv	s1,a0
    80001c92:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001c94:	92aff0ef          	jal	80000dbe <myproc>
  if (addr >= p->sz ||
    80001c98:	652c                	ld	a1,72(a0)
    80001c9a:	02b4f663          	bgeu	s1,a1,80001cc6 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80001c9e:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80001ca2:	02f5e463          	bltu	a1,a5,80001cca <fetchaddr+0x46>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80001ca6:	4721                	li	a4,8
    80001ca8:	86a6                	mv	a3,s1
    80001caa:	864a                	mv	a2,s2
    80001cac:	6928                	ld	a0,80(a0)
    80001cae:	e11fe0ef          	jal	80000abe <copyin>
    80001cb2:	00a03533          	snez	a0,a0
    80001cb6:	40a0053b          	negw	a0,a0
}
    80001cba:	60e2                	ld	ra,24(sp)
    80001cbc:	6442                	ld	s0,16(sp)
    80001cbe:	64a2                	ld	s1,8(sp)
    80001cc0:	6902                	ld	s2,0(sp)
    80001cc2:	6105                	addi	sp,sp,32
    80001cc4:	8082                	ret
    return -1;
    80001cc6:	557d                	li	a0,-1
    80001cc8:	bfcd                	j	80001cba <fetchaddr+0x36>
    80001cca:	557d                	li	a0,-1
    80001ccc:	b7fd                	j	80001cba <fetchaddr+0x36>

0000000080001cce <fetchstr>:
{
    80001cce:	7179                	addi	sp,sp,-48
    80001cd0:	f406                	sd	ra,40(sp)
    80001cd2:	f022                	sd	s0,32(sp)
    80001cd4:	ec26                	sd	s1,24(sp)
    80001cd6:	e84a                	sd	s2,16(sp)
    80001cd8:	e44e                	sd	s3,8(sp)
    80001cda:	1800                	addi	s0,sp,48
    80001cdc:	89aa                	mv	s3,a0
    80001cde:	84ae                	mv	s1,a1
    80001ce0:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80001ce2:	8dcff0ef          	jal	80000dbe <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80001ce6:	874a                	mv	a4,s2
    80001ce8:	86ce                	mv	a3,s3
    80001cea:	8626                	mv	a2,s1
    80001cec:	652c                	ld	a1,72(a0)
    80001cee:	6928                	ld	a0,80(a0)
    80001cf0:	e6bfe0ef          	jal	80000b5a <copyinstr>
    80001cf4:	00054c63          	bltz	a0,80001d0c <fetchstr+0x3e>
  return strlen(buf);
    80001cf8:	8526                	mv	a0,s1
    80001cfa:	deefe0ef          	jal	800002e8 <strlen>
}
    80001cfe:	70a2                	ld	ra,40(sp)
    80001d00:	7402                	ld	s0,32(sp)
    80001d02:	64e2                	ld	s1,24(sp)
    80001d04:	6942                	ld	s2,16(sp)
    80001d06:	69a2                	ld	s3,8(sp)
    80001d08:	6145                	addi	sp,sp,48
    80001d0a:	8082                	ret
    return -1;
    80001d0c:	557d                	li	a0,-1
    80001d0e:	bfc5                	j	80001cfe <fetchstr+0x30>

0000000080001d10 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80001d10:	1101                	addi	sp,sp,-32
    80001d12:	ec06                	sd	ra,24(sp)
    80001d14:	e822                	sd	s0,16(sp)
    80001d16:	e426                	sd	s1,8(sp)
    80001d18:	1000                	addi	s0,sp,32
    80001d1a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001d1c:	f09ff0ef          	jal	80001c24 <argraw>
    80001d20:	c088                	sw	a0,0(s1)
}
    80001d22:	60e2                	ld	ra,24(sp)
    80001d24:	6442                	ld	s0,16(sp)
    80001d26:	64a2                	ld	s1,8(sp)
    80001d28:	6105                	addi	sp,sp,32
    80001d2a:	8082                	ret

0000000080001d2c <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80001d2c:	1101                	addi	sp,sp,-32
    80001d2e:	ec06                	sd	ra,24(sp)
    80001d30:	e822                	sd	s0,16(sp)
    80001d32:	e426                	sd	s1,8(sp)
    80001d34:	1000                	addi	s0,sp,32
    80001d36:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001d38:	eedff0ef          	jal	80001c24 <argraw>
    80001d3c:	e088                	sd	a0,0(s1)
}
    80001d3e:	60e2                	ld	ra,24(sp)
    80001d40:	6442                	ld	s0,16(sp)
    80001d42:	64a2                	ld	s1,8(sp)
    80001d44:	6105                	addi	sp,sp,32
    80001d46:	8082                	ret

0000000080001d48 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80001d48:	1101                	addi	sp,sp,-32
    80001d4a:	ec06                	sd	ra,24(sp)
    80001d4c:	e822                	sd	s0,16(sp)
    80001d4e:	e426                	sd	s1,8(sp)
    80001d50:	e04a                	sd	s2,0(sp)
    80001d52:	1000                	addi	s0,sp,32
    80001d54:	892e                	mv	s2,a1
    80001d56:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80001d58:	ecdff0ef          	jal	80001c24 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80001d5c:	8626                	mv	a2,s1
    80001d5e:	85ca                	mv	a1,s2
    80001d60:	f6fff0ef          	jal	80001cce <fetchstr>
}
    80001d64:	60e2                	ld	ra,24(sp)
    80001d66:	6442                	ld	s0,16(sp)
    80001d68:	64a2                	ld	s1,8(sp)
    80001d6a:	6902                	ld	s2,0(sp)
    80001d6c:	6105                	addi	sp,sp,32
    80001d6e:	8082                	ret

0000000080001d70 <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80001d70:	1101                	addi	sp,sp,-32
    80001d72:	ec06                	sd	ra,24(sp)
    80001d74:	e822                	sd	s0,16(sp)
    80001d76:	e426                	sd	s1,8(sp)
    80001d78:	e04a                	sd	s2,0(sp)
    80001d7a:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80001d7c:	842ff0ef          	jal	80000dbe <myproc>
    80001d80:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80001d82:	05853903          	ld	s2,88(a0)
    80001d86:	0a893783          	ld	a5,168(s2)
    80001d8a:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80001d8e:	37fd                	addiw	a5,a5,-1
    80001d90:	4755                	li	a4,21
    80001d92:	00f76f63          	bltu	a4,a5,80001db0 <syscall+0x40>
    80001d96:	00369713          	slli	a4,a3,0x3
    80001d9a:	00006797          	auipc	a5,0x6
    80001d9e:	9de78793          	addi	a5,a5,-1570 # 80007778 <syscalls>
    80001da2:	97ba                	add	a5,a5,a4
    80001da4:	639c                	ld	a5,0(a5)
    80001da6:	c789                	beqz	a5,80001db0 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80001da8:	9782                	jalr	a5
    80001daa:	06a93823          	sd	a0,112(s2)
    80001dae:	a829                	j	80001dc8 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80001db0:	15848613          	addi	a2,s1,344
    80001db4:	588c                	lw	a1,48(s1)
    80001db6:	00005517          	auipc	a0,0x5
    80001dba:	57a50513          	addi	a0,a0,1402 # 80007330 <etext+0x330>
    80001dbe:	7b0030ef          	jal	8000556e <printk>
    p->trapframe->a0 = -1;
    80001dc2:	6cbc                	ld	a5,88(s1)
    80001dc4:	577d                	li	a4,-1
    80001dc6:	fbb8                	sd	a4,112(a5)
  }
}
    80001dc8:	60e2                	ld	ra,24(sp)
    80001dca:	6442                	ld	s0,16(sp)
    80001dcc:	64a2                	ld	s1,8(sp)
    80001dce:	6902                	ld	s2,0(sp)
    80001dd0:	6105                	addi	sp,sp,32
    80001dd2:	8082                	ret

0000000080001dd4 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80001dd4:	1101                	addi	sp,sp,-32
    80001dd6:	ec06                	sd	ra,24(sp)
    80001dd8:	e822                	sd	s0,16(sp)
    80001dda:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80001ddc:	fec40593          	addi	a1,s0,-20
    80001de0:	4501                	li	a0,0
    80001de2:	f2fff0ef          	jal	80001d10 <argint>
  kexit(n);
    80001de6:	fec42503          	lw	a0,-20(s0)
    80001dea:	f16ff0ef          	jal	80001500 <kexit>
  return 0; // not reached
}
    80001dee:	4501                	li	a0,0
    80001df0:	60e2                	ld	ra,24(sp)
    80001df2:	6442                	ld	s0,16(sp)
    80001df4:	6105                	addi	sp,sp,32
    80001df6:	8082                	ret

0000000080001df8 <sys_getpid>:

uint64
sys_getpid(void)
{
    80001df8:	1141                	addi	sp,sp,-16
    80001dfa:	e406                	sd	ra,8(sp)
    80001dfc:	e022                	sd	s0,0(sp)
    80001dfe:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80001e00:	fbffe0ef          	jal	80000dbe <myproc>
}
    80001e04:	5908                	lw	a0,48(a0)
    80001e06:	60a2                	ld	ra,8(sp)
    80001e08:	6402                	ld	s0,0(sp)
    80001e0a:	0141                	addi	sp,sp,16
    80001e0c:	8082                	ret

0000000080001e0e <sys_fork>:

uint64
sys_fork(void)
{
    80001e0e:	1141                	addi	sp,sp,-16
    80001e10:	e406                	sd	ra,8(sp)
    80001e12:	e022                	sd	s0,0(sp)
    80001e14:	0800                	addi	s0,sp,16
  return kfork();
    80001e16:	b18ff0ef          	jal	8000112e <kfork>
}
    80001e1a:	60a2                	ld	ra,8(sp)
    80001e1c:	6402                	ld	s0,0(sp)
    80001e1e:	0141                	addi	sp,sp,16
    80001e20:	8082                	ret

0000000080001e22 <sys_wait>:

uint64
sys_wait(void)
{
    80001e22:	1101                	addi	sp,sp,-32
    80001e24:	ec06                	sd	ra,24(sp)
    80001e26:	e822                	sd	s0,16(sp)
    80001e28:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80001e2a:	fe840593          	addi	a1,s0,-24
    80001e2e:	4501                	li	a0,0
    80001e30:	efdff0ef          	jal	80001d2c <argaddr>
  return kwait(p);
    80001e34:	fe843503          	ld	a0,-24(s0)
    80001e38:	823ff0ef          	jal	8000165a <kwait>
}
    80001e3c:	60e2                	ld	ra,24(sp)
    80001e3e:	6442                	ld	s0,16(sp)
    80001e40:	6105                	addi	sp,sp,32
    80001e42:	8082                	ret

0000000080001e44 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80001e44:	7179                	addi	sp,sp,-48
    80001e46:	f406                	sd	ra,40(sp)
    80001e48:	f022                	sd	s0,32(sp)
    80001e4a:	ec26                	sd	s1,24(sp)
    80001e4c:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80001e4e:	fd840593          	addi	a1,s0,-40
    80001e52:	4501                	li	a0,0
    80001e54:	ebdff0ef          	jal	80001d10 <argint>
  argint(1, &t);
    80001e58:	fdc40593          	addi	a1,s0,-36
    80001e5c:	4505                	li	a0,1
    80001e5e:	eb3ff0ef          	jal	80001d10 <argint>
  addr = myproc()->sz;
    80001e62:	f5dfe0ef          	jal	80000dbe <myproc>
    80001e66:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80001e68:	fdc42703          	lw	a4,-36(s0)
    80001e6c:	4785                	li	a5,1
    80001e6e:	02f70763          	beq	a4,a5,80001e9c <sys_sbrk+0x58>
    80001e72:	fd842783          	lw	a5,-40(s0)
    80001e76:	0207c363          	bltz	a5,80001e9c <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80001e7a:	97a6                	add	a5,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80001e7c:	02000737          	lui	a4,0x2000
    80001e80:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80001e82:	0736                	slli	a4,a4,0xd
    80001e84:	02f76a63          	bltu	a4,a5,80001eb8 <sys_sbrk+0x74>
    80001e88:	0297e863          	bltu	a5,s1,80001eb8 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80001e8c:	f33fe0ef          	jal	80000dbe <myproc>
    80001e90:	fd842703          	lw	a4,-40(s0)
    80001e94:	653c                	ld	a5,72(a0)
    80001e96:	97ba                	add	a5,a5,a4
    80001e98:	e53c                	sd	a5,72(a0)
    80001e9a:	a039                	j	80001ea8 <sys_sbrk+0x64>
    if (growproc(n) < 0) {
    80001e9c:	fd842503          	lw	a0,-40(s0)
    80001ea0:	a2cff0ef          	jal	800010cc <growproc>
    80001ea4:	00054863          	bltz	a0,80001eb4 <sys_sbrk+0x70>
  }
  return addr;
}
    80001ea8:	8526                	mv	a0,s1
    80001eaa:	70a2                	ld	ra,40(sp)
    80001eac:	7402                	ld	s0,32(sp)
    80001eae:	64e2                	ld	s1,24(sp)
    80001eb0:	6145                	addi	sp,sp,48
    80001eb2:	8082                	ret
      return -1;
    80001eb4:	54fd                	li	s1,-1
    80001eb6:	bfcd                	j	80001ea8 <sys_sbrk+0x64>
      return -1;
    80001eb8:	54fd                	li	s1,-1
    80001eba:	b7fd                	j	80001ea8 <sys_sbrk+0x64>

0000000080001ebc <sys_pause>:

uint64
sys_pause(void)
{
    80001ebc:	7139                	addi	sp,sp,-64
    80001ebe:	fc06                	sd	ra,56(sp)
    80001ec0:	f822                	sd	s0,48(sp)
    80001ec2:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80001ec4:	fcc40593          	addi	a1,s0,-52
    80001ec8:	4501                	li	a0,0
    80001eca:	e47ff0ef          	jal	80001d10 <argint>
  if (n < 0)
    80001ece:	fcc42783          	lw	a5,-52(s0)
    80001ed2:	0807c063          	bltz	a5,80001f52 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80001ed6:	0000e517          	auipc	a0,0xe
    80001eda:	24a50513          	addi	a0,a0,586 # 80010120 <tickslock>
    80001ede:	42d030ef          	jal	80005b0a <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80001ee2:	fcc42783          	lw	a5,-52(s0)
    80001ee6:	cbb9                	beqz	a5,80001f3c <sys_pause+0x80>
    80001ee8:	f426                	sd	s1,40(sp)
    80001eea:	f04a                	sd	s2,32(sp)
    80001eec:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80001eee:	00008997          	auipc	s3,0x8
    80001ef2:	3ca9a983          	lw	s3,970(s3) # 8000a2b8 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80001ef6:	00008917          	auipc	s2,0x8
    80001efa:	3c290913          	addi	s2,s2,962 # 8000a2b8 <ticks>
    release(&tickslock);
    80001efe:	0000e497          	auipc	s1,0xe
    80001f02:	22248493          	addi	s1,s1,546 # 80010120 <tickslock>
    if (killed(myproc())) {
    80001f06:	eb9fe0ef          	jal	80000dbe <myproc>
    80001f0a:	f26ff0ef          	jal	80001630 <killed>
    80001f0e:	e529                	bnez	a0,80001f58 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80001f10:	854a                	mv	a0,s2
    80001f12:	cc6ff0ef          	jal	800013d8 <sleep_prepare>
    release(&tickslock);
    80001f16:	8526                	mv	a0,s1
    80001f18:	47b030ef          	jal	80005b92 <release>
    sleep();
    80001f1c:	cf8ff0ef          	jal	80001414 <sleep>
    acquire(&tickslock);
    80001f20:	8526                	mv	a0,s1
    80001f22:	3e9030ef          	jal	80005b0a <acquire>
  while (ticks - ticks0 < n) {
    80001f26:	00092783          	lw	a5,0(s2)
    80001f2a:	413787bb          	subw	a5,a5,s3
    80001f2e:	fcc42703          	lw	a4,-52(s0)
    80001f32:	fce7eae3          	bltu	a5,a4,80001f06 <sys_pause+0x4a>
    80001f36:	74a2                	ld	s1,40(sp)
    80001f38:	7902                	ld	s2,32(sp)
    80001f3a:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80001f3c:	0000e517          	auipc	a0,0xe
    80001f40:	1e450513          	addi	a0,a0,484 # 80010120 <tickslock>
    80001f44:	44f030ef          	jal	80005b92 <release>
  return 0;
    80001f48:	4501                	li	a0,0
}
    80001f4a:	70e2                	ld	ra,56(sp)
    80001f4c:	7442                	ld	s0,48(sp)
    80001f4e:	6121                	addi	sp,sp,64
    80001f50:	8082                	ret
    n = 0;
    80001f52:	fc042623          	sw	zero,-52(s0)
    80001f56:	b741                	j	80001ed6 <sys_pause+0x1a>
      release(&tickslock);
    80001f58:	0000e517          	auipc	a0,0xe
    80001f5c:	1c850513          	addi	a0,a0,456 # 80010120 <tickslock>
    80001f60:	433030ef          	jal	80005b92 <release>
      return -1;
    80001f64:	557d                	li	a0,-1
    80001f66:	74a2                	ld	s1,40(sp)
    80001f68:	7902                	ld	s2,32(sp)
    80001f6a:	69e2                	ld	s3,24(sp)
    80001f6c:	bff9                	j	80001f4a <sys_pause+0x8e>

0000000080001f6e <sys_kill>:

uint64
sys_kill(void)
{
    80001f6e:	1101                	addi	sp,sp,-32
    80001f70:	ec06                	sd	ra,24(sp)
    80001f72:	e822                	sd	s0,16(sp)
    80001f74:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80001f76:	fec40593          	addi	a1,s0,-20
    80001f7a:	4501                	li	a0,0
    80001f7c:	d95ff0ef          	jal	80001d10 <argint>
  return kkill(pid);
    80001f80:	fec42503          	lw	a0,-20(s0)
    80001f84:	e22ff0ef          	jal	800015a6 <kkill>
}
    80001f88:	60e2                	ld	ra,24(sp)
    80001f8a:	6442                	ld	s0,16(sp)
    80001f8c:	6105                	addi	sp,sp,32
    80001f8e:	8082                	ret

0000000080001f90 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80001f90:	1101                	addi	sp,sp,-32
    80001f92:	ec06                	sd	ra,24(sp)
    80001f94:	e822                	sd	s0,16(sp)
    80001f96:	e426                	sd	s1,8(sp)
    80001f98:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80001f9a:	0000e517          	auipc	a0,0xe
    80001f9e:	18650513          	addi	a0,a0,390 # 80010120 <tickslock>
    80001fa2:	369030ef          	jal	80005b0a <acquire>
  xticks = ticks;
    80001fa6:	00008797          	auipc	a5,0x8
    80001faa:	3127a783          	lw	a5,786(a5) # 8000a2b8 <ticks>
    80001fae:	84be                	mv	s1,a5
  release(&tickslock);
    80001fb0:	0000e517          	auipc	a0,0xe
    80001fb4:	17050513          	addi	a0,a0,368 # 80010120 <tickslock>
    80001fb8:	3db030ef          	jal	80005b92 <release>
  return xticks;
}
    80001fbc:	02049513          	slli	a0,s1,0x20
    80001fc0:	9101                	srli	a0,a0,0x20
    80001fc2:	60e2                	ld	ra,24(sp)
    80001fc4:	6442                	ld	s0,16(sp)
    80001fc6:	64a2                	ld	s1,8(sp)
    80001fc8:	6105                	addi	sp,sp,32
    80001fca:	8082                	ret

0000000080001fcc <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80001fcc:	7179                	addi	sp,sp,-48
    80001fce:	f406                	sd	ra,40(sp)
    80001fd0:	f022                	sd	s0,32(sp)
    80001fd2:	ec26                	sd	s1,24(sp)
    80001fd4:	e84a                	sd	s2,16(sp)
    80001fd6:	e44e                	sd	s3,8(sp)
    80001fd8:	e052                	sd	s4,0(sp)
    80001fda:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80001fdc:	00005597          	auipc	a1,0x5
    80001fe0:	37458593          	addi	a1,a1,884 # 80007350 <etext+0x350>
    80001fe4:	0000e517          	auipc	a0,0xe
    80001fe8:	15450513          	addi	a0,a0,340 # 80010138 <bcache>
    80001fec:	29f030ef          	jal	80005a8a <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80001ff0:	00016797          	auipc	a5,0x16
    80001ff4:	14878793          	addi	a5,a5,328 # 80018138 <bcache+0x8000>
    80001ff8:	00016717          	auipc	a4,0x16
    80001ffc:	3a870713          	addi	a4,a4,936 # 800183a0 <bcache+0x8268>
    80002000:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002004:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002008:	0000e497          	auipc	s1,0xe
    8000200c:	14848493          	addi	s1,s1,328 # 80010150 <bcache+0x18>
    b->next = bcache.head.next;
    80002010:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002012:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002014:	00005a17          	auipc	s4,0x5
    80002018:	344a0a13          	addi	s4,s4,836 # 80007358 <etext+0x358>
    b->next = bcache.head.next;
    8000201c:	2b893783          	ld	a5,696(s2)
    80002020:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002022:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002026:	85d2                	mv	a1,s4
    80002028:	01048513          	addi	a0,s1,16
    8000202c:	40e010ef          	jal	8000343a <initsleeplock>
    bcache.head.next->prev = b;
    80002030:	2b893783          	ld	a5,696(s2)
    80002034:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002036:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    8000203a:	45848493          	addi	s1,s1,1112
    8000203e:	fd349fe3          	bne	s1,s3,8000201c <binit+0x50>
  }
}
    80002042:	70a2                	ld	ra,40(sp)
    80002044:	7402                	ld	s0,32(sp)
    80002046:	64e2                	ld	s1,24(sp)
    80002048:	6942                	ld	s2,16(sp)
    8000204a:	69a2                	ld	s3,8(sp)
    8000204c:	6a02                	ld	s4,0(sp)
    8000204e:	6145                	addi	sp,sp,48
    80002050:	8082                	ret

0000000080002052 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    80002052:	7179                	addi	sp,sp,-48
    80002054:	f406                	sd	ra,40(sp)
    80002056:	f022                	sd	s0,32(sp)
    80002058:	ec26                	sd	s1,24(sp)
    8000205a:	e84a                	sd	s2,16(sp)
    8000205c:	e44e                	sd	s3,8(sp)
    8000205e:	1800                	addi	s0,sp,48
    80002060:	892a                	mv	s2,a0
    80002062:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002064:	0000e517          	auipc	a0,0xe
    80002068:	0d450513          	addi	a0,a0,212 # 80010138 <bcache>
    8000206c:	29f030ef          	jal	80005b0a <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002070:	00016497          	auipc	s1,0x16
    80002074:	3804b483          	ld	s1,896(s1) # 800183f0 <bcache+0x82b8>
    80002078:	00016797          	auipc	a5,0x16
    8000207c:	32878793          	addi	a5,a5,808 # 800183a0 <bcache+0x8268>
    80002080:	02f48b63          	beq	s1,a5,800020b6 <bread+0x64>
    80002084:	873e                	mv	a4,a5
    80002086:	a021                	j	8000208e <bread+0x3c>
    80002088:	68a4                	ld	s1,80(s1)
    8000208a:	02e48663          	beq	s1,a4,800020b6 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    8000208e:	449c                	lw	a5,8(s1)
    80002090:	ff279ce3          	bne	a5,s2,80002088 <bread+0x36>
    80002094:	44dc                	lw	a5,12(s1)
    80002096:	ff3799e3          	bne	a5,s3,80002088 <bread+0x36>
      b->refcnt++;
    8000209a:	40bc                	lw	a5,64(s1)
    8000209c:	2785                	addiw	a5,a5,1
    8000209e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800020a0:	0000e517          	auipc	a0,0xe
    800020a4:	09850513          	addi	a0,a0,152 # 80010138 <bcache>
    800020a8:	2eb030ef          	jal	80005b92 <release>
      acquiresleep(&b->lock);
    800020ac:	01048513          	addi	a0,s1,16
    800020b0:	3c0010ef          	jal	80003470 <acquiresleep>
      return b;
    800020b4:	a889                	j	80002106 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800020b6:	00016497          	auipc	s1,0x16
    800020ba:	3324b483          	ld	s1,818(s1) # 800183e8 <bcache+0x82b0>
    800020be:	00016797          	auipc	a5,0x16
    800020c2:	2e278793          	addi	a5,a5,738 # 800183a0 <bcache+0x8268>
    800020c6:	00f48863          	beq	s1,a5,800020d6 <bread+0x84>
    800020ca:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    800020cc:	40bc                	lw	a5,64(s1)
    800020ce:	cb91                	beqz	a5,800020e2 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    800020d0:	64a4                	ld	s1,72(s1)
    800020d2:	fee49de3          	bne	s1,a4,800020cc <bread+0x7a>
  panic("bget: no buffers");
    800020d6:	00005517          	auipc	a0,0x5
    800020da:	28a50513          	addi	a0,a0,650 # 80007360 <etext+0x360>
    800020de:	7ba030ef          	jal	80005898 <panic>
      b->dev = dev;
    800020e2:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800020e6:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800020ea:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800020ee:	4785                	li	a5,1
    800020f0:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800020f2:	0000e517          	auipc	a0,0xe
    800020f6:	04650513          	addi	a0,a0,70 # 80010138 <bcache>
    800020fa:	299030ef          	jal	80005b92 <release>
      acquiresleep(&b->lock);
    800020fe:	01048513          	addi	a0,s1,16
    80002102:	36e010ef          	jal	80003470 <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002106:	409c                	lw	a5,0(s1)
    80002108:	cb89                	beqz	a5,8000211a <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000210a:	8526                	mv	a0,s1
    8000210c:	70a2                	ld	ra,40(sp)
    8000210e:	7402                	ld	s0,32(sp)
    80002110:	64e2                	ld	s1,24(sp)
    80002112:	6942                	ld	s2,16(sp)
    80002114:	69a2                	ld	s3,8(sp)
    80002116:	6145                	addi	sp,sp,48
    80002118:	8082                	ret
    virtio_disk_rw(b, 0);
    8000211a:	4581                	li	a1,0
    8000211c:	8526                	mv	a0,s1
    8000211e:	483020ef          	jal	80004da0 <virtio_disk_rw>
    b->valid = 1;
    80002122:	4785                	li	a5,1
    80002124:	c09c                	sw	a5,0(s1)
  return b;
    80002126:	b7d5                	j	8000210a <bread+0xb8>

0000000080002128 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    80002128:	1101                	addi	sp,sp,-32
    8000212a:	ec06                	sd	ra,24(sp)
    8000212c:	e822                	sd	s0,16(sp)
    8000212e:	e426                	sd	s1,8(sp)
    80002130:	1000                	addi	s0,sp,32
    80002132:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002134:	0541                	addi	a0,a0,16
    80002136:	3c6010ef          	jal	800034fc <holdingsleep>
    8000213a:	c911                	beqz	a0,8000214e <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    8000213c:	4585                	li	a1,1
    8000213e:	8526                	mv	a0,s1
    80002140:	461020ef          	jal	80004da0 <virtio_disk_rw>
}
    80002144:	60e2                	ld	ra,24(sp)
    80002146:	6442                	ld	s0,16(sp)
    80002148:	64a2                	ld	s1,8(sp)
    8000214a:	6105                	addi	sp,sp,32
    8000214c:	8082                	ret
    panic("bwrite");
    8000214e:	00005517          	auipc	a0,0x5
    80002152:	22a50513          	addi	a0,a0,554 # 80007378 <etext+0x378>
    80002156:	742030ef          	jal	80005898 <panic>

000000008000215a <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    8000215a:	1101                	addi	sp,sp,-32
    8000215c:	ec06                	sd	ra,24(sp)
    8000215e:	e822                	sd	s0,16(sp)
    80002160:	e426                	sd	s1,8(sp)
    80002162:	e04a                	sd	s2,0(sp)
    80002164:	1000                	addi	s0,sp,32
    80002166:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    80002168:	01050913          	addi	s2,a0,16
    8000216c:	854a                	mv	a0,s2
    8000216e:	38e010ef          	jal	800034fc <holdingsleep>
    80002172:	c125                	beqz	a0,800021d2 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002174:	854a                	mv	a0,s2
    80002176:	34e010ef          	jal	800034c4 <releasesleep>

  acquire(&bcache.lock);
    8000217a:	0000e517          	auipc	a0,0xe
    8000217e:	fbe50513          	addi	a0,a0,-66 # 80010138 <bcache>
    80002182:	189030ef          	jal	80005b0a <acquire>
  b->refcnt--;
    80002186:	40bc                	lw	a5,64(s1)
    80002188:	37fd                	addiw	a5,a5,-1
    8000218a:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    8000218c:	e79d                	bnez	a5,800021ba <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000218e:	68b8                	ld	a4,80(s1)
    80002190:	64bc                	ld	a5,72(s1)
    80002192:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002194:	68b8                	ld	a4,80(s1)
    80002196:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002198:	00016797          	auipc	a5,0x16
    8000219c:	fa078793          	addi	a5,a5,-96 # 80018138 <bcache+0x8000>
    800021a0:	2b87b703          	ld	a4,696(a5)
    800021a4:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    800021a6:	00016717          	auipc	a4,0x16
    800021aa:	1fa70713          	addi	a4,a4,506 # 800183a0 <bcache+0x8268>
    800021ae:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    800021b0:	2b87b703          	ld	a4,696(a5)
    800021b4:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800021b6:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    800021ba:	0000e517          	auipc	a0,0xe
    800021be:	f7e50513          	addi	a0,a0,-130 # 80010138 <bcache>
    800021c2:	1d1030ef          	jal	80005b92 <release>
}
    800021c6:	60e2                	ld	ra,24(sp)
    800021c8:	6442                	ld	s0,16(sp)
    800021ca:	64a2                	ld	s1,8(sp)
    800021cc:	6902                	ld	s2,0(sp)
    800021ce:	6105                	addi	sp,sp,32
    800021d0:	8082                	ret
    panic("brelse");
    800021d2:	00005517          	auipc	a0,0x5
    800021d6:	1ae50513          	addi	a0,a0,430 # 80007380 <etext+0x380>
    800021da:	6be030ef          	jal	80005898 <panic>

00000000800021de <bpin>:

void
bpin(struct buf *b)
{
    800021de:	1101                	addi	sp,sp,-32
    800021e0:	ec06                	sd	ra,24(sp)
    800021e2:	e822                	sd	s0,16(sp)
    800021e4:	e426                	sd	s1,8(sp)
    800021e6:	1000                	addi	s0,sp,32
    800021e8:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800021ea:	0000e517          	auipc	a0,0xe
    800021ee:	f4e50513          	addi	a0,a0,-178 # 80010138 <bcache>
    800021f2:	119030ef          	jal	80005b0a <acquire>
  b->refcnt++;
    800021f6:	40bc                	lw	a5,64(s1)
    800021f8:	2785                	addiw	a5,a5,1
    800021fa:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800021fc:	0000e517          	auipc	a0,0xe
    80002200:	f3c50513          	addi	a0,a0,-196 # 80010138 <bcache>
    80002204:	18f030ef          	jal	80005b92 <release>
}
    80002208:	60e2                	ld	ra,24(sp)
    8000220a:	6442                	ld	s0,16(sp)
    8000220c:	64a2                	ld	s1,8(sp)
    8000220e:	6105                	addi	sp,sp,32
    80002210:	8082                	ret

0000000080002212 <bunpin>:

void
bunpin(struct buf *b)
{
    80002212:	1101                	addi	sp,sp,-32
    80002214:	ec06                	sd	ra,24(sp)
    80002216:	e822                	sd	s0,16(sp)
    80002218:	e426                	sd	s1,8(sp)
    8000221a:	1000                	addi	s0,sp,32
    8000221c:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000221e:	0000e517          	auipc	a0,0xe
    80002222:	f1a50513          	addi	a0,a0,-230 # 80010138 <bcache>
    80002226:	0e5030ef          	jal	80005b0a <acquire>
  b->refcnt--;
    8000222a:	40bc                	lw	a5,64(s1)
    8000222c:	37fd                	addiw	a5,a5,-1
    8000222e:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002230:	0000e517          	auipc	a0,0xe
    80002234:	f0850513          	addi	a0,a0,-248 # 80010138 <bcache>
    80002238:	15b030ef          	jal	80005b92 <release>
}
    8000223c:	60e2                	ld	ra,24(sp)
    8000223e:	6442                	ld	s0,16(sp)
    80002240:	64a2                	ld	s1,8(sp)
    80002242:	6105                	addi	sp,sp,32
    80002244:	8082                	ret

0000000080002246 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002246:	1101                	addi	sp,sp,-32
    80002248:	ec06                	sd	ra,24(sp)
    8000224a:	e822                	sd	s0,16(sp)
    8000224c:	e426                	sd	s1,8(sp)
    8000224e:	e04a                	sd	s2,0(sp)
    80002250:	1000                	addi	s0,sp,32
    80002252:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002254:	00d5d79b          	srliw	a5,a1,0xd
    80002258:	00016597          	auipc	a1,0x16
    8000225c:	5bc5a583          	lw	a1,1468(a1) # 80018814 <sb+0x1c>
    80002260:	9dbd                	addw	a1,a1,a5
    80002262:	df1ff0ef          	jal	80002052 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002266:	0074f713          	andi	a4,s1,7
    8000226a:	4785                	li	a5,1
    8000226c:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80002270:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80002272:	90d9                	srli	s1,s1,0x36
    80002274:	00950733          	add	a4,a0,s1
    80002278:	05874703          	lbu	a4,88(a4)
    8000227c:	00e7f6b3          	and	a3,a5,a4
    80002280:	c29d                	beqz	a3,800022a6 <bfree+0x60>
    80002282:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80002284:	94aa                	add	s1,s1,a0
    80002286:	fff7c793          	not	a5,a5
    8000228a:	8f7d                	and	a4,a4,a5
    8000228c:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002290:	072010ef          	jal	80003302 <log_write>
  brelse(bp);
    80002294:	854a                	mv	a0,s2
    80002296:	ec5ff0ef          	jal	8000215a <brelse>
}
    8000229a:	60e2                	ld	ra,24(sp)
    8000229c:	6442                	ld	s0,16(sp)
    8000229e:	64a2                	ld	s1,8(sp)
    800022a0:	6902                	ld	s2,0(sp)
    800022a2:	6105                	addi	sp,sp,32
    800022a4:	8082                	ret
    panic("freeing free block");
    800022a6:	00005517          	auipc	a0,0x5
    800022aa:	0e250513          	addi	a0,a0,226 # 80007388 <etext+0x388>
    800022ae:	5ea030ef          	jal	80005898 <panic>

00000000800022b2 <balloc>:
{
    800022b2:	715d                	addi	sp,sp,-80
    800022b4:	e486                	sd	ra,72(sp)
    800022b6:	e0a2                	sd	s0,64(sp)
    800022b8:	fc26                	sd	s1,56(sp)
    800022ba:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    800022bc:	00016797          	auipc	a5,0x16
    800022c0:	5407a783          	lw	a5,1344(a5) # 800187fc <sb+0x4>
    800022c4:	0e078263          	beqz	a5,800023a8 <balloc+0xf6>
    800022c8:	f84a                	sd	s2,48(sp)
    800022ca:	f44e                	sd	s3,40(sp)
    800022cc:	f052                	sd	s4,32(sp)
    800022ce:	ec56                	sd	s5,24(sp)
    800022d0:	e85a                	sd	s6,16(sp)
    800022d2:	e45e                	sd	s7,8(sp)
    800022d4:	e062                	sd	s8,0(sp)
    800022d6:	8baa                	mv	s7,a0
    800022d8:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800022da:	00016b17          	auipc	s6,0x16
    800022de:	51eb0b13          	addi	s6,s6,1310 # 800187f8 <sb>
      m = 1 << (bi % 8);
    800022e2:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800022e4:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    800022e6:	6c09                	lui	s8,0x2
    800022e8:	a09d                	j	8000234e <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    800022ea:	97ca                	add	a5,a5,s2
    800022ec:	8e55                	or	a2,a2,a3
    800022ee:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800022f2:	854a                	mv	a0,s2
    800022f4:	00e010ef          	jal	80003302 <log_write>
        brelse(bp);
    800022f8:	854a                	mv	a0,s2
    800022fa:	e61ff0ef          	jal	8000215a <brelse>
  bp = bread(dev, bno);
    800022fe:	85a6                	mv	a1,s1
    80002300:	855e                	mv	a0,s7
    80002302:	d51ff0ef          	jal	80002052 <bread>
    80002306:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002308:	40000613          	li	a2,1024
    8000230c:	4581                	li	a1,0
    8000230e:	05850513          	addi	a0,a0,88
    80002312:	e4dfd0ef          	jal	8000015e <memset>
  log_write(bp);
    80002316:	854a                	mv	a0,s2
    80002318:	7eb000ef          	jal	80003302 <log_write>
  brelse(bp);
    8000231c:	854a                	mv	a0,s2
    8000231e:	e3dff0ef          	jal	8000215a <brelse>
}
    80002322:	7942                	ld	s2,48(sp)
    80002324:	79a2                	ld	s3,40(sp)
    80002326:	7a02                	ld	s4,32(sp)
    80002328:	6ae2                	ld	s5,24(sp)
    8000232a:	6b42                	ld	s6,16(sp)
    8000232c:	6ba2                	ld	s7,8(sp)
    8000232e:	6c02                	ld	s8,0(sp)
}
    80002330:	8526                	mv	a0,s1
    80002332:	60a6                	ld	ra,72(sp)
    80002334:	6406                	ld	s0,64(sp)
    80002336:	74e2                	ld	s1,56(sp)
    80002338:	6161                	addi	sp,sp,80
    8000233a:	8082                	ret
    brelse(bp);
    8000233c:	854a                	mv	a0,s2
    8000233e:	e1dff0ef          	jal	8000215a <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    80002342:	015c0abb          	addw	s5,s8,s5
    80002346:	004b2783          	lw	a5,4(s6)
    8000234a:	04faf863          	bgeu	s5,a5,8000239a <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    8000234e:	40dad59b          	sraiw	a1,s5,0xd
    80002352:	01cb2783          	lw	a5,28(s6)
    80002356:	9dbd                	addw	a1,a1,a5
    80002358:	855e                	mv	a0,s7
    8000235a:	cf9ff0ef          	jal	80002052 <bread>
    8000235e:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002360:	004b2503          	lw	a0,4(s6)
    80002364:	84d6                	mv	s1,s5
    80002366:	4701                	li	a4,0
    80002368:	fca4fae3          	bgeu	s1,a0,8000233c <balloc+0x8a>
      m = 1 << (bi % 8);
    8000236c:	00777693          	andi	a3,a4,7
    80002370:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80002374:	41f7579b          	sraiw	a5,a4,0x1f
    80002378:	01d7d79b          	srliw	a5,a5,0x1d
    8000237c:	9fb9                	addw	a5,a5,a4
    8000237e:	4037d79b          	sraiw	a5,a5,0x3
    80002382:	00f90633          	add	a2,s2,a5
    80002386:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    8000238a:	00c6f5b3          	and	a1,a3,a2
    8000238e:	ddb1                	beqz	a1,800022ea <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002390:	2705                	addiw	a4,a4,1
    80002392:	2485                	addiw	s1,s1,1
    80002394:	fd471ae3          	bne	a4,s4,80002368 <balloc+0xb6>
    80002398:	b755                	j	8000233c <balloc+0x8a>
    8000239a:	7942                	ld	s2,48(sp)
    8000239c:	79a2                	ld	s3,40(sp)
    8000239e:	7a02                	ld	s4,32(sp)
    800023a0:	6ae2                	ld	s5,24(sp)
    800023a2:	6b42                	ld	s6,16(sp)
    800023a4:	6ba2                	ld	s7,8(sp)
    800023a6:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    800023a8:	00005517          	auipc	a0,0x5
    800023ac:	ff850513          	addi	a0,a0,-8 # 800073a0 <etext+0x3a0>
    800023b0:	1be030ef          	jal	8000556e <printk>
  return 0;
    800023b4:	4481                	li	s1,0
    800023b6:	bfad                	j	80002330 <balloc+0x7e>

00000000800023b8 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800023b8:	7179                	addi	sp,sp,-48
    800023ba:	f406                	sd	ra,40(sp)
    800023bc:	f022                	sd	s0,32(sp)
    800023be:	ec26                	sd	s1,24(sp)
    800023c0:	e84a                	sd	s2,16(sp)
    800023c2:	e44e                	sd	s3,8(sp)
    800023c4:	1800                	addi	s0,sp,48
    800023c6:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    800023c8:	47ad                	li	a5,11
    800023ca:	02b7e363          	bltu	a5,a1,800023f0 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    800023ce:	02059793          	slli	a5,a1,0x20
    800023d2:	01e7d593          	srli	a1,a5,0x1e
    800023d6:	00b509b3          	add	s3,a0,a1
    800023da:	0509a483          	lw	s1,80(s3)
    800023de:	e0b5                	bnez	s1,80002442 <bmap+0x8a>
      addr = balloc(ip->dev);
    800023e0:	4108                	lw	a0,0(a0)
    800023e2:	ed1ff0ef          	jal	800022b2 <balloc>
    800023e6:	84aa                	mv	s1,a0
      if (addr == 0)
    800023e8:	cd29                	beqz	a0,80002442 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800023ea:	04a9a823          	sw	a0,80(s3)
    800023ee:	a891                	j	80002442 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800023f0:	ff45879b          	addiw	a5,a1,-12
    800023f4:	873e                	mv	a4,a5
    800023f6:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    800023f8:	0ff00793          	li	a5,255
    800023fc:	06e7e763          	bltu	a5,a4,8000246a <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80002400:	08052483          	lw	s1,128(a0)
    80002404:	e891                	bnez	s1,80002418 <bmap+0x60>
      addr = balloc(ip->dev);
    80002406:	4108                	lw	a0,0(a0)
    80002408:	eabff0ef          	jal	800022b2 <balloc>
    8000240c:	84aa                	mv	s1,a0
      if (addr == 0)
    8000240e:	c915                	beqz	a0,80002442 <bmap+0x8a>
    80002410:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002412:	08a92023          	sw	a0,128(s2)
    80002416:	a011                	j	8000241a <bmap+0x62>
    80002418:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000241a:	85a6                	mv	a1,s1
    8000241c:	00092503          	lw	a0,0(s2)
    80002420:	c33ff0ef          	jal	80002052 <bread>
    80002424:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    80002426:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    8000242a:	02099713          	slli	a4,s3,0x20
    8000242e:	01e75593          	srli	a1,a4,0x1e
    80002432:	97ae                	add	a5,a5,a1
    80002434:	89be                	mv	s3,a5
    80002436:	4384                	lw	s1,0(a5)
    80002438:	cc89                	beqz	s1,80002452 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    8000243a:	8552                	mv	a0,s4
    8000243c:	d1fff0ef          	jal	8000215a <brelse>
    return addr;
    80002440:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80002442:	8526                	mv	a0,s1
    80002444:	70a2                	ld	ra,40(sp)
    80002446:	7402                	ld	s0,32(sp)
    80002448:	64e2                	ld	s1,24(sp)
    8000244a:	6942                	ld	s2,16(sp)
    8000244c:	69a2                	ld	s3,8(sp)
    8000244e:	6145                	addi	sp,sp,48
    80002450:	8082                	ret
      addr = balloc(ip->dev);
    80002452:	00092503          	lw	a0,0(s2)
    80002456:	e5dff0ef          	jal	800022b2 <balloc>
    8000245a:	84aa                	mv	s1,a0
      if (addr) {
    8000245c:	dd79                	beqz	a0,8000243a <bmap+0x82>
        a[bn] = addr;
    8000245e:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80002462:	8552                	mv	a0,s4
    80002464:	69f000ef          	jal	80003302 <log_write>
    80002468:	bfc9                	j	8000243a <bmap+0x82>
    8000246a:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000246c:	00005517          	auipc	a0,0x5
    80002470:	f4c50513          	addi	a0,a0,-180 # 800073b8 <etext+0x3b8>
    80002474:	424030ef          	jal	80005898 <panic>

0000000080002478 <iget>:
{
    80002478:	7179                	addi	sp,sp,-48
    8000247a:	f406                	sd	ra,40(sp)
    8000247c:	f022                	sd	s0,32(sp)
    8000247e:	ec26                	sd	s1,24(sp)
    80002480:	e84a                	sd	s2,16(sp)
    80002482:	e44e                	sd	s3,8(sp)
    80002484:	e052                	sd	s4,0(sp)
    80002486:	1800                	addi	s0,sp,48
    80002488:	892a                	mv	s2,a0
    8000248a:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000248c:	00016517          	auipc	a0,0x16
    80002490:	38c50513          	addi	a0,a0,908 # 80018818 <itable>
    80002494:	676030ef          	jal	80005b0a <acquire>
  empty = 0;
    80002498:	4981                	li	s3,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000249a:	00016497          	auipc	s1,0x16
    8000249e:	39648493          	addi	s1,s1,918 # 80018830 <itable+0x18>
    800024a2:	00018697          	auipc	a3,0x18
    800024a6:	e1e68693          	addi	a3,a3,-482 # 8001a2c0 <log>
    800024aa:	a809                	j	800024bc <iget+0x44>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    800024ac:	e781                	bnez	a5,800024b4 <iget+0x3c>
    800024ae:	00099363          	bnez	s3,800024b4 <iget+0x3c>
      empty = ip;
    800024b2:	89a6                	mv	s3,s1
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    800024b4:	08848493          	addi	s1,s1,136
    800024b8:	02d48563          	beq	s1,a3,800024e2 <iget+0x6a>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    800024bc:	449c                	lw	a5,8(s1)
    800024be:	fef057e3          	blez	a5,800024ac <iget+0x34>
    800024c2:	4098                	lw	a4,0(s1)
    800024c4:	ff2718e3          	bne	a4,s2,800024b4 <iget+0x3c>
    800024c8:	40d8                	lw	a4,4(s1)
    800024ca:	ff4715e3          	bne	a4,s4,800024b4 <iget+0x3c>
      ip->ref++;
    800024ce:	2785                	addiw	a5,a5,1
    800024d0:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800024d2:	00016517          	auipc	a0,0x16
    800024d6:	34650513          	addi	a0,a0,838 # 80018818 <itable>
    800024da:	6b8030ef          	jal	80005b92 <release>
      return ip;
    800024de:	89a6                	mv	s3,s1
    800024e0:	a015                	j	80002504 <iget+0x8c>
  if (empty == 0)
    800024e2:	02098a63          	beqz	s3,80002516 <iget+0x9e>
  ip->dev = dev;
    800024e6:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800024ea:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800024ee:	4785                	li	a5,1
    800024f0:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800024f4:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    800024f8:	00016517          	auipc	a0,0x16
    800024fc:	32050513          	addi	a0,a0,800 # 80018818 <itable>
    80002500:	692030ef          	jal	80005b92 <release>
}
    80002504:	854e                	mv	a0,s3
    80002506:	70a2                	ld	ra,40(sp)
    80002508:	7402                	ld	s0,32(sp)
    8000250a:	64e2                	ld	s1,24(sp)
    8000250c:	6942                	ld	s2,16(sp)
    8000250e:	69a2                	ld	s3,8(sp)
    80002510:	6a02                	ld	s4,0(sp)
    80002512:	6145                	addi	sp,sp,48
    80002514:	8082                	ret
    panic("iget: no inodes");
    80002516:	00005517          	auipc	a0,0x5
    8000251a:	eba50513          	addi	a0,a0,-326 # 800073d0 <etext+0x3d0>
    8000251e:	37a030ef          	jal	80005898 <panic>

0000000080002522 <iinit>:
{
    80002522:	7179                	addi	sp,sp,-48
    80002524:	f406                	sd	ra,40(sp)
    80002526:	f022                	sd	s0,32(sp)
    80002528:	ec26                	sd	s1,24(sp)
    8000252a:	e84a                	sd	s2,16(sp)
    8000252c:	e44e                	sd	s3,8(sp)
    8000252e:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    80002530:	00005597          	auipc	a1,0x5
    80002534:	eb058593          	addi	a1,a1,-336 # 800073e0 <etext+0x3e0>
    80002538:	00016517          	auipc	a0,0x16
    8000253c:	2e050513          	addi	a0,a0,736 # 80018818 <itable>
    80002540:	54a030ef          	jal	80005a8a <initlock>
  for (i = 0; i < NINODE; i++) {
    80002544:	00016497          	auipc	s1,0x16
    80002548:	2fc48493          	addi	s1,s1,764 # 80018840 <itable+0x28>
    8000254c:	00018997          	auipc	s3,0x18
    80002550:	d8498993          	addi	s3,s3,-636 # 8001a2d0 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80002554:	00005917          	auipc	s2,0x5
    80002558:	e9490913          	addi	s2,s2,-364 # 800073e8 <etext+0x3e8>
    8000255c:	85ca                	mv	a1,s2
    8000255e:	8526                	mv	a0,s1
    80002560:	6db000ef          	jal	8000343a <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    80002564:	08848493          	addi	s1,s1,136
    80002568:	ff349ae3          	bne	s1,s3,8000255c <iinit+0x3a>
}
    8000256c:	70a2                	ld	ra,40(sp)
    8000256e:	7402                	ld	s0,32(sp)
    80002570:	64e2                	ld	s1,24(sp)
    80002572:	6942                	ld	s2,16(sp)
    80002574:	69a2                	ld	s3,8(sp)
    80002576:	6145                	addi	sp,sp,48
    80002578:	8082                	ret

000000008000257a <ialloc>:
{
    8000257a:	7139                	addi	sp,sp,-64
    8000257c:	fc06                	sd	ra,56(sp)
    8000257e:	f822                	sd	s0,48(sp)
    80002580:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    80002582:	00016717          	auipc	a4,0x16
    80002586:	28272703          	lw	a4,642(a4) # 80018804 <sb+0xc>
    8000258a:	4785                	li	a5,1
    8000258c:	06e7f063          	bgeu	a5,a4,800025ec <ialloc+0x72>
    80002590:	f426                	sd	s1,40(sp)
    80002592:	f04a                	sd	s2,32(sp)
    80002594:	ec4e                	sd	s3,24(sp)
    80002596:	e852                	sd	s4,16(sp)
    80002598:	e456                	sd	s5,8(sp)
    8000259a:	e05a                	sd	s6,0(sp)
    8000259c:	8aaa                	mv	s5,a0
    8000259e:	8b2e                	mv	s6,a1
    800025a0:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    800025a2:	00016a17          	auipc	s4,0x16
    800025a6:	256a0a13          	addi	s4,s4,598 # 800187f8 <sb>
    800025aa:	00495593          	srli	a1,s2,0x4
    800025ae:	018a2783          	lw	a5,24(s4)
    800025b2:	9dbd                	addw	a1,a1,a5
    800025b4:	8556                	mv	a0,s5
    800025b6:	a9dff0ef          	jal	80002052 <bread>
    800025ba:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    800025bc:	05850993          	addi	s3,a0,88
    800025c0:	00f97793          	andi	a5,s2,15
    800025c4:	079a                	slli	a5,a5,0x6
    800025c6:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    800025c8:	00099783          	lh	a5,0(s3)
    800025cc:	cb9d                	beqz	a5,80002602 <ialloc+0x88>
    brelse(bp);
    800025ce:	b8dff0ef          	jal	8000215a <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    800025d2:	0905                	addi	s2,s2,1
    800025d4:	00ca2703          	lw	a4,12(s4)
    800025d8:	0009079b          	sext.w	a5,s2
    800025dc:	fce7e7e3          	bltu	a5,a4,800025aa <ialloc+0x30>
    800025e0:	74a2                	ld	s1,40(sp)
    800025e2:	7902                	ld	s2,32(sp)
    800025e4:	69e2                	ld	s3,24(sp)
    800025e6:	6a42                	ld	s4,16(sp)
    800025e8:	6aa2                	ld	s5,8(sp)
    800025ea:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    800025ec:	00005517          	auipc	a0,0x5
    800025f0:	e0450513          	addi	a0,a0,-508 # 800073f0 <etext+0x3f0>
    800025f4:	77b020ef          	jal	8000556e <printk>
  return 0;
    800025f8:	4501                	li	a0,0
}
    800025fa:	70e2                	ld	ra,56(sp)
    800025fc:	7442                	ld	s0,48(sp)
    800025fe:	6121                	addi	sp,sp,64
    80002600:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    80002602:	04000613          	li	a2,64
    80002606:	4581                	li	a1,0
    80002608:	854e                	mv	a0,s3
    8000260a:	b55fd0ef          	jal	8000015e <memset>
      dip->type = type;
    8000260e:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    80002612:	8526                	mv	a0,s1
    80002614:	4ef000ef          	jal	80003302 <log_write>
      brelse(bp);
    80002618:	8526                	mv	a0,s1
    8000261a:	b41ff0ef          	jal	8000215a <brelse>
      return iget(dev, inum);
    8000261e:	0009059b          	sext.w	a1,s2
    80002622:	8556                	mv	a0,s5
    80002624:	e55ff0ef          	jal	80002478 <iget>
    80002628:	74a2                	ld	s1,40(sp)
    8000262a:	7902                	ld	s2,32(sp)
    8000262c:	69e2                	ld	s3,24(sp)
    8000262e:	6a42                	ld	s4,16(sp)
    80002630:	6aa2                	ld	s5,8(sp)
    80002632:	6b02                	ld	s6,0(sp)
    80002634:	b7d9                	j	800025fa <ialloc+0x80>

0000000080002636 <iupdate>:
{
    80002636:	1101                	addi	sp,sp,-32
    80002638:	ec06                	sd	ra,24(sp)
    8000263a:	e822                	sd	s0,16(sp)
    8000263c:	e426                	sd	s1,8(sp)
    8000263e:	e04a                	sd	s2,0(sp)
    80002640:	1000                	addi	s0,sp,32
    80002642:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002644:	415c                	lw	a5,4(a0)
    80002646:	0047d79b          	srliw	a5,a5,0x4
    8000264a:	00016597          	auipc	a1,0x16
    8000264e:	1c65a583          	lw	a1,454(a1) # 80018810 <sb+0x18>
    80002652:	9dbd                	addw	a1,a1,a5
    80002654:	4108                	lw	a0,0(a0)
    80002656:	9fdff0ef          	jal	80002052 <bread>
    8000265a:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000265c:	05850793          	addi	a5,a0,88
    80002660:	40d8                	lw	a4,4(s1)
    80002662:	8b3d                	andi	a4,a4,15
    80002664:	071a                	slli	a4,a4,0x6
    80002666:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80002668:	04449703          	lh	a4,68(s1)
    8000266c:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80002670:	04649703          	lh	a4,70(s1)
    80002674:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80002678:	04849703          	lh	a4,72(s1)
    8000267c:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80002680:	04a49703          	lh	a4,74(s1)
    80002684:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80002688:	44f8                	lw	a4,76(s1)
    8000268a:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000268c:	03400613          	li	a2,52
    80002690:	05048593          	addi	a1,s1,80
    80002694:	00c78513          	addi	a0,a5,12
    80002698:	b27fd0ef          	jal	800001be <memmove>
  log_write(bp);
    8000269c:	854a                	mv	a0,s2
    8000269e:	465000ef          	jal	80003302 <log_write>
  brelse(bp);
    800026a2:	854a                	mv	a0,s2
    800026a4:	ab7ff0ef          	jal	8000215a <brelse>
}
    800026a8:	60e2                	ld	ra,24(sp)
    800026aa:	6442                	ld	s0,16(sp)
    800026ac:	64a2                	ld	s1,8(sp)
    800026ae:	6902                	ld	s2,0(sp)
    800026b0:	6105                	addi	sp,sp,32
    800026b2:	8082                	ret

00000000800026b4 <idup>:
{
    800026b4:	1101                	addi	sp,sp,-32
    800026b6:	ec06                	sd	ra,24(sp)
    800026b8:	e822                	sd	s0,16(sp)
    800026ba:	e426                	sd	s1,8(sp)
    800026bc:	1000                	addi	s0,sp,32
    800026be:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800026c0:	00016517          	auipc	a0,0x16
    800026c4:	15850513          	addi	a0,a0,344 # 80018818 <itable>
    800026c8:	442030ef          	jal	80005b0a <acquire>
  ip->ref++;
    800026cc:	449c                	lw	a5,8(s1)
    800026ce:	2785                	addiw	a5,a5,1
    800026d0:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800026d2:	00016517          	auipc	a0,0x16
    800026d6:	14650513          	addi	a0,a0,326 # 80018818 <itable>
    800026da:	4b8030ef          	jal	80005b92 <release>
}
    800026de:	8526                	mv	a0,s1
    800026e0:	60e2                	ld	ra,24(sp)
    800026e2:	6442                	ld	s0,16(sp)
    800026e4:	64a2                	ld	s1,8(sp)
    800026e6:	6105                	addi	sp,sp,32
    800026e8:	8082                	ret

00000000800026ea <ilock>:
{
    800026ea:	1101                	addi	sp,sp,-32
    800026ec:	ec06                	sd	ra,24(sp)
    800026ee:	e822                	sd	s0,16(sp)
    800026f0:	e426                	sd	s1,8(sp)
    800026f2:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    800026f4:	cd19                	beqz	a0,80002712 <ilock+0x28>
    800026f6:	84aa                	mv	s1,a0
    800026f8:	451c                	lw	a5,8(a0)
    800026fa:	00f05c63          	blez	a5,80002712 <ilock+0x28>
  acquiresleep(&ip->lock);
    800026fe:	0541                	addi	a0,a0,16
    80002700:	571000ef          	jal	80003470 <acquiresleep>
  if (ip->valid == 0) {
    80002704:	40bc                	lw	a5,64(s1)
    80002706:	cf89                	beqz	a5,80002720 <ilock+0x36>
}
    80002708:	60e2                	ld	ra,24(sp)
    8000270a:	6442                	ld	s0,16(sp)
    8000270c:	64a2                	ld	s1,8(sp)
    8000270e:	6105                	addi	sp,sp,32
    80002710:	8082                	ret
    80002712:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80002714:	00005517          	auipc	a0,0x5
    80002718:	cf450513          	addi	a0,a0,-780 # 80007408 <etext+0x408>
    8000271c:	17c030ef          	jal	80005898 <panic>
    80002720:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002722:	40dc                	lw	a5,4(s1)
    80002724:	0047d79b          	srliw	a5,a5,0x4
    80002728:	00016597          	auipc	a1,0x16
    8000272c:	0e85a583          	lw	a1,232(a1) # 80018810 <sb+0x18>
    80002730:	9dbd                	addw	a1,a1,a5
    80002732:	4088                	lw	a0,0(s1)
    80002734:	91fff0ef          	jal	80002052 <bread>
    80002738:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    8000273a:	05850593          	addi	a1,a0,88
    8000273e:	40dc                	lw	a5,4(s1)
    80002740:	8bbd                	andi	a5,a5,15
    80002742:	079a                	slli	a5,a5,0x6
    80002744:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80002746:	00059783          	lh	a5,0(a1)
    8000274a:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000274e:	00259783          	lh	a5,2(a1)
    80002752:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80002756:	00459783          	lh	a5,4(a1)
    8000275a:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000275e:	00659783          	lh	a5,6(a1)
    80002762:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80002766:	459c                	lw	a5,8(a1)
    80002768:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000276a:	03400613          	li	a2,52
    8000276e:	05b1                	addi	a1,a1,12
    80002770:	05048513          	addi	a0,s1,80
    80002774:	a4bfd0ef          	jal	800001be <memmove>
    brelse(bp);
    80002778:	854a                	mv	a0,s2
    8000277a:	9e1ff0ef          	jal	8000215a <brelse>
    ip->valid = 1;
    8000277e:	4785                	li	a5,1
    80002780:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    80002782:	04449783          	lh	a5,68(s1)
    80002786:	c399                	beqz	a5,8000278c <ilock+0xa2>
    80002788:	6902                	ld	s2,0(sp)
    8000278a:	bfbd                	j	80002708 <ilock+0x1e>
      panic("ilock: no type");
    8000278c:	00005517          	auipc	a0,0x5
    80002790:	c8450513          	addi	a0,a0,-892 # 80007410 <etext+0x410>
    80002794:	104030ef          	jal	80005898 <panic>

0000000080002798 <iunlock>:
{
    80002798:	1101                	addi	sp,sp,-32
    8000279a:	ec06                	sd	ra,24(sp)
    8000279c:	e822                	sd	s0,16(sp)
    8000279e:	e426                	sd	s1,8(sp)
    800027a0:	e04a                	sd	s2,0(sp)
    800027a2:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800027a4:	c505                	beqz	a0,800027cc <iunlock+0x34>
    800027a6:	84aa                	mv	s1,a0
    800027a8:	01050913          	addi	s2,a0,16
    800027ac:	854a                	mv	a0,s2
    800027ae:	54f000ef          	jal	800034fc <holdingsleep>
    800027b2:	cd09                	beqz	a0,800027cc <iunlock+0x34>
    800027b4:	449c                	lw	a5,8(s1)
    800027b6:	00f05b63          	blez	a5,800027cc <iunlock+0x34>
  releasesleep(&ip->lock);
    800027ba:	854a                	mv	a0,s2
    800027bc:	509000ef          	jal	800034c4 <releasesleep>
}
    800027c0:	60e2                	ld	ra,24(sp)
    800027c2:	6442                	ld	s0,16(sp)
    800027c4:	64a2                	ld	s1,8(sp)
    800027c6:	6902                	ld	s2,0(sp)
    800027c8:	6105                	addi	sp,sp,32
    800027ca:	8082                	ret
    panic("iunlock");
    800027cc:	00005517          	auipc	a0,0x5
    800027d0:	c5450513          	addi	a0,a0,-940 # 80007420 <etext+0x420>
    800027d4:	0c4030ef          	jal	80005898 <panic>

00000000800027d8 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800027d8:	7179                	addi	sp,sp,-48
    800027da:	f406                	sd	ra,40(sp)
    800027dc:	f022                	sd	s0,32(sp)
    800027de:	ec26                	sd	s1,24(sp)
    800027e0:	e84a                	sd	s2,16(sp)
    800027e2:	e44e                	sd	s3,8(sp)
    800027e4:	1800                	addi	s0,sp,48
    800027e6:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    800027e8:	05050493          	addi	s1,a0,80
    800027ec:	08050913          	addi	s2,a0,128
    800027f0:	a021                	j	800027f8 <itrunc+0x20>
    800027f2:	0491                	addi	s1,s1,4
    800027f4:	01248b63          	beq	s1,s2,8000280a <itrunc+0x32>
    if (ip->addrs[i]) {
    800027f8:	408c                	lw	a1,0(s1)
    800027fa:	dde5                	beqz	a1,800027f2 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800027fc:	0009a503          	lw	a0,0(s3)
    80002800:	a47ff0ef          	jal	80002246 <bfree>
      ip->addrs[i] = 0;
    80002804:	0004a023          	sw	zero,0(s1)
    80002808:	b7ed                	j	800027f2 <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    8000280a:	0809a583          	lw	a1,128(s3)
    8000280e:	ed89                	bnez	a1,80002828 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    80002810:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80002814:	854e                	mv	a0,s3
    80002816:	e21ff0ef          	jal	80002636 <iupdate>
}
    8000281a:	70a2                	ld	ra,40(sp)
    8000281c:	7402                	ld	s0,32(sp)
    8000281e:	64e2                	ld	s1,24(sp)
    80002820:	6942                	ld	s2,16(sp)
    80002822:	69a2                	ld	s3,8(sp)
    80002824:	6145                	addi	sp,sp,48
    80002826:	8082                	ret
    80002828:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    8000282a:	0009a503          	lw	a0,0(s3)
    8000282e:	825ff0ef          	jal	80002052 <bread>
    80002832:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    80002834:	05850493          	addi	s1,a0,88
    80002838:	45850913          	addi	s2,a0,1112
    8000283c:	a021                	j	80002844 <itrunc+0x6c>
    8000283e:	0491                	addi	s1,s1,4
    80002840:	01248963          	beq	s1,s2,80002852 <itrunc+0x7a>
      if (a[j])
    80002844:	408c                	lw	a1,0(s1)
    80002846:	dde5                	beqz	a1,8000283e <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80002848:	0009a503          	lw	a0,0(s3)
    8000284c:	9fbff0ef          	jal	80002246 <bfree>
    80002850:	b7fd                	j	8000283e <itrunc+0x66>
    brelse(bp);
    80002852:	8552                	mv	a0,s4
    80002854:	907ff0ef          	jal	8000215a <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80002858:	0809a583          	lw	a1,128(s3)
    8000285c:	0009a503          	lw	a0,0(s3)
    80002860:	9e7ff0ef          	jal	80002246 <bfree>
    ip->addrs[NDIRECT] = 0;
    80002864:	0809a023          	sw	zero,128(s3)
    80002868:	6a02                	ld	s4,0(sp)
    8000286a:	b75d                	j	80002810 <itrunc+0x38>

000000008000286c <iput>:
{
    8000286c:	7179                	addi	sp,sp,-48
    8000286e:	f406                	sd	ra,40(sp)
    80002870:	f022                	sd	s0,32(sp)
    80002872:	ec26                	sd	s1,24(sp)
    80002874:	1800                	addi	s0,sp,48
    80002876:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002878:	00016517          	auipc	a0,0x16
    8000287c:	fa050513          	addi	a0,a0,-96 # 80018818 <itable>
    80002880:	28a030ef          	jal	80005b0a <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    80002884:	449c                	lw	a5,8(s1)
    80002886:	4705                	li	a4,1
    80002888:	00e78f63          	beq	a5,a4,800028a6 <iput+0x3a>
  ip->ref--;
    8000288c:	37fd                	addiw	a5,a5,-1
    8000288e:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002890:	00016517          	auipc	a0,0x16
    80002894:	f8850513          	addi	a0,a0,-120 # 80018818 <itable>
    80002898:	2fa030ef          	jal	80005b92 <release>
}
    8000289c:	70a2                	ld	ra,40(sp)
    8000289e:	7402                	ld	s0,32(sp)
    800028a0:	64e2                	ld	s1,24(sp)
    800028a2:	6145                	addi	sp,sp,48
    800028a4:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    800028a6:	40b8                	lw	a4,64(s1)
    800028a8:	d375                	beqz	a4,8000288c <iput+0x20>
    800028aa:	e84a                	sd	s2,16(sp)
    800028ac:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    800028ae:	0004aa03          	lw	s4,0(s1)
    800028b2:	0044a903          	lw	s2,4(s1)
  if (last) {
    800028b6:	04a49703          	lh	a4,74(s1)
    800028ba:	ef3d                	bnez	a4,80002938 <iput+0xcc>
    800028bc:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    800028be:	01048793          	addi	a5,s1,16
    800028c2:	89be                	mv	s3,a5
    800028c4:	853e                	mv	a0,a5
    800028c6:	3ab000ef          	jal	80003470 <acquiresleep>
    release(&itable.lock);
    800028ca:	00016517          	auipc	a0,0x16
    800028ce:	f4e50513          	addi	a0,a0,-178 # 80018818 <itable>
    800028d2:	2c0030ef          	jal	80005b92 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    800028d6:	8526                	mv	a0,s1
    800028d8:	f01ff0ef          	jal	800027d8 <itrunc>
    ip->valid = 0;
    800028dc:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800028e0:	854e                	mv	a0,s3
    800028e2:	3e3000ef          	jal	800034c4 <releasesleep>
    acquire(&itable.lock);
    800028e6:	00016517          	auipc	a0,0x16
    800028ea:	f3250513          	addi	a0,a0,-206 # 80018818 <itable>
    800028ee:	21c030ef          	jal	80005b0a <acquire>
  ip->ref--;
    800028f2:	449c                	lw	a5,8(s1)
    800028f4:	37fd                	addiw	a5,a5,-1
    800028f6:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800028f8:	00016517          	auipc	a0,0x16
    800028fc:	f2050513          	addi	a0,a0,-224 # 80018818 <itable>
    80002900:	292030ef          	jal	80005b92 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002904:	0049579b          	srliw	a5,s2,0x4
    80002908:	00016597          	auipc	a1,0x16
    8000290c:	f085a583          	lw	a1,-248(a1) # 80018810 <sb+0x18>
    80002910:	9dbd                	addw	a1,a1,a5
    80002912:	8552                	mv	a0,s4
    80002914:	f3eff0ef          	jal	80002052 <bread>
    80002918:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    8000291a:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    8000291e:	079a                	slli	a5,a5,0x6
    80002920:	97aa                	add	a5,a5,a0
    80002922:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    80002926:	1dd000ef          	jal	80003302 <log_write>
  brelse(bp);
    8000292a:	8526                	mv	a0,s1
    8000292c:	82fff0ef          	jal	8000215a <brelse>
}
    80002930:	6942                	ld	s2,16(sp)
    80002932:	69a2                	ld	s3,8(sp)
    80002934:	6a02                	ld	s4,0(sp)
    80002936:	b79d                	j	8000289c <iput+0x30>
    80002938:	6942                	ld	s2,16(sp)
    8000293a:	6a02                	ld	s4,0(sp)
    8000293c:	bf81                	j	8000288c <iput+0x20>

000000008000293e <iunlockput>:
{
    8000293e:	1101                	addi	sp,sp,-32
    80002940:	ec06                	sd	ra,24(sp)
    80002942:	e822                	sd	s0,16(sp)
    80002944:	e426                	sd	s1,8(sp)
    80002946:	1000                	addi	s0,sp,32
    80002948:	84aa                	mv	s1,a0
  iunlock(ip);
    8000294a:	e4fff0ef          	jal	80002798 <iunlock>
  iput(ip);
    8000294e:	8526                	mv	a0,s1
    80002950:	f1dff0ef          	jal	8000286c <iput>
}
    80002954:	60e2                	ld	ra,24(sp)
    80002956:	6442                	ld	s0,16(sp)
    80002958:	64a2                	ld	s1,8(sp)
    8000295a:	6105                	addi	sp,sp,32
    8000295c:	8082                	ret

000000008000295e <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    8000295e:	00016717          	auipc	a4,0x16
    80002962:	ea672703          	lw	a4,-346(a4) # 80018804 <sb+0xc>
    80002966:	4785                	li	a5,1
    80002968:	0ae7fe63          	bgeu	a5,a4,80002a24 <ireclaim+0xc6>
{
    8000296c:	7139                	addi	sp,sp,-64
    8000296e:	fc06                	sd	ra,56(sp)
    80002970:	f822                	sd	s0,48(sp)
    80002972:	f426                	sd	s1,40(sp)
    80002974:	f04a                	sd	s2,32(sp)
    80002976:	ec4e                	sd	s3,24(sp)
    80002978:	e852                	sd	s4,16(sp)
    8000297a:	e456                	sd	s5,8(sp)
    8000297c:	e05a                	sd	s6,0(sp)
    8000297e:	0080                	addi	s0,sp,64
    80002980:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002982:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002984:	00016a17          	auipc	s4,0x16
    80002988:	e74a0a13          	addi	s4,s4,-396 # 800187f8 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    8000298c:	00005b17          	auipc	s6,0x5
    80002990:	a9cb0b13          	addi	s6,s6,-1380 # 80007428 <etext+0x428>
    80002994:	a099                	j	800029da <ireclaim+0x7c>
    80002996:	85ce                	mv	a1,s3
    80002998:	855a                	mv	a0,s6
    8000299a:	3d5020ef          	jal	8000556e <printk>
      ip = iget(dev, inum);
    8000299e:	85ce                	mv	a1,s3
    800029a0:	8556                	mv	a0,s5
    800029a2:	ad7ff0ef          	jal	80002478 <iget>
    800029a6:	89aa                	mv	s3,a0
    brelse(bp);
    800029a8:	854a                	mv	a0,s2
    800029aa:	fb0ff0ef          	jal	8000215a <brelse>
    if (ip) {
    800029ae:	00098f63          	beqz	s3,800029cc <ireclaim+0x6e>
      begin_op();
    800029b2:	7a2000ef          	jal	80003154 <begin_op>
      ilock(ip);
    800029b6:	854e                	mv	a0,s3
    800029b8:	d33ff0ef          	jal	800026ea <ilock>
      iunlock(ip);
    800029bc:	854e                	mv	a0,s3
    800029be:	ddbff0ef          	jal	80002798 <iunlock>
      iput(ip);
    800029c2:	854e                	mv	a0,s3
    800029c4:	ea9ff0ef          	jal	8000286c <iput>
      end_op();
    800029c8:	019000ef          	jal	800031e0 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800029cc:	0485                	addi	s1,s1,1
    800029ce:	00ca2703          	lw	a4,12(s4)
    800029d2:	0004879b          	sext.w	a5,s1
    800029d6:	02e7fd63          	bgeu	a5,a4,80002a10 <ireclaim+0xb2>
    800029da:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800029de:	0044d593          	srli	a1,s1,0x4
    800029e2:	018a2783          	lw	a5,24(s4)
    800029e6:	9dbd                	addw	a1,a1,a5
    800029e8:	8556                	mv	a0,s5
    800029ea:	e68ff0ef          	jal	80002052 <bread>
    800029ee:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800029f0:	05850793          	addi	a5,a0,88
    800029f4:	00f9f713          	andi	a4,s3,15
    800029f8:	071a                	slli	a4,a4,0x6
    800029fa:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    800029fc:	00079703          	lh	a4,0(a5)
    80002a00:	c701                	beqz	a4,80002a08 <ireclaim+0xaa>
    80002a02:	00679783          	lh	a5,6(a5)
    80002a06:	dbc1                	beqz	a5,80002996 <ireclaim+0x38>
    brelse(bp);
    80002a08:	854a                	mv	a0,s2
    80002a0a:	f50ff0ef          	jal	8000215a <brelse>
    if (ip) {
    80002a0e:	bf7d                	j	800029cc <ireclaim+0x6e>
}
    80002a10:	70e2                	ld	ra,56(sp)
    80002a12:	7442                	ld	s0,48(sp)
    80002a14:	74a2                	ld	s1,40(sp)
    80002a16:	7902                	ld	s2,32(sp)
    80002a18:	69e2                	ld	s3,24(sp)
    80002a1a:	6a42                	ld	s4,16(sp)
    80002a1c:	6aa2                	ld	s5,8(sp)
    80002a1e:	6b02                	ld	s6,0(sp)
    80002a20:	6121                	addi	sp,sp,64
    80002a22:	8082                	ret
    80002a24:	8082                	ret

0000000080002a26 <fsinit>:
{
    80002a26:	1101                	addi	sp,sp,-32
    80002a28:	ec06                	sd	ra,24(sp)
    80002a2a:	e822                	sd	s0,16(sp)
    80002a2c:	e426                	sd	s1,8(sp)
    80002a2e:	e04a                	sd	s2,0(sp)
    80002a30:	1000                	addi	s0,sp,32
    80002a32:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80002a34:	4585                	li	a1,1
    80002a36:	e1cff0ef          	jal	80002052 <bread>
    80002a3a:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002a3c:	02000613          	li	a2,32
    80002a40:	05850593          	addi	a1,a0,88
    80002a44:	00016517          	auipc	a0,0x16
    80002a48:	db450513          	addi	a0,a0,-588 # 800187f8 <sb>
    80002a4c:	f72fd0ef          	jal	800001be <memmove>
  brelse(bp);
    80002a50:	8526                	mv	a0,s1
    80002a52:	f08ff0ef          	jal	8000215a <brelse>
  if (sb.magic != FSMAGIC)
    80002a56:	00016717          	auipc	a4,0x16
    80002a5a:	da272703          	lw	a4,-606(a4) # 800187f8 <sb>
    80002a5e:	102037b7          	lui	a5,0x10203
    80002a62:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002a66:	02f71263          	bne	a4,a5,80002a8a <fsinit+0x64>
  initlog(dev, &sb);
    80002a6a:	00016597          	auipc	a1,0x16
    80002a6e:	d8e58593          	addi	a1,a1,-626 # 800187f8 <sb>
    80002a72:	854a                	mv	a0,s2
    80002a74:	65e000ef          	jal	800030d2 <initlog>
  ireclaim(dev);
    80002a78:	854a                	mv	a0,s2
    80002a7a:	ee5ff0ef          	jal	8000295e <ireclaim>
}
    80002a7e:	60e2                	ld	ra,24(sp)
    80002a80:	6442                	ld	s0,16(sp)
    80002a82:	64a2                	ld	s1,8(sp)
    80002a84:	6902                	ld	s2,0(sp)
    80002a86:	6105                	addi	sp,sp,32
    80002a88:	8082                	ret
    panic("invalid file system");
    80002a8a:	00005517          	auipc	a0,0x5
    80002a8e:	9be50513          	addi	a0,a0,-1602 # 80007448 <etext+0x448>
    80002a92:	607020ef          	jal	80005898 <panic>

0000000080002a96 <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80002a96:	1141                	addi	sp,sp,-16
    80002a98:	e406                	sd	ra,8(sp)
    80002a9a:	e022                	sd	s0,0(sp)
    80002a9c:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80002a9e:	411c                	lw	a5,0(a0)
    80002aa0:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80002aa2:	415c                	lw	a5,4(a0)
    80002aa4:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80002aa6:	04451783          	lh	a5,68(a0)
    80002aaa:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80002aae:	04a51783          	lh	a5,74(a0)
    80002ab2:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80002ab6:	04c56783          	lwu	a5,76(a0)
    80002aba:	e99c                	sd	a5,16(a1)
}
    80002abc:	60a2                	ld	ra,8(sp)
    80002abe:	6402                	ld	s0,0(sp)
    80002ac0:	0141                	addi	sp,sp,16
    80002ac2:	8082                	ret

0000000080002ac4 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80002ac4:	457c                	lw	a5,76(a0)
    80002ac6:	0ed7e663          	bltu	a5,a3,80002bb2 <readi+0xee>
{
    80002aca:	7159                	addi	sp,sp,-112
    80002acc:	f486                	sd	ra,104(sp)
    80002ace:	f0a2                	sd	s0,96(sp)
    80002ad0:	eca6                	sd	s1,88(sp)
    80002ad2:	e0d2                	sd	s4,64(sp)
    80002ad4:	fc56                	sd	s5,56(sp)
    80002ad6:	f85a                	sd	s6,48(sp)
    80002ad8:	f45e                	sd	s7,40(sp)
    80002ada:	1880                	addi	s0,sp,112
    80002adc:	8b2a                	mv	s6,a0
    80002ade:	8bae                	mv	s7,a1
    80002ae0:	8a32                	mv	s4,a2
    80002ae2:	84b6                	mv	s1,a3
    80002ae4:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80002ae6:	9f35                	addw	a4,a4,a3
    return 0;
    80002ae8:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80002aea:	0ad76b63          	bltu	a4,a3,80002ba0 <readi+0xdc>
    80002aee:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80002af0:	00e7f463          	bgeu	a5,a4,80002af8 <readi+0x34>
    n = ip->size - off;
    80002af4:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002af8:	080a8b63          	beqz	s5,80002b8e <readi+0xca>
    80002afc:	e8ca                	sd	s2,80(sp)
    80002afe:	f062                	sd	s8,32(sp)
    80002b00:	ec66                	sd	s9,24(sp)
    80002b02:	e86a                	sd	s10,16(sp)
    80002b04:	e46e                	sd	s11,8(sp)
    80002b06:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80002b08:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80002b0c:	5c7d                	li	s8,-1
    80002b0e:	a80d                	j	80002b40 <readi+0x7c>
    80002b10:	020d1d93          	slli	s11,s10,0x20
    80002b14:	020ddd93          	srli	s11,s11,0x20
    80002b18:	05890613          	addi	a2,s2,88
    80002b1c:	86ee                	mv	a3,s11
    80002b1e:	963e                	add	a2,a2,a5
    80002b20:	85d2                	mv	a1,s4
    80002b22:	855e                	mv	a0,s7
    80002b24:	c41fe0ef          	jal	80001764 <either_copyout>
    80002b28:	05850363          	beq	a0,s8,80002b6e <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80002b2c:	854a                	mv	a0,s2
    80002b2e:	e2cff0ef          	jal	8000215a <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002b32:	013d09bb          	addw	s3,s10,s3
    80002b36:	009d04bb          	addw	s1,s10,s1
    80002b3a:	9a6e                	add	s4,s4,s11
    80002b3c:	0559f363          	bgeu	s3,s5,80002b82 <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80002b40:	00a4d59b          	srliw	a1,s1,0xa
    80002b44:	855a                	mv	a0,s6
    80002b46:	873ff0ef          	jal	800023b8 <bmap>
    80002b4a:	85aa                	mv	a1,a0
    if (addr == 0)
    80002b4c:	c139                	beqz	a0,80002b92 <readi+0xce>
    bp = bread(ip->dev, addr);
    80002b4e:	000b2503          	lw	a0,0(s6)
    80002b52:	d00ff0ef          	jal	80002052 <bread>
    80002b56:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80002b58:	3ff4f793          	andi	a5,s1,1023
    80002b5c:	40fc873b          	subw	a4,s9,a5
    80002b60:	413a86bb          	subw	a3,s5,s3
    80002b64:	8d3a                	mv	s10,a4
    80002b66:	fae6f5e3          	bgeu	a3,a4,80002b10 <readi+0x4c>
    80002b6a:	8d36                	mv	s10,a3
    80002b6c:	b755                	j	80002b10 <readi+0x4c>
      brelse(bp);
    80002b6e:	854a                	mv	a0,s2
    80002b70:	deaff0ef          	jal	8000215a <brelse>
      tot = -1;
    80002b74:	59fd                	li	s3,-1
      break;
    80002b76:	6946                	ld	s2,80(sp)
    80002b78:	7c02                	ld	s8,32(sp)
    80002b7a:	6ce2                	ld	s9,24(sp)
    80002b7c:	6d42                	ld	s10,16(sp)
    80002b7e:	6da2                	ld	s11,8(sp)
    80002b80:	a831                	j	80002b9c <readi+0xd8>
    80002b82:	6946                	ld	s2,80(sp)
    80002b84:	7c02                	ld	s8,32(sp)
    80002b86:	6ce2                	ld	s9,24(sp)
    80002b88:	6d42                	ld	s10,16(sp)
    80002b8a:	6da2                	ld	s11,8(sp)
    80002b8c:	a801                	j	80002b9c <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002b8e:	89d6                	mv	s3,s5
    80002b90:	a031                	j	80002b9c <readi+0xd8>
    80002b92:	6946                	ld	s2,80(sp)
    80002b94:	7c02                	ld	s8,32(sp)
    80002b96:	6ce2                	ld	s9,24(sp)
    80002b98:	6d42                	ld	s10,16(sp)
    80002b9a:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80002b9c:	854e                	mv	a0,s3
    80002b9e:	69a6                	ld	s3,72(sp)
}
    80002ba0:	70a6                	ld	ra,104(sp)
    80002ba2:	7406                	ld	s0,96(sp)
    80002ba4:	64e6                	ld	s1,88(sp)
    80002ba6:	6a06                	ld	s4,64(sp)
    80002ba8:	7ae2                	ld	s5,56(sp)
    80002baa:	7b42                	ld	s6,48(sp)
    80002bac:	7ba2                	ld	s7,40(sp)
    80002bae:	6165                	addi	sp,sp,112
    80002bb0:	8082                	ret
    return 0;
    80002bb2:	4501                	li	a0,0
}
    80002bb4:	8082                	ret

0000000080002bb6 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80002bb6:	457c                	lw	a5,76(a0)
    80002bb8:	0ed7ee63          	bltu	a5,a3,80002cb4 <writei+0xfe>
{
    80002bbc:	7159                	addi	sp,sp,-112
    80002bbe:	f486                	sd	ra,104(sp)
    80002bc0:	f0a2                	sd	s0,96(sp)
    80002bc2:	e8ca                	sd	s2,80(sp)
    80002bc4:	e0d2                	sd	s4,64(sp)
    80002bc6:	fc56                	sd	s5,56(sp)
    80002bc8:	f85a                	sd	s6,48(sp)
    80002bca:	f45e                	sd	s7,40(sp)
    80002bcc:	1880                	addi	s0,sp,112
    80002bce:	8aaa                	mv	s5,a0
    80002bd0:	8bae                	mv	s7,a1
    80002bd2:	8a32                	mv	s4,a2
    80002bd4:	8936                	mv	s2,a3
    80002bd6:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80002bd8:	00e687bb          	addw	a5,a3,a4
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80002bdc:	00043737          	lui	a4,0x43
    80002be0:	0cf76c63          	bltu	a4,a5,80002cb8 <writei+0x102>
    80002be4:	0cd7ea63          	bltu	a5,a3,80002cb8 <writei+0x102>
    80002be8:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002bea:	0a0b0d63          	beqz	s6,80002ca4 <writei+0xee>
    80002bee:	eca6                	sd	s1,88(sp)
    80002bf0:	f062                	sd	s8,32(sp)
    80002bf2:	ec66                	sd	s9,24(sp)
    80002bf4:	e86a                	sd	s10,16(sp)
    80002bf6:	e46e                	sd	s11,8(sp)
    80002bf8:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80002bfa:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80002bfe:	5c7d                	li	s8,-1
    80002c00:	a825                	j	80002c38 <writei+0x82>
    80002c02:	020d1d93          	slli	s11,s10,0x20
    80002c06:	020ddd93          	srli	s11,s11,0x20
    80002c0a:	05848513          	addi	a0,s1,88
    80002c0e:	86ee                	mv	a3,s11
    80002c10:	8652                	mv	a2,s4
    80002c12:	85de                	mv	a1,s7
    80002c14:	953e                	add	a0,a0,a5
    80002c16:	b9bfe0ef          	jal	800017b0 <either_copyin>
    80002c1a:	05850663          	beq	a0,s8,80002c66 <writei+0xb0>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80002c1e:	8526                	mv	a0,s1
    80002c20:	6e2000ef          	jal	80003302 <log_write>
    brelse(bp);
    80002c24:	8526                	mv	a0,s1
    80002c26:	d34ff0ef          	jal	8000215a <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002c2a:	013d09bb          	addw	s3,s10,s3
    80002c2e:	012d093b          	addw	s2,s10,s2
    80002c32:	9a6e                	add	s4,s4,s11
    80002c34:	0369ff63          	bgeu	s3,s6,80002c72 <writei+0xbc>
    uint addr = bmap(ip, off / BSIZE);
    80002c38:	00a9559b          	srliw	a1,s2,0xa
    80002c3c:	8556                	mv	a0,s5
    80002c3e:	f7aff0ef          	jal	800023b8 <bmap>
    80002c42:	85aa                	mv	a1,a0
    if (addr == 0)
    80002c44:	c51d                	beqz	a0,80002c72 <writei+0xbc>
    bp = bread(ip->dev, addr);
    80002c46:	000aa503          	lw	a0,0(s5)
    80002c4a:	c08ff0ef          	jal	80002052 <bread>
    80002c4e:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80002c50:	3ff97793          	andi	a5,s2,1023
    80002c54:	40fc873b          	subw	a4,s9,a5
    80002c58:	413b06bb          	subw	a3,s6,s3
    80002c5c:	8d3a                	mv	s10,a4
    80002c5e:	fae6f2e3          	bgeu	a3,a4,80002c02 <writei+0x4c>
    80002c62:	8d36                	mv	s10,a3
    80002c64:	bf79                	j	80002c02 <writei+0x4c>
      log_write(bp);
    80002c66:	8526                	mv	a0,s1
    80002c68:	69a000ef          	jal	80003302 <log_write>
      brelse(bp);
    80002c6c:	8526                	mv	a0,s1
    80002c6e:	cecff0ef          	jal	8000215a <brelse>
  }

  if (off > ip->size)
    80002c72:	04caa783          	lw	a5,76(s5)
    80002c76:	0327f963          	bgeu	a5,s2,80002ca8 <writei+0xf2>
    ip->size = off;
    80002c7a:	052aa623          	sw	s2,76(s5)
    80002c7e:	64e6                	ld	s1,88(sp)
    80002c80:	7c02                	ld	s8,32(sp)
    80002c82:	6ce2                	ld	s9,24(sp)
    80002c84:	6d42                	ld	s10,16(sp)
    80002c86:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80002c88:	8556                	mv	a0,s5
    80002c8a:	9adff0ef          	jal	80002636 <iupdate>

  return tot;
    80002c8e:	854e                	mv	a0,s3
    80002c90:	69a6                	ld	s3,72(sp)
}
    80002c92:	70a6                	ld	ra,104(sp)
    80002c94:	7406                	ld	s0,96(sp)
    80002c96:	6946                	ld	s2,80(sp)
    80002c98:	6a06                	ld	s4,64(sp)
    80002c9a:	7ae2                	ld	s5,56(sp)
    80002c9c:	7b42                	ld	s6,48(sp)
    80002c9e:	7ba2                	ld	s7,40(sp)
    80002ca0:	6165                	addi	sp,sp,112
    80002ca2:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002ca4:	89da                	mv	s3,s6
    80002ca6:	b7cd                	j	80002c88 <writei+0xd2>
    80002ca8:	64e6                	ld	s1,88(sp)
    80002caa:	7c02                	ld	s8,32(sp)
    80002cac:	6ce2                	ld	s9,24(sp)
    80002cae:	6d42                	ld	s10,16(sp)
    80002cb0:	6da2                	ld	s11,8(sp)
    80002cb2:	bfd9                	j	80002c88 <writei+0xd2>
    return -1;
    80002cb4:	557d                	li	a0,-1
}
    80002cb6:	8082                	ret
    return -1;
    80002cb8:	557d                	li	a0,-1
    80002cba:	bfe1                	j	80002c92 <writei+0xdc>

0000000080002cbc <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80002cbc:	1141                	addi	sp,sp,-16
    80002cbe:	e406                	sd	ra,8(sp)
    80002cc0:	e022                	sd	s0,0(sp)
    80002cc2:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80002cc4:	4639                	li	a2,14
    80002cc6:	d6cfd0ef          	jal	80000232 <strncmp>
}
    80002cca:	60a2                	ld	ra,8(sp)
    80002ccc:	6402                	ld	s0,0(sp)
    80002cce:	0141                	addi	sp,sp,16
    80002cd0:	8082                	ret

0000000080002cd2 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80002cd2:	711d                	addi	sp,sp,-96
    80002cd4:	ec86                	sd	ra,88(sp)
    80002cd6:	e8a2                	sd	s0,80(sp)
    80002cd8:	e4a6                	sd	s1,72(sp)
    80002cda:	e0ca                	sd	s2,64(sp)
    80002cdc:	fc4e                	sd	s3,56(sp)
    80002cde:	f852                	sd	s4,48(sp)
    80002ce0:	f456                	sd	s5,40(sp)
    80002ce2:	f05a                	sd	s6,32(sp)
    80002ce4:	ec5e                	sd	s7,24(sp)
    80002ce6:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80002ce8:	04451703          	lh	a4,68(a0)
    80002cec:	4785                	li	a5,1
    80002cee:	00f71f63          	bne	a4,a5,80002d0c <dirlookup+0x3a>
    80002cf2:	892a                	mv	s2,a0
    80002cf4:	8aae                	mv	s5,a1
    80002cf6:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002cf8:	457c                	lw	a5,76(a0)
    80002cfa:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002cfc:	fa040a13          	addi	s4,s0,-96
    80002d00:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80002d02:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80002d06:	4501                	li	a0,0
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002d08:	e39d                	bnez	a5,80002d2e <dirlookup+0x5c>
    80002d0a:	a8b9                	j	80002d68 <dirlookup+0x96>
    panic("dirlookup not DIR");
    80002d0c:	00004517          	auipc	a0,0x4
    80002d10:	75450513          	addi	a0,a0,1876 # 80007460 <etext+0x460>
    80002d14:	385020ef          	jal	80005898 <panic>
      panic("dirlookup read");
    80002d18:	00004517          	auipc	a0,0x4
    80002d1c:	76050513          	addi	a0,a0,1888 # 80007478 <etext+0x478>
    80002d20:	379020ef          	jal	80005898 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002d24:	24c1                	addiw	s1,s1,16
    80002d26:	04c92783          	lw	a5,76(s2)
    80002d2a:	02f4fe63          	bgeu	s1,a5,80002d66 <dirlookup+0x94>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002d2e:	874e                	mv	a4,s3
    80002d30:	86a6                	mv	a3,s1
    80002d32:	8652                	mv	a2,s4
    80002d34:	4581                	li	a1,0
    80002d36:	854a                	mv	a0,s2
    80002d38:	d8dff0ef          	jal	80002ac4 <readi>
    80002d3c:	fd351ee3          	bne	a0,s3,80002d18 <dirlookup+0x46>
    if (de.inum == 0)
    80002d40:	fa045783          	lhu	a5,-96(s0)
    80002d44:	d3e5                	beqz	a5,80002d24 <dirlookup+0x52>
    if (namecmp(name, de.name) == 0) {
    80002d46:	85da                	mv	a1,s6
    80002d48:	8556                	mv	a0,s5
    80002d4a:	f73ff0ef          	jal	80002cbc <namecmp>
    80002d4e:	f979                	bnez	a0,80002d24 <dirlookup+0x52>
      if (poff)
    80002d50:	000b8463          	beqz	s7,80002d58 <dirlookup+0x86>
        *poff = off;
    80002d54:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80002d58:	fa045583          	lhu	a1,-96(s0)
    80002d5c:	00092503          	lw	a0,0(s2)
    80002d60:	f18ff0ef          	jal	80002478 <iget>
    80002d64:	a011                	j	80002d68 <dirlookup+0x96>
  return 0;
    80002d66:	4501                	li	a0,0
}
    80002d68:	60e6                	ld	ra,88(sp)
    80002d6a:	6446                	ld	s0,80(sp)
    80002d6c:	64a6                	ld	s1,72(sp)
    80002d6e:	6906                	ld	s2,64(sp)
    80002d70:	79e2                	ld	s3,56(sp)
    80002d72:	7a42                	ld	s4,48(sp)
    80002d74:	7aa2                	ld	s5,40(sp)
    80002d76:	7b02                	ld	s6,32(sp)
    80002d78:	6be2                	ld	s7,24(sp)
    80002d7a:	6125                	addi	sp,sp,96
    80002d7c:	8082                	ret

0000000080002d7e <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80002d7e:	711d                	addi	sp,sp,-96
    80002d80:	ec86                	sd	ra,88(sp)
    80002d82:	e8a2                	sd	s0,80(sp)
    80002d84:	e4a6                	sd	s1,72(sp)
    80002d86:	e0ca                	sd	s2,64(sp)
    80002d88:	fc4e                	sd	s3,56(sp)
    80002d8a:	f852                	sd	s4,48(sp)
    80002d8c:	f456                	sd	s5,40(sp)
    80002d8e:	f05a                	sd	s6,32(sp)
    80002d90:	ec5e                	sd	s7,24(sp)
    80002d92:	e862                	sd	s8,16(sp)
    80002d94:	e466                	sd	s9,8(sp)
    80002d96:	e06a                	sd	s10,0(sp)
    80002d98:	1080                	addi	s0,sp,96
    80002d9a:	84aa                	mv	s1,a0
    80002d9c:	8b2e                	mv	s6,a1
    80002d9e:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80002da0:	00054703          	lbu	a4,0(a0)
    80002da4:	02f00793          	li	a5,47
    80002da8:	00f70f63          	beq	a4,a5,80002dc6 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80002dac:	812fe0ef          	jal	80000dbe <myproc>
    80002db0:	15053503          	ld	a0,336(a0)
    80002db4:	901ff0ef          	jal	800026b4 <idup>
    80002db8:	8a2a                	mv	s4,a0
  while (*path == '/')
    80002dba:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80002dbe:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80002dc0:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80002dc2:	4b85                	li	s7,1
    80002dc4:	a07d                	j	80002e72 <namex+0xf4>
    ip = iget(ROOTDEV, ROOTINO);
    80002dc6:	4585                	li	a1,1
    80002dc8:	852e                	mv	a0,a1
    80002dca:	eaeff0ef          	jal	80002478 <iget>
    80002dce:	8a2a                	mv	s4,a0
    80002dd0:	b7ed                	j	80002dba <namex+0x3c>
      iunlockput(ip);
    80002dd2:	8552                	mv	a0,s4
    80002dd4:	b6bff0ef          	jal	8000293e <iunlockput>
      return 0;
    80002dd8:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80002dda:	8552                	mv	a0,s4
    80002ddc:	60e6                	ld	ra,88(sp)
    80002dde:	6446                	ld	s0,80(sp)
    80002de0:	64a6                	ld	s1,72(sp)
    80002de2:	6906                	ld	s2,64(sp)
    80002de4:	79e2                	ld	s3,56(sp)
    80002de6:	7a42                	ld	s4,48(sp)
    80002de8:	7aa2                	ld	s5,40(sp)
    80002dea:	7b02                	ld	s6,32(sp)
    80002dec:	6be2                	ld	s7,24(sp)
    80002dee:	6c42                	ld	s8,16(sp)
    80002df0:	6ca2                	ld	s9,8(sp)
    80002df2:	6d02                	ld	s10,0(sp)
    80002df4:	6125                	addi	sp,sp,96
    80002df6:	8082                	ret
      iunlockput(ip);
    80002df8:	8552                	mv	a0,s4
    80002dfa:	b45ff0ef          	jal	8000293e <iunlockput>
      return 0;
    80002dfe:	4a01                	li	s4,0
    80002e00:	bfe9                	j	80002dda <namex+0x5c>
      iunlock(ip);
    80002e02:	8552                	mv	a0,s4
    80002e04:	995ff0ef          	jal	80002798 <iunlock>
      return ip;
    80002e08:	bfc9                	j	80002dda <namex+0x5c>
      iunlockput(ip);
    80002e0a:	8552                	mv	a0,s4
    80002e0c:	b33ff0ef          	jal	8000293e <iunlockput>
      return 0;
    80002e10:	8a4a                	mv	s4,s2
    80002e12:	b7e1                	j	80002dda <namex+0x5c>
  len = path - s;
    80002e14:	40990633          	sub	a2,s2,s1
    80002e18:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80002e1c:	09ac5763          	bge	s8,s10,80002eaa <namex+0x12c>
    memmove(name, s, DIRSIZ);
    80002e20:	8666                	mv	a2,s9
    80002e22:	85a6                	mv	a1,s1
    80002e24:	8556                	mv	a0,s5
    80002e26:	b98fd0ef          	jal	800001be <memmove>
    80002e2a:	84ca                	mv	s1,s2
  while (*path == '/')
    80002e2c:	0004c783          	lbu	a5,0(s1)
    80002e30:	01379763          	bne	a5,s3,80002e3e <namex+0xc0>
    path++;
    80002e34:	0485                	addi	s1,s1,1
  while (*path == '/')
    80002e36:	0004c783          	lbu	a5,0(s1)
    80002e3a:	ff378de3          	beq	a5,s3,80002e34 <namex+0xb6>
    ilock(ip);
    80002e3e:	8552                	mv	a0,s4
    80002e40:	8abff0ef          	jal	800026ea <ilock>
    if (ip->type != T_DIR) {
    80002e44:	044a1783          	lh	a5,68(s4)
    80002e48:	f97795e3          	bne	a5,s7,80002dd2 <namex+0x54>
    if (ip->nlink == 0) {
    80002e4c:	04aa1783          	lh	a5,74(s4)
    80002e50:	d7c5                	beqz	a5,80002df8 <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80002e52:	000b0563          	beqz	s6,80002e5c <namex+0xde>
    80002e56:	0004c783          	lbu	a5,0(s1)
    80002e5a:	d7c5                	beqz	a5,80002e02 <namex+0x84>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80002e5c:	4601                	li	a2,0
    80002e5e:	85d6                	mv	a1,s5
    80002e60:	8552                	mv	a0,s4
    80002e62:	e71ff0ef          	jal	80002cd2 <dirlookup>
    80002e66:	892a                	mv	s2,a0
    80002e68:	d14d                	beqz	a0,80002e0a <namex+0x8c>
    iunlockput(ip);
    80002e6a:	8552                	mv	a0,s4
    80002e6c:	ad3ff0ef          	jal	8000293e <iunlockput>
    ip = next;
    80002e70:	8a4a                	mv	s4,s2
  while (*path == '/')
    80002e72:	0004c783          	lbu	a5,0(s1)
    80002e76:	01379763          	bne	a5,s3,80002e84 <namex+0x106>
    path++;
    80002e7a:	0485                	addi	s1,s1,1
  while (*path == '/')
    80002e7c:	0004c783          	lbu	a5,0(s1)
    80002e80:	ff378de3          	beq	a5,s3,80002e7a <namex+0xfc>
  if (*path == 0)
    80002e84:	cf8d                	beqz	a5,80002ebe <namex+0x140>
  while (*path != '/' && *path != 0)
    80002e86:	0004c783          	lbu	a5,0(s1)
    80002e8a:	fd178713          	addi	a4,a5,-47
    80002e8e:	cb19                	beqz	a4,80002ea4 <namex+0x126>
    80002e90:	cb91                	beqz	a5,80002ea4 <namex+0x126>
    80002e92:	8926                	mv	s2,s1
    path++;
    80002e94:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80002e96:	00094783          	lbu	a5,0(s2)
    80002e9a:	fd178713          	addi	a4,a5,-47
    80002e9e:	db3d                	beqz	a4,80002e14 <namex+0x96>
    80002ea0:	fbf5                	bnez	a5,80002e94 <namex+0x116>
    80002ea2:	bf8d                	j	80002e14 <namex+0x96>
    80002ea4:	8926                	mv	s2,s1
  len = path - s;
    80002ea6:	4d01                	li	s10,0
    80002ea8:	4601                	li	a2,0
    memmove(name, s, len);
    80002eaa:	2601                	sext.w	a2,a2
    80002eac:	85a6                	mv	a1,s1
    80002eae:	8556                	mv	a0,s5
    80002eb0:	b0efd0ef          	jal	800001be <memmove>
    name[len] = 0;
    80002eb4:	9d56                	add	s10,s10,s5
    80002eb6:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffdba10>
    80002eba:	84ca                	mv	s1,s2
    80002ebc:	bf85                	j	80002e2c <namex+0xae>
  if (nameiparent) {
    80002ebe:	f00b0ee3          	beqz	s6,80002dda <namex+0x5c>
    iput(ip);
    80002ec2:	8552                	mv	a0,s4
    80002ec4:	9a9ff0ef          	jal	8000286c <iput>
    return 0;
    80002ec8:	4a01                	li	s4,0
    80002eca:	bf01                	j	80002dda <namex+0x5c>

0000000080002ecc <dirlink>:
{
    80002ecc:	715d                	addi	sp,sp,-80
    80002ece:	e486                	sd	ra,72(sp)
    80002ed0:	e0a2                	sd	s0,64(sp)
    80002ed2:	f84a                	sd	s2,48(sp)
    80002ed4:	ec56                	sd	s5,24(sp)
    80002ed6:	e85a                	sd	s6,16(sp)
    80002ed8:	0880                	addi	s0,sp,80
    80002eda:	892a                	mv	s2,a0
    80002edc:	8aae                	mv	s5,a1
    80002ede:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80002ee0:	4601                	li	a2,0
    80002ee2:	df1ff0ef          	jal	80002cd2 <dirlookup>
    80002ee6:	ed1d                	bnez	a0,80002f24 <dirlink+0x58>
    80002ee8:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002eea:	04c92483          	lw	s1,76(s2)
    80002eee:	c4b9                	beqz	s1,80002f3c <dirlink+0x70>
    80002ef0:	f44e                	sd	s3,40(sp)
    80002ef2:	f052                	sd	s4,32(sp)
    80002ef4:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002ef6:	fb040a13          	addi	s4,s0,-80
    80002efa:	49c1                	li	s3,16
    80002efc:	874e                	mv	a4,s3
    80002efe:	86a6                	mv	a3,s1
    80002f00:	8652                	mv	a2,s4
    80002f02:	4581                	li	a1,0
    80002f04:	854a                	mv	a0,s2
    80002f06:	bbfff0ef          	jal	80002ac4 <readi>
    80002f0a:	03351163          	bne	a0,s3,80002f2c <dirlink+0x60>
    if (de.inum == 0)
    80002f0e:	fb045783          	lhu	a5,-80(s0)
    80002f12:	c39d                	beqz	a5,80002f38 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002f14:	24c1                	addiw	s1,s1,16
    80002f16:	04c92783          	lw	a5,76(s2)
    80002f1a:	fef4e1e3          	bltu	s1,a5,80002efc <dirlink+0x30>
    80002f1e:	79a2                	ld	s3,40(sp)
    80002f20:	7a02                	ld	s4,32(sp)
    80002f22:	a829                	j	80002f3c <dirlink+0x70>
    iput(ip);
    80002f24:	949ff0ef          	jal	8000286c <iput>
    return -1;
    80002f28:	557d                	li	a0,-1
    80002f2a:	a83d                	j	80002f68 <dirlink+0x9c>
      panic("dirlink read");
    80002f2c:	00004517          	auipc	a0,0x4
    80002f30:	55c50513          	addi	a0,a0,1372 # 80007488 <etext+0x488>
    80002f34:	165020ef          	jal	80005898 <panic>
    80002f38:	79a2                	ld	s3,40(sp)
    80002f3a:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80002f3c:	4639                	li	a2,14
    80002f3e:	85d6                	mv	a1,s5
    80002f40:	fb240513          	addi	a0,s0,-78
    80002f44:	b28fd0ef          	jal	8000026c <strncpy>
  de.inum = inum;
    80002f48:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002f4c:	4741                	li	a4,16
    80002f4e:	86a6                	mv	a3,s1
    80002f50:	fb040613          	addi	a2,s0,-80
    80002f54:	4581                	li	a1,0
    80002f56:	854a                	mv	a0,s2
    80002f58:	c5fff0ef          	jal	80002bb6 <writei>
    80002f5c:	1541                	addi	a0,a0,-16
    80002f5e:	00a03533          	snez	a0,a0
    80002f62:	40a0053b          	negw	a0,a0
    80002f66:	74e2                	ld	s1,56(sp)
}
    80002f68:	60a6                	ld	ra,72(sp)
    80002f6a:	6406                	ld	s0,64(sp)
    80002f6c:	7942                	ld	s2,48(sp)
    80002f6e:	6ae2                	ld	s5,24(sp)
    80002f70:	6b42                	ld	s6,16(sp)
    80002f72:	6161                	addi	sp,sp,80
    80002f74:	8082                	ret

0000000080002f76 <namei>:

struct inode *
namei(char *path)
{
    80002f76:	1101                	addi	sp,sp,-32
    80002f78:	ec06                	sd	ra,24(sp)
    80002f7a:	e822                	sd	s0,16(sp)
    80002f7c:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80002f7e:	fe040613          	addi	a2,s0,-32
    80002f82:	4581                	li	a1,0
    80002f84:	dfbff0ef          	jal	80002d7e <namex>
}
    80002f88:	60e2                	ld	ra,24(sp)
    80002f8a:	6442                	ld	s0,16(sp)
    80002f8c:	6105                	addi	sp,sp,32
    80002f8e:	8082                	ret

0000000080002f90 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80002f90:	1141                	addi	sp,sp,-16
    80002f92:	e406                	sd	ra,8(sp)
    80002f94:	e022                	sd	s0,0(sp)
    80002f96:	0800                	addi	s0,sp,16
    80002f98:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80002f9a:	4585                	li	a1,1
    80002f9c:	de3ff0ef          	jal	80002d7e <namex>
}
    80002fa0:	60a2                	ld	ra,8(sp)
    80002fa2:	6402                	ld	s0,0(sp)
    80002fa4:	0141                	addi	sp,sp,16
    80002fa6:	8082                	ret

0000000080002fa8 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80002fa8:	1101                	addi	sp,sp,-32
    80002faa:	ec06                	sd	ra,24(sp)
    80002fac:	e822                	sd	s0,16(sp)
    80002fae:	e426                	sd	s1,8(sp)
    80002fb0:	e04a                	sd	s2,0(sp)
    80002fb2:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80002fb4:	00017917          	auipc	s2,0x17
    80002fb8:	30c90913          	addi	s2,s2,780 # 8001a2c0 <log>
    80002fbc:	01892583          	lw	a1,24(s2)
    80002fc0:	02492503          	lw	a0,36(s2)
    80002fc4:	88eff0ef          	jal	80002052 <bread>
    80002fc8:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    80002fca:	02c92603          	lw	a2,44(s2)
    80002fce:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80002fd0:	00c05f63          	blez	a2,80002fee <write_head+0x46>
    80002fd4:	00017717          	auipc	a4,0x17
    80002fd8:	31c70713          	addi	a4,a4,796 # 8001a2f0 <log+0x30>
    80002fdc:	87aa                	mv	a5,a0
    80002fde:	060a                	slli	a2,a2,0x2
    80002fe0:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80002fe2:	4314                	lw	a3,0(a4)
    80002fe4:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80002fe6:	0711                	addi	a4,a4,4
    80002fe8:	0791                	addi	a5,a5,4
    80002fea:	fec79ce3          	bne	a5,a2,80002fe2 <write_head+0x3a>
  }
  bwrite(buf);
    80002fee:	8526                	mv	a0,s1
    80002ff0:	938ff0ef          	jal	80002128 <bwrite>
  brelse(buf);
    80002ff4:	8526                	mv	a0,s1
    80002ff6:	964ff0ef          	jal	8000215a <brelse>
}
    80002ffa:	60e2                	ld	ra,24(sp)
    80002ffc:	6442                	ld	s0,16(sp)
    80002ffe:	64a2                	ld	s1,8(sp)
    80003000:	6902                	ld	s2,0(sp)
    80003002:	6105                	addi	sp,sp,32
    80003004:	8082                	ret

0000000080003006 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003006:	00017797          	auipc	a5,0x17
    8000300a:	2e67a783          	lw	a5,742(a5) # 8001a2ec <log+0x2c>
    8000300e:	0cf05163          	blez	a5,800030d0 <install_trans+0xca>
{
    80003012:	715d                	addi	sp,sp,-80
    80003014:	e486                	sd	ra,72(sp)
    80003016:	e0a2                	sd	s0,64(sp)
    80003018:	fc26                	sd	s1,56(sp)
    8000301a:	f84a                	sd	s2,48(sp)
    8000301c:	f44e                	sd	s3,40(sp)
    8000301e:	f052                	sd	s4,32(sp)
    80003020:	ec56                	sd	s5,24(sp)
    80003022:	e85a                	sd	s6,16(sp)
    80003024:	e45e                	sd	s7,8(sp)
    80003026:	e062                	sd	s8,0(sp)
    80003028:	0880                	addi	s0,sp,80
    8000302a:	8b2a                	mv	s6,a0
    8000302c:	00017a97          	auipc	s5,0x17
    80003030:	2c4a8a93          	addi	s5,s5,708 # 8001a2f0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003034:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003036:	00004c17          	auipc	s8,0x4
    8000303a:	462c0c13          	addi	s8,s8,1122 # 80007498 <etext+0x498>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    8000303e:	00017a17          	auipc	s4,0x17
    80003042:	282a0a13          	addi	s4,s4,642 # 8001a2c0 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003046:	40000b93          	li	s7,1024
    8000304a:	a025                	j	80003072 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    8000304c:	000aa603          	lw	a2,0(s5)
    80003050:	85ce                	mv	a1,s3
    80003052:	8562                	mv	a0,s8
    80003054:	51a020ef          	jal	8000556e <printk>
    80003058:	a839                	j	80003076 <install_trans+0x70>
    brelse(lbuf);
    8000305a:	854a                	mv	a0,s2
    8000305c:	8feff0ef          	jal	8000215a <brelse>
    brelse(dbuf);
    80003060:	8526                	mv	a0,s1
    80003062:	8f8ff0ef          	jal	8000215a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003066:	2985                	addiw	s3,s3,1
    80003068:	0a91                	addi	s5,s5,4
    8000306a:	02ca2783          	lw	a5,44(s4)
    8000306e:	04f9d563          	bge	s3,a5,800030b8 <install_trans+0xb2>
    if (recovering) {
    80003072:	fc0b1de3          	bnez	s6,8000304c <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003076:	018a2583          	lw	a1,24(s4)
    8000307a:	013585bb          	addw	a1,a1,s3
    8000307e:	2585                	addiw	a1,a1,1
    80003080:	024a2503          	lw	a0,36(s4)
    80003084:	fcffe0ef          	jal	80002052 <bread>
    80003088:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    8000308a:	000aa583          	lw	a1,0(s5)
    8000308e:	024a2503          	lw	a0,36(s4)
    80003092:	fc1fe0ef          	jal	80002052 <bread>
    80003096:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003098:	865e                	mv	a2,s7
    8000309a:	05890593          	addi	a1,s2,88
    8000309e:	05850513          	addi	a0,a0,88
    800030a2:	91cfd0ef          	jal	800001be <memmove>
    bwrite(dbuf);                           // write dst to disk
    800030a6:	8526                	mv	a0,s1
    800030a8:	880ff0ef          	jal	80002128 <bwrite>
    if (recovering == 0)
    800030ac:	fa0b17e3          	bnez	s6,8000305a <install_trans+0x54>
      bunpin(dbuf);
    800030b0:	8526                	mv	a0,s1
    800030b2:	960ff0ef          	jal	80002212 <bunpin>
    800030b6:	b755                	j	8000305a <install_trans+0x54>
}
    800030b8:	60a6                	ld	ra,72(sp)
    800030ba:	6406                	ld	s0,64(sp)
    800030bc:	74e2                	ld	s1,56(sp)
    800030be:	7942                	ld	s2,48(sp)
    800030c0:	79a2                	ld	s3,40(sp)
    800030c2:	7a02                	ld	s4,32(sp)
    800030c4:	6ae2                	ld	s5,24(sp)
    800030c6:	6b42                	ld	s6,16(sp)
    800030c8:	6ba2                	ld	s7,8(sp)
    800030ca:	6c02                	ld	s8,0(sp)
    800030cc:	6161                	addi	sp,sp,80
    800030ce:	8082                	ret
    800030d0:	8082                	ret

00000000800030d2 <initlog>:
{
    800030d2:	7179                	addi	sp,sp,-48
    800030d4:	f406                	sd	ra,40(sp)
    800030d6:	f022                	sd	s0,32(sp)
    800030d8:	ec26                	sd	s1,24(sp)
    800030da:	e84a                	sd	s2,16(sp)
    800030dc:	e44e                	sd	s3,8(sp)
    800030de:	1800                	addi	s0,sp,48
    800030e0:	84aa                	mv	s1,a0
    800030e2:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    800030e4:	00017917          	auipc	s2,0x17
    800030e8:	1dc90913          	addi	s2,s2,476 # 8001a2c0 <log>
    800030ec:	00004597          	auipc	a1,0x4
    800030f0:	3cc58593          	addi	a1,a1,972 # 800074b8 <etext+0x4b8>
    800030f4:	854a                	mv	a0,s2
    800030f6:	195020ef          	jal	80005a8a <initlock>
  log.start = sb->logstart;
    800030fa:	0149a583          	lw	a1,20(s3)
    800030fe:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003102:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003106:	8526                	mv	a0,s1
    80003108:	f4bfe0ef          	jal	80002052 <bread>
  log.lh.n = lh->n;
    8000310c:	4d30                	lw	a2,88(a0)
    8000310e:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003112:	00c05f63          	blez	a2,80003130 <initlog+0x5e>
    80003116:	87aa                	mv	a5,a0
    80003118:	00017717          	auipc	a4,0x17
    8000311c:	1d870713          	addi	a4,a4,472 # 8001a2f0 <log+0x30>
    80003120:	060a                	slli	a2,a2,0x2
    80003122:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003124:	4ff4                	lw	a3,92(a5)
    80003126:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003128:	0791                	addi	a5,a5,4
    8000312a:	0711                	addi	a4,a4,4
    8000312c:	fec79ce3          	bne	a5,a2,80003124 <initlog+0x52>
  brelse(buf);
    80003130:	82aff0ef          	jal	8000215a <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003134:	4505                	li	a0,1
    80003136:	ed1ff0ef          	jal	80003006 <install_trans>
  log.lh.n = 0;
    8000313a:	00017797          	auipc	a5,0x17
    8000313e:	1a07a923          	sw	zero,434(a5) # 8001a2ec <log+0x2c>
  write_head(); // clear the log
    80003142:	e67ff0ef          	jal	80002fa8 <write_head>
}
    80003146:	70a2                	ld	ra,40(sp)
    80003148:	7402                	ld	s0,32(sp)
    8000314a:	64e2                	ld	s1,24(sp)
    8000314c:	6942                	ld	s2,16(sp)
    8000314e:	69a2                	ld	s3,8(sp)
    80003150:	6145                	addi	sp,sp,48
    80003152:	8082                	ret

0000000080003154 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003154:	1101                	addi	sp,sp,-32
    80003156:	ec06                	sd	ra,24(sp)
    80003158:	e822                	sd	s0,16(sp)
    8000315a:	e426                	sd	s1,8(sp)
    8000315c:	e04a                	sd	s2,0(sp)
    8000315e:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003160:	00017517          	auipc	a0,0x17
    80003164:	16050513          	addi	a0,a0,352 # 8001a2c0 <log>
    80003168:	1a3020ef          	jal	80005b0a <acquire>
  while (1) {
    if (log.committing) {
    8000316c:	00017497          	auipc	s1,0x17
    80003170:	15448493          	addi	s1,s1,340 # 8001a2c0 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003174:	4979                	li	s2,30
    80003176:	a821                	j	8000318e <begin_op+0x3a>
      sleep_prepare(&log);
    80003178:	8526                	mv	a0,s1
    8000317a:	a5efe0ef          	jal	800013d8 <sleep_prepare>
      release(&log.lock);
    8000317e:	8526                	mv	a0,s1
    80003180:	213020ef          	jal	80005b92 <release>
      sleep();
    80003184:	a90fe0ef          	jal	80001414 <sleep>
      acquire(&log.lock);
    80003188:	8526                	mv	a0,s1
    8000318a:	181020ef          	jal	80005b0a <acquire>
    if (log.committing) {
    8000318e:	509c                	lw	a5,32(s1)
    80003190:	f7e5                	bnez	a5,80003178 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003192:	4cd8                	lw	a4,28(s1)
    80003194:	2705                	addiw	a4,a4,1
    80003196:	0027179b          	slliw	a5,a4,0x2
    8000319a:	9fb9                	addw	a5,a5,a4
    8000319c:	0017979b          	slliw	a5,a5,0x1
    800031a0:	54d4                	lw	a3,44(s1)
    800031a2:	9fb5                	addw	a5,a5,a3
    800031a4:	00f95e63          	bge	s2,a5,800031c0 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    800031a8:	8526                	mv	a0,s1
    800031aa:	a2efe0ef          	jal	800013d8 <sleep_prepare>
      release(&log.lock);
    800031ae:	8526                	mv	a0,s1
    800031b0:	1e3020ef          	jal	80005b92 <release>
      sleep();
    800031b4:	a60fe0ef          	jal	80001414 <sleep>
      acquire(&log.lock);
    800031b8:	8526                	mv	a0,s1
    800031ba:	151020ef          	jal	80005b0a <acquire>
    800031be:	bfc1                	j	8000318e <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    800031c0:	00017797          	auipc	a5,0x17
    800031c4:	10e7ae23          	sw	a4,284(a5) # 8001a2dc <log+0x1c>
      release(&log.lock);
    800031c8:	00017517          	auipc	a0,0x17
    800031cc:	0f850513          	addi	a0,a0,248 # 8001a2c0 <log>
    800031d0:	1c3020ef          	jal	80005b92 <release>
      break;
    }
  }
}
    800031d4:	60e2                	ld	ra,24(sp)
    800031d6:	6442                	ld	s0,16(sp)
    800031d8:	64a2                	ld	s1,8(sp)
    800031da:	6902                	ld	s2,0(sp)
    800031dc:	6105                	addi	sp,sp,32
    800031de:	8082                	ret

00000000800031e0 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    800031e0:	7139                	addi	sp,sp,-64
    800031e2:	fc06                	sd	ra,56(sp)
    800031e4:	f822                	sd	s0,48(sp)
    800031e6:	f426                	sd	s1,40(sp)
    800031e8:	f04a                	sd	s2,32(sp)
    800031ea:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    800031ec:	00017497          	auipc	s1,0x17
    800031f0:	0d448493          	addi	s1,s1,212 # 8001a2c0 <log>
    800031f4:	8526                	mv	a0,s1
    800031f6:	115020ef          	jal	80005b0a <acquire>
  log.outstanding -= 1;
    800031fa:	4cdc                	lw	a5,28(s1)
    800031fc:	37fd                	addiw	a5,a5,-1
    800031fe:	893e                	mv	s2,a5
    80003200:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    80003202:	509c                	lw	a5,32(s1)
    80003204:	e3b1                	bnez	a5,80003248 <end_op+0x68>
    panic("log.committing");
  if (log.outstanding == 0) {
    80003206:	04091a63          	bnez	s2,8000325a <end_op+0x7a>
    do_commit = 1;
    log.committing = 1;
    8000320a:	00017497          	auipc	s1,0x17
    8000320e:	0b648493          	addi	s1,s1,182 # 8001a2c0 <log>
    80003212:	4785                	li	a5,1
    80003214:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003216:	8526                	mv	a0,s1
    80003218:	17b020ef          	jal	80005b92 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    8000321c:	54dc                	lw	a5,44(s1)
    8000321e:	06f04063          	bgtz	a5,8000327e <end_op+0x9e>
    acquire(&log.lock);
    80003222:	00017497          	auipc	s1,0x17
    80003226:	09e48493          	addi	s1,s1,158 # 8001a2c0 <log>
    8000322a:	8526                	mv	a0,s1
    8000322c:	0df020ef          	jal	80005b0a <acquire>
    log.committing = 0;
    80003230:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    80003234:	549c                	lw	a5,40(s1)
    80003236:	2785                	addiw	a5,a5,1
    80003238:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    8000323a:	8526                	mv	a0,s1
    8000323c:	a08fe0ef          	jal	80001444 <wakeup>
    release(&log.lock);
    80003240:	8526                	mv	a0,s1
    80003242:	151020ef          	jal	80005b92 <release>
}
    80003246:	a035                	j	80003272 <end_op+0x92>
    80003248:	ec4e                	sd	s3,24(sp)
    8000324a:	e852                	sd	s4,16(sp)
    8000324c:	e456                	sd	s5,8(sp)
    panic("log.committing");
    8000324e:	00004517          	auipc	a0,0x4
    80003252:	27250513          	addi	a0,a0,626 # 800074c0 <etext+0x4c0>
    80003256:	642020ef          	jal	80005898 <panic>
    wakeup(&log);
    8000325a:	00017517          	auipc	a0,0x17
    8000325e:	06650513          	addi	a0,a0,102 # 8001a2c0 <log>
    80003262:	9e2fe0ef          	jal	80001444 <wakeup>
  release(&log.lock);
    80003266:	00017517          	auipc	a0,0x17
    8000326a:	05a50513          	addi	a0,a0,90 # 8001a2c0 <log>
    8000326e:	125020ef          	jal	80005b92 <release>
}
    80003272:	70e2                	ld	ra,56(sp)
    80003274:	7442                	ld	s0,48(sp)
    80003276:	74a2                	ld	s1,40(sp)
    80003278:	7902                	ld	s2,32(sp)
    8000327a:	6121                	addi	sp,sp,64
    8000327c:	8082                	ret
    8000327e:	ec4e                	sd	s3,24(sp)
    80003280:	e852                	sd	s4,16(sp)
    80003282:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003284:	00017a97          	auipc	s5,0x17
    80003288:	06ca8a93          	addi	s5,s5,108 # 8001a2f0 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    8000328c:	00017a17          	auipc	s4,0x17
    80003290:	034a0a13          	addi	s4,s4,52 # 8001a2c0 <log>
    80003294:	018a2583          	lw	a1,24(s4)
    80003298:	012585bb          	addw	a1,a1,s2
    8000329c:	2585                	addiw	a1,a1,1
    8000329e:	024a2503          	lw	a0,36(s4)
    800032a2:	db1fe0ef          	jal	80002052 <bread>
    800032a6:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    800032a8:	000aa583          	lw	a1,0(s5)
    800032ac:	024a2503          	lw	a0,36(s4)
    800032b0:	da3fe0ef          	jal	80002052 <bread>
    800032b4:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    800032b6:	40000613          	li	a2,1024
    800032ba:	05850593          	addi	a1,a0,88
    800032be:	05848513          	addi	a0,s1,88
    800032c2:	efdfc0ef          	jal	800001be <memmove>
    bwrite(to); // write the log
    800032c6:	8526                	mv	a0,s1
    800032c8:	e61fe0ef          	jal	80002128 <bwrite>
    brelse(from);
    800032cc:	854e                	mv	a0,s3
    800032ce:	e8dfe0ef          	jal	8000215a <brelse>
    brelse(to);
    800032d2:	8526                	mv	a0,s1
    800032d4:	e87fe0ef          	jal	8000215a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    800032d8:	2905                	addiw	s2,s2,1
    800032da:	0a91                	addi	s5,s5,4
    800032dc:	02ca2783          	lw	a5,44(s4)
    800032e0:	faf94ae3          	blt	s2,a5,80003294 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    800032e4:	cc5ff0ef          	jal	80002fa8 <write_head>
    install_trans(0); // Now install writes to home locations
    800032e8:	4501                	li	a0,0
    800032ea:	d1dff0ef          	jal	80003006 <install_trans>
    log.lh.n = 0;
    800032ee:	00017797          	auipc	a5,0x17
    800032f2:	fe07af23          	sw	zero,-2(a5) # 8001a2ec <log+0x2c>
    write_head(); // Erase the transaction from the log
    800032f6:	cb3ff0ef          	jal	80002fa8 <write_head>
    800032fa:	69e2                	ld	s3,24(sp)
    800032fc:	6a42                	ld	s4,16(sp)
    800032fe:	6aa2                	ld	s5,8(sp)
    80003300:	b70d                	j	80003222 <end_op+0x42>

0000000080003302 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003302:	1101                	addi	sp,sp,-32
    80003304:	ec06                	sd	ra,24(sp)
    80003306:	e822                	sd	s0,16(sp)
    80003308:	e426                	sd	s1,8(sp)
    8000330a:	1000                	addi	s0,sp,32
    8000330c:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    8000330e:	00017517          	auipc	a0,0x17
    80003312:	fb250513          	addi	a0,a0,-78 # 8001a2c0 <log>
    80003316:	7f4020ef          	jal	80005b0a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    8000331a:	00017617          	auipc	a2,0x17
    8000331e:	fd262603          	lw	a2,-46(a2) # 8001a2ec <log+0x2c>
    80003322:	47f5                	li	a5,29
    80003324:	04c7cd63          	blt	a5,a2,8000337e <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003328:	00017797          	auipc	a5,0x17
    8000332c:	fb47a783          	lw	a5,-76(a5) # 8001a2dc <log+0x1c>
    80003330:	04f05d63          	blez	a5,8000338a <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003334:	4781                	li	a5,0
    80003336:	06c05063          	blez	a2,80003396 <log_write+0x94>
    if (log.lh.block[i] == b->blockno) // log absorption
    8000333a:	44cc                	lw	a1,12(s1)
    8000333c:	00017717          	auipc	a4,0x17
    80003340:	fb470713          	addi	a4,a4,-76 # 8001a2f0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    80003344:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    80003346:	4314                	lw	a3,0(a4)
    80003348:	04b68763          	beq	a3,a1,80003396 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    8000334c:	2785                	addiw	a5,a5,1
    8000334e:	0711                	addi	a4,a4,4
    80003350:	fef61be3          	bne	a2,a5,80003346 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003354:	060a                	slli	a2,a2,0x2
    80003356:	02060613          	addi	a2,a2,32
    8000335a:	00017797          	auipc	a5,0x17
    8000335e:	f6678793          	addi	a5,a5,-154 # 8001a2c0 <log>
    80003362:	97b2                	add	a5,a5,a2
    80003364:	44d8                	lw	a4,12(s1)
    80003366:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80003368:	8526                	mv	a0,s1
    8000336a:	e75fe0ef          	jal	800021de <bpin>
    log.lh.n++;
    8000336e:	00017717          	auipc	a4,0x17
    80003372:	f5270713          	addi	a4,a4,-174 # 8001a2c0 <log>
    80003376:	575c                	lw	a5,44(a4)
    80003378:	2785                	addiw	a5,a5,1
    8000337a:	d75c                	sw	a5,44(a4)
    8000337c:	a815                	j	800033b0 <log_write+0xae>
    panic("too big a transaction");
    8000337e:	00004517          	auipc	a0,0x4
    80003382:	15250513          	addi	a0,a0,338 # 800074d0 <etext+0x4d0>
    80003386:	512020ef          	jal	80005898 <panic>
    panic("log_write outside of trans");
    8000338a:	00004517          	auipc	a0,0x4
    8000338e:	15e50513          	addi	a0,a0,350 # 800074e8 <etext+0x4e8>
    80003392:	506020ef          	jal	80005898 <panic>
  log.lh.block[i] = b->blockno;
    80003396:	00279693          	slli	a3,a5,0x2
    8000339a:	02068693          	addi	a3,a3,32
    8000339e:	00017717          	auipc	a4,0x17
    800033a2:	f2270713          	addi	a4,a4,-222 # 8001a2c0 <log>
    800033a6:	9736                	add	a4,a4,a3
    800033a8:	44d4                	lw	a3,12(s1)
    800033aa:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    800033ac:	faf60ee3          	beq	a2,a5,80003368 <log_write+0x66>
  }
  release(&log.lock);
    800033b0:	00017517          	auipc	a0,0x17
    800033b4:	f1050513          	addi	a0,a0,-240 # 8001a2c0 <log>
    800033b8:	7da020ef          	jal	80005b92 <release>
}
    800033bc:	60e2                	ld	ra,24(sp)
    800033be:	6442                	ld	s0,16(sp)
    800033c0:	64a2                	ld	s1,8(sp)
    800033c2:	6105                	addi	sp,sp,32
    800033c4:	8082                	ret

00000000800033c6 <sys_sync>:

uint64
sys_sync(void)
{
    800033c6:	1101                	addi	sp,sp,-32
    800033c8:	ec06                	sd	ra,24(sp)
    800033ca:	e822                	sd	s0,16(sp)
    800033cc:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800033ce:	00017517          	auipc	a0,0x17
    800033d2:	ef250513          	addi	a0,a0,-270 # 8001a2c0 <log>
    800033d6:	734020ef          	jal	80005b0a <acquire>
  if (log.committing || log.outstanding > 0) {
    800033da:	00017797          	auipc	a5,0x17
    800033de:	f067a783          	lw	a5,-250(a5) # 8001a2e0 <log+0x20>
    800033e2:	e799                	bnez	a5,800033f0 <sys_sync+0x2a>
    800033e4:	00017797          	auipc	a5,0x17
    800033e8:	ef87a783          	lw	a5,-264(a5) # 8001a2dc <log+0x1c>
    800033ec:	02f05c63          	blez	a5,80003424 <sys_sync+0x5e>
    800033f0:	e426                	sd	s1,8(sp)
    800033f2:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    800033f4:	00017917          	auipc	s2,0x17
    800033f8:	ef492903          	lw	s2,-268(s2) # 8001a2e8 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    800033fc:	00017497          	auipc	s1,0x17
    80003400:	ec448493          	addi	s1,s1,-316 # 8001a2c0 <log>
    80003404:	8526                	mv	a0,s1
    80003406:	fd3fd0ef          	jal	800013d8 <sleep_prepare>
      release(&log.lock);
    8000340a:	8526                	mv	a0,s1
    8000340c:	786020ef          	jal	80005b92 <release>
      sleep();
    80003410:	804fe0ef          	jal	80001414 <sleep>
      acquire(&log.lock);
    80003414:	8526                	mv	a0,s1
    80003416:	6f4020ef          	jal	80005b0a <acquire>
    while (log.ncommit < n) {
    8000341a:	549c                	lw	a5,40(s1)
    8000341c:	fef954e3          	bge	s2,a5,80003404 <sys_sync+0x3e>
    80003420:	64a2                	ld	s1,8(sp)
    80003422:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    80003424:	00017517          	auipc	a0,0x17
    80003428:	e9c50513          	addi	a0,a0,-356 # 8001a2c0 <log>
    8000342c:	766020ef          	jal	80005b92 <release>
  return 0;
}
    80003430:	4501                	li	a0,0
    80003432:	60e2                	ld	ra,24(sp)
    80003434:	6442                	ld	s0,16(sp)
    80003436:	6105                	addi	sp,sp,32
    80003438:	8082                	ret

000000008000343a <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    8000343a:	1101                	addi	sp,sp,-32
    8000343c:	ec06                	sd	ra,24(sp)
    8000343e:	e822                	sd	s0,16(sp)
    80003440:	e426                	sd	s1,8(sp)
    80003442:	e04a                	sd	s2,0(sp)
    80003444:	1000                	addi	s0,sp,32
    80003446:	84aa                	mv	s1,a0
    80003448:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    8000344a:	00004597          	auipc	a1,0x4
    8000344e:	0be58593          	addi	a1,a1,190 # 80007508 <etext+0x508>
    80003452:	0521                	addi	a0,a0,8
    80003454:	636020ef          	jal	80005a8a <initlock>
  lk->name = name;
    80003458:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    8000345c:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    80003460:	0204a423          	sw	zero,40(s1)
}
    80003464:	60e2                	ld	ra,24(sp)
    80003466:	6442                	ld	s0,16(sp)
    80003468:	64a2                	ld	s1,8(sp)
    8000346a:	6902                	ld	s2,0(sp)
    8000346c:	6105                	addi	sp,sp,32
    8000346e:	8082                	ret

0000000080003470 <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    80003470:	1101                	addi	sp,sp,-32
    80003472:	ec06                	sd	ra,24(sp)
    80003474:	e822                	sd	s0,16(sp)
    80003476:	e426                	sd	s1,8(sp)
    80003478:	e04a                	sd	s2,0(sp)
    8000347a:	1000                	addi	s0,sp,32
    8000347c:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000347e:	00850913          	addi	s2,a0,8
    80003482:	854a                	mv	a0,s2
    80003484:	686020ef          	jal	80005b0a <acquire>
  while (lk->locked) {
    80003488:	409c                	lw	a5,0(s1)
    8000348a:	cf91                	beqz	a5,800034a6 <acquiresleep+0x36>
    sleep_prepare(lk);
    8000348c:	8526                	mv	a0,s1
    8000348e:	f4bfd0ef          	jal	800013d8 <sleep_prepare>
    release(&lk->lk);
    80003492:	854a                	mv	a0,s2
    80003494:	6fe020ef          	jal	80005b92 <release>
    sleep();
    80003498:	f7dfd0ef          	jal	80001414 <sleep>
    acquire(&lk->lk);
    8000349c:	854a                	mv	a0,s2
    8000349e:	66c020ef          	jal	80005b0a <acquire>
  while (lk->locked) {
    800034a2:	409c                	lw	a5,0(s1)
    800034a4:	f7e5                	bnez	a5,8000348c <acquiresleep+0x1c>
  }
  lk->locked = 1;
    800034a6:	4785                	li	a5,1
    800034a8:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    800034aa:	915fd0ef          	jal	80000dbe <myproc>
    800034ae:	591c                	lw	a5,48(a0)
    800034b0:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800034b2:	854a                	mv	a0,s2
    800034b4:	6de020ef          	jal	80005b92 <release>
}
    800034b8:	60e2                	ld	ra,24(sp)
    800034ba:	6442                	ld	s0,16(sp)
    800034bc:	64a2                	ld	s1,8(sp)
    800034be:	6902                	ld	s2,0(sp)
    800034c0:	6105                	addi	sp,sp,32
    800034c2:	8082                	ret

00000000800034c4 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800034c4:	1101                	addi	sp,sp,-32
    800034c6:	ec06                	sd	ra,24(sp)
    800034c8:	e822                	sd	s0,16(sp)
    800034ca:	e426                	sd	s1,8(sp)
    800034cc:	e04a                	sd	s2,0(sp)
    800034ce:	1000                	addi	s0,sp,32
    800034d0:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800034d2:	00850913          	addi	s2,a0,8
    800034d6:	854a                	mv	a0,s2
    800034d8:	632020ef          	jal	80005b0a <acquire>
  lk->locked = 0;
    800034dc:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800034e0:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800034e4:	8526                	mv	a0,s1
    800034e6:	f5ffd0ef          	jal	80001444 <wakeup>
  release(&lk->lk);
    800034ea:	854a                	mv	a0,s2
    800034ec:	6a6020ef          	jal	80005b92 <release>
}
    800034f0:	60e2                	ld	ra,24(sp)
    800034f2:	6442                	ld	s0,16(sp)
    800034f4:	64a2                	ld	s1,8(sp)
    800034f6:	6902                	ld	s2,0(sp)
    800034f8:	6105                	addi	sp,sp,32
    800034fa:	8082                	ret

00000000800034fc <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800034fc:	7179                	addi	sp,sp,-48
    800034fe:	f406                	sd	ra,40(sp)
    80003500:	f022                	sd	s0,32(sp)
    80003502:	ec26                	sd	s1,24(sp)
    80003504:	e84a                	sd	s2,16(sp)
    80003506:	1800                	addi	s0,sp,48
    80003508:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    8000350a:	00850913          	addi	s2,a0,8
    8000350e:	854a                	mv	a0,s2
    80003510:	5fa020ef          	jal	80005b0a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80003514:	409c                	lw	a5,0(s1)
    80003516:	ef81                	bnez	a5,8000352e <holdingsleep+0x32>
    80003518:	4481                	li	s1,0
  release(&lk->lk);
    8000351a:	854a                	mv	a0,s2
    8000351c:	676020ef          	jal	80005b92 <release>
  return r;
}
    80003520:	8526                	mv	a0,s1
    80003522:	70a2                	ld	ra,40(sp)
    80003524:	7402                	ld	s0,32(sp)
    80003526:	64e2                	ld	s1,24(sp)
    80003528:	6942                	ld	s2,16(sp)
    8000352a:	6145                	addi	sp,sp,48
    8000352c:	8082                	ret
    8000352e:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    80003530:	0284a983          	lw	s3,40(s1)
    80003534:	88bfd0ef          	jal	80000dbe <myproc>
    80003538:	5904                	lw	s1,48(a0)
    8000353a:	413484b3          	sub	s1,s1,s3
    8000353e:	0014b493          	seqz	s1,s1
    80003542:	69a2                	ld	s3,8(sp)
    80003544:	bfd9                	j	8000351a <holdingsleep+0x1e>

0000000080003546 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80003546:	1141                	addi	sp,sp,-16
    80003548:	e406                	sd	ra,8(sp)
    8000354a:	e022                	sd	s0,0(sp)
    8000354c:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000354e:	00004597          	auipc	a1,0x4
    80003552:	fca58593          	addi	a1,a1,-54 # 80007518 <etext+0x518>
    80003556:	00017517          	auipc	a0,0x17
    8000355a:	eb250513          	addi	a0,a0,-334 # 8001a408 <ftable>
    8000355e:	52c020ef          	jal	80005a8a <initlock>
}
    80003562:	60a2                	ld	ra,8(sp)
    80003564:	6402                	ld	s0,0(sp)
    80003566:	0141                	addi	sp,sp,16
    80003568:	8082                	ret

000000008000356a <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    8000356a:	1101                	addi	sp,sp,-32
    8000356c:	ec06                	sd	ra,24(sp)
    8000356e:	e822                	sd	s0,16(sp)
    80003570:	e426                	sd	s1,8(sp)
    80003572:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003574:	00017517          	auipc	a0,0x17
    80003578:	e9450513          	addi	a0,a0,-364 # 8001a408 <ftable>
    8000357c:	58e020ef          	jal	80005b0a <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80003580:	00017497          	auipc	s1,0x17
    80003584:	ea048493          	addi	s1,s1,-352 # 8001a420 <ftable+0x18>
    80003588:	00018717          	auipc	a4,0x18
    8000358c:	e3870713          	addi	a4,a4,-456 # 8001b3c0 <disk>
    if (f->ref == 0) {
    80003590:	40dc                	lw	a5,4(s1)
    80003592:	cf89                	beqz	a5,800035ac <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80003594:	02848493          	addi	s1,s1,40
    80003598:	fee49ce3          	bne	s1,a4,80003590 <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000359c:	00017517          	auipc	a0,0x17
    800035a0:	e6c50513          	addi	a0,a0,-404 # 8001a408 <ftable>
    800035a4:	5ee020ef          	jal	80005b92 <release>
  return 0;
    800035a8:	4481                	li	s1,0
    800035aa:	a809                	j	800035bc <filealloc+0x52>
      f->ref = 1;
    800035ac:	4785                	li	a5,1
    800035ae:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    800035b0:	00017517          	auipc	a0,0x17
    800035b4:	e5850513          	addi	a0,a0,-424 # 8001a408 <ftable>
    800035b8:	5da020ef          	jal	80005b92 <release>
}
    800035bc:	8526                	mv	a0,s1
    800035be:	60e2                	ld	ra,24(sp)
    800035c0:	6442                	ld	s0,16(sp)
    800035c2:	64a2                	ld	s1,8(sp)
    800035c4:	6105                	addi	sp,sp,32
    800035c6:	8082                	ret

00000000800035c8 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    800035c8:	1101                	addi	sp,sp,-32
    800035ca:	ec06                	sd	ra,24(sp)
    800035cc:	e822                	sd	s0,16(sp)
    800035ce:	e426                	sd	s1,8(sp)
    800035d0:	1000                	addi	s0,sp,32
    800035d2:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800035d4:	00017517          	auipc	a0,0x17
    800035d8:	e3450513          	addi	a0,a0,-460 # 8001a408 <ftable>
    800035dc:	52e020ef          	jal	80005b0a <acquire>
  if (f->ref < 1)
    800035e0:	40dc                	lw	a5,4(s1)
    800035e2:	02f05063          	blez	a5,80003602 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800035e6:	2785                	addiw	a5,a5,1
    800035e8:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800035ea:	00017517          	auipc	a0,0x17
    800035ee:	e1e50513          	addi	a0,a0,-482 # 8001a408 <ftable>
    800035f2:	5a0020ef          	jal	80005b92 <release>
  return f;
}
    800035f6:	8526                	mv	a0,s1
    800035f8:	60e2                	ld	ra,24(sp)
    800035fa:	6442                	ld	s0,16(sp)
    800035fc:	64a2                	ld	s1,8(sp)
    800035fe:	6105                	addi	sp,sp,32
    80003600:	8082                	ret
    panic("filedup");
    80003602:	00004517          	auipc	a0,0x4
    80003606:	f1e50513          	addi	a0,a0,-226 # 80007520 <etext+0x520>
    8000360a:	28e020ef          	jal	80005898 <panic>

000000008000360e <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    8000360e:	7139                	addi	sp,sp,-64
    80003610:	fc06                	sd	ra,56(sp)
    80003612:	f822                	sd	s0,48(sp)
    80003614:	f426                	sd	s1,40(sp)
    80003616:	0080                	addi	s0,sp,64
    80003618:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    8000361a:	00017517          	auipc	a0,0x17
    8000361e:	dee50513          	addi	a0,a0,-530 # 8001a408 <ftable>
    80003622:	4e8020ef          	jal	80005b0a <acquire>
  if (f->ref < 1)
    80003626:	40dc                	lw	a5,4(s1)
    80003628:	04f05a63          	blez	a5,8000367c <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    8000362c:	37fd                	addiw	a5,a5,-1
    8000362e:	c0dc                	sw	a5,4(s1)
    80003630:	06f04063          	bgtz	a5,80003690 <fileclose+0x82>
    80003634:	f04a                	sd	s2,32(sp)
    80003636:	ec4e                	sd	s3,24(sp)
    80003638:	e852                	sd	s4,16(sp)
    8000363a:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000363c:	0004a903          	lw	s2,0(s1)
    80003640:	0094c783          	lbu	a5,9(s1)
    80003644:	89be                	mv	s3,a5
    80003646:	689c                	ld	a5,16(s1)
    80003648:	8a3e                	mv	s4,a5
    8000364a:	6c9c                	ld	a5,24(s1)
    8000364c:	8abe                	mv	s5,a5
  f->ref = 0;
    8000364e:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80003652:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80003656:	00017517          	auipc	a0,0x17
    8000365a:	db250513          	addi	a0,a0,-590 # 8001a408 <ftable>
    8000365e:	534020ef          	jal	80005b92 <release>

  if (ff.type == FD_PIPE) {
    80003662:	4785                	li	a5,1
    80003664:	04f90163          	beq	s2,a5,800036a6 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80003668:	ffe9079b          	addiw	a5,s2,-2
    8000366c:	4705                	li	a4,1
    8000366e:	04f77563          	bgeu	a4,a5,800036b8 <fileclose+0xaa>
    80003672:	7902                	ld	s2,32(sp)
    80003674:	69e2                	ld	s3,24(sp)
    80003676:	6a42                	ld	s4,16(sp)
    80003678:	6aa2                	ld	s5,8(sp)
    8000367a:	a00d                	j	8000369c <fileclose+0x8e>
    8000367c:	f04a                	sd	s2,32(sp)
    8000367e:	ec4e                	sd	s3,24(sp)
    80003680:	e852                	sd	s4,16(sp)
    80003682:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80003684:	00004517          	auipc	a0,0x4
    80003688:	ea450513          	addi	a0,a0,-348 # 80007528 <etext+0x528>
    8000368c:	20c020ef          	jal	80005898 <panic>
    release(&ftable.lock);
    80003690:	00017517          	auipc	a0,0x17
    80003694:	d7850513          	addi	a0,a0,-648 # 8001a408 <ftable>
    80003698:	4fa020ef          	jal	80005b92 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000369c:	70e2                	ld	ra,56(sp)
    8000369e:	7442                	ld	s0,48(sp)
    800036a0:	74a2                	ld	s1,40(sp)
    800036a2:	6121                	addi	sp,sp,64
    800036a4:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    800036a6:	85ce                	mv	a1,s3
    800036a8:	8552                	mv	a0,s4
    800036aa:	360000ef          	jal	80003a0a <pipeclose>
    800036ae:	7902                	ld	s2,32(sp)
    800036b0:	69e2                	ld	s3,24(sp)
    800036b2:	6a42                	ld	s4,16(sp)
    800036b4:	6aa2                	ld	s5,8(sp)
    800036b6:	b7dd                	j	8000369c <fileclose+0x8e>
    begin_op();
    800036b8:	a9dff0ef          	jal	80003154 <begin_op>
    iput(ff.ip);
    800036bc:	8556                	mv	a0,s5
    800036be:	9aeff0ef          	jal	8000286c <iput>
    end_op();
    800036c2:	b1fff0ef          	jal	800031e0 <end_op>
    800036c6:	7902                	ld	s2,32(sp)
    800036c8:	69e2                	ld	s3,24(sp)
    800036ca:	6a42                	ld	s4,16(sp)
    800036cc:	6aa2                	ld	s5,8(sp)
    800036ce:	b7f9                	j	8000369c <fileclose+0x8e>

00000000800036d0 <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800036d0:	715d                	addi	sp,sp,-80
    800036d2:	e486                	sd	ra,72(sp)
    800036d4:	e0a2                	sd	s0,64(sp)
    800036d6:	fc26                	sd	s1,56(sp)
    800036d8:	f052                	sd	s4,32(sp)
    800036da:	0880                	addi	s0,sp,80
    800036dc:	84aa                	mv	s1,a0
    800036de:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800036e0:	edefd0ef          	jal	80000dbe <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    800036e4:	409c                	lw	a5,0(s1)
    800036e6:	37f9                	addiw	a5,a5,-2
    800036e8:	4705                	li	a4,1
    800036ea:	04f76463          	bltu	a4,a5,80003732 <filestat+0x62>
    800036ee:	f84a                	sd	s2,48(sp)
    800036f0:	f44e                	sd	s3,40(sp)
    800036f2:	892a                	mv	s2,a0
    ilock(f->ip);
    800036f4:	6c88                	ld	a0,24(s1)
    800036f6:	ff5fe0ef          	jal	800026ea <ilock>
    stati(f->ip, &st);
    800036fa:	fb840993          	addi	s3,s0,-72
    800036fe:	85ce                	mv	a1,s3
    80003700:	6c88                	ld	a0,24(s1)
    80003702:	b94ff0ef          	jal	80002a96 <stati>
    iunlock(f->ip);
    80003706:	6c88                	ld	a0,24(s1)
    80003708:	890ff0ef          	jal	80002798 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    8000370c:	4761                	li	a4,24
    8000370e:	86ce                	mv	a3,s3
    80003710:	8652                	mv	a2,s4
    80003712:	04893583          	ld	a1,72(s2)
    80003716:	05093503          	ld	a0,80(s2)
    8000371a:	adefd0ef          	jal	800009f8 <copyout>
    8000371e:	41f5551b          	sraiw	a0,a0,0x1f
    80003722:	7942                	ld	s2,48(sp)
    80003724:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    80003726:	60a6                	ld	ra,72(sp)
    80003728:	6406                	ld	s0,64(sp)
    8000372a:	74e2                	ld	s1,56(sp)
    8000372c:	7a02                	ld	s4,32(sp)
    8000372e:	6161                	addi	sp,sp,80
    80003730:	8082                	ret
  return -1;
    80003732:	557d                	li	a0,-1
    80003734:	bfcd                	j	80003726 <filestat+0x56>

0000000080003736 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    80003736:	7179                	addi	sp,sp,-48
    80003738:	f406                	sd	ra,40(sp)
    8000373a:	f022                	sd	s0,32(sp)
    8000373c:	e84a                	sd	s2,16(sp)
    8000373e:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    80003740:	00854783          	lbu	a5,8(a0)
    80003744:	c3dd                	beqz	a5,800037ea <fileread+0xb4>
    80003746:	ec26                	sd	s1,24(sp)
    80003748:	e44e                	sd	s3,8(sp)
    8000374a:	84aa                	mv	s1,a0
    8000374c:	892e                	mv	s2,a1
    8000374e:	89b2                	mv	s3,a2
    80003750:	01f6579b          	srliw	a5,a2,0x1f
    80003754:	ebc9                	bnez	a5,800037e6 <fileread+0xb0>
    return -1;

  if (f->type == FD_PIPE) {
    80003756:	411c                	lw	a5,0(a0)
    80003758:	4705                	li	a4,1
    8000375a:	04e78363          	beq	a5,a4,800037a0 <fileread+0x6a>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    8000375e:	470d                	li	a4,3
    80003760:	04e78763          	beq	a5,a4,800037ae <fileread+0x78>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80003764:	4709                	li	a4,2
    80003766:	06e79a63          	bne	a5,a4,800037da <fileread+0xa4>
    ilock(f->ip);
    8000376a:	6d08                	ld	a0,24(a0)
    8000376c:	f7ffe0ef          	jal	800026ea <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003770:	874e                	mv	a4,s3
    80003772:	5094                	lw	a3,32(s1)
    80003774:	864a                	mv	a2,s2
    80003776:	4585                	li	a1,1
    80003778:	6c88                	ld	a0,24(s1)
    8000377a:	b4aff0ef          	jal	80002ac4 <readi>
    8000377e:	892a                	mv	s2,a0
    80003780:	00a05563          	blez	a0,8000378a <fileread+0x54>
      f->off += r;
    80003784:	509c                	lw	a5,32(s1)
    80003786:	9fa9                	addw	a5,a5,a0
    80003788:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000378a:	6c88                	ld	a0,24(s1)
    8000378c:	80cff0ef          	jal	80002798 <iunlock>
    80003790:	64e2                	ld	s1,24(sp)
    80003792:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80003794:	854a                	mv	a0,s2
    80003796:	70a2                	ld	ra,40(sp)
    80003798:	7402                	ld	s0,32(sp)
    8000379a:	6942                	ld	s2,16(sp)
    8000379c:	6145                	addi	sp,sp,48
    8000379e:	8082                	ret
    r = piperead(f->pipe, addr, n);
    800037a0:	6908                	ld	a0,16(a0)
    800037a2:	3e2000ef          	jal	80003b84 <piperead>
    800037a6:	892a                	mv	s2,a0
    800037a8:	64e2                	ld	s1,24(sp)
    800037aa:	69a2                	ld	s3,8(sp)
    800037ac:	b7e5                	j	80003794 <fileread+0x5e>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    800037ae:	02451783          	lh	a5,36(a0)
    800037b2:	03079693          	slli	a3,a5,0x30
    800037b6:	92c1                	srli	a3,a3,0x30
    800037b8:	4725                	li	a4,9
    800037ba:	02d76b63          	bltu	a4,a3,800037f0 <fileread+0xba>
    800037be:	0792                	slli	a5,a5,0x4
    800037c0:	00017717          	auipc	a4,0x17
    800037c4:	ba870713          	addi	a4,a4,-1112 # 8001a368 <devsw>
    800037c8:	97ba                	add	a5,a5,a4
    800037ca:	639c                	ld	a5,0(a5)
    800037cc:	c79d                	beqz	a5,800037fa <fileread+0xc4>
    r = devsw[f->major].read(1, addr, n);
    800037ce:	4505                	li	a0,1
    800037d0:	9782                	jalr	a5
    800037d2:	892a                	mv	s2,a0
    800037d4:	64e2                	ld	s1,24(sp)
    800037d6:	69a2                	ld	s3,8(sp)
    800037d8:	bf75                	j	80003794 <fileread+0x5e>
    panic("fileread");
    800037da:	00004517          	auipc	a0,0x4
    800037de:	d5e50513          	addi	a0,a0,-674 # 80007538 <etext+0x538>
    800037e2:	0b6020ef          	jal	80005898 <panic>
    800037e6:	64e2                	ld	s1,24(sp)
    800037e8:	69a2                	ld	s3,8(sp)
    return -1;
    800037ea:	57fd                	li	a5,-1
    800037ec:	893e                	mv	s2,a5
    800037ee:	b75d                	j	80003794 <fileread+0x5e>
      return -1;
    800037f0:	57fd                	li	a5,-1
    800037f2:	893e                	mv	s2,a5
    800037f4:	64e2                	ld	s1,24(sp)
    800037f6:	69a2                	ld	s3,8(sp)
    800037f8:	bf71                	j	80003794 <fileread+0x5e>
    800037fa:	57fd                	li	a5,-1
    800037fc:	893e                	mv	s2,a5
    800037fe:	64e2                	ld	s1,24(sp)
    80003800:	69a2                	ld	s3,8(sp)
    80003802:	bf49                	j	80003794 <fileread+0x5e>

0000000080003804 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80003804:	00954783          	lbu	a5,9(a0)
    80003808:	12078b63          	beqz	a5,8000393e <filewrite+0x13a>
{
    8000380c:	711d                	addi	sp,sp,-96
    8000380e:	ec86                	sd	ra,88(sp)
    80003810:	e8a2                	sd	s0,80(sp)
    80003812:	e0ca                	sd	s2,64(sp)
    80003814:	f456                	sd	s5,40(sp)
    80003816:	f05a                	sd	s6,32(sp)
    80003818:	1080                	addi	s0,sp,96
    8000381a:	892a                	mv	s2,a0
    8000381c:	8b2e                	mv	s6,a1
    8000381e:	8ab2                	mv	s5,a2
  if (f->writable == 0 || n < 0)
    80003820:	01f6579b          	srliw	a5,a2,0x1f
    80003824:	0e079d63          	bnez	a5,8000391e <filewrite+0x11a>
    return -1;

  if (f->type == FD_PIPE) {
    80003828:	411c                	lw	a5,0(a0)
    8000382a:	4705                	li	a4,1
    8000382c:	02e78a63          	beq	a5,a4,80003860 <filewrite+0x5c>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    80003830:	470d                	li	a4,3
    80003832:	02e78b63          	beq	a5,a4,80003868 <filewrite+0x64>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    80003836:	4709                	li	a4,2
    80003838:	0ce79763          	bne	a5,a4,80003906 <filewrite+0x102>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    8000383c:	0ec05763          	blez	a2,8000392a <filewrite+0x126>
    80003840:	e4a6                	sd	s1,72(sp)
    80003842:	fc4e                	sd	s3,56(sp)
    80003844:	f852                	sd	s4,48(sp)
    80003846:	ec5e                	sd	s7,24(sp)
    80003848:	e862                	sd	s8,16(sp)
    8000384a:	e466                	sd	s9,8(sp)
    int i = 0;
    8000384c:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    8000384e:	6b85                	lui	s7,0x1
    80003850:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80003854:	6785                	lui	a5,0x1
    80003856:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    8000385a:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000385c:	4c05                	li	s8,1
    8000385e:	a8ad                	j	800038d8 <filewrite+0xd4>
    ret = pipewrite(f->pipe, addr, n);
    80003860:	6908                	ld	a0,16(a0)
    80003862:	206000ef          	jal	80003a68 <pipewrite>
    80003866:	a849                	j	800038f8 <filewrite+0xf4>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80003868:	02451783          	lh	a5,36(a0)
    8000386c:	03079693          	slli	a3,a5,0x30
    80003870:	92c1                	srli	a3,a3,0x30
    80003872:	4725                	li	a4,9
    80003874:	0ad76763          	bltu	a4,a3,80003922 <filewrite+0x11e>
    80003878:	0792                	slli	a5,a5,0x4
    8000387a:	00017717          	auipc	a4,0x17
    8000387e:	aee70713          	addi	a4,a4,-1298 # 8001a368 <devsw>
    80003882:	97ba                	add	a5,a5,a4
    80003884:	679c                	ld	a5,8(a5)
    80003886:	c3c5                	beqz	a5,80003926 <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80003888:	4505                	li	a0,1
    8000388a:	9782                	jalr	a5
    8000388c:	a0b5                	j	800038f8 <filewrite+0xf4>
      if (n1 > max)
    8000388e:	2981                	sext.w	s3,s3
      begin_op();
    80003890:	8c5ff0ef          	jal	80003154 <begin_op>
      ilock(f->ip);
    80003894:	01893503          	ld	a0,24(s2)
    80003898:	e53fe0ef          	jal	800026ea <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    8000389c:	874e                	mv	a4,s3
    8000389e:	02092683          	lw	a3,32(s2)
    800038a2:	016a0633          	add	a2,s4,s6
    800038a6:	85e2                	mv	a1,s8
    800038a8:	01893503          	ld	a0,24(s2)
    800038ac:	b0aff0ef          	jal	80002bb6 <writei>
    800038b0:	84aa                	mv	s1,a0
    800038b2:	00a05763          	blez	a0,800038c0 <filewrite+0xbc>
        f->off += r;
    800038b6:	02092783          	lw	a5,32(s2)
    800038ba:	9fa9                	addw	a5,a5,a0
    800038bc:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    800038c0:	01893503          	ld	a0,24(s2)
    800038c4:	ed5fe0ef          	jal	80002798 <iunlock>
      end_op();
    800038c8:	919ff0ef          	jal	800031e0 <end_op>

      if (r != n1) {
    800038cc:	00999d63          	bne	s3,s1,800038e6 <filewrite+0xe2>
        // error from writei
        break;
      }
      i += r;
    800038d0:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    800038d4:	015a5963          	bge	s4,s5,800038e6 <filewrite+0xe2>
      int n1 = n - i;
    800038d8:	414a87bb          	subw	a5,s5,s4
    800038dc:	89be                	mv	s3,a5
      if (n1 > max)
    800038de:	fafbd8e3          	bge	s7,a5,8000388e <filewrite+0x8a>
    800038e2:	89e6                	mv	s3,s9
    800038e4:	b76d                	j	8000388e <filewrite+0x8a>
    }
    ret = (i == n ? n : -1);
    800038e6:	054a9463          	bne	s5,s4,8000392e <filewrite+0x12a>
    800038ea:	8556                	mv	a0,s5
    800038ec:	64a6                	ld	s1,72(sp)
    800038ee:	79e2                	ld	s3,56(sp)
    800038f0:	7a42                	ld	s4,48(sp)
    800038f2:	6be2                	ld	s7,24(sp)
    800038f4:	6c42                	ld	s8,16(sp)
    800038f6:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800038f8:	60e6                	ld	ra,88(sp)
    800038fa:	6446                	ld	s0,80(sp)
    800038fc:	6906                	ld	s2,64(sp)
    800038fe:	7aa2                	ld	s5,40(sp)
    80003900:	7b02                	ld	s6,32(sp)
    80003902:	6125                	addi	sp,sp,96
    80003904:	8082                	ret
    80003906:	e4a6                	sd	s1,72(sp)
    80003908:	fc4e                	sd	s3,56(sp)
    8000390a:	f852                	sd	s4,48(sp)
    8000390c:	ec5e                	sd	s7,24(sp)
    8000390e:	e862                	sd	s8,16(sp)
    80003910:	e466                	sd	s9,8(sp)
    panic("filewrite");
    80003912:	00004517          	auipc	a0,0x4
    80003916:	c3650513          	addi	a0,a0,-970 # 80007548 <etext+0x548>
    8000391a:	77f010ef          	jal	80005898 <panic>
    return -1;
    8000391e:	557d                	li	a0,-1
    80003920:	bfe1                	j	800038f8 <filewrite+0xf4>
      return -1;
    80003922:	557d                	li	a0,-1
    80003924:	bfd1                	j	800038f8 <filewrite+0xf4>
    80003926:	557d                	li	a0,-1
    80003928:	bfc1                	j	800038f8 <filewrite+0xf4>
    ret = (i == n ? n : -1);
    8000392a:	8532                	mv	a0,a2
    8000392c:	b7f1                	j	800038f8 <filewrite+0xf4>
    8000392e:	557d                	li	a0,-1
    80003930:	64a6                	ld	s1,72(sp)
    80003932:	79e2                	ld	s3,56(sp)
    80003934:	7a42                	ld	s4,48(sp)
    80003936:	6be2                	ld	s7,24(sp)
    80003938:	6c42                	ld	s8,16(sp)
    8000393a:	6ca2                	ld	s9,8(sp)
    8000393c:	bf75                	j	800038f8 <filewrite+0xf4>
    return -1;
    8000393e:	557d                	li	a0,-1
}
    80003940:	8082                	ret

0000000080003942 <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80003942:	7179                	addi	sp,sp,-48
    80003944:	f406                	sd	ra,40(sp)
    80003946:	f022                	sd	s0,32(sp)
    80003948:	ec26                	sd	s1,24(sp)
    8000394a:	e052                	sd	s4,0(sp)
    8000394c:	1800                	addi	s0,sp,48
    8000394e:	84aa                	mv	s1,a0
    80003950:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80003952:	0005b023          	sd	zero,0(a1)
    80003956:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000395a:	c11ff0ef          	jal	8000356a <filealloc>
    8000395e:	e088                	sd	a0,0(s1)
    80003960:	c549                	beqz	a0,800039ea <pipealloc+0xa8>
    80003962:	c09ff0ef          	jal	8000356a <filealloc>
    80003966:	00aa3023          	sd	a0,0(s4)
    8000396a:	cd25                	beqz	a0,800039e2 <pipealloc+0xa0>
    8000396c:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    8000396e:	f96fc0ef          	jal	80000104 <kalloc>
    80003972:	892a                	mv	s2,a0
    80003974:	c12d                	beqz	a0,800039d6 <pipealloc+0x94>
    80003976:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80003978:	4985                	li	s3,1
    8000397a:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    8000397e:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80003982:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80003986:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000398a:	00004597          	auipc	a1,0x4
    8000398e:	bce58593          	addi	a1,a1,-1074 # 80007558 <etext+0x558>
    80003992:	0f8020ef          	jal	80005a8a <initlock>
  (*f0)->type = FD_PIPE;
    80003996:	609c                	ld	a5,0(s1)
    80003998:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    8000399c:	609c                	ld	a5,0(s1)
    8000399e:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    800039a2:	609c                	ld	a5,0(s1)
    800039a4:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    800039a8:	609c                	ld	a5,0(s1)
    800039aa:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    800039ae:	000a3783          	ld	a5,0(s4)
    800039b2:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    800039b6:	000a3783          	ld	a5,0(s4)
    800039ba:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    800039be:	000a3783          	ld	a5,0(s4)
    800039c2:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    800039c6:	000a3783          	ld	a5,0(s4)
    800039ca:	0127b823          	sd	s2,16(a5)
  return 0;
    800039ce:	4501                	li	a0,0
    800039d0:	6942                	ld	s2,16(sp)
    800039d2:	69a2                	ld	s3,8(sp)
    800039d4:	a01d                	j	800039fa <pipealloc+0xb8>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    800039d6:	6088                	ld	a0,0(s1)
    800039d8:	c119                	beqz	a0,800039de <pipealloc+0x9c>
    800039da:	6942                	ld	s2,16(sp)
    800039dc:	a029                	j	800039e6 <pipealloc+0xa4>
    800039de:	6942                	ld	s2,16(sp)
    800039e0:	a029                	j	800039ea <pipealloc+0xa8>
    800039e2:	6088                	ld	a0,0(s1)
    800039e4:	c10d                	beqz	a0,80003a06 <pipealloc+0xc4>
    fileclose(*f0);
    800039e6:	c29ff0ef          	jal	8000360e <fileclose>
  if (*f1)
    800039ea:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800039ee:	557d                	li	a0,-1
  if (*f1)
    800039f0:	c789                	beqz	a5,800039fa <pipealloc+0xb8>
    fileclose(*f1);
    800039f2:	853e                	mv	a0,a5
    800039f4:	c1bff0ef          	jal	8000360e <fileclose>
  return -1;
    800039f8:	557d                	li	a0,-1
}
    800039fa:	70a2                	ld	ra,40(sp)
    800039fc:	7402                	ld	s0,32(sp)
    800039fe:	64e2                	ld	s1,24(sp)
    80003a00:	6a02                	ld	s4,0(sp)
    80003a02:	6145                	addi	sp,sp,48
    80003a04:	8082                	ret
  return -1;
    80003a06:	557d                	li	a0,-1
    80003a08:	bfcd                	j	800039fa <pipealloc+0xb8>

0000000080003a0a <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80003a0a:	1101                	addi	sp,sp,-32
    80003a0c:	ec06                	sd	ra,24(sp)
    80003a0e:	e822                	sd	s0,16(sp)
    80003a10:	e426                	sd	s1,8(sp)
    80003a12:	e04a                	sd	s2,0(sp)
    80003a14:	1000                	addi	s0,sp,32
    80003a16:	84aa                	mv	s1,a0
    80003a18:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80003a1a:	0f0020ef          	jal	80005b0a <acquire>
  if (writable) {
    80003a1e:	02090763          	beqz	s2,80003a4c <pipeclose+0x42>
    pi->writeopen = 0;
    80003a22:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80003a26:	21848513          	addi	a0,s1,536
    80003a2a:	a1bfd0ef          	jal	80001444 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80003a2e:	2204a783          	lw	a5,544(s1)
    80003a32:	e781                	bnez	a5,80003a3a <pipeclose+0x30>
    80003a34:	2244a783          	lw	a5,548(s1)
    80003a38:	c38d                	beqz	a5,80003a5a <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80003a3a:	8526                	mv	a0,s1
    80003a3c:	156020ef          	jal	80005b92 <release>
}
    80003a40:	60e2                	ld	ra,24(sp)
    80003a42:	6442                	ld	s0,16(sp)
    80003a44:	64a2                	ld	s1,8(sp)
    80003a46:	6902                	ld	s2,0(sp)
    80003a48:	6105                	addi	sp,sp,32
    80003a4a:	8082                	ret
    pi->readopen = 0;
    80003a4c:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80003a50:	21c48513          	addi	a0,s1,540
    80003a54:	9f1fd0ef          	jal	80001444 <wakeup>
    80003a58:	bfd9                	j	80003a2e <pipeclose+0x24>
    release(&pi->lock);
    80003a5a:	8526                	mv	a0,s1
    80003a5c:	136020ef          	jal	80005b92 <release>
    kfree((char *)pi);
    80003a60:	8526                	mv	a0,s1
    80003a62:	dbafc0ef          	jal	8000001c <kfree>
    80003a66:	bfe9                	j	80003a40 <pipeclose+0x36>

0000000080003a68 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80003a68:	7159                	addi	sp,sp,-112
    80003a6a:	f486                	sd	ra,104(sp)
    80003a6c:	f0a2                	sd	s0,96(sp)
    80003a6e:	eca6                	sd	s1,88(sp)
    80003a70:	e8ca                	sd	s2,80(sp)
    80003a72:	e4ce                	sd	s3,72(sp)
    80003a74:	e0d2                	sd	s4,64(sp)
    80003a76:	fc56                	sd	s5,56(sp)
    80003a78:	1880                	addi	s0,sp,112
    80003a7a:	84aa                	mv	s1,a0
    80003a7c:	8aae                	mv	s5,a1
    80003a7e:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80003a80:	b3efd0ef          	jal	80000dbe <myproc>
    80003a84:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80003a86:	8526                	mv	a0,s1
    80003a88:	082020ef          	jal	80005b0a <acquire>
  while (i < n) {
    80003a8c:	0f405a63          	blez	s4,80003b80 <pipewrite+0x118>
    80003a90:	f85a                	sd	s6,48(sp)
    80003a92:	f45e                	sd	s7,40(sp)
    80003a94:	f062                	sd	s8,32(sp)
    80003a96:	ec66                	sd	s9,24(sp)
    80003a98:	e86a                	sd	s10,16(sp)
  int i = 0;
    80003a9a:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80003a9c:	f9f40c13          	addi	s8,s0,-97
    80003aa0:	4b85                	li	s7,1
    80003aa2:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80003aa4:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80003aa8:	21c48c93          	addi	s9,s1,540
    80003aac:	a0a1                	j	80003af4 <pipewrite+0x8c>
      release(&pi->lock);
    80003aae:	8526                	mv	a0,s1
    80003ab0:	0e2020ef          	jal	80005b92 <release>
      return -1;
    80003ab4:	597d                	li	s2,-1
    80003ab6:	7b42                	ld	s6,48(sp)
    80003ab8:	7ba2                	ld	s7,40(sp)
    80003aba:	7c02                	ld	s8,32(sp)
    80003abc:	6ce2                	ld	s9,24(sp)
    80003abe:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80003ac0:	854a                	mv	a0,s2
    80003ac2:	70a6                	ld	ra,104(sp)
    80003ac4:	7406                	ld	s0,96(sp)
    80003ac6:	64e6                	ld	s1,88(sp)
    80003ac8:	6946                	ld	s2,80(sp)
    80003aca:	69a6                	ld	s3,72(sp)
    80003acc:	6a06                	ld	s4,64(sp)
    80003ace:	7ae2                	ld	s5,56(sp)
    80003ad0:	6165                	addi	sp,sp,112
    80003ad2:	8082                	ret
      wakeup(&pi->nread);
    80003ad4:	856a                	mv	a0,s10
    80003ad6:	96ffd0ef          	jal	80001444 <wakeup>
      sleep_prepare(&pi->nwrite);
    80003ada:	8566                	mv	a0,s9
    80003adc:	8fdfd0ef          	jal	800013d8 <sleep_prepare>
      release(&pi->lock);
    80003ae0:	8526                	mv	a0,s1
    80003ae2:	0b0020ef          	jal	80005b92 <release>
      sleep();
    80003ae6:	92ffd0ef          	jal	80001414 <sleep>
      acquire(&pi->lock);
    80003aea:	8526                	mv	a0,s1
    80003aec:	01e020ef          	jal	80005b0a <acquire>
  while (i < n) {
    80003af0:	07495b63          	bge	s2,s4,80003b66 <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80003af4:	2204a783          	lw	a5,544(s1)
    80003af8:	dbdd                	beqz	a5,80003aae <pipewrite+0x46>
    80003afa:	854e                	mv	a0,s3
    80003afc:	b35fd0ef          	jal	80001630 <killed>
    80003b00:	f55d                	bnez	a0,80003aae <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80003b02:	2184a783          	lw	a5,536(s1)
    80003b06:	21c4a703          	lw	a4,540(s1)
    80003b0a:	2007879b          	addiw	a5,a5,512
    80003b0e:	fcf703e3          	beq	a4,a5,80003ad4 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80003b12:	875e                	mv	a4,s7
    80003b14:	015906b3          	add	a3,s2,s5
    80003b18:	8662                	mv	a2,s8
    80003b1a:	0489b583          	ld	a1,72(s3)
    80003b1e:	0509b503          	ld	a0,80(s3)
    80003b22:	f9dfc0ef          	jal	80000abe <copyin>
    80003b26:	03650163          	beq	a0,s6,80003b48 <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80003b2a:	21c4a783          	lw	a5,540(s1)
    80003b2e:	0017871b          	addiw	a4,a5,1
    80003b32:	20e4ae23          	sw	a4,540(s1)
    80003b36:	1ff7f793          	andi	a5,a5,511
    80003b3a:	97a6                	add	a5,a5,s1
    80003b3c:	f9f44703          	lbu	a4,-97(s0)
    80003b40:	00e78c23          	sb	a4,24(a5)
      i++;
    80003b44:	2905                	addiw	s2,s2,1
    80003b46:	b76d                	j	80003af0 <pipewrite+0x88>
        if (i == 0)
    80003b48:	00090863          	beqz	s2,80003b58 <pipewrite+0xf0>
    80003b4c:	7b42                	ld	s6,48(sp)
    80003b4e:	7ba2                	ld	s7,40(sp)
    80003b50:	7c02                	ld	s8,32(sp)
    80003b52:	6ce2                	ld	s9,24(sp)
    80003b54:	6d42                	ld	s10,16(sp)
    80003b56:	a829                	j	80003b70 <pipewrite+0x108>
          i = -1;
    80003b58:	892a                	mv	s2,a0
        break;
    80003b5a:	7b42                	ld	s6,48(sp)
    80003b5c:	7ba2                	ld	s7,40(sp)
    80003b5e:	7c02                	ld	s8,32(sp)
    80003b60:	6ce2                	ld	s9,24(sp)
    80003b62:	6d42                	ld	s10,16(sp)
    80003b64:	a031                	j	80003b70 <pipewrite+0x108>
    80003b66:	7b42                	ld	s6,48(sp)
    80003b68:	7ba2                	ld	s7,40(sp)
    80003b6a:	7c02                	ld	s8,32(sp)
    80003b6c:	6ce2                	ld	s9,24(sp)
    80003b6e:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80003b70:	21848513          	addi	a0,s1,536
    80003b74:	8d1fd0ef          	jal	80001444 <wakeup>
  release(&pi->lock);
    80003b78:	8526                	mv	a0,s1
    80003b7a:	018020ef          	jal	80005b92 <release>
  return i;
    80003b7e:	b789                	j	80003ac0 <pipewrite+0x58>
  int i = 0;
    80003b80:	4901                	li	s2,0
    80003b82:	b7fd                	j	80003b70 <pipewrite+0x108>

0000000080003b84 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80003b84:	711d                	addi	sp,sp,-96
    80003b86:	ec86                	sd	ra,88(sp)
    80003b88:	e8a2                	sd	s0,80(sp)
    80003b8a:	e4a6                	sd	s1,72(sp)
    80003b8c:	e0ca                	sd	s2,64(sp)
    80003b8e:	fc4e                	sd	s3,56(sp)
    80003b90:	f852                	sd	s4,48(sp)
    80003b92:	f456                	sd	s5,40(sp)
    80003b94:	1080                	addi	s0,sp,96
    80003b96:	84aa                	mv	s1,a0
    80003b98:	89ae                	mv	s3,a1
    80003b9a:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80003b9c:	a22fd0ef          	jal	80000dbe <myproc>
    80003ba0:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80003ba2:	8526                	mv	a0,s1
    80003ba4:	767010ef          	jal	80005b0a <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003ba8:	2184a703          	lw	a4,536(s1)
    80003bac:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80003bb0:	21848a13          	addi	s4,s1,536
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003bb4:	02f71e63          	bne	a4,a5,80003bf0 <piperead+0x6c>
    80003bb8:	2244a783          	lw	a5,548(s1)
    80003bbc:	c3b9                	beqz	a5,80003c02 <piperead+0x7e>
    if (killed(pr)) {
    80003bbe:	854a                	mv	a0,s2
    80003bc0:	a71fd0ef          	jal	80001630 <killed>
    80003bc4:	e915                	bnez	a0,80003bf8 <piperead+0x74>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80003bc6:	8552                	mv	a0,s4
    80003bc8:	811fd0ef          	jal	800013d8 <sleep_prepare>
    release(&pi->lock);
    80003bcc:	8526                	mv	a0,s1
    80003bce:	7c5010ef          	jal	80005b92 <release>
    sleep();
    80003bd2:	843fd0ef          	jal	80001414 <sleep>
    acquire(&pi->lock);
    80003bd6:	8526                	mv	a0,s1
    80003bd8:	733010ef          	jal	80005b0a <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003bdc:	2184a703          	lw	a4,536(s1)
    80003be0:	21c4a783          	lw	a5,540(s1)
    80003be4:	fcf70ae3          	beq	a4,a5,80003bb8 <piperead+0x34>
    80003be8:	f05a                	sd	s6,32(sp)
    80003bea:	ec5e                	sd	s7,24(sp)
    80003bec:	e862                	sd	s8,16(sp)
    80003bee:	a829                	j	80003c08 <piperead+0x84>
    80003bf0:	f05a                	sd	s6,32(sp)
    80003bf2:	ec5e                	sd	s7,24(sp)
    80003bf4:	e862                	sd	s8,16(sp)
    80003bf6:	a809                	j	80003c08 <piperead+0x84>
      release(&pi->lock);
    80003bf8:	8526                	mv	a0,s1
    80003bfa:	799010ef          	jal	80005b92 <release>
      return -1;
    80003bfe:	5a7d                	li	s4,-1
    80003c00:	a0b5                	j	80003c6c <piperead+0xe8>
    80003c02:	f05a                	sd	s6,32(sp)
    80003c04:	ec5e                	sd	s7,24(sp)
    80003c06:	e862                	sd	s8,16(sp)
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003c08:	4a01                	li	s4,0
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80003c0a:	faf40c13          	addi	s8,s0,-81
    80003c0e:	4b85                	li	s7,1
    80003c10:	5b7d                	li	s6,-1
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003c12:	05505363          	blez	s5,80003c58 <piperead+0xd4>
    if (pi->nread == pi->nwrite)
    80003c16:	2184a783          	lw	a5,536(s1)
    80003c1a:	21c4a703          	lw	a4,540(s1)
    80003c1e:	02f70d63          	beq	a4,a5,80003c58 <piperead+0xd4>
    ch = pi->data[pi->nread % PIPESIZE];
    80003c22:	1ff7f793          	andi	a5,a5,511
    80003c26:	97a6                	add	a5,a5,s1
    80003c28:	0187c783          	lbu	a5,24(a5)
    80003c2c:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80003c30:	875e                	mv	a4,s7
    80003c32:	86e2                	mv	a3,s8
    80003c34:	864e                	mv	a2,s3
    80003c36:	04893583          	ld	a1,72(s2)
    80003c3a:	05093503          	ld	a0,80(s2)
    80003c3e:	dbbfc0ef          	jal	800009f8 <copyout>
    80003c42:	03650f63          	beq	a0,s6,80003c80 <piperead+0xfc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80003c46:	2184a783          	lw	a5,536(s1)
    80003c4a:	2785                	addiw	a5,a5,1
    80003c4c:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003c50:	2a05                	addiw	s4,s4,1
    80003c52:	0985                	addi	s3,s3,1
    80003c54:	fd4a91e3          	bne	s5,s4,80003c16 <piperead+0x92>
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80003c58:	21c48513          	addi	a0,s1,540
    80003c5c:	fe8fd0ef          	jal	80001444 <wakeup>
  release(&pi->lock);
    80003c60:	8526                	mv	a0,s1
    80003c62:	731010ef          	jal	80005b92 <release>
    80003c66:	7b02                	ld	s6,32(sp)
    80003c68:	6be2                	ld	s7,24(sp)
    80003c6a:	6c42                	ld	s8,16(sp)
  return i;
}
    80003c6c:	8552                	mv	a0,s4
    80003c6e:	60e6                	ld	ra,88(sp)
    80003c70:	6446                	ld	s0,80(sp)
    80003c72:	64a6                	ld	s1,72(sp)
    80003c74:	6906                	ld	s2,64(sp)
    80003c76:	79e2                	ld	s3,56(sp)
    80003c78:	7a42                	ld	s4,48(sp)
    80003c7a:	7aa2                	ld	s5,40(sp)
    80003c7c:	6125                	addi	sp,sp,96
    80003c7e:	8082                	ret
      if (i == 0)
    80003c80:	fc0a1ce3          	bnez	s4,80003c58 <piperead+0xd4>
        i = -1;
    80003c84:	8a2a                	mv	s4,a0
    80003c86:	bfc9                	j	80003c58 <piperead+0xd4>

0000000080003c88 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80003c88:	1141                	addi	sp,sp,-16
    80003c8a:	e406                	sd	ra,8(sp)
    80003c8c:	e022                	sd	s0,0(sp)
    80003c8e:	0800                	addi	s0,sp,16
    80003c90:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80003c92:	0035151b          	slliw	a0,a0,0x3
    80003c96:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80003c98:	8b89                	andi	a5,a5,2
    80003c9a:	c399                	beqz	a5,80003ca0 <flags2perm+0x18>
    perm |= PTE_W;
    80003c9c:	00456513          	ori	a0,a0,4
  return perm;
}
    80003ca0:	60a2                	ld	ra,8(sp)
    80003ca2:	6402                	ld	s0,0(sp)
    80003ca4:	0141                	addi	sp,sp,16
    80003ca6:	8082                	ret

0000000080003ca8 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80003ca8:	de010113          	addi	sp,sp,-544
    80003cac:	20113c23          	sd	ra,536(sp)
    80003cb0:	20813823          	sd	s0,528(sp)
    80003cb4:	20913423          	sd	s1,520(sp)
    80003cb8:	21213023          	sd	s2,512(sp)
    80003cbc:	1400                	addi	s0,sp,544
    80003cbe:	892a                	mv	s2,a0
    80003cc0:	dea43823          	sd	a0,-528(s0)
    80003cc4:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80003cc8:	8f6fd0ef          	jal	80000dbe <myproc>
    80003ccc:	84aa                	mv	s1,a0

  begin_op();
    80003cce:	c86ff0ef          	jal	80003154 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80003cd2:	854a                	mv	a0,s2
    80003cd4:	aa2ff0ef          	jal	80002f76 <namei>
    80003cd8:	cd21                	beqz	a0,80003d30 <kexec+0x88>
    80003cda:	fbd2                	sd	s4,496(sp)
    80003cdc:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80003cde:	a0dfe0ef          	jal	800026ea <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80003ce2:	04000713          	li	a4,64
    80003ce6:	4681                	li	a3,0
    80003ce8:	e5040613          	addi	a2,s0,-432
    80003cec:	4581                	li	a1,0
    80003cee:	8552                	mv	a0,s4
    80003cf0:	dd5fe0ef          	jal	80002ac4 <readi>
    80003cf4:	04000793          	li	a5,64
    80003cf8:	00f51a63          	bne	a0,a5,80003d0c <kexec+0x64>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80003cfc:	e5042703          	lw	a4,-432(s0)
    80003d00:	464c47b7          	lui	a5,0x464c4
    80003d04:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80003d08:	02f70863          	beq	a4,a5,80003d38 <kexec+0x90>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80003d0c:	8552                	mv	a0,s4
    80003d0e:	c31fe0ef          	jal	8000293e <iunlockput>
    end_op();
    80003d12:	cceff0ef          	jal	800031e0 <end_op>
  }
  return -1;
    80003d16:	557d                	li	a0,-1
    80003d18:	7a5e                	ld	s4,496(sp)
}
    80003d1a:	21813083          	ld	ra,536(sp)
    80003d1e:	21013403          	ld	s0,528(sp)
    80003d22:	20813483          	ld	s1,520(sp)
    80003d26:	20013903          	ld	s2,512(sp)
    80003d2a:	22010113          	addi	sp,sp,544
    80003d2e:	8082                	ret
    end_op();
    80003d30:	cb0ff0ef          	jal	800031e0 <end_op>
    return -1;
    80003d34:	557d                	li	a0,-1
    80003d36:	b7d5                	j	80003d1a <kexec+0x72>
    80003d38:	f3da                	sd	s6,480(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80003d3a:	8526                	mv	a0,s1
    80003d3c:	998fd0ef          	jal	80000ed4 <proc_pagetable>
    80003d40:	8b2a                	mv	s6,a0
    80003d42:	26050c63          	beqz	a0,80003fba <kexec+0x312>
    80003d46:	ffce                	sd	s3,504(sp)
    80003d48:	f7d6                	sd	s5,488(sp)
    80003d4a:	efde                	sd	s7,472(sp)
    80003d4c:	ebe2                	sd	s8,464(sp)
    80003d4e:	e7e6                	sd	s9,456(sp)
    80003d50:	e3ea                	sd	s10,448(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003d52:	e8845783          	lhu	a5,-376(s0)
    80003d56:	14078263          	beqz	a5,80003e9a <kexec+0x1f2>
    80003d5a:	ff6e                	sd	s11,440(sp)
    80003d5c:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003d60:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003d62:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003d64:	03800d93          	li	s11,56
    if (ph.vaddr % PGSIZE != 0)
    80003d68:	6c85                	lui	s9,0x1
    80003d6a:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80003d6e:	def43423          	sd	a5,-536(s0)

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80003d72:	6a85                	lui	s5,0x1
    80003d74:	a085                	j	80003dd4 <kexec+0x12c>
      panic("loadseg: address should exist");
    80003d76:	00003517          	auipc	a0,0x3
    80003d7a:	7ea50513          	addi	a0,a0,2026 # 80007560 <etext+0x560>
    80003d7e:	31b010ef          	jal	80005898 <panic>
    if (sz - i < PGSIZE)
    80003d82:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80003d84:	874a                	mv	a4,s2
    80003d86:	009b86bb          	addw	a3,s7,s1
    80003d8a:	4581                	li	a1,0
    80003d8c:	8552                	mv	a0,s4
    80003d8e:	d37fe0ef          	jal	80002ac4 <readi>
    80003d92:	22a91863          	bne	s2,a0,80003fc2 <kexec+0x31a>
  for (i = 0; i < sz; i += PGSIZE) {
    80003d96:	009a84bb          	addw	s1,s5,s1
    80003d9a:	0334f263          	bgeu	s1,s3,80003dbe <kexec+0x116>
    pa = walkaddr(pagetable, va + i);
    80003d9e:	02049593          	slli	a1,s1,0x20
    80003da2:	9181                	srli	a1,a1,0x20
    80003da4:	95e2                	add	a1,a1,s8
    80003da6:	855a                	mv	a0,s6
    80003da8:	ee6fc0ef          	jal	8000048e <walkaddr>
    80003dac:	862a                	mv	a2,a0
    if (pa == 0)
    80003dae:	d561                	beqz	a0,80003d76 <kexec+0xce>
    if (sz - i < PGSIZE)
    80003db0:	409987bb          	subw	a5,s3,s1
    80003db4:	893e                	mv	s2,a5
    80003db6:	fcfcf6e3          	bgeu	s9,a5,80003d82 <kexec+0xda>
    80003dba:	8956                	mv	s2,s5
    80003dbc:	b7d9                	j	80003d82 <kexec+0xda>
    sz = sz1;
    80003dbe:	df843903          	ld	s2,-520(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003dc2:	2d05                	addiw	s10,s10,1
    80003dc4:	e0843783          	ld	a5,-504(s0)
    80003dc8:	0387869b          	addiw	a3,a5,56
    80003dcc:	e8845783          	lhu	a5,-376(s0)
    80003dd0:	06fd5d63          	bge	s10,a5,80003e4a <kexec+0x1a2>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003dd4:	e0d43423          	sd	a3,-504(s0)
    80003dd8:	876e                	mv	a4,s11
    80003dda:	e1840613          	addi	a2,s0,-488
    80003dde:	4581                	li	a1,0
    80003de0:	8552                	mv	a0,s4
    80003de2:	ce3fe0ef          	jal	80002ac4 <readi>
    80003de6:	1db51c63          	bne	a0,s11,80003fbe <kexec+0x316>
    if (ph.type != ELF_PROG_LOAD)
    80003dea:	e1842783          	lw	a5,-488(s0)
    80003dee:	4705                	li	a4,1
    80003df0:	fce799e3          	bne	a5,a4,80003dc2 <kexec+0x11a>
    if (ph.memsz < ph.filesz)
    80003df4:	e4043483          	ld	s1,-448(s0)
    80003df8:	e3843783          	ld	a5,-456(s0)
    80003dfc:	1ef4e163          	bltu	s1,a5,80003fde <kexec+0x336>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80003e00:	e2843783          	ld	a5,-472(s0)
    80003e04:	94be                	add	s1,s1,a5
    80003e06:	1cf4ef63          	bltu	s1,a5,80003fe4 <kexec+0x33c>
    if (ph.vaddr % PGSIZE != 0)
    80003e0a:	de843703          	ld	a4,-536(s0)
    80003e0e:	8ff9                	and	a5,a5,a4
    80003e10:	1c079d63          	bnez	a5,80003fea <kexec+0x342>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80003e14:	e1c42503          	lw	a0,-484(s0)
    80003e18:	e71ff0ef          	jal	80003c88 <flags2perm>
    80003e1c:	86aa                	mv	a3,a0
    80003e1e:	8626                	mv	a2,s1
    80003e20:	85ca                	mv	a1,s2
    80003e22:	855a                	mv	a0,s6
    80003e24:	941fc0ef          	jal	80000764 <uvmalloc>
    80003e28:	dea43c23          	sd	a0,-520(s0)
    80003e2c:	1c050263          	beqz	a0,80003ff0 <kexec+0x348>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003e30:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80003e34:	00098863          	beqz	s3,80003e44 <kexec+0x19c>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003e38:	e2843c03          	ld	s8,-472(s0)
    80003e3c:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80003e40:	4481                	li	s1,0
    80003e42:	bfb1                	j	80003d9e <kexec+0xf6>
    sz = sz1;
    80003e44:	df843903          	ld	s2,-520(s0)
    80003e48:	bfad                	j	80003dc2 <kexec+0x11a>
    80003e4a:	7dfa                	ld	s11,440(sp)
  iunlockput(ip);
    80003e4c:	8552                	mv	a0,s4
    80003e4e:	af1fe0ef          	jal	8000293e <iunlockput>
  end_op();
    80003e52:	b8eff0ef          	jal	800031e0 <end_op>
  p = myproc();
    80003e56:	f69fc0ef          	jal	80000dbe <myproc>
    80003e5a:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80003e5c:	04853a83          	ld	s5,72(a0)
  sz = PGROUNDUP(sz);
    80003e60:	6c05                	lui	s8,0x1
    80003e62:	1c7d                	addi	s8,s8,-1 # fff <_entry-0x7ffff001>
    80003e64:	9c4a                	add	s8,s8,s2
    80003e66:	77fd                	lui	a5,0xfffff
    80003e68:	00fc7c33          	and	s8,s8,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80003e6c:	4691                	li	a3,4
    80003e6e:	660d                	lui	a2,0x3
    80003e70:	9662                	add	a2,a2,s8
    80003e72:	85e2                	mv	a1,s8
    80003e74:	855a                	mv	a0,s6
    80003e76:	8effc0ef          	jal	80000764 <uvmalloc>
    80003e7a:	892a                	mv	s2,a0
    80003e7c:	e10d                	bnez	a0,80003e9e <kexec+0x1f6>
    proc_freepagetable(pagetable, sz);
    80003e7e:	85e2                	mv	a1,s8
    80003e80:	855a                	mv	a0,s6
    80003e82:	8d6fd0ef          	jal	80000f58 <proc_freepagetable>
  return -1;
    80003e86:	557d                	li	a0,-1
    80003e88:	79fe                	ld	s3,504(sp)
    80003e8a:	7a5e                	ld	s4,496(sp)
    80003e8c:	7abe                	ld	s5,488(sp)
    80003e8e:	7b1e                	ld	s6,480(sp)
    80003e90:	6bfe                	ld	s7,472(sp)
    80003e92:	6c5e                	ld	s8,464(sp)
    80003e94:	6cbe                	ld	s9,456(sp)
    80003e96:	6d1e                	ld	s10,448(sp)
    80003e98:	b549                	j	80003d1a <kexec+0x72>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003e9a:	4901                	li	s2,0
    80003e9c:	bf45                	j	80003e4c <kexec+0x1a4>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80003e9e:	75f5                	lui	a1,0xffffd
    80003ea0:	95aa                	add	a1,a1,a0
    80003ea2:	855a                	mv	a0,s6
    80003ea4:	a93fc0ef          	jal	80000936 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80003ea8:	7a79                	lui	s4,0xffffe
    80003eaa:	9a4a                	add	s4,s4,s2
  for (argc = 0; argv[argc]; argc++) {
    80003eac:	e0043783          	ld	a5,-512(s0)
    80003eb0:	6388                	ld	a0,0(a5)
    80003eb2:	c545                	beqz	a0,80003f5a <kexec+0x2b2>
  sp = sz;
    80003eb4:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80003eb6:	4481                	li	s1,0
    ustack[argc] = sp;
    80003eb8:	e9040b93          	addi	s7,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80003ebc:	c2cfc0ef          	jal	800002e8 <strlen>
    80003ec0:	0015079b          	addiw	a5,a0,1
    80003ec4:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80003ec8:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80003ecc:	134c6563          	bltu	s8,s4,80003ff6 <kexec+0x34e>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80003ed0:	e0043d03          	ld	s10,-512(s0)
    80003ed4:	000d3c83          	ld	s9,0(s10)
    80003ed8:	8566                	mv	a0,s9
    80003eda:	c0efc0ef          	jal	800002e8 <strlen>
    80003ede:	0015071b          	addiw	a4,a0,1
    80003ee2:	86e6                	mv	a3,s9
    80003ee4:	8662                	mv	a2,s8
    80003ee6:	85ca                	mv	a1,s2
    80003ee8:	855a                	mv	a0,s6
    80003eea:	b0ffc0ef          	jal	800009f8 <copyout>
    80003eee:	10054663          	bltz	a0,80003ffa <kexec+0x352>
    ustack[argc] = sp;
    80003ef2:	00349793          	slli	a5,s1,0x3
    80003ef6:	97de                	add	a5,a5,s7
    80003ef8:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffdba10>
  for (argc = 0; argv[argc]; argc++) {
    80003efc:	0485                	addi	s1,s1,1
    80003efe:	008d0793          	addi	a5,s10,8
    80003f02:	e0f43023          	sd	a5,-512(s0)
    80003f06:	008d3503          	ld	a0,8(s10)
    80003f0a:	f94d                	bnez	a0,80003ebc <kexec+0x214>
  ustack[argc] = 0;
    80003f0c:	00349793          	slli	a5,s1,0x3
    80003f10:	f9078793          	addi	a5,a5,-112
    80003f14:	97a2                	add	a5,a5,s0
    80003f16:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80003f1a:	00349713          	slli	a4,s1,0x3
    80003f1e:	0721                	addi	a4,a4,8
    80003f20:	40ec0bb3          	sub	s7,s8,a4
  sp -= sp % 16;
    80003f24:	ff0bfb93          	andi	s7,s7,-16
  sz = sz1;
    80003f28:	8c4a                	mv	s8,s2
  if (sp < stackbase)
    80003f2a:	f54beae3          	bltu	s7,s4,80003e7e <kexec+0x1d6>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80003f2e:	e9040693          	addi	a3,s0,-368
    80003f32:	865e                	mv	a2,s7
    80003f34:	85ca                	mv	a1,s2
    80003f36:	855a                	mv	a0,s6
    80003f38:	ac1fc0ef          	jal	800009f8 <copyout>
    80003f3c:	f40541e3          	bltz	a0,80003e7e <kexec+0x1d6>
  p->trapframe->a1 = sp;
    80003f40:	0589b783          	ld	a5,88(s3)
    80003f44:	0777bc23          	sd	s7,120(a5)
  for (last = s = path; *s; s++)
    80003f48:	df043783          	ld	a5,-528(s0)
    80003f4c:	0007c703          	lbu	a4,0(a5)
    80003f50:	c30d                	beqz	a4,80003f72 <kexec+0x2ca>
    80003f52:	0785                	addi	a5,a5,1
    if (*s == '/')
    80003f54:	02f00693          	li	a3,47
    80003f58:	a801                	j	80003f68 <kexec+0x2c0>
  sp = sz;
    80003f5a:	8c4a                	mv	s8,s2
  for (argc = 0; argv[argc]; argc++) {
    80003f5c:	4481                	li	s1,0
    80003f5e:	b77d                	j	80003f0c <kexec+0x264>
  for (last = s = path; *s; s++)
    80003f60:	0785                	addi	a5,a5,1
    80003f62:	fff7c703          	lbu	a4,-1(a5)
    80003f66:	c711                	beqz	a4,80003f72 <kexec+0x2ca>
    if (*s == '/')
    80003f68:	fed71ce3          	bne	a4,a3,80003f60 <kexec+0x2b8>
      last = s + 1;
    80003f6c:	def43823          	sd	a5,-528(s0)
    80003f70:	bfc5                	j	80003f60 <kexec+0x2b8>
  safestrcpy(p->name, last, sizeof(p->name));
    80003f72:	4641                	li	a2,16
    80003f74:	df043583          	ld	a1,-528(s0)
    80003f78:	15898513          	addi	a0,s3,344
    80003f7c:	b36fc0ef          	jal	800002b2 <safestrcpy>
  oldpagetable = p->pagetable;
    80003f80:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80003f84:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80003f88:	0529b423          	sd	s2,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80003f8c:	0589b783          	ld	a5,88(s3)
    80003f90:	e6843703          	ld	a4,-408(s0)
    80003f94:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80003f96:	0589b783          	ld	a5,88(s3)
    80003f9a:	0377b823          	sd	s7,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80003f9e:	85d6                	mv	a1,s5
    80003fa0:	fb9fc0ef          	jal	80000f58 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80003fa4:	0004851b          	sext.w	a0,s1
    80003fa8:	79fe                	ld	s3,504(sp)
    80003faa:	7a5e                	ld	s4,496(sp)
    80003fac:	7abe                	ld	s5,488(sp)
    80003fae:	7b1e                	ld	s6,480(sp)
    80003fb0:	6bfe                	ld	s7,472(sp)
    80003fb2:	6c5e                	ld	s8,464(sp)
    80003fb4:	6cbe                	ld	s9,456(sp)
    80003fb6:	6d1e                	ld	s10,448(sp)
    80003fb8:	b38d                	j	80003d1a <kexec+0x72>
    80003fba:	7b1e                	ld	s6,480(sp)
    80003fbc:	bb81                	j	80003d0c <kexec+0x64>
    80003fbe:	df243c23          	sd	s2,-520(s0)
    proc_freepagetable(pagetable, sz);
    80003fc2:	df843583          	ld	a1,-520(s0)
    80003fc6:	855a                	mv	a0,s6
    80003fc8:	f91fc0ef          	jal	80000f58 <proc_freepagetable>
  if (ip) {
    80003fcc:	79fe                	ld	s3,504(sp)
    80003fce:	7abe                	ld	s5,488(sp)
    80003fd0:	7b1e                	ld	s6,480(sp)
    80003fd2:	6bfe                	ld	s7,472(sp)
    80003fd4:	6c5e                	ld	s8,464(sp)
    80003fd6:	6cbe                	ld	s9,456(sp)
    80003fd8:	6d1e                	ld	s10,448(sp)
    80003fda:	7dfa                	ld	s11,440(sp)
    80003fdc:	bb05                	j	80003d0c <kexec+0x64>
    80003fde:	df243c23          	sd	s2,-520(s0)
    80003fe2:	b7c5                	j	80003fc2 <kexec+0x31a>
    80003fe4:	df243c23          	sd	s2,-520(s0)
    80003fe8:	bfe9                	j	80003fc2 <kexec+0x31a>
    80003fea:	df243c23          	sd	s2,-520(s0)
    80003fee:	bfd1                	j	80003fc2 <kexec+0x31a>
    80003ff0:	df243c23          	sd	s2,-520(s0)
    80003ff4:	b7f9                	j	80003fc2 <kexec+0x31a>
  sz = sz1;
    80003ff6:	8c4a                	mv	s8,s2
    80003ff8:	b559                	j	80003e7e <kexec+0x1d6>
    80003ffa:	8c4a                	mv	s8,s2
    80003ffc:	b549                	j	80003e7e <kexec+0x1d6>

0000000080003ffe <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80003ffe:	7179                	addi	sp,sp,-48
    80004000:	f406                	sd	ra,40(sp)
    80004002:	f022                	sd	s0,32(sp)
    80004004:	ec26                	sd	s1,24(sp)
    80004006:	e84a                	sd	s2,16(sp)
    80004008:	1800                	addi	s0,sp,48
    8000400a:	892e                	mv	s2,a1
    8000400c:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    8000400e:	fdc40593          	addi	a1,s0,-36
    80004012:	cfffd0ef          	jal	80001d10 <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004016:	fdc42703          	lw	a4,-36(s0)
    8000401a:	47bd                	li	a5,15
    8000401c:	02e7ea63          	bltu	a5,a4,80004050 <argfd+0x52>
    80004020:	d9ffc0ef          	jal	80000dbe <myproc>
    80004024:	fdc42703          	lw	a4,-36(s0)
    80004028:	00371793          	slli	a5,a4,0x3
    8000402c:	0d078793          	addi	a5,a5,208
    80004030:	953e                	add	a0,a0,a5
    80004032:	611c                	ld	a5,0(a0)
    80004034:	c385                	beqz	a5,80004054 <argfd+0x56>
    return -1;
  if (pfd)
    80004036:	00090463          	beqz	s2,8000403e <argfd+0x40>
    *pfd = fd;
    8000403a:	00e92023          	sw	a4,0(s2)
  if (pf)
    *pf = f;
  return 0;
    8000403e:	4501                	li	a0,0
  if (pf)
    80004040:	c091                	beqz	s1,80004044 <argfd+0x46>
    *pf = f;
    80004042:	e09c                	sd	a5,0(s1)
}
    80004044:	70a2                	ld	ra,40(sp)
    80004046:	7402                	ld	s0,32(sp)
    80004048:	64e2                	ld	s1,24(sp)
    8000404a:	6942                	ld	s2,16(sp)
    8000404c:	6145                	addi	sp,sp,48
    8000404e:	8082                	ret
    return -1;
    80004050:	557d                	li	a0,-1
    80004052:	bfcd                	j	80004044 <argfd+0x46>
    80004054:	557d                	li	a0,-1
    80004056:	b7fd                	j	80004044 <argfd+0x46>

0000000080004058 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004058:	1101                	addi	sp,sp,-32
    8000405a:	ec06                	sd	ra,24(sp)
    8000405c:	e822                	sd	s0,16(sp)
    8000405e:	e426                	sd	s1,8(sp)
    80004060:	1000                	addi	s0,sp,32
    80004062:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004064:	d5bfc0ef          	jal	80000dbe <myproc>
    80004068:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    8000406a:	0d050793          	addi	a5,a0,208
    8000406e:	4501                	li	a0,0
    80004070:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    80004072:	6398                	ld	a4,0(a5)
    80004074:	cb19                	beqz	a4,8000408a <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    80004076:	2505                	addiw	a0,a0,1
    80004078:	07a1                	addi	a5,a5,8
    8000407a:	fed51ce3          	bne	a0,a3,80004072 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    8000407e:	557d                	li	a0,-1
}
    80004080:	60e2                	ld	ra,24(sp)
    80004082:	6442                	ld	s0,16(sp)
    80004084:	64a2                	ld	s1,8(sp)
    80004086:	6105                	addi	sp,sp,32
    80004088:	8082                	ret
      p->ofile[fd] = f;
    8000408a:	00351793          	slli	a5,a0,0x3
    8000408e:	0d078793          	addi	a5,a5,208
    80004092:	963e                	add	a2,a2,a5
    80004094:	e204                	sd	s1,0(a2)
      return fd;
    80004096:	b7ed                	j	80004080 <fdalloc+0x28>

0000000080004098 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    80004098:	715d                	addi	sp,sp,-80
    8000409a:	e486                	sd	ra,72(sp)
    8000409c:	e0a2                	sd	s0,64(sp)
    8000409e:	fc26                	sd	s1,56(sp)
    800040a0:	f84a                	sd	s2,48(sp)
    800040a2:	f052                	sd	s4,32(sp)
    800040a4:	ec56                	sd	s5,24(sp)
    800040a6:	e85a                	sd	s6,16(sp)
    800040a8:	0880                	addi	s0,sp,80
    800040aa:	8a2e                	mv	s4,a1
    800040ac:	8ab2                	mv	s5,a2
    800040ae:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800040b0:	fb040593          	addi	a1,s0,-80
    800040b4:	eddfe0ef          	jal	80002f90 <nameiparent>
    800040b8:	84aa                	mv	s1,a0
    800040ba:	12050f63          	beqz	a0,800041f8 <create+0x160>
    return 0;

  ilock(dp);
    800040be:	e2cfe0ef          	jal	800026ea <ilock>

  if (dp->nlink == 0) {
    800040c2:	04a49783          	lh	a5,74(s1)
    800040c6:	cbb9                	beqz	a5,8000411c <create+0x84>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    800040c8:	7761                	lui	a4,0xffff8
    800040ca:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd4a11>
    800040cc:	97ba                	add	a5,a5,a4
    800040ce:	e781                	bnez	a5,800040d6 <create+0x3e>
    800040d0:	fffa0793          	addi	a5,s4,-1 # ffffffffffffdfff <end+0xffffffff7ffdaa0f>
    800040d4:	cba9                	beqz	a5,80004126 <create+0x8e>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    800040d6:	4601                	li	a2,0
    800040d8:	fb040593          	addi	a1,s0,-80
    800040dc:	8526                	mv	a0,s1
    800040de:	bf5fe0ef          	jal	80002cd2 <dirlookup>
    800040e2:	892a                	mv	s2,a0
    800040e4:	c939                	beqz	a0,8000413a <create+0xa2>
    iunlockput(dp);
    800040e6:	8526                	mv	a0,s1
    800040e8:	857fe0ef          	jal	8000293e <iunlockput>
    ilock(ip);
    800040ec:	854a                	mv	a0,s2
    800040ee:	dfcfe0ef          	jal	800026ea <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    800040f2:	4789                	li	a5,2
    800040f4:	02fa1e63          	bne	s4,a5,80004130 <create+0x98>
    800040f8:	04495783          	lhu	a5,68(s2)
    800040fc:	37f9                	addiw	a5,a5,-2
    800040fe:	17c2                	slli	a5,a5,0x30
    80004100:	93c1                	srli	a5,a5,0x30
    80004102:	4705                	li	a4,1
    80004104:	02f76663          	bltu	a4,a5,80004130 <create+0x98>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004108:	854a                	mv	a0,s2
    8000410a:	60a6                	ld	ra,72(sp)
    8000410c:	6406                	ld	s0,64(sp)
    8000410e:	74e2                	ld	s1,56(sp)
    80004110:	7942                	ld	s2,48(sp)
    80004112:	7a02                	ld	s4,32(sp)
    80004114:	6ae2                	ld	s5,24(sp)
    80004116:	6b42                	ld	s6,16(sp)
    80004118:	6161                	addi	sp,sp,80
    8000411a:	8082                	ret
    iunlockput(dp);
    8000411c:	8526                	mv	a0,s1
    8000411e:	821fe0ef          	jal	8000293e <iunlockput>
    return 0;
    80004122:	4901                	li	s2,0
    80004124:	b7d5                	j	80004108 <create+0x70>
    iunlockput(dp);
    80004126:	8526                	mv	a0,s1
    80004128:	817fe0ef          	jal	8000293e <iunlockput>
    return 0;
    8000412c:	4901                	li	s2,0
    8000412e:	bfe9                	j	80004108 <create+0x70>
    iunlockput(ip);
    80004130:	854a                	mv	a0,s2
    80004132:	80dfe0ef          	jal	8000293e <iunlockput>
    return 0;
    80004136:	4901                	li	s2,0
    80004138:	bfc1                	j	80004108 <create+0x70>
    8000413a:	f44e                	sd	s3,40(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    8000413c:	85d2                	mv	a1,s4
    8000413e:	4088                	lw	a0,0(s1)
    80004140:	c3afe0ef          	jal	8000257a <ialloc>
    80004144:	89aa                	mv	s3,a0
    80004146:	cd1d                	beqz	a0,80004184 <create+0xec>
  ilock(ip);
    80004148:	da2fe0ef          	jal	800026ea <ilock>
  ip->major = major;
    8000414c:	05599323          	sh	s5,70(s3)
  ip->minor = minor;
    80004150:	05699423          	sh	s6,72(s3)
  ip->nlink = 1;
    80004154:	4705                	li	a4,1
    80004156:	04e99523          	sh	a4,74(s3)
  iupdate(ip);
    8000415a:	854e                	mv	a0,s3
    8000415c:	cdafe0ef          	jal	80002636 <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    80004160:	4705                	li	a4,1
    80004162:	02ea0763          	beq	s4,a4,80004190 <create+0xf8>
  if (dirlink(dp, name, ip->inum) < 0)
    80004166:	0049a603          	lw	a2,4(s3)
    8000416a:	fb040593          	addi	a1,s0,-80
    8000416e:	8526                	mv	a0,s1
    80004170:	d5dfe0ef          	jal	80002ecc <dirlink>
    80004174:	06054563          	bltz	a0,800041de <create+0x146>
  iunlockput(dp);
    80004178:	8526                	mv	a0,s1
    8000417a:	fc4fe0ef          	jal	8000293e <iunlockput>
  return ip;
    8000417e:	894e                	mv	s2,s3
    80004180:	79a2                	ld	s3,40(sp)
    80004182:	b759                	j	80004108 <create+0x70>
    iunlockput(dp);
    80004184:	8526                	mv	a0,s1
    80004186:	fb8fe0ef          	jal	8000293e <iunlockput>
    return 0;
    8000418a:	894e                	mv	s2,s3
    8000418c:	79a2                	ld	s3,40(sp)
    8000418e:	bfad                	j	80004108 <create+0x70>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004190:	0049a603          	lw	a2,4(s3)
    80004194:	00003597          	auipc	a1,0x3
    80004198:	3ec58593          	addi	a1,a1,1004 # 80007580 <etext+0x580>
    8000419c:	854e                	mv	a0,s3
    8000419e:	d2ffe0ef          	jal	80002ecc <dirlink>
    800041a2:	02054e63          	bltz	a0,800041de <create+0x146>
    800041a6:	40d0                	lw	a2,4(s1)
    800041a8:	00003597          	auipc	a1,0x3
    800041ac:	3e058593          	addi	a1,a1,992 # 80007588 <etext+0x588>
    800041b0:	854e                	mv	a0,s3
    800041b2:	d1bfe0ef          	jal	80002ecc <dirlink>
    800041b6:	02054463          	bltz	a0,800041de <create+0x146>
  if (dirlink(dp, name, ip->inum) < 0)
    800041ba:	0049a603          	lw	a2,4(s3)
    800041be:	fb040593          	addi	a1,s0,-80
    800041c2:	8526                	mv	a0,s1
    800041c4:	d09fe0ef          	jal	80002ecc <dirlink>
    800041c8:	00054b63          	bltz	a0,800041de <create+0x146>
    dp->nlink++; // for ".."
    800041cc:	04a4d783          	lhu	a5,74(s1)
    800041d0:	2785                	addiw	a5,a5,1
    800041d2:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800041d6:	8526                	mv	a0,s1
    800041d8:	c5efe0ef          	jal	80002636 <iupdate>
    800041dc:	bf71                	j	80004178 <create+0xe0>
  ip->nlink = 0;
    800041de:	04099523          	sh	zero,74(s3)
  iupdate(ip);
    800041e2:	854e                	mv	a0,s3
    800041e4:	c52fe0ef          	jal	80002636 <iupdate>
  iunlockput(ip);
    800041e8:	854e                	mv	a0,s3
    800041ea:	f54fe0ef          	jal	8000293e <iunlockput>
  iunlockput(dp);
    800041ee:	8526                	mv	a0,s1
    800041f0:	f4efe0ef          	jal	8000293e <iunlockput>
  return 0;
    800041f4:	79a2                	ld	s3,40(sp)
    800041f6:	bf09                	j	80004108 <create+0x70>
    return 0;
    800041f8:	892a                	mv	s2,a0
    800041fa:	b739                	j	80004108 <create+0x70>

00000000800041fc <sys_dup>:
{
    800041fc:	7179                	addi	sp,sp,-48
    800041fe:	f406                	sd	ra,40(sp)
    80004200:	f022                	sd	s0,32(sp)
    80004202:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004204:	fd840613          	addi	a2,s0,-40
    80004208:	4581                	li	a1,0
    8000420a:	4501                	li	a0,0
    8000420c:	df3ff0ef          	jal	80003ffe <argfd>
    return -1;
    80004210:	57fd                	li	a5,-1
  if (argfd(0, 0, &f) < 0)
    80004212:	02054363          	bltz	a0,80004238 <sys_dup+0x3c>
    80004216:	ec26                	sd	s1,24(sp)
    80004218:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    8000421a:	fd843483          	ld	s1,-40(s0)
    8000421e:	8526                	mv	a0,s1
    80004220:	e39ff0ef          	jal	80004058 <fdalloc>
    80004224:	892a                	mv	s2,a0
    return -1;
    80004226:	57fd                	li	a5,-1
  if ((fd = fdalloc(f)) < 0)
    80004228:	00054d63          	bltz	a0,80004242 <sys_dup+0x46>
  filedup(f);
    8000422c:	8526                	mv	a0,s1
    8000422e:	b9aff0ef          	jal	800035c8 <filedup>
  return fd;
    80004232:	87ca                	mv	a5,s2
    80004234:	64e2                	ld	s1,24(sp)
    80004236:	6942                	ld	s2,16(sp)
}
    80004238:	853e                	mv	a0,a5
    8000423a:	70a2                	ld	ra,40(sp)
    8000423c:	7402                	ld	s0,32(sp)
    8000423e:	6145                	addi	sp,sp,48
    80004240:	8082                	ret
    80004242:	64e2                	ld	s1,24(sp)
    80004244:	6942                	ld	s2,16(sp)
    80004246:	bfcd                	j	80004238 <sys_dup+0x3c>

0000000080004248 <sys_read>:
{
    80004248:	7179                	addi	sp,sp,-48
    8000424a:	f406                	sd	ra,40(sp)
    8000424c:	f022                	sd	s0,32(sp)
    8000424e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004250:	fd840593          	addi	a1,s0,-40
    80004254:	4505                	li	a0,1
    80004256:	ad7fd0ef          	jal	80001d2c <argaddr>
  argint(2, &n);
    8000425a:	fe440593          	addi	a1,s0,-28
    8000425e:	4509                	li	a0,2
    80004260:	ab1fd0ef          	jal	80001d10 <argint>
  if (argfd(0, 0, &f) < 0)
    80004264:	fe840613          	addi	a2,s0,-24
    80004268:	4581                	li	a1,0
    8000426a:	4501                	li	a0,0
    8000426c:	d93ff0ef          	jal	80003ffe <argfd>
    80004270:	87aa                	mv	a5,a0
    return -1;
    80004272:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    80004274:	0007ca63          	bltz	a5,80004288 <sys_read+0x40>
  return fileread(f, p, n);
    80004278:	fe442603          	lw	a2,-28(s0)
    8000427c:	fd843583          	ld	a1,-40(s0)
    80004280:	fe843503          	ld	a0,-24(s0)
    80004284:	cb2ff0ef          	jal	80003736 <fileread>
}
    80004288:	70a2                	ld	ra,40(sp)
    8000428a:	7402                	ld	s0,32(sp)
    8000428c:	6145                	addi	sp,sp,48
    8000428e:	8082                	ret

0000000080004290 <sys_write>:
{
    80004290:	7179                	addi	sp,sp,-48
    80004292:	f406                	sd	ra,40(sp)
    80004294:	f022                	sd	s0,32(sp)
    80004296:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004298:	fd840593          	addi	a1,s0,-40
    8000429c:	4505                	li	a0,1
    8000429e:	a8ffd0ef          	jal	80001d2c <argaddr>
  argint(2, &n);
    800042a2:	fe440593          	addi	a1,s0,-28
    800042a6:	4509                	li	a0,2
    800042a8:	a69fd0ef          	jal	80001d10 <argint>
  if (argfd(0, 0, &f) < 0)
    800042ac:	fe840613          	addi	a2,s0,-24
    800042b0:	4581                	li	a1,0
    800042b2:	4501                	li	a0,0
    800042b4:	d4bff0ef          	jal	80003ffe <argfd>
    800042b8:	87aa                	mv	a5,a0
    return -1;
    800042ba:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800042bc:	0007ca63          	bltz	a5,800042d0 <sys_write+0x40>
  return filewrite(f, p, n);
    800042c0:	fe442603          	lw	a2,-28(s0)
    800042c4:	fd843583          	ld	a1,-40(s0)
    800042c8:	fe843503          	ld	a0,-24(s0)
    800042cc:	d38ff0ef          	jal	80003804 <filewrite>
}
    800042d0:	70a2                	ld	ra,40(sp)
    800042d2:	7402                	ld	s0,32(sp)
    800042d4:	6145                	addi	sp,sp,48
    800042d6:	8082                	ret

00000000800042d8 <sys_close>:
{
    800042d8:	1101                	addi	sp,sp,-32
    800042da:	ec06                	sd	ra,24(sp)
    800042dc:	e822                	sd	s0,16(sp)
    800042de:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    800042e0:	fe040613          	addi	a2,s0,-32
    800042e4:	fec40593          	addi	a1,s0,-20
    800042e8:	4501                	li	a0,0
    800042ea:	d15ff0ef          	jal	80003ffe <argfd>
    return -1;
    800042ee:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    800042f0:	02054163          	bltz	a0,80004312 <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    800042f4:	acbfc0ef          	jal	80000dbe <myproc>
    800042f8:	fec42783          	lw	a5,-20(s0)
    800042fc:	078e                	slli	a5,a5,0x3
    800042fe:	0d078793          	addi	a5,a5,208
    80004302:	953e                	add	a0,a0,a5
    80004304:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004308:	fe043503          	ld	a0,-32(s0)
    8000430c:	b02ff0ef          	jal	8000360e <fileclose>
  return 0;
    80004310:	4781                	li	a5,0
}
    80004312:	853e                	mv	a0,a5
    80004314:	60e2                	ld	ra,24(sp)
    80004316:	6442                	ld	s0,16(sp)
    80004318:	6105                	addi	sp,sp,32
    8000431a:	8082                	ret

000000008000431c <sys_fstat>:
{
    8000431c:	1101                	addi	sp,sp,-32
    8000431e:	ec06                	sd	ra,24(sp)
    80004320:	e822                	sd	s0,16(sp)
    80004322:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004324:	fe040593          	addi	a1,s0,-32
    80004328:	4505                	li	a0,1
    8000432a:	a03fd0ef          	jal	80001d2c <argaddr>
  if (argfd(0, 0, &f) < 0)
    8000432e:	fe840613          	addi	a2,s0,-24
    80004332:	4581                	li	a1,0
    80004334:	4501                	li	a0,0
    80004336:	cc9ff0ef          	jal	80003ffe <argfd>
    8000433a:	87aa                	mv	a5,a0
    return -1;
    8000433c:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000433e:	0007c863          	bltz	a5,8000434e <sys_fstat+0x32>
  return filestat(f, st);
    80004342:	fe043583          	ld	a1,-32(s0)
    80004346:	fe843503          	ld	a0,-24(s0)
    8000434a:	b86ff0ef          	jal	800036d0 <filestat>
}
    8000434e:	60e2                	ld	ra,24(sp)
    80004350:	6442                	ld	s0,16(sp)
    80004352:	6105                	addi	sp,sp,32
    80004354:	8082                	ret

0000000080004356 <sys_link>:
{
    80004356:	7169                	addi	sp,sp,-304
    80004358:	f606                	sd	ra,296(sp)
    8000435a:	f222                	sd	s0,288(sp)
    8000435c:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000435e:	08000613          	li	a2,128
    80004362:	ed040593          	addi	a1,s0,-304
    80004366:	4501                	li	a0,0
    80004368:	9e1fd0ef          	jal	80001d48 <argstr>
    return -1;
    8000436c:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000436e:	10054163          	bltz	a0,80004470 <sys_link+0x11a>
    80004372:	08000613          	li	a2,128
    80004376:	f5040593          	addi	a1,s0,-176
    8000437a:	4505                	li	a0,1
    8000437c:	9cdfd0ef          	jal	80001d48 <argstr>
    return -1;
    80004380:	57fd                	li	a5,-1
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004382:	0e054763          	bltz	a0,80004470 <sys_link+0x11a>
    80004386:	ee26                	sd	s1,280(sp)
  begin_op();
    80004388:	dcdfe0ef          	jal	80003154 <begin_op>
  if ((ip = namei(old)) == 0) {
    8000438c:	ed040513          	addi	a0,s0,-304
    80004390:	be7fe0ef          	jal	80002f76 <namei>
    80004394:	84aa                	mv	s1,a0
    80004396:	cd35                	beqz	a0,80004412 <sys_link+0xbc>
  ilock(ip);
    80004398:	b52fe0ef          	jal	800026ea <ilock>
  if (ip->type == T_DIR) {
    8000439c:	04449703          	lh	a4,68(s1)
    800043a0:	4785                	li	a5,1
    800043a2:	06f70d63          	beq	a4,a5,8000441c <sys_link+0xc6>
  if (ip->nlink >= NLINK_MAX) {
    800043a6:	04a49783          	lh	a5,74(s1)
    800043aa:	6721                	lui	a4,0x8
    800043ac:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    800043ae:	06e78f63          	beq	a5,a4,8000442c <sys_link+0xd6>
    800043b2:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800043b4:	2785                	addiw	a5,a5,1
    800043b6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800043ba:	8526                	mv	a0,s1
    800043bc:	a7afe0ef          	jal	80002636 <iupdate>
  iunlock(ip);
    800043c0:	8526                	mv	a0,s1
    800043c2:	bd6fe0ef          	jal	80002798 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    800043c6:	fd040593          	addi	a1,s0,-48
    800043ca:	f5040513          	addi	a0,s0,-176
    800043ce:	bc3fe0ef          	jal	80002f90 <nameiparent>
    800043d2:	892a                	mv	s2,a0
    800043d4:	c93d                	beqz	a0,8000444a <sys_link+0xf4>
  ilock(dp);
    800043d6:	b14fe0ef          	jal	800026ea <ilock>
  if (dp->nlink == 0) {
    800043da:	04a91783          	lh	a5,74(s2)
    800043de:	cfb9                	beqz	a5,8000443c <sys_link+0xe6>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    800043e0:	854a                	mv	a0,s2
    800043e2:	00092703          	lw	a4,0(s2)
    800043e6:	409c                	lw	a5,0(s1)
    800043e8:	04f71e63          	bne	a4,a5,80004444 <sys_link+0xee>
    800043ec:	40d0                	lw	a2,4(s1)
    800043ee:	fd040593          	addi	a1,s0,-48
    800043f2:	adbfe0ef          	jal	80002ecc <dirlink>
    800043f6:	04054763          	bltz	a0,80004444 <sys_link+0xee>
  iunlockput(dp);
    800043fa:	854a                	mv	a0,s2
    800043fc:	d42fe0ef          	jal	8000293e <iunlockput>
  iput(ip);
    80004400:	8526                	mv	a0,s1
    80004402:	c6afe0ef          	jal	8000286c <iput>
  end_op();
    80004406:	ddbfe0ef          	jal	800031e0 <end_op>
  return 0;
    8000440a:	4781                	li	a5,0
    8000440c:	64f2                	ld	s1,280(sp)
    8000440e:	6952                	ld	s2,272(sp)
    80004410:	a085                	j	80004470 <sys_link+0x11a>
    end_op();
    80004412:	dcffe0ef          	jal	800031e0 <end_op>
    return -1;
    80004416:	57fd                	li	a5,-1
    80004418:	64f2                	ld	s1,280(sp)
    8000441a:	a899                	j	80004470 <sys_link+0x11a>
    iunlockput(ip);
    8000441c:	8526                	mv	a0,s1
    8000441e:	d20fe0ef          	jal	8000293e <iunlockput>
    end_op();
    80004422:	dbffe0ef          	jal	800031e0 <end_op>
    return -1;
    80004426:	57fd                	li	a5,-1
    80004428:	64f2                	ld	s1,280(sp)
    8000442a:	a099                	j	80004470 <sys_link+0x11a>
    iunlockput(ip);
    8000442c:	8526                	mv	a0,s1
    8000442e:	d10fe0ef          	jal	8000293e <iunlockput>
    end_op();
    80004432:	daffe0ef          	jal	800031e0 <end_op>
    return -1;
    80004436:	57fd                	li	a5,-1
    80004438:	64f2                	ld	s1,280(sp)
    8000443a:	a81d                	j	80004470 <sys_link+0x11a>
    iunlockput(dp);
    8000443c:	854a                	mv	a0,s2
    8000443e:	d00fe0ef          	jal	8000293e <iunlockput>
    goto bad;
    80004442:	a021                	j	8000444a <sys_link+0xf4>
    iunlockput(dp);
    80004444:	854a                	mv	a0,s2
    80004446:	cf8fe0ef          	jal	8000293e <iunlockput>
  ilock(ip);
    8000444a:	8526                	mv	a0,s1
    8000444c:	a9efe0ef          	jal	800026ea <ilock>
  ip->nlink--;
    80004450:	04a4d783          	lhu	a5,74(s1)
    80004454:	37fd                	addiw	a5,a5,-1
    80004456:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000445a:	8526                	mv	a0,s1
    8000445c:	9dafe0ef          	jal	80002636 <iupdate>
  iunlockput(ip);
    80004460:	8526                	mv	a0,s1
    80004462:	cdcfe0ef          	jal	8000293e <iunlockput>
  end_op();
    80004466:	d7bfe0ef          	jal	800031e0 <end_op>
  return -1;
    8000446a:	57fd                	li	a5,-1
    8000446c:	64f2                	ld	s1,280(sp)
    8000446e:	6952                	ld	s2,272(sp)
}
    80004470:	853e                	mv	a0,a5
    80004472:	70b2                	ld	ra,296(sp)
    80004474:	7412                	ld	s0,288(sp)
    80004476:	6155                	addi	sp,sp,304
    80004478:	8082                	ret

000000008000447a <sys_unlink>:
{
    8000447a:	7151                	addi	sp,sp,-240
    8000447c:	f586                	sd	ra,232(sp)
    8000447e:	f1a2                	sd	s0,224(sp)
    80004480:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    80004482:	08000613          	li	a2,128
    80004486:	f3040593          	addi	a1,s0,-208
    8000448a:	4501                	li	a0,0
    8000448c:	8bdfd0ef          	jal	80001d48 <argstr>
    80004490:	14054d63          	bltz	a0,800045ea <sys_unlink+0x170>
    80004494:	eda6                	sd	s1,216(sp)
  begin_op();
    80004496:	cbffe0ef          	jal	80003154 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    8000449a:	fb040593          	addi	a1,s0,-80
    8000449e:	f3040513          	addi	a0,s0,-208
    800044a2:	aeffe0ef          	jal	80002f90 <nameiparent>
    800044a6:	84aa                	mv	s1,a0
    800044a8:	c955                	beqz	a0,8000455c <sys_unlink+0xe2>
  ilock(dp);
    800044aa:	a40fe0ef          	jal	800026ea <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800044ae:	00003597          	auipc	a1,0x3
    800044b2:	0d258593          	addi	a1,a1,210 # 80007580 <etext+0x580>
    800044b6:	fb040513          	addi	a0,s0,-80
    800044ba:	803fe0ef          	jal	80002cbc <namecmp>
    800044be:	10050b63          	beqz	a0,800045d4 <sys_unlink+0x15a>
    800044c2:	00003597          	auipc	a1,0x3
    800044c6:	0c658593          	addi	a1,a1,198 # 80007588 <etext+0x588>
    800044ca:	fb040513          	addi	a0,s0,-80
    800044ce:	feefe0ef          	jal	80002cbc <namecmp>
    800044d2:	10050163          	beqz	a0,800045d4 <sys_unlink+0x15a>
    800044d6:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    800044d8:	f2c40613          	addi	a2,s0,-212
    800044dc:	fb040593          	addi	a1,s0,-80
    800044e0:	8526                	mv	a0,s1
    800044e2:	ff0fe0ef          	jal	80002cd2 <dirlookup>
    800044e6:	892a                	mv	s2,a0
    800044e8:	0e050563          	beqz	a0,800045d2 <sys_unlink+0x158>
    800044ec:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    800044ee:	9fcfe0ef          	jal	800026ea <ilock>
  if (ip->nlink < 1)
    800044f2:	04a91783          	lh	a5,74(s2)
    800044f6:	06f05863          	blez	a5,80004566 <sys_unlink+0xec>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    800044fa:	04491703          	lh	a4,68(s2)
    800044fe:	4785                	li	a5,1
    80004500:	06f70963          	beq	a4,a5,80004572 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    80004504:	fc040993          	addi	s3,s0,-64
    80004508:	4641                	li	a2,16
    8000450a:	4581                	li	a1,0
    8000450c:	854e                	mv	a0,s3
    8000450e:	c51fb0ef          	jal	8000015e <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004512:	4741                	li	a4,16
    80004514:	f2c42683          	lw	a3,-212(s0)
    80004518:	864e                	mv	a2,s3
    8000451a:	4581                	li	a1,0
    8000451c:	8526                	mv	a0,s1
    8000451e:	e98fe0ef          	jal	80002bb6 <writei>
    80004522:	47c1                	li	a5,16
    80004524:	08f51863          	bne	a0,a5,800045b4 <sys_unlink+0x13a>
  if (ip->type == T_DIR) {
    80004528:	04491703          	lh	a4,68(s2)
    8000452c:	4785                	li	a5,1
    8000452e:	08f70963          	beq	a4,a5,800045c0 <sys_unlink+0x146>
  iunlockput(dp);
    80004532:	8526                	mv	a0,s1
    80004534:	c0afe0ef          	jal	8000293e <iunlockput>
  ip->nlink--;
    80004538:	04a95783          	lhu	a5,74(s2)
    8000453c:	37fd                	addiw	a5,a5,-1
    8000453e:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004542:	854a                	mv	a0,s2
    80004544:	8f2fe0ef          	jal	80002636 <iupdate>
  iunlockput(ip);
    80004548:	854a                	mv	a0,s2
    8000454a:	bf4fe0ef          	jal	8000293e <iunlockput>
  end_op();
    8000454e:	c93fe0ef          	jal	800031e0 <end_op>
  return 0;
    80004552:	4501                	li	a0,0
    80004554:	64ee                	ld	s1,216(sp)
    80004556:	694e                	ld	s2,208(sp)
    80004558:	69ae                	ld	s3,200(sp)
    8000455a:	a061                	j	800045e2 <sys_unlink+0x168>
    end_op();
    8000455c:	c85fe0ef          	jal	800031e0 <end_op>
    return -1;
    80004560:	557d                	li	a0,-1
    80004562:	64ee                	ld	s1,216(sp)
    80004564:	a8bd                	j	800045e2 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80004566:	00003517          	auipc	a0,0x3
    8000456a:	02a50513          	addi	a0,a0,42 # 80007590 <etext+0x590>
    8000456e:	32a010ef          	jal	80005898 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    80004572:	04c92703          	lw	a4,76(s2)
    80004576:	02000793          	li	a5,32
    8000457a:	f8e7f5e3          	bgeu	a5,a4,80004504 <sys_unlink+0x8a>
    8000457e:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004580:	4741                	li	a4,16
    80004582:	86ce                	mv	a3,s3
    80004584:	f1840613          	addi	a2,s0,-232
    80004588:	4581                	li	a1,0
    8000458a:	854a                	mv	a0,s2
    8000458c:	d38fe0ef          	jal	80002ac4 <readi>
    80004590:	47c1                	li	a5,16
    80004592:	00f51b63          	bne	a0,a5,800045a8 <sys_unlink+0x12e>
    if (de.inum != 0)
    80004596:	f1845783          	lhu	a5,-232(s0)
    8000459a:	ebb1                	bnez	a5,800045ee <sys_unlink+0x174>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    8000459c:	29c1                	addiw	s3,s3,16
    8000459e:	04c92783          	lw	a5,76(s2)
    800045a2:	fcf9efe3          	bltu	s3,a5,80004580 <sys_unlink+0x106>
    800045a6:	bfb9                	j	80004504 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    800045a8:	00003517          	auipc	a0,0x3
    800045ac:	00050513          	mv	a0,a0
    800045b0:	2e8010ef          	jal	80005898 <panic>
    panic("unlink: writei");
    800045b4:	00003517          	auipc	a0,0x3
    800045b8:	00c50513          	addi	a0,a0,12 # 800075c0 <etext+0x5c0>
    800045bc:	2dc010ef          	jal	80005898 <panic>
    dp->nlink--;
    800045c0:	04a4d783          	lhu	a5,74(s1)
    800045c4:	37fd                	addiw	a5,a5,-1
    800045c6:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800045ca:	8526                	mv	a0,s1
    800045cc:	86afe0ef          	jal	80002636 <iupdate>
    800045d0:	b78d                	j	80004532 <sys_unlink+0xb8>
    800045d2:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800045d4:	8526                	mv	a0,s1
    800045d6:	b68fe0ef          	jal	8000293e <iunlockput>
  end_op();
    800045da:	c07fe0ef          	jal	800031e0 <end_op>
  return -1;
    800045de:	557d                	li	a0,-1
    800045e0:	64ee                	ld	s1,216(sp)
}
    800045e2:	70ae                	ld	ra,232(sp)
    800045e4:	740e                	ld	s0,224(sp)
    800045e6:	616d                	addi	sp,sp,240
    800045e8:	8082                	ret
    return -1;
    800045ea:	557d                	li	a0,-1
    800045ec:	bfdd                	j	800045e2 <sys_unlink+0x168>
    iunlockput(ip);
    800045ee:	854a                	mv	a0,s2
    800045f0:	b4efe0ef          	jal	8000293e <iunlockput>
    goto bad;
    800045f4:	694e                	ld	s2,208(sp)
    800045f6:	69ae                	ld	s3,200(sp)
    800045f8:	bff1                	j	800045d4 <sys_unlink+0x15a>

00000000800045fa <sys_open>:

uint64
sys_open(void)
{
    800045fa:	7131                	addi	sp,sp,-192
    800045fc:	fd06                	sd	ra,184(sp)
    800045fe:	f922                	sd	s0,176(sp)
    80004600:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80004602:	f4c40593          	addi	a1,s0,-180
    80004606:	4505                	li	a0,1
    80004608:	f08fd0ef          	jal	80001d10 <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000460c:	08000613          	li	a2,128
    80004610:	f5040593          	addi	a1,s0,-176
    80004614:	4501                	li	a0,0
    80004616:	f32fd0ef          	jal	80001d48 <argstr>
    8000461a:	87aa                	mv	a5,a0
    return -1;
    8000461c:	557d                	li	a0,-1
  if ((n = argstr(0, path, MAXPATH)) < 0)
    8000461e:	0a07c363          	bltz	a5,800046c4 <sys_open+0xca>
    80004622:	f526                	sd	s1,168(sp)

  begin_op();
    80004624:	b31fe0ef          	jal	80003154 <begin_op>

  if (omode & O_CREATE) {
    80004628:	f4c42783          	lw	a5,-180(s0)
    8000462c:	2007f793          	andi	a5,a5,512
    80004630:	c3dd                	beqz	a5,800046d6 <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    80004632:	4681                	li	a3,0
    80004634:	4601                	li	a2,0
    80004636:	4589                	li	a1,2
    80004638:	f5040513          	addi	a0,s0,-176
    8000463c:	a5dff0ef          	jal	80004098 <create>
    80004640:	84aa                	mv	s1,a0
    if (ip == 0) {
    80004642:	c549                	beqz	a0,800046cc <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    80004644:	04449703          	lh	a4,68(s1)
    80004648:	478d                	li	a5,3
    8000464a:	00f71763          	bne	a4,a5,80004658 <sys_open+0x5e>
    8000464e:	0464d703          	lhu	a4,70(s1)
    80004652:	47a5                	li	a5,9
    80004654:	0ae7ee63          	bltu	a5,a4,80004710 <sys_open+0x116>
    80004658:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    8000465a:	f11fe0ef          	jal	8000356a <filealloc>
    8000465e:	892a                	mv	s2,a0
    80004660:	c561                	beqz	a0,80004728 <sys_open+0x12e>
    80004662:	ed4e                	sd	s3,152(sp)
    80004664:	9f5ff0ef          	jal	80004058 <fdalloc>
    80004668:	89aa                	mv	s3,a0
    8000466a:	0a054b63          	bltz	a0,80004720 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    8000466e:	04449703          	lh	a4,68(s1)
    80004672:	478d                	li	a5,3
    80004674:	0cf70363          	beq	a4,a5,8000473a <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004678:	4789                	li	a5,2
    8000467a:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000467e:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80004682:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80004686:	f4c42783          	lw	a5,-180(s0)
    8000468a:	0017f713          	andi	a4,a5,1
    8000468e:	00174713          	xori	a4,a4,1
    80004692:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80004696:	0037f713          	andi	a4,a5,3
    8000469a:	00e03733          	snez	a4,a4
    8000469e:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800046a2:	4007f793          	andi	a5,a5,1024
    800046a6:	c791                	beqz	a5,800046b2 <sys_open+0xb8>
    800046a8:	04449703          	lh	a4,68(s1)
    800046ac:	4789                	li	a5,2
    800046ae:	08f70d63          	beq	a4,a5,80004748 <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    800046b2:	8526                	mv	a0,s1
    800046b4:	8e4fe0ef          	jal	80002798 <iunlock>
  end_op();
    800046b8:	b29fe0ef          	jal	800031e0 <end_op>

  return fd;
    800046bc:	854e                	mv	a0,s3
    800046be:	74aa                	ld	s1,168(sp)
    800046c0:	790a                	ld	s2,160(sp)
    800046c2:	69ea                	ld	s3,152(sp)
}
    800046c4:	70ea                	ld	ra,184(sp)
    800046c6:	744a                	ld	s0,176(sp)
    800046c8:	6129                	addi	sp,sp,192
    800046ca:	8082                	ret
      end_op();
    800046cc:	b15fe0ef          	jal	800031e0 <end_op>
      return -1;
    800046d0:	557d                	li	a0,-1
    800046d2:	74aa                	ld	s1,168(sp)
    800046d4:	bfc5                	j	800046c4 <sys_open+0xca>
    if ((ip = namei(path)) == 0) {
    800046d6:	f5040513          	addi	a0,s0,-176
    800046da:	89dfe0ef          	jal	80002f76 <namei>
    800046de:	84aa                	mv	s1,a0
    800046e0:	c11d                	beqz	a0,80004706 <sys_open+0x10c>
    ilock(ip);
    800046e2:	808fe0ef          	jal	800026ea <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    800046e6:	04449703          	lh	a4,68(s1)
    800046ea:	4785                	li	a5,1
    800046ec:	f4f71ce3          	bne	a4,a5,80004644 <sys_open+0x4a>
    800046f0:	f4c42783          	lw	a5,-180(s0)
    800046f4:	d3b5                	beqz	a5,80004658 <sys_open+0x5e>
      iunlockput(ip);
    800046f6:	8526                	mv	a0,s1
    800046f8:	a46fe0ef          	jal	8000293e <iunlockput>
      end_op();
    800046fc:	ae5fe0ef          	jal	800031e0 <end_op>
      return -1;
    80004700:	557d                	li	a0,-1
    80004702:	74aa                	ld	s1,168(sp)
    80004704:	b7c1                	j	800046c4 <sys_open+0xca>
      end_op();
    80004706:	adbfe0ef          	jal	800031e0 <end_op>
      return -1;
    8000470a:	557d                	li	a0,-1
    8000470c:	74aa                	ld	s1,168(sp)
    8000470e:	bf5d                	j	800046c4 <sys_open+0xca>
    iunlockput(ip);
    80004710:	8526                	mv	a0,s1
    80004712:	a2cfe0ef          	jal	8000293e <iunlockput>
    end_op();
    80004716:	acbfe0ef          	jal	800031e0 <end_op>
    return -1;
    8000471a:	557d                	li	a0,-1
    8000471c:	74aa                	ld	s1,168(sp)
    8000471e:	b75d                	j	800046c4 <sys_open+0xca>
      fileclose(f);
    80004720:	854a                	mv	a0,s2
    80004722:	eedfe0ef          	jal	8000360e <fileclose>
    80004726:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80004728:	8526                	mv	a0,s1
    8000472a:	a14fe0ef          	jal	8000293e <iunlockput>
    end_op();
    8000472e:	ab3fe0ef          	jal	800031e0 <end_op>
    return -1;
    80004732:	557d                	li	a0,-1
    80004734:	74aa                	ld	s1,168(sp)
    80004736:	790a                	ld	s2,160(sp)
    80004738:	b771                	j	800046c4 <sys_open+0xca>
    f->type = FD_DEVICE;
    8000473a:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    8000473e:	04649783          	lh	a5,70(s1)
    80004742:	02f91223          	sh	a5,36(s2)
    80004746:	bf35                	j	80004682 <sys_open+0x88>
    itrunc(ip);
    80004748:	8526                	mv	a0,s1
    8000474a:	88efe0ef          	jal	800027d8 <itrunc>
    8000474e:	b795                	j	800046b2 <sys_open+0xb8>

0000000080004750 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004750:	7175                	addi	sp,sp,-144
    80004752:	e506                	sd	ra,136(sp)
    80004754:	e122                	sd	s0,128(sp)
    80004756:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004758:	9fdfe0ef          	jal	80003154 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    8000475c:	08000613          	li	a2,128
    80004760:	f7040593          	addi	a1,s0,-144
    80004764:	4501                	li	a0,0
    80004766:	de2fd0ef          	jal	80001d48 <argstr>
    8000476a:	02054363          	bltz	a0,80004790 <sys_mkdir+0x40>
    8000476e:	4681                	li	a3,0
    80004770:	4601                	li	a2,0
    80004772:	4585                	li	a1,1
    80004774:	f7040513          	addi	a0,s0,-144
    80004778:	921ff0ef          	jal	80004098 <create>
    8000477c:	c911                	beqz	a0,80004790 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000477e:	9c0fe0ef          	jal	8000293e <iunlockput>
  end_op();
    80004782:	a5ffe0ef          	jal	800031e0 <end_op>
  return 0;
    80004786:	4501                	li	a0,0
}
    80004788:	60aa                	ld	ra,136(sp)
    8000478a:	640a                	ld	s0,128(sp)
    8000478c:	6149                	addi	sp,sp,144
    8000478e:	8082                	ret
    end_op();
    80004790:	a51fe0ef          	jal	800031e0 <end_op>
    return -1;
    80004794:	557d                	li	a0,-1
    80004796:	bfcd                	j	80004788 <sys_mkdir+0x38>

0000000080004798 <sys_mknod>:

uint64
sys_mknod(void)
{
    80004798:	7135                	addi	sp,sp,-160
    8000479a:	ed06                	sd	ra,152(sp)
    8000479c:	e922                	sd	s0,144(sp)
    8000479e:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800047a0:	9b5fe0ef          	jal	80003154 <begin_op>
  argint(1, &major);
    800047a4:	f6c40593          	addi	a1,s0,-148
    800047a8:	4505                	li	a0,1
    800047aa:	d66fd0ef          	jal	80001d10 <argint>
  argint(2, &minor);
    800047ae:	f6840593          	addi	a1,s0,-152
    800047b2:	4509                	li	a0,2
    800047b4:	d5cfd0ef          	jal	80001d10 <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800047b8:	08000613          	li	a2,128
    800047bc:	f7040593          	addi	a1,s0,-144
    800047c0:	4501                	li	a0,0
    800047c2:	d86fd0ef          	jal	80001d48 <argstr>
    800047c6:	02054563          	bltz	a0,800047f0 <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800047ca:	f6841683          	lh	a3,-152(s0)
    800047ce:	f6c41603          	lh	a2,-148(s0)
    800047d2:	458d                	li	a1,3
    800047d4:	f7040513          	addi	a0,s0,-144
    800047d8:	8c1ff0ef          	jal	80004098 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800047dc:	c911                	beqz	a0,800047f0 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800047de:	960fe0ef          	jal	8000293e <iunlockput>
  end_op();
    800047e2:	9fffe0ef          	jal	800031e0 <end_op>
  return 0;
    800047e6:	4501                	li	a0,0
}
    800047e8:	60ea                	ld	ra,152(sp)
    800047ea:	644a                	ld	s0,144(sp)
    800047ec:	610d                	addi	sp,sp,160
    800047ee:	8082                	ret
    end_op();
    800047f0:	9f1fe0ef          	jal	800031e0 <end_op>
    return -1;
    800047f4:	557d                	li	a0,-1
    800047f6:	bfcd                	j	800047e8 <sys_mknod+0x50>

00000000800047f8 <sys_chdir>:

uint64
sys_chdir(void)
{
    800047f8:	7135                	addi	sp,sp,-160
    800047fa:	ed06                	sd	ra,152(sp)
    800047fc:	e922                	sd	s0,144(sp)
    800047fe:	e14a                	sd	s2,128(sp)
    80004800:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004802:	dbcfc0ef          	jal	80000dbe <myproc>
    80004806:	892a                	mv	s2,a0

  begin_op();
    80004808:	94dfe0ef          	jal	80003154 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    8000480c:	08000613          	li	a2,128
    80004810:	f6040593          	addi	a1,s0,-160
    80004814:	4501                	li	a0,0
    80004816:	d32fd0ef          	jal	80001d48 <argstr>
    8000481a:	04054363          	bltz	a0,80004860 <sys_chdir+0x68>
    8000481e:	e526                	sd	s1,136(sp)
    80004820:	f6040513          	addi	a0,s0,-160
    80004824:	f52fe0ef          	jal	80002f76 <namei>
    80004828:	84aa                	mv	s1,a0
    8000482a:	c915                	beqz	a0,8000485e <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000482c:	ebffd0ef          	jal	800026ea <ilock>
  if (ip->type != T_DIR) {
    80004830:	04449703          	lh	a4,68(s1)
    80004834:	4785                	li	a5,1
    80004836:	02f71963          	bne	a4,a5,80004868 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000483a:	8526                	mv	a0,s1
    8000483c:	f5dfd0ef          	jal	80002798 <iunlock>
  iput(p->cwd);
    80004840:	15093503          	ld	a0,336(s2)
    80004844:	828fe0ef          	jal	8000286c <iput>
  end_op();
    80004848:	999fe0ef          	jal	800031e0 <end_op>
  p->cwd = ip;
    8000484c:	14993823          	sd	s1,336(s2)
  return 0;
    80004850:	4501                	li	a0,0
    80004852:	64aa                	ld	s1,136(sp)
}
    80004854:	60ea                	ld	ra,152(sp)
    80004856:	644a                	ld	s0,144(sp)
    80004858:	690a                	ld	s2,128(sp)
    8000485a:	610d                	addi	sp,sp,160
    8000485c:	8082                	ret
    8000485e:	64aa                	ld	s1,136(sp)
    end_op();
    80004860:	981fe0ef          	jal	800031e0 <end_op>
    return -1;
    80004864:	557d                	li	a0,-1
    80004866:	b7fd                	j	80004854 <sys_chdir+0x5c>
    iunlockput(ip);
    80004868:	8526                	mv	a0,s1
    8000486a:	8d4fe0ef          	jal	8000293e <iunlockput>
    end_op();
    8000486e:	973fe0ef          	jal	800031e0 <end_op>
    return -1;
    80004872:	557d                	li	a0,-1
    80004874:	64aa                	ld	s1,136(sp)
    80004876:	bff9                	j	80004854 <sys_chdir+0x5c>

0000000080004878 <sys_exec>:

uint64
sys_exec(void)
{
    80004878:	7105                	addi	sp,sp,-480
    8000487a:	ef86                	sd	ra,472(sp)
    8000487c:	eba2                	sd	s0,464(sp)
    8000487e:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80004880:	e2840593          	addi	a1,s0,-472
    80004884:	4505                	li	a0,1
    80004886:	ca6fd0ef          	jal	80001d2c <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    8000488a:	08000613          	li	a2,128
    8000488e:	f3040593          	addi	a1,s0,-208
    80004892:	4501                	li	a0,0
    80004894:	cb4fd0ef          	jal	80001d48 <argstr>
    80004898:	87aa                	mv	a5,a0
    return -1;
    8000489a:	557d                	li	a0,-1
  if (argstr(0, path, MAXPATH) < 0) {
    8000489c:	0e07c063          	bltz	a5,8000497c <sys_exec+0x104>
    800048a0:	e7a6                	sd	s1,456(sp)
    800048a2:	e3ca                	sd	s2,448(sp)
    800048a4:	ff4e                	sd	s3,440(sp)
    800048a6:	fb52                	sd	s4,432(sp)
    800048a8:	f756                	sd	s5,424(sp)
    800048aa:	f35a                	sd	s6,416(sp)
    800048ac:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    800048ae:	e3040a13          	addi	s4,s0,-464
    800048b2:	10000613          	li	a2,256
    800048b6:	4581                	li	a1,0
    800048b8:	8552                	mv	a0,s4
    800048ba:	8a5fb0ef          	jal	8000015e <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    800048be:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    800048c0:	89d2                	mv	s3,s4
    800048c2:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800048c4:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800048c8:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    800048ca:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800048ce:	00391513          	slli	a0,s2,0x3
    800048d2:	85d6                	mv	a1,s5
    800048d4:	e2843783          	ld	a5,-472(s0)
    800048d8:	953e                	add	a0,a0,a5
    800048da:	baafd0ef          	jal	80001c84 <fetchaddr>
    800048de:	02054663          	bltz	a0,8000490a <sys_exec+0x92>
    if (uarg == 0) {
    800048e2:	e2043783          	ld	a5,-480(s0)
    800048e6:	c7a1                	beqz	a5,8000492e <sys_exec+0xb6>
    argv[i] = kalloc();
    800048e8:	81dfb0ef          	jal	80000104 <kalloc>
    800048ec:	85aa                	mv	a1,a0
    800048ee:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    800048f2:	cd01                	beqz	a0,8000490a <sys_exec+0x92>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800048f4:	865a                	mv	a2,s6
    800048f6:	e2043503          	ld	a0,-480(s0)
    800048fa:	bd4fd0ef          	jal	80001cce <fetchstr>
    800048fe:	00054663          	bltz	a0,8000490a <sys_exec+0x92>
    if (i >= NELEM(argv)) {
    80004902:	0905                	addi	s2,s2,1
    80004904:	09a1                	addi	s3,s3,8
    80004906:	fd7914e3          	bne	s2,s7,800048ce <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000490a:	100a0a13          	addi	s4,s4,256
    8000490e:	6088                	ld	a0,0(s1)
    80004910:	cd31                	beqz	a0,8000496c <sys_exec+0xf4>
    kfree(argv[i]);
    80004912:	f0afb0ef          	jal	8000001c <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004916:	04a1                	addi	s1,s1,8
    80004918:	ff449be3          	bne	s1,s4,8000490e <sys_exec+0x96>
  return -1;
    8000491c:	557d                	li	a0,-1
    8000491e:	64be                	ld	s1,456(sp)
    80004920:	691e                	ld	s2,448(sp)
    80004922:	79fa                	ld	s3,440(sp)
    80004924:	7a5a                	ld	s4,432(sp)
    80004926:	7aba                	ld	s5,424(sp)
    80004928:	7b1a                	ld	s6,416(sp)
    8000492a:	6bfa                	ld	s7,408(sp)
    8000492c:	a881                	j	8000497c <sys_exec+0x104>
      argv[i] = 0;
    8000492e:	0009079b          	sext.w	a5,s2
    80004932:	e3040593          	addi	a1,s0,-464
    80004936:	078e                	slli	a5,a5,0x3
    80004938:	97ae                	add	a5,a5,a1
    8000493a:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    8000493e:	f3040513          	addi	a0,s0,-208
    80004942:	b66ff0ef          	jal	80003ca8 <kexec>
    80004946:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004948:	100a0a13          	addi	s4,s4,256
    8000494c:	6088                	ld	a0,0(s1)
    8000494e:	c511                	beqz	a0,8000495a <sys_exec+0xe2>
    kfree(argv[i]);
    80004950:	eccfb0ef          	jal	8000001c <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004954:	04a1                	addi	s1,s1,8
    80004956:	ff449be3          	bne	s1,s4,8000494c <sys_exec+0xd4>
  return ret;
    8000495a:	854a                	mv	a0,s2
    8000495c:	64be                	ld	s1,456(sp)
    8000495e:	691e                	ld	s2,448(sp)
    80004960:	79fa                	ld	s3,440(sp)
    80004962:	7a5a                	ld	s4,432(sp)
    80004964:	7aba                	ld	s5,424(sp)
    80004966:	7b1a                	ld	s6,416(sp)
    80004968:	6bfa                	ld	s7,408(sp)
    8000496a:	a809                	j	8000497c <sys_exec+0x104>
  return -1;
    8000496c:	557d                	li	a0,-1
    8000496e:	64be                	ld	s1,456(sp)
    80004970:	691e                	ld	s2,448(sp)
    80004972:	79fa                	ld	s3,440(sp)
    80004974:	7a5a                	ld	s4,432(sp)
    80004976:	7aba                	ld	s5,424(sp)
    80004978:	7b1a                	ld	s6,416(sp)
    8000497a:	6bfa                	ld	s7,408(sp)
}
    8000497c:	60fe                	ld	ra,472(sp)
    8000497e:	645e                	ld	s0,464(sp)
    80004980:	613d                	addi	sp,sp,480
    80004982:	8082                	ret

0000000080004984 <sys_pipe>:

uint64
sys_pipe(void)
{
    80004984:	7139                	addi	sp,sp,-64
    80004986:	fc06                	sd	ra,56(sp)
    80004988:	f822                	sd	s0,48(sp)
    8000498a:	f426                	sd	s1,40(sp)
    8000498c:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    8000498e:	c30fc0ef          	jal	80000dbe <myproc>
    80004992:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80004994:	fd840593          	addi	a1,s0,-40
    80004998:	4501                	li	a0,0
    8000499a:	b92fd0ef          	jal	80001d2c <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    8000499e:	fc840593          	addi	a1,s0,-56
    800049a2:	fd040513          	addi	a0,s0,-48
    800049a6:	f9dfe0ef          	jal	80003942 <pipealloc>
    return -1;
    800049aa:	57fd                	li	a5,-1
  if (pipealloc(&rf, &wf) < 0)
    800049ac:	0a054963          	bltz	a0,80004a5e <sys_pipe+0xda>
  fd0 = -1;
    800049b0:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    800049b4:	fd043503          	ld	a0,-48(s0)
    800049b8:	ea0ff0ef          	jal	80004058 <fdalloc>
    800049bc:	fca42223          	sw	a0,-60(s0)
    800049c0:	08054663          	bltz	a0,80004a4c <sys_pipe+0xc8>
    800049c4:	fc843503          	ld	a0,-56(s0)
    800049c8:	e90ff0ef          	jal	80004058 <fdalloc>
    800049cc:	fca42023          	sw	a0,-64(s0)
    800049d0:	06054463          	bltz	a0,80004a38 <sys_pipe+0xb4>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800049d4:	4711                	li	a4,4
    800049d6:	fc440693          	addi	a3,s0,-60
    800049da:	fd843603          	ld	a2,-40(s0)
    800049de:	64ac                	ld	a1,72(s1)
    800049e0:	68a8                	ld	a0,80(s1)
    800049e2:	816fc0ef          	jal	800009f8 <copyout>
    800049e6:	00054f63          	bltz	a0,80004a04 <sys_pipe+0x80>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    800049ea:	4711                	li	a4,4
    800049ec:	fc040693          	addi	a3,s0,-64
    800049f0:	fd843603          	ld	a2,-40(s0)
    800049f4:	963a                	add	a2,a2,a4
    800049f6:	64ac                	ld	a1,72(s1)
    800049f8:	68a8                	ld	a0,80(s1)
    800049fa:	ffffb0ef          	jal	800009f8 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800049fe:	4781                	li	a5,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80004a00:	04055f63          	bgez	a0,80004a5e <sys_pipe+0xda>
    p->ofile[fd0] = 0;
    80004a04:	fc442783          	lw	a5,-60(s0)
    80004a08:	078e                	slli	a5,a5,0x3
    80004a0a:	0d078793          	addi	a5,a5,208
    80004a0e:	97a6                	add	a5,a5,s1
    80004a10:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80004a14:	fc042783          	lw	a5,-64(s0)
    80004a18:	078e                	slli	a5,a5,0x3
    80004a1a:	0d078793          	addi	a5,a5,208
    80004a1e:	94be                	add	s1,s1,a5
    80004a20:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80004a24:	fd043503          	ld	a0,-48(s0)
    80004a28:	be7fe0ef          	jal	8000360e <fileclose>
    fileclose(wf);
    80004a2c:	fc843503          	ld	a0,-56(s0)
    80004a30:	bdffe0ef          	jal	8000360e <fileclose>
    return -1;
    80004a34:	57fd                	li	a5,-1
    80004a36:	a025                	j	80004a5e <sys_pipe+0xda>
    if (fd0 >= 0)
    80004a38:	fc442783          	lw	a5,-60(s0)
    80004a3c:	0007c863          	bltz	a5,80004a4c <sys_pipe+0xc8>
      p->ofile[fd0] = 0;
    80004a40:	078e                	slli	a5,a5,0x3
    80004a42:	0d078793          	addi	a5,a5,208
    80004a46:	97a6                	add	a5,a5,s1
    80004a48:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80004a4c:	fd043503          	ld	a0,-48(s0)
    80004a50:	bbffe0ef          	jal	8000360e <fileclose>
    fileclose(wf);
    80004a54:	fc843503          	ld	a0,-56(s0)
    80004a58:	bb7fe0ef          	jal	8000360e <fileclose>
    return -1;
    80004a5c:	57fd                	li	a5,-1
}
    80004a5e:	853e                	mv	a0,a5
    80004a60:	70e2                	ld	ra,56(sp)
    80004a62:	7442                	ld	s0,48(sp)
    80004a64:	74a2                	ld	s1,40(sp)
    80004a66:	6121                	addi	sp,sp,64
    80004a68:	8082                	ret
    80004a6a:	0000                	unimp
    80004a6c:	0000                	unimp
	...

0000000080004a70 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80004a70:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80004a72:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80004a74:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80004a76:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80004a78:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80004a7a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80004a7c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80004a7e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80004a80:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80004a82:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80004a84:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80004a86:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80004a88:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80004a8a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80004a8c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80004a8e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80004a90:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80004a92:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80004a94:	8fefd0ef          	jal	80001b92 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80004a98:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80004a9a:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80004a9c:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80004a9e:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80004aa0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80004aa2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80004aa4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80004aa6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80004aa8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80004aaa:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80004aac:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80004aae:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80004ab0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80004ab2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80004ab4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80004ab6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80004ab8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80004aba:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80004abc:	10200073          	sret
    80004ac0:	0001                	nop
    80004ac2:	00000013          	nop
    80004ac6:	00000013          	nop
    80004aca:	00000013          	nop

0000000080004ace <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80004ace:	1141                	addi	sp,sp,-16
    80004ad0:	e406                	sd	ra,8(sp)
    80004ad2:	e022                	sd	s0,0(sp)
    80004ad4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80004ad6:	0c000737          	lui	a4,0xc000
    80004ada:	4785                	li	a5,1
    80004adc:	d71c                	sw	a5,40(a4)
  *(uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80004ade:	c35c                	sw	a5,4(a4)
}
    80004ae0:	60a2                	ld	ra,8(sp)
    80004ae2:	6402                	ld	s0,0(sp)
    80004ae4:	0141                	addi	sp,sp,16
    80004ae6:	8082                	ret

0000000080004ae8 <plicinithart>:

void
plicinithart(void)
{
    80004ae8:	1141                	addi	sp,sp,-16
    80004aea:	e406                	sd	ra,8(sp)
    80004aec:	e022                	sd	s0,0(sp)
    80004aee:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004af0:	a9afc0ef          	jal	80000d8a <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32 *)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80004af4:	0085171b          	slliw	a4,a0,0x8
    80004af8:	0c0027b7          	lui	a5,0xc002
    80004afc:	97ba                	add	a5,a5,a4
    80004afe:	40200713          	li	a4,1026
    80004b02:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32 *)PLIC_SPRIORITY(hart) = 0;
    80004b06:	00d5151b          	slliw	a0,a0,0xd
    80004b0a:	0c2017b7          	lui	a5,0xc201
    80004b0e:	97aa                	add	a5,a5,a0
    80004b10:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80004b14:	60a2                	ld	ra,8(sp)
    80004b16:	6402                	ld	s0,0(sp)
    80004b18:	0141                	addi	sp,sp,16
    80004b1a:	8082                	ret

0000000080004b1c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80004b1c:	1141                	addi	sp,sp,-16
    80004b1e:	e406                	sd	ra,8(sp)
    80004b20:	e022                	sd	s0,0(sp)
    80004b22:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004b24:	a66fc0ef          	jal	80000d8a <cpuid>
  int irq = *(uint32 *)PLIC_SCLAIM(hart);
    80004b28:	00d5151b          	slliw	a0,a0,0xd
    80004b2c:	0c2017b7          	lui	a5,0xc201
    80004b30:	97aa                	add	a5,a5,a0
  return irq;
}
    80004b32:	43c8                	lw	a0,4(a5)
    80004b34:	60a2                	ld	ra,8(sp)
    80004b36:	6402                	ld	s0,0(sp)
    80004b38:	0141                	addi	sp,sp,16
    80004b3a:	8082                	ret

0000000080004b3c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80004b3c:	1101                	addi	sp,sp,-32
    80004b3e:	ec06                	sd	ra,24(sp)
    80004b40:	e822                	sd	s0,16(sp)
    80004b42:	e426                	sd	s1,8(sp)
    80004b44:	1000                	addi	s0,sp,32
    80004b46:	84aa                	mv	s1,a0
  int hart = cpuid();
    80004b48:	a42fc0ef          	jal	80000d8a <cpuid>
  *(uint32 *)PLIC_SCLAIM(hart) = irq;
    80004b4c:	00d5179b          	slliw	a5,a0,0xd
    80004b50:	0c201737          	lui	a4,0xc201
    80004b54:	97ba                	add	a5,a5,a4
    80004b56:	c3c4                	sw	s1,4(a5)
}
    80004b58:	60e2                	ld	ra,24(sp)
    80004b5a:	6442                	ld	s0,16(sp)
    80004b5c:	64a2                	ld	s1,8(sp)
    80004b5e:	6105                	addi	sp,sp,32
    80004b60:	8082                	ret

0000000080004b62 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80004b62:	1141                	addi	sp,sp,-16
    80004b64:	e406                	sd	ra,8(sp)
    80004b66:	e022                	sd	s0,0(sp)
    80004b68:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80004b6a:	479d                	li	a5,7
    80004b6c:	04a7ca63          	blt	a5,a0,80004bc0 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80004b70:	00017797          	auipc	a5,0x17
    80004b74:	85078793          	addi	a5,a5,-1968 # 8001b3c0 <disk>
    80004b78:	97aa                	add	a5,a5,a0
    80004b7a:	0187c783          	lbu	a5,24(a5)
    80004b7e:	e7b9                	bnez	a5,80004bcc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80004b80:	00451693          	slli	a3,a0,0x4
    80004b84:	00017797          	auipc	a5,0x17
    80004b88:	83c78793          	addi	a5,a5,-1988 # 8001b3c0 <disk>
    80004b8c:	6398                	ld	a4,0(a5)
    80004b8e:	9736                	add	a4,a4,a3
    80004b90:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80004b94:	6398                	ld	a4,0(a5)
    80004b96:	9736                	add	a4,a4,a3
    80004b98:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80004b9c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80004ba0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80004ba4:	97aa                	add	a5,a5,a0
    80004ba6:	4705                	li	a4,1
    80004ba8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80004bac:	00017517          	auipc	a0,0x17
    80004bb0:	82c50513          	addi	a0,a0,-2004 # 8001b3d8 <disk+0x18>
    80004bb4:	891fc0ef          	jal	80001444 <wakeup>
}
    80004bb8:	60a2                	ld	ra,8(sp)
    80004bba:	6402                	ld	s0,0(sp)
    80004bbc:	0141                	addi	sp,sp,16
    80004bbe:	8082                	ret
    panic("free_desc 1");
    80004bc0:	00003517          	auipc	a0,0x3
    80004bc4:	a1050513          	addi	a0,a0,-1520 # 800075d0 <etext+0x5d0>
    80004bc8:	4d1000ef          	jal	80005898 <panic>
    panic("free_desc 2");
    80004bcc:	00003517          	auipc	a0,0x3
    80004bd0:	a1450513          	addi	a0,a0,-1516 # 800075e0 <etext+0x5e0>
    80004bd4:	4c5000ef          	jal	80005898 <panic>

0000000080004bd8 <virtio_disk_init>:
{
    80004bd8:	1101                	addi	sp,sp,-32
    80004bda:	ec06                	sd	ra,24(sp)
    80004bdc:	e822                	sd	s0,16(sp)
    80004bde:	e426                	sd	s1,8(sp)
    80004be0:	e04a                	sd	s2,0(sp)
    80004be2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80004be4:	00003597          	auipc	a1,0x3
    80004be8:	a0c58593          	addi	a1,a1,-1524 # 800075f0 <etext+0x5f0>
    80004bec:	00017517          	auipc	a0,0x17
    80004bf0:	8fc50513          	addi	a0,a0,-1796 # 8001b4e8 <disk+0x128>
    80004bf4:	697000ef          	jal	80005a8a <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004bf8:	100017b7          	lui	a5,0x10001
    80004bfc:	4398                	lw	a4,0(a5)
    80004bfe:	2701                	sext.w	a4,a4
    80004c00:	747277b7          	lui	a5,0x74727
    80004c04:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80004c08:	14f71863          	bne	a4,a5,80004d58 <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c0c:	100017b7          	lui	a5,0x10001
    80004c10:	43dc                	lw	a5,4(a5)
    80004c12:	2781                	sext.w	a5,a5
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004c14:	4709                	li	a4,2
    80004c16:	14e79163          	bne	a5,a4,80004d58 <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c1a:	100017b7          	lui	a5,0x10001
    80004c1e:	479c                	lw	a5,8(a5)
    80004c20:	2781                	sext.w	a5,a5
    80004c22:	12e79b63          	bne	a5,a4,80004d58 <virtio_disk_init+0x180>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80004c26:	100017b7          	lui	a5,0x10001
    80004c2a:	47d8                	lw	a4,12(a5)
    80004c2c:	2701                	sext.w	a4,a4
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c2e:	554d47b7          	lui	a5,0x554d4
    80004c32:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80004c36:	12f71163          	bne	a4,a5,80004d58 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c3a:	100017b7          	lui	a5,0x10001
    80004c3e:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c42:	4705                	li	a4,1
    80004c44:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c46:	470d                	li	a4,3
    80004c48:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80004c4a:	10001737          	lui	a4,0x10001
    80004c4e:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80004c50:	c7ffe6b7          	lui	a3,0xc7ffe
    80004c54:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fdaf6f>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80004c58:	8f75                	and	a4,a4,a3
    80004c5a:	100016b7          	lui	a3,0x10001
    80004c5e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c60:	472d                	li	a4,11
    80004c62:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c64:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80004c68:	439c                	lw	a5,0(a5)
    80004c6a:	0007891b          	sext.w	s2,a5
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80004c6e:	8ba1                	andi	a5,a5,8
    80004c70:	0e078a63          	beqz	a5,80004d64 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80004c74:	100017b7          	lui	a5,0x10001
    80004c78:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80004c7c:	43fc                	lw	a5,68(a5)
    80004c7e:	2781                	sext.w	a5,a5
    80004c80:	0e079863          	bnez	a5,80004d70 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80004c84:	100017b7          	lui	a5,0x10001
    80004c88:	5bdc                	lw	a5,52(a5)
    80004c8a:	2781                	sext.w	a5,a5
  if (max == 0)
    80004c8c:	0e078863          	beqz	a5,80004d7c <virtio_disk_init+0x1a4>
  if (max < NUM)
    80004c90:	471d                	li	a4,7
    80004c92:	0ef77b63          	bgeu	a4,a5,80004d88 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80004c96:	c6efb0ef          	jal	80000104 <kalloc>
    80004c9a:	00016497          	auipc	s1,0x16
    80004c9e:	72648493          	addi	s1,s1,1830 # 8001b3c0 <disk>
    80004ca2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80004ca4:	c60fb0ef          	jal	80000104 <kalloc>
    80004ca8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80004caa:	c5afb0ef          	jal	80000104 <kalloc>
    80004cae:	87aa                	mv	a5,a0
    80004cb0:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80004cb2:	6088                	ld	a0,0(s1)
    80004cb4:	0e050063          	beqz	a0,80004d94 <virtio_disk_init+0x1bc>
    80004cb8:	00016717          	auipc	a4,0x16
    80004cbc:	71073703          	ld	a4,1808(a4) # 8001b3c8 <disk+0x8>
    80004cc0:	cb71                	beqz	a4,80004d94 <virtio_disk_init+0x1bc>
    80004cc2:	cbe9                	beqz	a5,80004d94 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    80004cc4:	6605                	lui	a2,0x1
    80004cc6:	4581                	li	a1,0
    80004cc8:	c96fb0ef          	jal	8000015e <memset>
  memset(disk.avail, 0, PGSIZE);
    80004ccc:	00016497          	auipc	s1,0x16
    80004cd0:	6f448493          	addi	s1,s1,1780 # 8001b3c0 <disk>
    80004cd4:	6605                	lui	a2,0x1
    80004cd6:	4581                	li	a1,0
    80004cd8:	6488                	ld	a0,8(s1)
    80004cda:	c84fb0ef          	jal	8000015e <memset>
  memset(disk.used, 0, PGSIZE);
    80004cde:	6605                	lui	a2,0x1
    80004ce0:	4581                	li	a1,0
    80004ce2:	6888                	ld	a0,16(s1)
    80004ce4:	c7afb0ef          	jal	8000015e <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80004ce8:	100017b7          	lui	a5,0x10001
    80004cec:	4721                	li	a4,8
    80004cee:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80004cf0:	4098                	lw	a4,0(s1)
    80004cf2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80004cf6:	40d8                	lw	a4,4(s1)
    80004cf8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80004cfc:	649c                	ld	a5,8(s1)
    80004cfe:	0007869b          	sext.w	a3,a5
    80004d02:	10001737          	lui	a4,0x10001
    80004d06:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80004d0a:	9781                	srai	a5,a5,0x20
    80004d0c:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80004d10:	689c                	ld	a5,16(s1)
    80004d12:	0007869b          	sext.w	a3,a5
    80004d16:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80004d1a:	9781                	srai	a5,a5,0x20
    80004d1c:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80004d20:	4785                	li	a5,1
    80004d22:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80004d24:	00f48c23          	sb	a5,24(s1)
    80004d28:	00f48ca3          	sb	a5,25(s1)
    80004d2c:	00f48d23          	sb	a5,26(s1)
    80004d30:	00f48da3          	sb	a5,27(s1)
    80004d34:	00f48e23          	sb	a5,28(s1)
    80004d38:	00f48ea3          	sb	a5,29(s1)
    80004d3c:	00f48f23          	sb	a5,30(s1)
    80004d40:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80004d44:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80004d48:	07272823          	sw	s2,112(a4)
}
    80004d4c:	60e2                	ld	ra,24(sp)
    80004d4e:	6442                	ld	s0,16(sp)
    80004d50:	64a2                	ld	s1,8(sp)
    80004d52:	6902                	ld	s2,0(sp)
    80004d54:	6105                	addi	sp,sp,32
    80004d56:	8082                	ret
    panic("could not find virtio disk");
    80004d58:	00003517          	auipc	a0,0x3
    80004d5c:	8a850513          	addi	a0,a0,-1880 # 80007600 <etext+0x600>
    80004d60:	339000ef          	jal	80005898 <panic>
    panic("virtio disk FEATURES_OK unset");
    80004d64:	00003517          	auipc	a0,0x3
    80004d68:	8bc50513          	addi	a0,a0,-1860 # 80007620 <etext+0x620>
    80004d6c:	32d000ef          	jal	80005898 <panic>
    panic("virtio disk should not be ready");
    80004d70:	00003517          	auipc	a0,0x3
    80004d74:	8d050513          	addi	a0,a0,-1840 # 80007640 <etext+0x640>
    80004d78:	321000ef          	jal	80005898 <panic>
    panic("virtio disk has no queue 0");
    80004d7c:	00003517          	auipc	a0,0x3
    80004d80:	8e450513          	addi	a0,a0,-1820 # 80007660 <etext+0x660>
    80004d84:	315000ef          	jal	80005898 <panic>
    panic("virtio disk max queue too short");
    80004d88:	00003517          	auipc	a0,0x3
    80004d8c:	8f850513          	addi	a0,a0,-1800 # 80007680 <etext+0x680>
    80004d90:	309000ef          	jal	80005898 <panic>
    panic("virtio disk kalloc");
    80004d94:	00003517          	auipc	a0,0x3
    80004d98:	90c50513          	addi	a0,a0,-1780 # 800076a0 <etext+0x6a0>
    80004d9c:	2fd000ef          	jal	80005898 <panic>

0000000080004da0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80004da0:	711d                	addi	sp,sp,-96
    80004da2:	ec86                	sd	ra,88(sp)
    80004da4:	e8a2                	sd	s0,80(sp)
    80004da6:	e4a6                	sd	s1,72(sp)
    80004da8:	e0ca                	sd	s2,64(sp)
    80004daa:	fc4e                	sd	s3,56(sp)
    80004dac:	f852                	sd	s4,48(sp)
    80004dae:	f456                	sd	s5,40(sp)
    80004db0:	f05a                	sd	s6,32(sp)
    80004db2:	ec5e                	sd	s7,24(sp)
    80004db4:	e862                	sd	s8,16(sp)
    80004db6:	1080                	addi	s0,sp,96
    80004db8:	89aa                	mv	s3,a0
    80004dba:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80004dbc:	00c52b83          	lw	s7,12(a0)
    80004dc0:	001b9b9b          	slliw	s7,s7,0x1
    80004dc4:	1b82                	slli	s7,s7,0x20
    80004dc6:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80004dca:	00016517          	auipc	a0,0x16
    80004dce:	71e50513          	addi	a0,a0,1822 # 8001b4e8 <disk+0x128>
    80004dd2:	539000ef          	jal	80005b0a <acquire>
  for (int i = 0; i < NUM; i++) {
    80004dd6:	44a1                	li	s1,8
      disk.free[i] = 0;
    80004dd8:	00016a97          	auipc	s5,0x16
    80004ddc:	5e8a8a93          	addi	s5,s5,1512 # 8001b3c0 <disk>
  for (int i = 0; i < 3; i++) {
    80004de0:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80004de2:	5c7d                	li	s8,-1
    80004de4:	a8a5                	j	80004e5c <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80004de6:	00fa8733          	add	a4,s5,a5
    80004dea:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80004dee:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80004df0:	0207c563          	bltz	a5,80004e1a <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80004df4:	2905                	addiw	s2,s2,1
    80004df6:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80004df8:	07490663          	beq	s2,s4,80004e64 <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80004dfc:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80004dfe:	00016717          	auipc	a4,0x16
    80004e02:	5c270713          	addi	a4,a4,1474 # 8001b3c0 <disk>
    80004e06:	4781                	li	a5,0
    if (disk.free[i]) {
    80004e08:	01874683          	lbu	a3,24(a4)
    80004e0c:	fee9                	bnez	a3,80004de6 <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80004e0e:	2785                	addiw	a5,a5,1
    80004e10:	0705                	addi	a4,a4,1
    80004e12:	fe979be3          	bne	a5,s1,80004e08 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80004e16:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80004e1a:	01205d63          	blez	s2,80004e34 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004e1e:	fa042503          	lw	a0,-96(s0)
    80004e22:	d41ff0ef          	jal	80004b62 <free_desc>
      for (int j = 0; j < i; j++)
    80004e26:	4785                	li	a5,1
    80004e28:	0127d663          	bge	a5,s2,80004e34 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004e2c:	fa442503          	lw	a0,-92(s0)
    80004e30:	d33ff0ef          	jal	80004b62 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80004e34:	00016517          	auipc	a0,0x16
    80004e38:	5a450513          	addi	a0,a0,1444 # 8001b3d8 <disk+0x18>
    80004e3c:	d9cfc0ef          	jal	800013d8 <sleep_prepare>
    release(&disk.vdisk_lock);
    80004e40:	00016517          	auipc	a0,0x16
    80004e44:	6a850513          	addi	a0,a0,1704 # 8001b4e8 <disk+0x128>
    80004e48:	54b000ef          	jal	80005b92 <release>
    sleep();
    80004e4c:	dc8fc0ef          	jal	80001414 <sleep>
    acquire(&disk.vdisk_lock);
    80004e50:	00016517          	auipc	a0,0x16
    80004e54:	69850513          	addi	a0,a0,1688 # 8001b4e8 <disk+0x128>
    80004e58:	4b3000ef          	jal	80005b0a <acquire>
  for (int i = 0; i < 3; i++) {
    80004e5c:	fa040613          	addi	a2,s0,-96
    80004e60:	4901                	li	s2,0
    80004e62:	bf69                	j	80004dfc <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004e64:	fa042503          	lw	a0,-96(s0)
    80004e68:	00451693          	slli	a3,a0,0x4

  if (write)
    80004e6c:	00016797          	auipc	a5,0x16
    80004e70:	55478793          	addi	a5,a5,1364 # 8001b3c0 <disk>
    80004e74:	00451713          	slli	a4,a0,0x4
    80004e78:	0a070713          	addi	a4,a4,160
    80004e7c:	973e                	add	a4,a4,a5
    80004e7e:	01603633          	snez	a2,s6
    80004e82:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80004e84:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80004e88:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80004e8c:	6398                	ld	a4,0(a5)
    80004e8e:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004e90:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80004e94:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80004e96:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80004e98:	6390                	ld	a2,0(a5)
    80004e9a:	00d60833          	add	a6,a2,a3
    80004e9e:	4741                	li	a4,16
    80004ea0:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80004ea4:	4585                	li	a1,1
    80004ea6:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80004eaa:	fa442703          	lw	a4,-92(s0)
    80004eae:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80004eb2:	0712                	slli	a4,a4,0x4
    80004eb4:	963a                	add	a2,a2,a4
    80004eb6:	05898813          	addi	a6,s3,88
    80004eba:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80004ebe:	0007b883          	ld	a7,0(a5)
    80004ec2:	9746                	add	a4,a4,a7
    80004ec4:	40000613          	li	a2,1024
    80004ec8:	c710                	sw	a2,8(a4)
  if (write)
    80004eca:	001b3613          	seqz	a2,s6
    80004ece:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80004ed2:	8e4d                	or	a2,a2,a1
    80004ed4:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80004ed8:	fa842603          	lw	a2,-88(s0)
    80004edc:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80004ee0:	00451813          	slli	a6,a0,0x4
    80004ee4:	02080813          	addi	a6,a6,32
    80004ee8:	983e                	add	a6,a6,a5
    80004eea:	577d                	li	a4,-1
    80004eec:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80004ef0:	0612                	slli	a2,a2,0x4
    80004ef2:	98b2                	add	a7,a7,a2
    80004ef4:	03068713          	addi	a4,a3,48
    80004ef8:	973e                	add	a4,a4,a5
    80004efa:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80004efe:	6398                	ld	a4,0(a5)
    80004f00:	9732                	add	a4,a4,a2
    80004f02:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80004f04:	4689                	li	a3,2
    80004f06:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80004f0a:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80004f0e:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    80004f12:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80004f16:	6794                	ld	a3,8(a5)
    80004f18:	0026d703          	lhu	a4,2(a3)
    80004f1c:	8b1d                	andi	a4,a4,7
    80004f1e:	0706                	slli	a4,a4,0x1
    80004f20:	96ba                	add	a3,a3,a4
    80004f22:	00a69223          	sh	a0,4(a3)

// fence for memory-mapped IO
static inline void
io_fence()
{
  asm volatile("fence iorw, iorw" ::: "memory");
    80004f26:	0ff0000f          	fence

  io_fence();

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80004f2a:	6798                	ld	a4,8(a5)
    80004f2c:	00275783          	lhu	a5,2(a4)
    80004f30:	2785                	addiw	a5,a5,1
    80004f32:	00f71123          	sh	a5,2(a4)
    80004f36:	0ff0000f          	fence

  io_fence();

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80004f3a:	100017b7          	lui	a5,0x10001
    80004f3e:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while (b->disk == 1) {
    80004f42:	0049a783          	lw	a5,4(s3)
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80004f46:	00016497          	auipc	s1,0x16
    80004f4a:	5a248493          	addi	s1,s1,1442 # 8001b4e8 <disk+0x128>
  while (b->disk == 1) {
    80004f4e:	892e                	mv	s2,a1
    80004f50:	02b79163          	bne	a5,a1,80004f72 <virtio_disk_rw+0x1d2>
    sleep_prepare(b);
    80004f54:	854e                	mv	a0,s3
    80004f56:	c82fc0ef          	jal	800013d8 <sleep_prepare>
    release(&disk.vdisk_lock);
    80004f5a:	8526                	mv	a0,s1
    80004f5c:	437000ef          	jal	80005b92 <release>
    sleep();
    80004f60:	cb4fc0ef          	jal	80001414 <sleep>
    acquire(&disk.vdisk_lock);
    80004f64:	8526                	mv	a0,s1
    80004f66:	3a5000ef          	jal	80005b0a <acquire>
  while (b->disk == 1) {
    80004f6a:	0049a783          	lw	a5,4(s3)
    80004f6e:	ff2783e3          	beq	a5,s2,80004f54 <virtio_disk_rw+0x1b4>
  }

  disk.info[idx[0]].b = 0;
    80004f72:	fa042903          	lw	s2,-96(s0)
    80004f76:	00491713          	slli	a4,s2,0x4
    80004f7a:	02070713          	addi	a4,a4,32
    80004f7e:	00016797          	auipc	a5,0x16
    80004f82:	44278793          	addi	a5,a5,1090 # 8001b3c0 <disk>
    80004f86:	97ba                	add	a5,a5,a4
    80004f88:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80004f8c:	00016997          	auipc	s3,0x16
    80004f90:	43498993          	addi	s3,s3,1076 # 8001b3c0 <disk>
    80004f94:	00491713          	slli	a4,s2,0x4
    80004f98:	0009b783          	ld	a5,0(s3)
    80004f9c:	97ba                	add	a5,a5,a4
    80004f9e:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80004fa2:	854a                	mv	a0,s2
    80004fa4:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80004fa8:	bbbff0ef          	jal	80004b62 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80004fac:	8885                	andi	s1,s1,1
    80004fae:	f0fd                	bnez	s1,80004f94 <virtio_disk_rw+0x1f4>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80004fb0:	00016517          	auipc	a0,0x16
    80004fb4:	53850513          	addi	a0,a0,1336 # 8001b4e8 <disk+0x128>
    80004fb8:	3db000ef          	jal	80005b92 <release>
}
    80004fbc:	60e6                	ld	ra,88(sp)
    80004fbe:	6446                	ld	s0,80(sp)
    80004fc0:	64a6                	ld	s1,72(sp)
    80004fc2:	6906                	ld	s2,64(sp)
    80004fc4:	79e2                	ld	s3,56(sp)
    80004fc6:	7a42                	ld	s4,48(sp)
    80004fc8:	7aa2                	ld	s5,40(sp)
    80004fca:	7b02                	ld	s6,32(sp)
    80004fcc:	6be2                	ld	s7,24(sp)
    80004fce:	6c42                	ld	s8,16(sp)
    80004fd0:	6125                	addi	sp,sp,96
    80004fd2:	8082                	ret

0000000080004fd4 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80004fd4:	1101                	addi	sp,sp,-32
    80004fd6:	ec06                	sd	ra,24(sp)
    80004fd8:	e822                	sd	s0,16(sp)
    80004fda:	e426                	sd	s1,8(sp)
    80004fdc:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80004fde:	00016497          	auipc	s1,0x16
    80004fe2:	3e248493          	addi	s1,s1,994 # 8001b3c0 <disk>
    80004fe6:	00016517          	auipc	a0,0x16
    80004fea:	50250513          	addi	a0,a0,1282 # 8001b4e8 <disk+0x128>
    80004fee:	31d000ef          	jal	80005b0a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80004ff2:	100017b7          	lui	a5,0x10001
    80004ff6:	53bc                	lw	a5,96(a5)
    80004ff8:	8b8d                	andi	a5,a5,3
    80004ffa:	10001737          	lui	a4,0x10001
    80004ffe:	d37c                	sw	a5,100(a4)
    80005000:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005004:	689c                	ld	a5,16(s1)
    80005006:	0204d703          	lhu	a4,32(s1)
    8000500a:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000500e:	04f70863          	beq	a4,a5,8000505e <virtio_disk_intr+0x8a>
    80005012:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005016:	6898                	ld	a4,16(s1)
    80005018:	0204d783          	lhu	a5,32(s1)
    8000501c:	8b9d                	andi	a5,a5,7
    8000501e:	078e                	slli	a5,a5,0x3
    80005020:	97ba                	add	a5,a5,a4
    80005022:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005024:	00479713          	slli	a4,a5,0x4
    80005028:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    8000502c:	9726                	add	a4,a4,s1
    8000502e:	01074703          	lbu	a4,16(a4)
    80005032:	e329                	bnez	a4,80005074 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005034:	0792                	slli	a5,a5,0x4
    80005036:	02078793          	addi	a5,a5,32
    8000503a:	97a6                	add	a5,a5,s1
    8000503c:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    8000503e:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005042:	c02fc0ef          	jal	80001444 <wakeup>

    disk.used_idx += 1;
    80005046:	0204d783          	lhu	a5,32(s1)
    8000504a:	2785                	addiw	a5,a5,1
    8000504c:	17c2                	slli	a5,a5,0x30
    8000504e:	93c1                	srli	a5,a5,0x30
    80005050:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    80005054:	6898                	ld	a4,16(s1)
    80005056:	00275703          	lhu	a4,2(a4)
    8000505a:	faf71ce3          	bne	a4,a5,80005012 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    8000505e:	00016517          	auipc	a0,0x16
    80005062:	48a50513          	addi	a0,a0,1162 # 8001b4e8 <disk+0x128>
    80005066:	32d000ef          	jal	80005b92 <release>
}
    8000506a:	60e2                	ld	ra,24(sp)
    8000506c:	6442                	ld	s0,16(sp)
    8000506e:	64a2                	ld	s1,8(sp)
    80005070:	6105                	addi	sp,sp,32
    80005072:	8082                	ret
      panic("virtio_disk_intr status");
    80005074:	00002517          	auipc	a0,0x2
    80005078:	64450513          	addi	a0,a0,1604 # 800076b8 <etext+0x6b8>
    8000507c:	01d000ef          	jal	80005898 <panic>

0000000080005080 <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    80005080:	1141                	addi	sp,sp,-16
    80005082:	e406                	sd	ra,8(sp)
    80005084:	e022                	sd	s0,0(sp)
    80005086:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80005088:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    8000508c:	577d                	li	a4,-1
    8000508e:	177e                	slli	a4,a4,0x3f
    80005090:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    80005092:	30a79073          	csrw	0x30a,a5
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80005096:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    8000509a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    8000509e:	30679073          	csrw	mcounteren,a5
  asm volatile("csrr %0, time" : "=r"(x));
    800050a2:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    800050a6:	000f4737          	lui	a4,0xf4
    800050aa:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800050ae:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800050b0:	14d79073          	csrw	stimecmp,a5
}
    800050b4:	60a2                	ld	ra,8(sp)
    800050b6:	6402                	ld	s0,0(sp)
    800050b8:	0141                	addi	sp,sp,16
    800050ba:	8082                	ret

00000000800050bc <start>:
{
    800050bc:	1141                	addi	sp,sp,-16
    800050be:	e406                	sd	ra,8(sp)
    800050c0:	e022                	sd	s0,0(sp)
    800050c2:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    800050c4:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    800050c8:	7779                	lui	a4,0xffffe
    800050ca:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdb20f>
    800050ce:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800050d0:	6705                	lui	a4,0x1
    800050d2:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800050d6:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    800050d8:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    800050dc:	ffffb797          	auipc	a5,0xffffb
    800050e0:	23878793          	addi	a5,a5,568 # 80000314 <main>
    800050e4:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    800050e8:	4781                	li	a5,0
    800050ea:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    800050ee:	67c1                	lui	a5,0x10
    800050f0:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800050f2:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    800050f6:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    800050fa:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800050fe:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    80005102:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    80005106:	57fd                	li	a5,-1
    80005108:	83a9                	srli	a5,a5,0xa
    8000510a:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    8000510e:	47bd                	li	a5,15
    80005110:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80005114:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    80005118:	4705                	li	a4,1
    8000511a:	1776                	slli	a4,a4,0x3d
    8000511c:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000511e:	30a79073          	csrw	0x30a,a5
  timerinit();
    80005122:	f5fff0ef          	jal	80005080 <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    80005126:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    8000512a:	2781                	sext.w	a5,a5
  asm volatile("mv tp, %0" : : "r"(x));
    8000512c:	823e                	mv	tp,a5
  asm volatile("mret");
    8000512e:	30200073          	mret
}
    80005132:	60a2                	ld	ra,8(sp)
    80005134:	6402                	ld	s0,0(sp)
    80005136:	0141                	addi	sp,sp,16
    80005138:	8082                	ret

000000008000513a <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    8000513a:	7119                	addi	sp,sp,-128
    8000513c:	fc86                	sd	ra,120(sp)
    8000513e:	f8a2                	sd	s0,112(sp)
    80005140:	f4a6                	sd	s1,104(sp)
    80005142:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    80005144:	06c05b63          	blez	a2,800051ba <consolewrite+0x80>
    80005148:	f0ca                	sd	s2,96(sp)
    8000514a:	ecce                	sd	s3,88(sp)
    8000514c:	e8d2                	sd	s4,80(sp)
    8000514e:	e4d6                	sd	s5,72(sp)
    80005150:	e0da                	sd	s6,64(sp)
    80005152:	fc5e                	sd	s7,56(sp)
    80005154:	f862                	sd	s8,48(sp)
    80005156:	f466                	sd	s9,40(sp)
    80005158:	f06a                	sd	s10,32(sp)
    8000515a:	8b2a                	mv	s6,a0
    8000515c:	8bae                	mv	s7,a1
    8000515e:	8a32                	mv	s4,a2
  int i = 0;
    80005160:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    80005162:	02000c93          	li	s9,32
    80005166:	02000d13          	li	s10,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    8000516a:	f8040a93          	addi	s5,s0,-128
    8000516e:	5c7d                	li	s8,-1
    80005170:	a025                	j	80005198 <consolewrite+0x5e>
    if (nn > n - i)
    80005172:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80005176:	86ce                	mv	a3,s3
    80005178:	01748633          	add	a2,s1,s7
    8000517c:	85da                	mv	a1,s6
    8000517e:	8556                	mv	a0,s5
    80005180:	e30fc0ef          	jal	800017b0 <either_copyin>
    80005184:	03850d63          	beq	a0,s8,800051be <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80005188:	85ce                	mv	a1,s3
    8000518a:	8556                	mv	a0,s5
    8000518c:	7c2000ef          	jal	8000594e <uartwrite>
    i += nn;
    80005190:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    80005194:	0144d963          	bge	s1,s4,800051a6 <consolewrite+0x6c>
    if (nn > n - i)
    80005198:	409a07bb          	subw	a5,s4,s1
    8000519c:	893e                	mv	s2,a5
    8000519e:	fcfcdae3          	bge	s9,a5,80005172 <consolewrite+0x38>
    800051a2:	896a                	mv	s2,s10
    800051a4:	b7f9                	j	80005172 <consolewrite+0x38>
    800051a6:	7906                	ld	s2,96(sp)
    800051a8:	69e6                	ld	s3,88(sp)
    800051aa:	6a46                	ld	s4,80(sp)
    800051ac:	6aa6                	ld	s5,72(sp)
    800051ae:	6b06                	ld	s6,64(sp)
    800051b0:	7be2                	ld	s7,56(sp)
    800051b2:	7c42                	ld	s8,48(sp)
    800051b4:	7ca2                	ld	s9,40(sp)
    800051b6:	7d02                	ld	s10,32(sp)
    800051b8:	a821                	j	800051d0 <consolewrite+0x96>
  int i = 0;
    800051ba:	4481                	li	s1,0
    800051bc:	a811                	j	800051d0 <consolewrite+0x96>
    800051be:	7906                	ld	s2,96(sp)
    800051c0:	69e6                	ld	s3,88(sp)
    800051c2:	6a46                	ld	s4,80(sp)
    800051c4:	6aa6                	ld	s5,72(sp)
    800051c6:	6b06                	ld	s6,64(sp)
    800051c8:	7be2                	ld	s7,56(sp)
    800051ca:	7c42                	ld	s8,48(sp)
    800051cc:	7ca2                	ld	s9,40(sp)
    800051ce:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    800051d0:	8526                	mv	a0,s1
    800051d2:	70e6                	ld	ra,120(sp)
    800051d4:	7446                	ld	s0,112(sp)
    800051d6:	74a6                	ld	s1,104(sp)
    800051d8:	6109                	addi	sp,sp,128
    800051da:	8082                	ret

00000000800051dc <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    800051dc:	711d                	addi	sp,sp,-96
    800051de:	ec86                	sd	ra,88(sp)
    800051e0:	e8a2                	sd	s0,80(sp)
    800051e2:	e4a6                	sd	s1,72(sp)
    800051e4:	e0ca                	sd	s2,64(sp)
    800051e6:	fc4e                	sd	s3,56(sp)
    800051e8:	f852                	sd	s4,48(sp)
    800051ea:	f05a                	sd	s6,32(sp)
    800051ec:	ec5e                	sd	s7,24(sp)
    800051ee:	1080                	addi	s0,sp,96
    800051f0:	8b2a                	mv	s6,a0
    800051f2:	8a2e                	mv	s4,a1
    800051f4:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    800051f6:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    800051f8:	0001e517          	auipc	a0,0x1e
    800051fc:	30850513          	addi	a0,a0,776 # 80023500 <cons>
    80005200:	10b000ef          	jal	80005b0a <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    80005204:	0001e497          	auipc	s1,0x1e
    80005208:	2fc48493          	addi	s1,s1,764 # 80023500 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    8000520c:	0001e917          	auipc	s2,0x1e
    80005210:	38c90913          	addi	s2,s2,908 # 80023598 <cons+0x98>
  while (n > 0) {
    80005214:	0d305263          	blez	s3,800052d8 <consoleread+0xfc>
    while (cons.r == cons.w) {
    80005218:	0984a783          	lw	a5,152(s1)
    8000521c:	09c4a703          	lw	a4,156(s1)
    80005220:	0af71763          	bne	a4,a5,800052ce <consoleread+0xf2>
      if (killed(myproc())) {
    80005224:	b9bfb0ef          	jal	80000dbe <myproc>
    80005228:	c08fc0ef          	jal	80001630 <killed>
    8000522c:	e925                	bnez	a0,8000529c <consoleread+0xc0>
      sleep_prepare(&cons.r);
    8000522e:	854a                	mv	a0,s2
    80005230:	9a8fc0ef          	jal	800013d8 <sleep_prepare>
      release(&cons.lock);
    80005234:	8526                	mv	a0,s1
    80005236:	15d000ef          	jal	80005b92 <release>
      sleep();
    8000523a:	9dafc0ef          	jal	80001414 <sleep>
      acquire(&cons.lock);
    8000523e:	8526                	mv	a0,s1
    80005240:	0cb000ef          	jal	80005b0a <acquire>
    while (cons.r == cons.w) {
    80005244:	0984a783          	lw	a5,152(s1)
    80005248:	09c4a703          	lw	a4,156(s1)
    8000524c:	fcf70ce3          	beq	a4,a5,80005224 <consoleread+0x48>
    80005250:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    80005252:	0001e717          	auipc	a4,0x1e
    80005256:	2ae70713          	addi	a4,a4,686 # 80023500 <cons>
    8000525a:	0017869b          	addiw	a3,a5,1
    8000525e:	08d72c23          	sw	a3,152(a4)
    80005262:	07f7f693          	andi	a3,a5,127
    80005266:	9736                	add	a4,a4,a3
    80005268:	01874703          	lbu	a4,24(a4)
    8000526c:	00070a9b          	sext.w	s5,a4

    if (c == C('D')) { // end-of-file
    80005270:	4691                	li	a3,4
    80005272:	04da8663          	beq	s5,a3,800052be <consoleread+0xe2>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80005276:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    8000527a:	4685                	li	a3,1
    8000527c:	faf40613          	addi	a2,s0,-81
    80005280:	85d2                	mv	a1,s4
    80005282:	855a                	mv	a0,s6
    80005284:	ce0fc0ef          	jal	80001764 <either_copyout>
    80005288:	57fd                	li	a5,-1
    8000528a:	04f50663          	beq	a0,a5,800052d6 <consoleread+0xfa>
      break;

    dst++;
    8000528e:	0a05                	addi	s4,s4,1
    --n;
    80005290:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    80005292:	47a9                	li	a5,10
    80005294:	04fa8b63          	beq	s5,a5,800052ea <consoleread+0x10e>
    80005298:	7aa2                	ld	s5,40(sp)
    8000529a:	bfad                	j	80005214 <consoleread+0x38>
        release(&cons.lock);
    8000529c:	0001e517          	auipc	a0,0x1e
    800052a0:	26450513          	addi	a0,a0,612 # 80023500 <cons>
    800052a4:	0ef000ef          	jal	80005b92 <release>
        return -1;
    800052a8:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    800052aa:	60e6                	ld	ra,88(sp)
    800052ac:	6446                	ld	s0,80(sp)
    800052ae:	64a6                	ld	s1,72(sp)
    800052b0:	6906                	ld	s2,64(sp)
    800052b2:	79e2                	ld	s3,56(sp)
    800052b4:	7a42                	ld	s4,48(sp)
    800052b6:	7b02                	ld	s6,32(sp)
    800052b8:	6be2                	ld	s7,24(sp)
    800052ba:	6125                	addi	sp,sp,96
    800052bc:	8082                	ret
      if (n < target) {
    800052be:	0179fa63          	bgeu	s3,s7,800052d2 <consoleread+0xf6>
        cons.r--;
    800052c2:	0001e717          	auipc	a4,0x1e
    800052c6:	2cf72b23          	sw	a5,726(a4) # 80023598 <cons+0x98>
    800052ca:	7aa2                	ld	s5,40(sp)
    800052cc:	a031                	j	800052d8 <consoleread+0xfc>
    800052ce:	f456                	sd	s5,40(sp)
    800052d0:	b749                	j	80005252 <consoleread+0x76>
    800052d2:	7aa2                	ld	s5,40(sp)
    800052d4:	a011                	j	800052d8 <consoleread+0xfc>
    800052d6:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    800052d8:	0001e517          	auipc	a0,0x1e
    800052dc:	22850513          	addi	a0,a0,552 # 80023500 <cons>
    800052e0:	0b3000ef          	jal	80005b92 <release>
  return target - n;
    800052e4:	413b853b          	subw	a0,s7,s3
    800052e8:	b7c9                	j	800052aa <consoleread+0xce>
    800052ea:	7aa2                	ld	s5,40(sp)
    800052ec:	b7f5                	j	800052d8 <consoleread+0xfc>

00000000800052ee <consputc>:
{
    800052ee:	1141                	addi	sp,sp,-16
    800052f0:	e406                	sd	ra,8(sp)
    800052f2:	e022                	sd	s0,0(sp)
    800052f4:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    800052f6:	10000793          	li	a5,256
    800052fa:	00f50863          	beq	a0,a5,8000530a <consputc+0x1c>
    uartputc_sync(c);
    800052fe:	6d6000ef          	jal	800059d4 <uartputc_sync>
}
    80005302:	60a2                	ld	ra,8(sp)
    80005304:	6402                	ld	s0,0(sp)
    80005306:	0141                	addi	sp,sp,16
    80005308:	8082                	ret
    uartputc_sync('\b');
    8000530a:	4521                	li	a0,8
    8000530c:	6c8000ef          	jal	800059d4 <uartputc_sync>
    uartputc_sync(' ');
    80005310:	02000513          	li	a0,32
    80005314:	6c0000ef          	jal	800059d4 <uartputc_sync>
    uartputc_sync('\b');
    80005318:	4521                	li	a0,8
    8000531a:	6ba000ef          	jal	800059d4 <uartputc_sync>
    8000531e:	b7d5                	j	80005302 <consputc+0x14>

0000000080005320 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    80005320:	1101                	addi	sp,sp,-32
    80005322:	ec06                	sd	ra,24(sp)
    80005324:	e822                	sd	s0,16(sp)
    80005326:	e426                	sd	s1,8(sp)
    80005328:	1000                	addi	s0,sp,32
    8000532a:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    8000532c:	0001e517          	auipc	a0,0x1e
    80005330:	1d450513          	addi	a0,a0,468 # 80023500 <cons>
    80005334:	7d6000ef          	jal	80005b0a <acquire>

  switch (c) {
    80005338:	47d5                	li	a5,21
    8000533a:	08f48d63          	beq	s1,a5,800053d4 <consoleintr+0xb4>
    8000533e:	0297c563          	blt	a5,s1,80005368 <consoleintr+0x48>
    80005342:	47a1                	li	a5,8
    80005344:	0ef48263          	beq	s1,a5,80005428 <consoleintr+0x108>
    80005348:	47c1                	li	a5,16
    8000534a:	10f49363          	bne	s1,a5,80005450 <consoleintr+0x130>
  case C('P'): // Print process list.
    procdump();
    8000534e:	caefc0ef          	jal	800017fc <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    80005352:	0001e517          	auipc	a0,0x1e
    80005356:	1ae50513          	addi	a0,a0,430 # 80023500 <cons>
    8000535a:	039000ef          	jal	80005b92 <release>
}
    8000535e:	60e2                	ld	ra,24(sp)
    80005360:	6442                	ld	s0,16(sp)
    80005362:	64a2                	ld	s1,8(sp)
    80005364:	6105                	addi	sp,sp,32
    80005366:	8082                	ret
  switch (c) {
    80005368:	07f00793          	li	a5,127
    8000536c:	0af48e63          	beq	s1,a5,80005428 <consoleintr+0x108>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    80005370:	0001e717          	auipc	a4,0x1e
    80005374:	19070713          	addi	a4,a4,400 # 80023500 <cons>
    80005378:	0a072783          	lw	a5,160(a4)
    8000537c:	09872703          	lw	a4,152(a4)
    80005380:	9f99                	subw	a5,a5,a4
    80005382:	07f00713          	li	a4,127
    80005386:	fcf766e3          	bltu	a4,a5,80005352 <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    8000538a:	47b5                	li	a5,13
    8000538c:	0cf48563          	beq	s1,a5,80005456 <consoleintr+0x136>
      consputc(c);
    80005390:	8526                	mv	a0,s1
    80005392:	f5dff0ef          	jal	800052ee <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80005396:	0001e717          	auipc	a4,0x1e
    8000539a:	16a70713          	addi	a4,a4,362 # 80023500 <cons>
    8000539e:	0a072683          	lw	a3,160(a4)
    800053a2:	0016879b          	addiw	a5,a3,1
    800053a6:	863e                	mv	a2,a5
    800053a8:	0af72023          	sw	a5,160(a4)
    800053ac:	07f6f693          	andi	a3,a3,127
    800053b0:	9736                	add	a4,a4,a3
    800053b2:	00970c23          	sb	s1,24(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    800053b6:	ff648713          	addi	a4,s1,-10
    800053ba:	c371                	beqz	a4,8000547e <consoleintr+0x15e>
    800053bc:	14f1                	addi	s1,s1,-4
    800053be:	c0e1                	beqz	s1,8000547e <consoleintr+0x15e>
    800053c0:	0001e717          	auipc	a4,0x1e
    800053c4:	1d872703          	lw	a4,472(a4) # 80023598 <cons+0x98>
    800053c8:	9f99                	subw	a5,a5,a4
    800053ca:	08000713          	li	a4,128
    800053ce:	f8e792e3          	bne	a5,a4,80005352 <consoleintr+0x32>
    800053d2:	a075                	j	8000547e <consoleintr+0x15e>
    800053d4:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    800053d6:	0001e717          	auipc	a4,0x1e
    800053da:	12a70713          	addi	a4,a4,298 # 80023500 <cons>
    800053de:	0a072783          	lw	a5,160(a4)
    800053e2:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    800053e6:	0001e497          	auipc	s1,0x1e
    800053ea:	11a48493          	addi	s1,s1,282 # 80023500 <cons>
    while (cons.e != cons.w &&
    800053ee:	4929                	li	s2,10
    800053f0:	02f70863          	beq	a4,a5,80005420 <consoleintr+0x100>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    800053f4:	37fd                	addiw	a5,a5,-1
    800053f6:	07f7f713          	andi	a4,a5,127
    800053fa:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    800053fc:	01874703          	lbu	a4,24(a4)
    80005400:	03270263          	beq	a4,s2,80005424 <consoleintr+0x104>
      cons.e--;
    80005404:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80005408:	10000513          	li	a0,256
    8000540c:	ee3ff0ef          	jal	800052ee <consputc>
    while (cons.e != cons.w &&
    80005410:	0a04a783          	lw	a5,160(s1)
    80005414:	09c4a703          	lw	a4,156(s1)
    80005418:	fcf71ee3          	bne	a4,a5,800053f4 <consoleintr+0xd4>
    8000541c:	6902                	ld	s2,0(sp)
    8000541e:	bf15                	j	80005352 <consoleintr+0x32>
    80005420:	6902                	ld	s2,0(sp)
    80005422:	bf05                	j	80005352 <consoleintr+0x32>
    80005424:	6902                	ld	s2,0(sp)
    80005426:	b735                	j	80005352 <consoleintr+0x32>
    if (cons.e != cons.w) {
    80005428:	0001e717          	auipc	a4,0x1e
    8000542c:	0d870713          	addi	a4,a4,216 # 80023500 <cons>
    80005430:	0a072783          	lw	a5,160(a4)
    80005434:	09c72703          	lw	a4,156(a4)
    80005438:	f0f70de3          	beq	a4,a5,80005352 <consoleintr+0x32>
      cons.e--;
    8000543c:	37fd                	addiw	a5,a5,-1
    8000543e:	0001e717          	auipc	a4,0x1e
    80005442:	16f72123          	sw	a5,354(a4) # 800235a0 <cons+0xa0>
      consputc(BACKSPACE);
    80005446:	10000513          	li	a0,256
    8000544a:	ea5ff0ef          	jal	800052ee <consputc>
    8000544e:	b711                	j	80005352 <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    80005450:	f00481e3          	beqz	s1,80005352 <consoleintr+0x32>
    80005454:	bf31                	j	80005370 <consoleintr+0x50>
      consputc(c);
    80005456:	4529                	li	a0,10
    80005458:	e97ff0ef          	jal	800052ee <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000545c:	0001e797          	auipc	a5,0x1e
    80005460:	0a478793          	addi	a5,a5,164 # 80023500 <cons>
    80005464:	0a07a703          	lw	a4,160(a5)
    80005468:	0017069b          	addiw	a3,a4,1
    8000546c:	8636                	mv	a2,a3
    8000546e:	0ad7a023          	sw	a3,160(a5)
    80005472:	07f77713          	andi	a4,a4,127
    80005476:	97ba                	add	a5,a5,a4
    80005478:	4729                	li	a4,10
    8000547a:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000547e:	0001e797          	auipc	a5,0x1e
    80005482:	10c7af23          	sw	a2,286(a5) # 8002359c <cons+0x9c>
        wakeup(&cons.r);
    80005486:	0001e517          	auipc	a0,0x1e
    8000548a:	11250513          	addi	a0,a0,274 # 80023598 <cons+0x98>
    8000548e:	fb7fb0ef          	jal	80001444 <wakeup>
    80005492:	b5c1                	j	80005352 <consoleintr+0x32>

0000000080005494 <consoleinit>:

void
consoleinit(void)
{
    80005494:	1141                	addi	sp,sp,-16
    80005496:	e406                	sd	ra,8(sp)
    80005498:	e022                	sd	s0,0(sp)
    8000549a:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000549c:	00002597          	auipc	a1,0x2
    800054a0:	23458593          	addi	a1,a1,564 # 800076d0 <etext+0x6d0>
    800054a4:	0001e517          	auipc	a0,0x1e
    800054a8:	05c50513          	addi	a0,a0,92 # 80023500 <cons>
    800054ac:	5de000ef          	jal	80005a8a <initlock>

  uartinit();
    800054b0:	448000ef          	jal	800058f8 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800054b4:	00015797          	auipc	a5,0x15
    800054b8:	eb478793          	addi	a5,a5,-332 # 8001a368 <devsw>
    800054bc:	00000717          	auipc	a4,0x0
    800054c0:	d2070713          	addi	a4,a4,-736 # 800051dc <consoleread>
    800054c4:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800054c6:	00000717          	auipc	a4,0x0
    800054ca:	c7470713          	addi	a4,a4,-908 # 8000513a <consolewrite>
    800054ce:	ef98                	sd	a4,24(a5)
}
    800054d0:	60a2                	ld	ra,8(sp)
    800054d2:	6402                	ld	s0,0(sp)
    800054d4:	0141                	addi	sp,sp,16
    800054d6:	8082                	ret

00000000800054d8 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    800054d8:	7139                	addi	sp,sp,-64
    800054da:	fc06                	sd	ra,56(sp)
    800054dc:	f822                	sd	s0,48(sp)
    800054de:	f04a                	sd	s2,32(sp)
    800054e0:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    800054e2:	c219                	beqz	a2,800054e8 <printint+0x10>
    800054e4:	08054163          	bltz	a0,80005566 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    800054e8:	4301                	li	t1,0

  i = 0;
    800054ea:	fc840913          	addi	s2,s0,-56
    x = xx;
    800054ee:	86ca                	mv	a3,s2
  i = 0;
    800054f0:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800054f2:	00002817          	auipc	a6,0x2
    800054f6:	33e80813          	addi	a6,a6,830 # 80007830 <digits>
    800054fa:	88ba                	mv	a7,a4
    800054fc:	0017061b          	addiw	a2,a4,1
    80005500:	8732                	mv	a4,a2
    80005502:	02b577b3          	remu	a5,a0,a1
    80005506:	97c2                	add	a5,a5,a6
    80005508:	0007c783          	lbu	a5,0(a5)
    8000550c:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    80005510:	87aa                	mv	a5,a0
    80005512:	02b55533          	divu	a0,a0,a1
    80005516:	0685                	addi	a3,a3,1
    80005518:	feb7f1e3          	bgeu	a5,a1,800054fa <printint+0x22>

  if (sign)
    8000551c:	00030c63          	beqz	t1,80005534 <printint+0x5c>
    buf[i++] = '-';
    80005520:	fe060793          	addi	a5,a2,-32
    80005524:	00878633          	add	a2,a5,s0
    80005528:	02d00793          	li	a5,45
    8000552c:	fef60423          	sb	a5,-24(a2)
    80005530:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    80005534:	02e05463          	blez	a4,8000555c <printint+0x84>
    80005538:	f426                	sd	s1,40(sp)
    8000553a:	377d                	addiw	a4,a4,-1
    8000553c:	00e904b3          	add	s1,s2,a4
    80005540:	197d                	addi	s2,s2,-1
    80005542:	993a                	add	s2,s2,a4
    80005544:	1702                	slli	a4,a4,0x20
    80005546:	9301                	srli	a4,a4,0x20
    80005548:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    8000554c:	0004c503          	lbu	a0,0(s1)
    80005550:	d9fff0ef          	jal	800052ee <consputc>
  while (--i >= 0)
    80005554:	14fd                	addi	s1,s1,-1
    80005556:	ff249be3          	bne	s1,s2,8000554c <printint+0x74>
    8000555a:	74a2                	ld	s1,40(sp)
}
    8000555c:	70e2                	ld	ra,56(sp)
    8000555e:	7442                	ld	s0,48(sp)
    80005560:	7902                	ld	s2,32(sp)
    80005562:	6121                	addi	sp,sp,64
    80005564:	8082                	ret
    x = -xx;
    80005566:	40a00533          	neg	a0,a0
  if (sign && (sign = (xx < 0)))
    8000556a:	4305                	li	t1,1
    x = -xx;
    8000556c:	bfbd                	j	800054ea <printint+0x12>

000000008000556e <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000556e:	7131                	addi	sp,sp,-192
    80005570:	fc86                	sd	ra,120(sp)
    80005572:	f8a2                	sd	s0,112(sp)
    80005574:	f0ca                	sd	s2,96(sp)
    80005576:	0100                	addi	s0,sp,128
    80005578:	892a                	mv	s2,a0
    8000557a:	e40c                	sd	a1,8(s0)
    8000557c:	e810                	sd	a2,16(s0)
    8000557e:	ec14                	sd	a3,24(s0)
    80005580:	f018                	sd	a4,32(s0)
    80005582:	f41c                	sd	a5,40(s0)
    80005584:	03043823          	sd	a6,48(s0)
    80005588:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if (panicking == 0)
    8000558c:	00005797          	auipc	a5,0x5
    80005590:	d347a783          	lw	a5,-716(a5) # 8000a2c0 <panicking>
    80005594:	cf9d                	beqz	a5,800055d2 <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80005596:	00840793          	addi	a5,s0,8
    8000559a:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000559e:	00094503          	lbu	a0,0(s2)
    800055a2:	22050663          	beqz	a0,800057ce <printk+0x260>
    800055a6:	f4a6                	sd	s1,104(sp)
    800055a8:	ecce                	sd	s3,88(sp)
    800055aa:	e8d2                	sd	s4,80(sp)
    800055ac:	e4d6                	sd	s5,72(sp)
    800055ae:	e0da                	sd	s6,64(sp)
    800055b0:	fc5e                	sd	s7,56(sp)
    800055b2:	f862                	sd	s8,48(sp)
    800055b4:	f06a                	sd	s10,32(sp)
    800055b6:	ec6e                	sd	s11,24(sp)
    800055b8:	4a01                	li	s4,0
    if (cx != '%') {
    800055ba:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if (c0 == 'u') {
    800055be:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if (c0 == 'x') {
    800055c2:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if (c0 == 'p') {
    800055c6:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    800055ca:	4b29                	li	s6,10
    if (c0 == 'd') {
    800055cc:	06400b93          	li	s7,100
    800055d0:	a015                	j	800055f4 <printk+0x86>
    acquire(&pr.lock);
    800055d2:	0001e517          	auipc	a0,0x1e
    800055d6:	fd650513          	addi	a0,a0,-42 # 800235a8 <pr>
    800055da:	530000ef          	jal	80005b0a <acquire>
    800055de:	bf65                	j	80005596 <printk+0x28>
      consputc(cx);
    800055e0:	d0fff0ef          	jal	800052ee <consputc>
      continue;
    800055e4:	84d2                	mv	s1,s4
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    800055e6:	2485                	addiw	s1,s1,1
    800055e8:	8a26                	mv	s4,s1
    800055ea:	94ca                	add	s1,s1,s2
    800055ec:	0004c503          	lbu	a0,0(s1)
    800055f0:	1c050663          	beqz	a0,800057bc <printk+0x24e>
    if (cx != '%') {
    800055f4:	ff3516e3          	bne	a0,s3,800055e0 <printk+0x72>
    i++;
    800055f8:	001a079b          	addiw	a5,s4,1
    800055fc:	84be                	mv	s1,a5
    c0 = fmt[i + 0] & 0xff;
    800055fe:	00f90733          	add	a4,s2,a5
    80005602:	00074a83          	lbu	s5,0(a4)
    if (c0)
    80005606:	200a8963          	beqz	s5,80005818 <printk+0x2aa>
      c1 = fmt[i + 1] & 0xff;
    8000560a:	00174683          	lbu	a3,1(a4)
    if (c1)
    8000560e:	1e068c63          	beqz	a3,80005806 <printk+0x298>
    if (c0 == 'd') {
    80005612:	037a8863          	beq	s5,s7,80005642 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    80005616:	f94a8713          	addi	a4,s5,-108
    8000561a:	00173713          	seqz	a4,a4
    8000561e:	f9c68613          	addi	a2,a3,-100
    80005622:	ee05                	bnez	a2,8000565a <printk+0xec>
    80005624:	cb1d                	beqz	a4,8000565a <printk+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    80005626:	f8843783          	ld	a5,-120(s0)
    8000562a:	00878713          	addi	a4,a5,8
    8000562e:	f8e43423          	sd	a4,-120(s0)
    80005632:	4605                	li	a2,1
    80005634:	85da                	mv	a1,s6
    80005636:	6388                	ld	a0,0(a5)
    80005638:	ea1ff0ef          	jal	800054d8 <printint>
      i += 1;
    8000563c:	002a049b          	addiw	s1,s4,2
    80005640:	b75d                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, int), 10, 1);
    80005642:	f8843783          	ld	a5,-120(s0)
    80005646:	00878713          	addi	a4,a5,8
    8000564a:	f8e43423          	sd	a4,-120(s0)
    8000564e:	4605                	li	a2,1
    80005650:	85da                	mv	a1,s6
    80005652:	4388                	lw	a0,0(a5)
    80005654:	e85ff0ef          	jal	800054d8 <printint>
    80005658:	b779                	j	800055e6 <printk+0x78>
      c2 = fmt[i + 2] & 0xff;
    8000565a:	97ca                	add	a5,a5,s2
    8000565c:	8636                	mv	a2,a3
    8000565e:	0027c683          	lbu	a3,2(a5)
    80005662:	a2c9                	j	80005824 <printk+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    80005664:	f8843783          	ld	a5,-120(s0)
    80005668:	00878713          	addi	a4,a5,8
    8000566c:	f8e43423          	sd	a4,-120(s0)
    80005670:	4605                	li	a2,1
    80005672:	45a9                	li	a1,10
    80005674:	6388                	ld	a0,0(a5)
    80005676:	e63ff0ef          	jal	800054d8 <printint>
      i += 2;
    8000567a:	003a049b          	addiw	s1,s4,3
    8000567e:	b7a5                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    80005680:	f8843783          	ld	a5,-120(s0)
    80005684:	00878713          	addi	a4,a5,8
    80005688:	f8e43423          	sd	a4,-120(s0)
    8000568c:	4601                	li	a2,0
    8000568e:	85da                	mv	a1,s6
    80005690:	0007e503          	lwu	a0,0(a5)
    80005694:	e45ff0ef          	jal	800054d8 <printint>
    80005698:	b7b9                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    8000569a:	f8843783          	ld	a5,-120(s0)
    8000569e:	00878713          	addi	a4,a5,8
    800056a2:	f8e43423          	sd	a4,-120(s0)
    800056a6:	4601                	li	a2,0
    800056a8:	85da                	mv	a1,s6
    800056aa:	6388                	ld	a0,0(a5)
    800056ac:	e2dff0ef          	jal	800054d8 <printint>
      i += 1;
    800056b0:	002a049b          	addiw	s1,s4,2
    800056b4:	bf0d                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    800056b6:	f8843783          	ld	a5,-120(s0)
    800056ba:	00878713          	addi	a4,a5,8
    800056be:	f8e43423          	sd	a4,-120(s0)
    800056c2:	4601                	li	a2,0
    800056c4:	45a9                	li	a1,10
    800056c6:	6388                	ld	a0,0(a5)
    800056c8:	e11ff0ef          	jal	800054d8 <printint>
      i += 2;
    800056cc:	003a049b          	addiw	s1,s4,3
    800056d0:	bf19                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    800056d2:	f8843783          	ld	a5,-120(s0)
    800056d6:	00878713          	addi	a4,a5,8
    800056da:	f8e43423          	sd	a4,-120(s0)
    800056de:	4601                	li	a2,0
    800056e0:	45c1                	li	a1,16
    800056e2:	0007e503          	lwu	a0,0(a5)
    800056e6:	df3ff0ef          	jal	800054d8 <printint>
    800056ea:	bdf5                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    800056ec:	f8843783          	ld	a5,-120(s0)
    800056f0:	00878713          	addi	a4,a5,8
    800056f4:	f8e43423          	sd	a4,-120(s0)
    800056f8:	45c1                	li	a1,16
    800056fa:	6388                	ld	a0,0(a5)
    800056fc:	dddff0ef          	jal	800054d8 <printint>
      i += 1;
    80005700:	002a049b          	addiw	s1,s4,2
    80005704:	b5cd                	j	800055e6 <printk+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80005706:	f8843783          	ld	a5,-120(s0)
    8000570a:	00878713          	addi	a4,a5,8
    8000570e:	f8e43423          	sd	a4,-120(s0)
    80005712:	4601                	li	a2,0
    80005714:	45c1                	li	a1,16
    80005716:	6388                	ld	a0,0(a5)
    80005718:	dc1ff0ef          	jal	800054d8 <printint>
      i += 2;
    8000571c:	003a049b          	addiw	s1,s4,3
    80005720:	b5d9                	j	800055e6 <printk+0x78>
    80005722:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    80005724:	f8843783          	ld	a5,-120(s0)
    80005728:	00878713          	addi	a4,a5,8
    8000572c:	f8e43423          	sd	a4,-120(s0)
    80005730:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    80005734:	03000513          	li	a0,48
    80005738:	bb7ff0ef          	jal	800052ee <consputc>
  consputc('x');
    8000573c:	07800513          	li	a0,120
    80005740:	bafff0ef          	jal	800052ee <consputc>
    80005744:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80005746:	00002c97          	auipc	s9,0x2
    8000574a:	0eac8c93          	addi	s9,s9,234 # 80007830 <digits>
    8000574e:	03cad793          	srli	a5,s5,0x3c
    80005752:	97e6                	add	a5,a5,s9
    80005754:	0007c503          	lbu	a0,0(a5)
    80005758:	b97ff0ef          	jal	800052ee <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    8000575c:	0a92                	slli	s5,s5,0x4
    8000575e:	3a7d                	addiw	s4,s4,-1
    80005760:	fe0a17e3          	bnez	s4,8000574e <printk+0x1e0>
    80005764:	7ca2                	ld	s9,40(sp)
    80005766:	b541                	j	800055e6 <printk+0x78>
    } else if (c0 == 'c') {
      consputc(va_arg(ap, uint));
    80005768:	f8843783          	ld	a5,-120(s0)
    8000576c:	00878713          	addi	a4,a5,8
    80005770:	f8e43423          	sd	a4,-120(s0)
    80005774:	4388                	lw	a0,0(a5)
    80005776:	b79ff0ef          	jal	800052ee <consputc>
    8000577a:	b5b5                	j	800055e6 <printk+0x78>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    8000577c:	f8843783          	ld	a5,-120(s0)
    80005780:	00878713          	addi	a4,a5,8
    80005784:	f8e43423          	sd	a4,-120(s0)
    80005788:	0007ba03          	ld	s4,0(a5)
    8000578c:	000a0d63          	beqz	s4,800057a6 <printk+0x238>
        s = "(null)";
      for (; *s; s++)
    80005790:	000a4503          	lbu	a0,0(s4)
    80005794:	e40509e3          	beqz	a0,800055e6 <printk+0x78>
        consputc(*s);
    80005798:	b57ff0ef          	jal	800052ee <consputc>
      for (; *s; s++)
    8000579c:	0a05                	addi	s4,s4,1
    8000579e:	000a4503          	lbu	a0,0(s4)
    800057a2:	f97d                	bnez	a0,80005798 <printk+0x22a>
    800057a4:	b589                	j	800055e6 <printk+0x78>
        s = "(null)";
    800057a6:	00002a17          	auipc	s4,0x2
    800057aa:	f32a0a13          	addi	s4,s4,-206 # 800076d8 <etext+0x6d8>
      for (; *s; s++)
    800057ae:	02800513          	li	a0,40
    800057b2:	b7dd                	j	80005798 <printk+0x22a>
    } else if (c0 == '%') {
      consputc('%');
    800057b4:	8556                	mv	a0,s5
    800057b6:	b39ff0ef          	jal	800052ee <consputc>
    800057ba:	b535                	j	800055e6 <printk+0x78>
    800057bc:	74a6                	ld	s1,104(sp)
    800057be:	69e6                	ld	s3,88(sp)
    800057c0:	6a46                	ld	s4,80(sp)
    800057c2:	6aa6                	ld	s5,72(sp)
    800057c4:	6b06                	ld	s6,64(sp)
    800057c6:	7be2                	ld	s7,56(sp)
    800057c8:	7c42                	ld	s8,48(sp)
    800057ca:	7d02                	ld	s10,32(sp)
    800057cc:	6de2                	ld	s11,24(sp)
      consputc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    800057ce:	00005797          	auipc	a5,0x5
    800057d2:	af27a783          	lw	a5,-1294(a5) # 8000a2c0 <panicking>
    800057d6:	c38d                	beqz	a5,800057f8 <printk+0x28a>
    release(&pr.lock);

  return 0;
}
    800057d8:	4501                	li	a0,0
    800057da:	70e6                	ld	ra,120(sp)
    800057dc:	7446                	ld	s0,112(sp)
    800057de:	7906                	ld	s2,96(sp)
    800057e0:	6129                	addi	sp,sp,192
    800057e2:	8082                	ret
    800057e4:	74a6                	ld	s1,104(sp)
    800057e6:	69e6                	ld	s3,88(sp)
    800057e8:	6a46                	ld	s4,80(sp)
    800057ea:	6aa6                	ld	s5,72(sp)
    800057ec:	6b06                	ld	s6,64(sp)
    800057ee:	7be2                	ld	s7,56(sp)
    800057f0:	7c42                	ld	s8,48(sp)
    800057f2:	7d02                	ld	s10,32(sp)
    800057f4:	6de2                	ld	s11,24(sp)
    800057f6:	bfe1                	j	800057ce <printk+0x260>
    release(&pr.lock);
    800057f8:	0001e517          	auipc	a0,0x1e
    800057fc:	db050513          	addi	a0,a0,-592 # 800235a8 <pr>
    80005800:	392000ef          	jal	80005b92 <release>
  return 0;
    80005804:	bfd1                	j	800057d8 <printk+0x26a>
    if (c0 == 'd') {
    80005806:	e37a8ee3          	beq	s5,s7,80005642 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    8000580a:	f94a8713          	addi	a4,s5,-108
    8000580e:	00173713          	seqz	a4,a4
    80005812:	8636                	mv	a2,a3
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    80005814:	4781                	li	a5,0
    80005816:	a00d                	j	80005838 <printk+0x2ca>
    } else if (c0 == 'l' && c1 == 'd') {
    80005818:	f94a8713          	addi	a4,s5,-108
    8000581c:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    80005820:	8656                	mv	a2,s5
    80005822:	86d6                	mv	a3,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    80005824:	f9460793          	addi	a5,a2,-108
    80005828:	0017b793          	seqz	a5,a5
    8000582c:	8ff9                	and	a5,a5,a4
    8000582e:	f9c68593          	addi	a1,a3,-100
    80005832:	e199                	bnez	a1,80005838 <printk+0x2ca>
    80005834:	e20798e3          	bnez	a5,80005664 <printk+0xf6>
    } else if (c0 == 'u') {
    80005838:	e58a84e3          	beq	s5,s8,80005680 <printk+0x112>
    } else if (c0 == 'l' && c1 == 'u') {
    8000583c:	f8b60593          	addi	a1,a2,-117
    80005840:	e199                	bnez	a1,80005846 <printk+0x2d8>
    80005842:	e4071ce3          	bnez	a4,8000569a <printk+0x12c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80005846:	f8b68593          	addi	a1,a3,-117
    8000584a:	e199                	bnez	a1,80005850 <printk+0x2e2>
    8000584c:	e60795e3          	bnez	a5,800056b6 <printk+0x148>
    } else if (c0 == 'x') {
    80005850:	e9aa81e3          	beq	s5,s10,800056d2 <printk+0x164>
    } else if (c0 == 'l' && c1 == 'x') {
    80005854:	f8860613          	addi	a2,a2,-120
    80005858:	e219                	bnez	a2,8000585e <printk+0x2f0>
    8000585a:	e80719e3          	bnez	a4,800056ec <printk+0x17e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    8000585e:	f8868693          	addi	a3,a3,-120
    80005862:	e299                	bnez	a3,80005868 <printk+0x2fa>
    80005864:	ea0791e3          	bnez	a5,80005706 <printk+0x198>
    } else if (c0 == 'p') {
    80005868:	ebba8de3          	beq	s5,s11,80005722 <printk+0x1b4>
    } else if (c0 == 'c') {
    8000586c:	06300793          	li	a5,99
    80005870:	eefa8ce3          	beq	s5,a5,80005768 <printk+0x1fa>
    } else if (c0 == 's') {
    80005874:	07300793          	li	a5,115
    80005878:	f0fa82e3          	beq	s5,a5,8000577c <printk+0x20e>
    } else if (c0 == '%') {
    8000587c:	02500793          	li	a5,37
    80005880:	f2fa8ae3          	beq	s5,a5,800057b4 <printk+0x246>
    } else if (c0 == 0) {
    80005884:	f60a80e3          	beqz	s5,800057e4 <printk+0x276>
      consputc('%');
    80005888:	02500513          	li	a0,37
    8000588c:	a63ff0ef          	jal	800052ee <consputc>
      consputc(c0);
    80005890:	8556                	mv	a0,s5
    80005892:	a5dff0ef          	jal	800052ee <consputc>
    80005896:	bb81                	j	800055e6 <printk+0x78>

0000000080005898 <panic>:

void
panic(char *s)
{
    80005898:	1101                	addi	sp,sp,-32
    8000589a:	ec06                	sd	ra,24(sp)
    8000589c:	e822                	sd	s0,16(sp)
    8000589e:	e426                	sd	s1,8(sp)
    800058a0:	e04a                	sd	s2,0(sp)
    800058a2:	1000                	addi	s0,sp,32
    800058a4:	892a                	mv	s2,a0
  panicking = 1;
    800058a6:	4485                	li	s1,1
    800058a8:	00005797          	auipc	a5,0x5
    800058ac:	a097ac23          	sw	s1,-1512(a5) # 8000a2c0 <panicking>
  printk("panic: ");
    800058b0:	00002517          	auipc	a0,0x2
    800058b4:	e3050513          	addi	a0,a0,-464 # 800076e0 <etext+0x6e0>
    800058b8:	cb7ff0ef          	jal	8000556e <printk>
  printk("%s\n", s);
    800058bc:	85ca                	mv	a1,s2
    800058be:	00002517          	auipc	a0,0x2
    800058c2:	e2a50513          	addi	a0,a0,-470 # 800076e8 <etext+0x6e8>
    800058c6:	ca9ff0ef          	jal	8000556e <printk>
  panicked = 1; // freeze uart output from other CPUs
    800058ca:	00005797          	auipc	a5,0x5
    800058ce:	9e97a923          	sw	s1,-1550(a5) # 8000a2bc <panicked>
  for (;;)
    800058d2:	a001                	j	800058d2 <panic+0x3a>

00000000800058d4 <printkinit>:
    ;
}

void
printkinit(void)
{
    800058d4:	1141                	addi	sp,sp,-16
    800058d6:	e406                	sd	ra,8(sp)
    800058d8:	e022                	sd	s0,0(sp)
    800058da:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    800058dc:	00002597          	auipc	a1,0x2
    800058e0:	e1458593          	addi	a1,a1,-492 # 800076f0 <etext+0x6f0>
    800058e4:	0001e517          	auipc	a0,0x1e
    800058e8:	cc450513          	addi	a0,a0,-828 # 800235a8 <pr>
    800058ec:	19e000ef          	jal	80005a8a <initlock>
}
    800058f0:	60a2                	ld	ra,8(sp)
    800058f2:	6402                	ld	s0,0(sp)
    800058f4:	0141                	addi	sp,sp,16
    800058f6:	8082                	ret

00000000800058f8 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    800058f8:	1141                	addi	sp,sp,-16
    800058fa:	e406                	sd	ra,8(sp)
    800058fc:	e022                	sd	s0,0(sp)
    800058fe:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80005900:	100007b7          	lui	a5,0x10000
    80005904:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80005908:	10000737          	lui	a4,0x10000
    8000590c:	f8000693          	li	a3,-128
    80005910:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80005914:	468d                	li	a3,3
    80005916:	10000637          	lui	a2,0x10000
    8000591a:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    8000591e:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    80005922:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80005926:	8732                	mv	a4,a2
    80005928:	461d                	li	a2,7
    8000592a:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    8000592e:	00d780a3          	sb	a3,1(a5)

  initsleeplock(&tx_lock, "uart");
    80005932:	00002597          	auipc	a1,0x2
    80005936:	dc658593          	addi	a1,a1,-570 # 800076f8 <etext+0x6f8>
    8000593a:	0001e517          	auipc	a0,0x1e
    8000593e:	c8650513          	addi	a0,a0,-890 # 800235c0 <tx_lock>
    80005942:	af9fd0ef          	jal	8000343a <initsleeplock>
}
    80005946:	60a2                	ld	ra,8(sp)
    80005948:	6402                	ld	s0,0(sp)
    8000594a:	0141                	addi	sp,sp,16
    8000594c:	8082                	ret

000000008000594e <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    8000594e:	7139                	addi	sp,sp,-64
    80005950:	fc06                	sd	ra,56(sp)
    80005952:	f822                	sd	s0,48(sp)
    80005954:	f04a                	sd	s2,32(sp)
    80005956:	e456                	sd	s5,8(sp)
    80005958:	0080                	addi	s0,sp,64
    8000595a:	8aaa                	mv	s5,a0
    8000595c:	892e                	mv	s2,a1
  acquiresleep(&tx_lock);
    8000595e:	0001e517          	auipc	a0,0x1e
    80005962:	c6250513          	addi	a0,a0,-926 # 800235c0 <tx_lock>
    80005966:	b0bfd0ef          	jal	80003470 <acquiresleep>

  int i = 0;
  while (i < n) {
    8000596a:	05205963          	blez	s2,800059bc <uartwrite+0x6e>
    8000596e:	f426                	sd	s1,40(sp)
    80005970:	ec4e                	sd	s3,24(sp)
    80005972:	e852                	sd	s4,16(sp)
    80005974:	e05a                	sd	s6,0(sp)
  int i = 0;
    80005976:	4481                	li	s1,0
    sleep_prepare(&tx_chan);
    80005978:	00005a17          	auipc	s4,0x5
    8000597c:	94ca0a13          	addi	s4,s4,-1716 # 8000a2c4 <tx_chan>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    80005980:	100009b7          	lui	s3,0x10000
    80005984:	0995                	addi	s3,s3,5 # 10000005 <_entry-0x6ffffffb>
      WriteReg(THR, buf[i]);
    80005986:	10000b37          	lui	s6,0x10000
    8000598a:	a029                	j	80005994 <uartwrite+0x46>
      i += 1;
    } else {
      sleep();
    8000598c:	a89fb0ef          	jal	80001414 <sleep>
  while (i < n) {
    80005990:	0324d263          	bge	s1,s2,800059b4 <uartwrite+0x66>
    sleep_prepare(&tx_chan);
    80005994:	8552                	mv	a0,s4
    80005996:	a43fb0ef          	jal	800013d8 <sleep_prepare>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    8000599a:	0009c783          	lbu	a5,0(s3)
    8000599e:	0207f793          	andi	a5,a5,32
    800059a2:	d7ed                	beqz	a5,8000598c <uartwrite+0x3e>
      WriteReg(THR, buf[i]);
    800059a4:	009a87b3          	add	a5,s5,s1
    800059a8:	0007c783          	lbu	a5,0(a5)
    800059ac:	00fb0023          	sb	a5,0(s6) # 10000000 <_entry-0x70000000>
      i += 1;
    800059b0:	2485                	addiw	s1,s1,1
    800059b2:	bff9                	j	80005990 <uartwrite+0x42>
    800059b4:	74a2                	ld	s1,40(sp)
    800059b6:	69e2                	ld	s3,24(sp)
    800059b8:	6a42                	ld	s4,16(sp)
    800059ba:	6b02                	ld	s6,0(sp)
    }
  }

  releasesleep(&tx_lock);
    800059bc:	0001e517          	auipc	a0,0x1e
    800059c0:	c0450513          	addi	a0,a0,-1020 # 800235c0 <tx_lock>
    800059c4:	b01fd0ef          	jal	800034c4 <releasesleep>
}
    800059c8:	70e2                	ld	ra,56(sp)
    800059ca:	7442                	ld	s0,48(sp)
    800059cc:	7902                	ld	s2,32(sp)
    800059ce:	6aa2                	ld	s5,8(sp)
    800059d0:	6121                	addi	sp,sp,64
    800059d2:	8082                	ret

00000000800059d4 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    800059d4:	1101                	addi	sp,sp,-32
    800059d6:	ec06                	sd	ra,24(sp)
    800059d8:	e822                	sd	s0,16(sp)
    800059da:	e426                	sd	s1,8(sp)
    800059dc:	1000                	addi	s0,sp,32
    800059de:	84aa                	mv	s1,a0
  if (panicking == 0)
    800059e0:	00005797          	auipc	a5,0x5
    800059e4:	8e07a783          	lw	a5,-1824(a5) # 8000a2c0 <panicking>
    800059e8:	cf95                	beqz	a5,80005a24 <uartputc_sync+0x50>
    push_off();

  if (panicked) {
    800059ea:	00005797          	auipc	a5,0x5
    800059ee:	8d27a783          	lw	a5,-1838(a5) # 8000a2bc <panicked>
    800059f2:	ef85                	bnez	a5,80005a2a <uartputc_sync+0x56>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    800059f4:	10000737          	lui	a4,0x10000
    800059f8:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    800059fa:	00074783          	lbu	a5,0(a4)
    800059fe:	0207f793          	andi	a5,a5,32
    80005a02:	dfe5                	beqz	a5,800059fa <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    80005a04:	0ff4f513          	zext.b	a0,s1
    80005a08:	100007b7          	lui	a5,0x10000
    80005a0c:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    80005a10:	00005797          	auipc	a5,0x5
    80005a14:	8b07a783          	lw	a5,-1872(a5) # 8000a2c0 <panicking>
    80005a18:	cb91                	beqz	a5,80005a2c <uartputc_sync+0x58>
    pop_off();
}
    80005a1a:	60e2                	ld	ra,24(sp)
    80005a1c:	6442                	ld	s0,16(sp)
    80005a1e:	64a2                	ld	s1,8(sp)
    80005a20:	6105                	addi	sp,sp,32
    80005a22:	8082                	ret
    push_off();
    80005a24:	0ac000ef          	jal	80005ad0 <push_off>
    80005a28:	b7c9                	j	800059ea <uartputc_sync+0x16>
    for (;;)
    80005a2a:	a001                	j	80005a2a <uartputc_sync+0x56>
    pop_off();
    80005a2c:	11e000ef          	jal	80005b4a <pop_off>
}
    80005a30:	b7ed                	j	80005a1a <uartputc_sync+0x46>

0000000080005a32 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    80005a32:	1101                	addi	sp,sp,-32
    80005a34:	ec06                	sd	ra,24(sp)
    80005a36:	e822                	sd	s0,16(sp)
    80005a38:	e426                	sd	s1,8(sp)
    80005a3a:	e04a                	sd	s2,0(sp)
    80005a3c:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80005a3e:	100007b7          	lui	a5,0x10000
    80005a42:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  if (ReadReg(LSR) & LSR_TX_IDLE) {
    80005a46:	100007b7          	lui	a5,0x10000
    80005a4a:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80005a4e:	0207f793          	andi	a5,a5,32
    80005a52:	ef99                	bnez	a5,80005a70 <uartintr+0x3e>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80005a54:	100004b7          	lui	s1,0x10000
    80005a58:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80005a5a:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80005a5e:	0004c783          	lbu	a5,0(s1)
    80005a62:	8b85                	andi	a5,a5,1
    80005a64:	cf89                	beqz	a5,80005a7e <uartintr+0x4c>
    return ReadReg(RHR);
    80005a66:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80005a6a:	8b7ff0ef          	jal	80005320 <consoleintr>
  while (1) {
    80005a6e:	bfc5                	j	80005a5e <uartintr+0x2c>
    wakeup(&tx_chan);
    80005a70:	00005517          	auipc	a0,0x5
    80005a74:	85450513          	addi	a0,a0,-1964 # 8000a2c4 <tx_chan>
    80005a78:	9cdfb0ef          	jal	80001444 <wakeup>
    80005a7c:	bfe1                	j	80005a54 <uartintr+0x22>
  }
}
    80005a7e:	60e2                	ld	ra,24(sp)
    80005a80:	6442                	ld	s0,16(sp)
    80005a82:	64a2                	ld	s1,8(sp)
    80005a84:	6902                	ld	s2,0(sp)
    80005a86:	6105                	addi	sp,sp,32
    80005a88:	8082                	ret

0000000080005a8a <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80005a8a:	1141                	addi	sp,sp,-16
    80005a8c:	e406                	sd	ra,8(sp)
    80005a8e:	e022                	sd	s0,0(sp)
    80005a90:	0800                	addi	s0,sp,16
  lk->name = name;
    80005a92:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80005a94:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80005a98:	00053823          	sd	zero,16(a0)
}
    80005a9c:	60a2                	ld	ra,8(sp)
    80005a9e:	6402                	ld	s0,0(sp)
    80005aa0:	0141                	addi	sp,sp,16
    80005aa2:	8082                	ret

0000000080005aa4 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80005aa4:	411c                	lw	a5,0(a0)
    80005aa6:	e399                	bnez	a5,80005aac <holding+0x8>
    80005aa8:	4501                	li	a0,0
  return r;
}
    80005aaa:	8082                	ret
{
    80005aac:	1101                	addi	sp,sp,-32
    80005aae:	ec06                	sd	ra,24(sp)
    80005ab0:	e822                	sd	s0,16(sp)
    80005ab2:	e426                	sd	s1,8(sp)
    80005ab4:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80005ab6:	691c                	ld	a5,16(a0)
    80005ab8:	84be                	mv	s1,a5
    80005aba:	ae4fb0ef          	jal	80000d9e <mycpu>
    80005abe:	40a48533          	sub	a0,s1,a0
    80005ac2:	00153513          	seqz	a0,a0
}
    80005ac6:	60e2                	ld	ra,24(sp)
    80005ac8:	6442                	ld	s0,16(sp)
    80005aca:	64a2                	ld	s1,8(sp)
    80005acc:	6105                	addi	sp,sp,32
    80005ace:	8082                	ret

0000000080005ad0 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80005ad0:	1101                	addi	sp,sp,-32
    80005ad2:	ec06                	sd	ra,24(sp)
    80005ad4:	e822                	sd	s0,16(sp)
    80005ad6:	e426                	sd	s1,8(sp)
    80005ad8:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80005ada:	100177f3          	csrrci	a5,sstatus,2
    80005ade:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80005ae0:	abefb0ef          	jal	80000d9e <mycpu>
    80005ae4:	5d3c                	lw	a5,120(a0)
    80005ae6:	cb99                	beqz	a5,80005afc <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80005ae8:	ab6fb0ef          	jal	80000d9e <mycpu>
    80005aec:	5d3c                	lw	a5,120(a0)
    80005aee:	2785                	addiw	a5,a5,1
    80005af0:	dd3c                	sw	a5,120(a0)
}
    80005af2:	60e2                	ld	ra,24(sp)
    80005af4:	6442                	ld	s0,16(sp)
    80005af6:	64a2                	ld	s1,8(sp)
    80005af8:	6105                	addi	sp,sp,32
    80005afa:	8082                	ret
    mycpu()->intena = old;
    80005afc:	aa2fb0ef          	jal	80000d9e <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80005b00:	0014d793          	srli	a5,s1,0x1
    80005b04:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80005b06:	dd7c                	sw	a5,124(a0)
    80005b08:	b7c5                	j	80005ae8 <push_off+0x18>

0000000080005b0a <acquire>:
{
    80005b0a:	1101                	addi	sp,sp,-32
    80005b0c:	ec06                	sd	ra,24(sp)
    80005b0e:	e822                	sd	s0,16(sp)
    80005b10:	e426                	sd	s1,8(sp)
    80005b12:	1000                	addi	s0,sp,32
    80005b14:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80005b16:	fbbff0ef          	jal	80005ad0 <push_off>
  if (holding(lk))
    80005b1a:	8526                	mv	a0,s1
    80005b1c:	f89ff0ef          	jal	80005aa4 <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80005b20:	4705                	li	a4,1
  if (holding(lk))
    80005b22:	ed11                	bnez	a0,80005b3e <acquire+0x34>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80005b24:	87ba                	mv	a5,a4
    80005b26:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80005b2a:	2781                	sext.w	a5,a5
    80005b2c:	ffe5                	bnez	a5,80005b24 <acquire+0x1a>
  lk->cpu = mycpu();
    80005b2e:	a70fb0ef          	jal	80000d9e <mycpu>
    80005b32:	e888                	sd	a0,16(s1)
}
    80005b34:	60e2                	ld	ra,24(sp)
    80005b36:	6442                	ld	s0,16(sp)
    80005b38:	64a2                	ld	s1,8(sp)
    80005b3a:	6105                	addi	sp,sp,32
    80005b3c:	8082                	ret
    panic("acquire");
    80005b3e:	00002517          	auipc	a0,0x2
    80005b42:	bc250513          	addi	a0,a0,-1086 # 80007700 <etext+0x700>
    80005b46:	d53ff0ef          	jal	80005898 <panic>

0000000080005b4a <pop_off>:

void
pop_off(void)
{
    80005b4a:	1141                	addi	sp,sp,-16
    80005b4c:	e406                	sd	ra,8(sp)
    80005b4e:	e022                	sd	s0,0(sp)
    80005b50:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80005b52:	a4cfb0ef          	jal	80000d9e <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80005b56:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80005b5a:	8b89                	andi	a5,a5,2
  if (intr_get())
    80005b5c:	ef99                	bnez	a5,80005b7a <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80005b5e:	5d3c                	lw	a5,120(a0)
    80005b60:	02f05363          	blez	a5,80005b86 <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80005b64:	37fd                	addiw	a5,a5,-1
    80005b66:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80005b68:	e789                	bnez	a5,80005b72 <pop_off+0x28>
    80005b6a:	5d7c                	lw	a5,124(a0)
    80005b6c:	c399                	beqz	a5,80005b72 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80005b6e:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80005b72:	60a2                	ld	ra,8(sp)
    80005b74:	6402                	ld	s0,0(sp)
    80005b76:	0141                	addi	sp,sp,16
    80005b78:	8082                	ret
    panic("pop_off - interruptible");
    80005b7a:	00002517          	auipc	a0,0x2
    80005b7e:	b8e50513          	addi	a0,a0,-1138 # 80007708 <etext+0x708>
    80005b82:	d17ff0ef          	jal	80005898 <panic>
    panic("pop_off");
    80005b86:	00002517          	auipc	a0,0x2
    80005b8a:	b9a50513          	addi	a0,a0,-1126 # 80007720 <etext+0x720>
    80005b8e:	d0bff0ef          	jal	80005898 <panic>

0000000080005b92 <release>:
{
    80005b92:	1101                	addi	sp,sp,-32
    80005b94:	ec06                	sd	ra,24(sp)
    80005b96:	e822                	sd	s0,16(sp)
    80005b98:	e426                	sd	s1,8(sp)
    80005b9a:	1000                	addi	s0,sp,32
    80005b9c:	84aa                	mv	s1,a0
  if (!holding(lk))
    80005b9e:	f07ff0ef          	jal	80005aa4 <holding>
    80005ba2:	cd11                	beqz	a0,80005bbe <release+0x2c>
  lk->cpu = 0;
    80005ba4:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80005ba8:	0310000f          	fence	rw,w
    80005bac:	0004a023          	sw	zero,0(s1)
  pop_off();
    80005bb0:	f9bff0ef          	jal	80005b4a <pop_off>
}
    80005bb4:	60e2                	ld	ra,24(sp)
    80005bb6:	6442                	ld	s0,16(sp)
    80005bb8:	64a2                	ld	s1,8(sp)
    80005bba:	6105                	addi	sp,sp,32
    80005bbc:	8082                	ret
    panic("release");
    80005bbe:	00002517          	auipc	a0,0x2
    80005bc2:	b6a50513          	addi	a0,a0,-1174 # 80007728 <etext+0x728>
    80005bc6:	cd3ff0ef          	jal	80005898 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	0000100f          	fence.i
    800060a0:	12000073          	sfence.vma
    800060a4:	18051073          	csrw	satp,a0
    800060a8:	12000073          	sfence.vma
    800060ac:	02000537          	lui	a0,0x2000
    800060b0:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060b2:	0536                	slli	a0,a0,0xd
    800060b4:	02853083          	ld	ra,40(a0)
    800060b8:	03053103          	ld	sp,48(a0)
    800060bc:	03853183          	ld	gp,56(a0)
    800060c0:	04053203          	ld	tp,64(a0)
    800060c4:	04853283          	ld	t0,72(a0)
    800060c8:	05053303          	ld	t1,80(a0)
    800060cc:	05853383          	ld	t2,88(a0)
    800060d0:	7120                	ld	s0,96(a0)
    800060d2:	7524                	ld	s1,104(a0)
    800060d4:	7d2c                	ld	a1,120(a0)
    800060d6:	6150                	ld	a2,128(a0)
    800060d8:	6554                	ld	a3,136(a0)
    800060da:	6958                	ld	a4,144(a0)
    800060dc:	6d5c                	ld	a5,152(a0)
    800060de:	0a053803          	ld	a6,160(a0)
    800060e2:	0a853883          	ld	a7,168(a0)
    800060e6:	0b053903          	ld	s2,176(a0)
    800060ea:	0b853983          	ld	s3,184(a0)
    800060ee:	0c053a03          	ld	s4,192(a0)
    800060f2:	0c853a83          	ld	s5,200(a0)
    800060f6:	0d053b03          	ld	s6,208(a0)
    800060fa:	0d853b83          	ld	s7,216(a0)
    800060fe:	0e053c03          	ld	s8,224(a0)
    80006102:	0e853c83          	ld	s9,232(a0)
    80006106:	0f053d03          	ld	s10,240(a0)
    8000610a:	0f853d83          	ld	s11,248(a0)
    8000610e:	10053e03          	ld	t3,256(a0)
    80006112:	10853e83          	ld	t4,264(a0)
    80006116:	11053f03          	ld	t5,272(a0)
    8000611a:	11853f83          	ld	t6,280(a0)
    8000611e:	7928                	ld	a0,112(a0)
    80006120:	10200073          	sret
	...
