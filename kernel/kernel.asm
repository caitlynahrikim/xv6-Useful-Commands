
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00019117          	auipc	sp,0x19
    80000004:	dc010113          	addi	sp,sp,-576 # 80018dc0 <stack0>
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
    80000016:	0a0050ef          	jal	800050b6 <start>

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
    80000028:	00021797          	auipc	a5,0x21
    8000002c:	e8878793          	addi	a5,a5,-376 # 80020eb0 <end>
    80000030:	00f53733          	sltu	a4,a0,a5
    80000034:	47c5                	li	a5,17
    80000036:	07ee                	slli	a5,a5,0x1b
    80000038:	17fd                	addi	a5,a5,-1
    8000003a:	00a7b7b3          	sltu	a5,a5,a0
    8000003e:	8fd9                	or	a5,a5,a4
    80000040:	03451713          	slli	a4,a0,0x34
    80000044:	8fd9                	or	a5,a5,a4
    80000046:	eb9d                	bnez	a5,8000007c <kfree+0x60>
    80000048:	84aa                	mv	s1,a0
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    8000004a:	6605                	lui	a2,0x1
    8000004c:	4585                	li	a1,1
    8000004e:	110000ef          	jal	8000015e <memset>

  r = (struct run *)pa;

  acquire(&kmem.lock);
    80000052:	00008917          	auipc	s2,0x8
    80000056:	93e90913          	addi	s2,s2,-1730 # 80007990 <kmem>
    8000005a:	854a                	mv	a0,s2
    8000005c:	2b9050ef          	jal	80005b14 <acquire>
  r->next = kmem.freelist;
    80000060:	01893783          	ld	a5,24(s2)
    80000064:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000066:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    8000006a:	854a                	mv	a0,s2
    8000006c:	32d050ef          	jal	80005b98 <release>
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
    80000084:	023050ef          	jal	800058a6 <panic>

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
    800000e0:	00008517          	auipc	a0,0x8
    800000e4:	8b050513          	addi	a0,a0,-1872 # 80007990 <kmem>
    800000e8:	1ad050ef          	jal	80005a94 <initlock>
  freerange(end, (void *)PHYSTOP);
    800000ec:	45c5                	li	a1,17
    800000ee:	05ee                	slli	a1,a1,0x1b
    800000f0:	00021517          	auipc	a0,0x21
    800000f4:	dc050513          	addi	a0,a0,-576 # 80020eb0 <end>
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
    8000010e:	00008517          	auipc	a0,0x8
    80000112:	88250513          	addi	a0,a0,-1918 # 80007990 <kmem>
    80000116:	1ff050ef          	jal	80005b14 <acquire>
  r = kmem.freelist;
    8000011a:	00008497          	auipc	s1,0x8
    8000011e:	88e4b483          	ld	s1,-1906(s1) # 800079a8 <kmem+0x18>
  if (r)
    80000122:	c49d                	beqz	s1,80000150 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000124:	609c                	ld	a5,0(s1)
    80000126:	00008717          	auipc	a4,0x8
    8000012a:	88f73123          	sd	a5,-1918(a4) # 800079a8 <kmem+0x18>
  release(&kmem.lock);
    8000012e:	00008517          	auipc	a0,0x8
    80000132:	86250513          	addi	a0,a0,-1950 # 80007990 <kmem>
    80000136:	263050ef          	jal	80005b98 <release>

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
    80000150:	00008517          	auipc	a0,0x8
    80000154:	84050513          	addi	a0,a0,-1984 # 80007990 <kmem>
    80000158:	241050ef          	jal	80005b98 <release>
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
    8000018c:	ce19                	beqz	a2,800001aa <memcmp+0x26>
    8000018e:	1602                	slli	a2,a2,0x20
    80000190:	9201                	srli	a2,a2,0x20
    80000192:	00c506b3          	add	a3,a0,a2
    if (*s1 != *s2)
    80000196:	00054783          	lbu	a5,0(a0)
    8000019a:	0005c703          	lbu	a4,0(a1)
    8000019e:	00e79b63          	bne	a5,a4,800001b4 <memcmp+0x30>
      return *s1 - *s2;
    s1++, s2++;
    800001a2:	0505                	addi	a0,a0,1
    800001a4:	0585                	addi	a1,a1,1
  while (n-- > 0) {
    800001a6:	fed518e3          	bne	a0,a3,80000196 <memcmp+0x12>
  }

  return 0;
    800001aa:	4501                	li	a0,0
}
    800001ac:	60a2                	ld	ra,8(sp)
    800001ae:	6402                	ld	s0,0(sp)
    800001b0:	0141                	addi	sp,sp,16
    800001b2:	8082                	ret
      return *s1 - *s2;
    800001b4:	40e7853b          	subw	a0,a5,a4
    800001b8:	bfd5                	j	800001ac <memcmp+0x28>

00000000800001ba <memmove>:

void *
memmove(void *dst, const void *src, uint n)
{
    800001ba:	1141                	addi	sp,sp,-16
    800001bc:	e406                	sd	ra,8(sp)
    800001be:	e022                	sd	s0,0(sp)
    800001c0:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if (n == 0)
    800001c2:	c61d                	beqz	a2,800001f0 <memmove+0x36>
    return dst;

  s = src;
  d = dst;
  if (s < d && s + n > d) {
    800001c4:	00a5f963          	bgeu	a1,a0,800001d6 <memmove+0x1c>
    800001c8:	02061693          	slli	a3,a2,0x20
    800001cc:	9281                	srli	a3,a3,0x20
    800001ce:	00d58733          	add	a4,a1,a3
    800001d2:	02e56363          	bltu	a0,a4,800001f8 <memmove+0x3e>
    s += n;
    d += n;
    while (n-- > 0)
      *--d = *--s;
  } else
    while (n-- > 0)
    800001d6:	1602                	slli	a2,a2,0x20
    800001d8:	9201                	srli	a2,a2,0x20
    800001da:	00c587b3          	add	a5,a1,a2
{
    800001de:	872a                	mv	a4,a0
      *d++ = *s++;
    800001e0:	0585                	addi	a1,a1,1
    800001e2:	0705                	addi	a4,a4,1
    800001e4:	fff5c683          	lbu	a3,-1(a1)
    800001e8:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
    800001ec:	fef59ae3          	bne	a1,a5,800001e0 <memmove+0x26>

  return dst;
}
    800001f0:	60a2                	ld	ra,8(sp)
    800001f2:	6402                	ld	s0,0(sp)
    800001f4:	0141                	addi	sp,sp,16
    800001f6:	8082                	ret
    d += n;
    800001f8:	96aa                	add	a3,a3,a0
    while (n-- > 0)
    800001fa:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    800001fe:	1782                	slli	a5,a5,0x20
    80000200:	9381                	srli	a5,a5,0x20
    80000202:	fff7c793          	not	a5,a5
    80000206:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000208:	177d                	addi	a4,a4,-1
    8000020a:	16fd                	addi	a3,a3,-1
    8000020c:	00074603          	lbu	a2,0(a4)
    80000210:	00c68023          	sb	a2,0(a3)
    while (n-- > 0)
    80000214:	fee79ae3          	bne	a5,a4,80000208 <memmove+0x4e>
    80000218:	bfe1                	j	800001f0 <memmove+0x36>

000000008000021a <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void *
memcpy(void *dst, const void *src, uint n)
{
    8000021a:	1141                	addi	sp,sp,-16
    8000021c:	e406                	sd	ra,8(sp)
    8000021e:	e022                	sd	s0,0(sp)
    80000220:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000222:	f99ff0ef          	jal	800001ba <memmove>
}
    80000226:	60a2                	ld	ra,8(sp)
    80000228:	6402                	ld	s0,0(sp)
    8000022a:	0141                	addi	sp,sp,16
    8000022c:	8082                	ret

000000008000022e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    8000022e:	1141                	addi	sp,sp,-16
    80000230:	e406                	sd	ra,8(sp)
    80000232:	e022                	sd	s0,0(sp)
    80000234:	0800                	addi	s0,sp,16
  while (n > 0 && *p && *p == *q)
    80000236:	ce01                	beqz	a2,8000024e <strncmp+0x20>
    80000238:	00054783          	lbu	a5,0(a0)
    8000023c:	cb99                	beqz	a5,80000252 <strncmp+0x24>
    8000023e:	0005c703          	lbu	a4,0(a1)
    80000242:	00f71863          	bne	a4,a5,80000252 <strncmp+0x24>
    n--, p++, q++;
    80000246:	367d                	addiw	a2,a2,-1
    80000248:	0505                	addi	a0,a0,1
    8000024a:	0585                	addi	a1,a1,1
  while (n > 0 && *p && *p == *q)
    8000024c:	f675                	bnez	a2,80000238 <strncmp+0xa>
  if (n == 0)
    return 0;
    8000024e:	4501                	li	a0,0
    80000250:	a031                	j	8000025c <strncmp+0x2e>
  return (uchar)*p - (uchar)*q;
    80000252:	00054503          	lbu	a0,0(a0)
    80000256:	0005c783          	lbu	a5,0(a1)
    8000025a:	9d1d                	subw	a0,a0,a5
}
    8000025c:	60a2                	ld	ra,8(sp)
    8000025e:	6402                	ld	s0,0(sp)
    80000260:	0141                	addi	sp,sp,16
    80000262:	8082                	ret

0000000080000264 <strncpy>:

char *
strncpy(char *s, const char *t, int n)
{
    80000264:	1141                	addi	sp,sp,-16
    80000266:	e406                	sd	ra,8(sp)
    80000268:	e022                	sd	s0,0(sp)
    8000026a:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while (n-- > 0 && (*s++ = *t++) != 0)
    8000026c:	87aa                	mv	a5,a0
    8000026e:	a011                	j	80000272 <strncpy+0xe>
    80000270:	8636                	mv	a2,a3
    80000272:	02c05763          	blez	a2,800002a0 <strncpy+0x3c>
    80000276:	fff6069b          	addiw	a3,a2,-1
    8000027a:	0785                	addi	a5,a5,1
    8000027c:	0005c703          	lbu	a4,0(a1)
    80000280:	fee78fa3          	sb	a4,-1(a5)
    80000284:	0585                	addi	a1,a1,1
    80000286:	f76d                	bnez	a4,80000270 <strncpy+0xc>
    ;
  while (n-- > 0)
    80000288:	873e                	mv	a4,a5
    8000028a:	00d05b63          	blez	a3,800002a0 <strncpy+0x3c>
    8000028e:	9fb1                	addw	a5,a5,a2
    80000290:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000292:	0705                	addi	a4,a4,1
    80000294:	fe070fa3          	sb	zero,-1(a4)
  while (n-- > 0)
    80000298:	40e786bb          	subw	a3,a5,a4
    8000029c:	fed04be3          	bgtz	a3,80000292 <strncpy+0x2e>
  return os;
}
    800002a0:	60a2                	ld	ra,8(sp)
    800002a2:	6402                	ld	s0,0(sp)
    800002a4:	0141                	addi	sp,sp,16
    800002a6:	8082                	ret

00000000800002a8 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char *
safestrcpy(char *s, const char *t, int n)
{
    800002a8:	1141                	addi	sp,sp,-16
    800002aa:	e406                	sd	ra,8(sp)
    800002ac:	e022                	sd	s0,0(sp)
    800002ae:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if (n <= 0)
    800002b0:	02c05363          	blez	a2,800002d6 <safestrcpy+0x2e>
    800002b4:	fff6069b          	addiw	a3,a2,-1
    800002b8:	1682                	slli	a3,a3,0x20
    800002ba:	9281                	srli	a3,a3,0x20
    800002bc:	96ae                	add	a3,a3,a1
    800002be:	87aa                	mv	a5,a0
    return os;
  while (--n > 0 && (*s++ = *t++) != 0)
    800002c0:	00d58963          	beq	a1,a3,800002d2 <safestrcpy+0x2a>
    800002c4:	0585                	addi	a1,a1,1
    800002c6:	0785                	addi	a5,a5,1
    800002c8:	fff5c703          	lbu	a4,-1(a1)
    800002cc:	fee78fa3          	sb	a4,-1(a5)
    800002d0:	fb65                	bnez	a4,800002c0 <safestrcpy+0x18>
    ;
  *s = 0;
    800002d2:	00078023          	sb	zero,0(a5)
  return os;
}
    800002d6:	60a2                	ld	ra,8(sp)
    800002d8:	6402                	ld	s0,0(sp)
    800002da:	0141                	addi	sp,sp,16
    800002dc:	8082                	ret

00000000800002de <strlen>:

int
strlen(const char *s)
{
    800002de:	1141                	addi	sp,sp,-16
    800002e0:	e406                	sd	ra,8(sp)
    800002e2:	e022                	sd	s0,0(sp)
    800002e4:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
    800002e6:	00054783          	lbu	a5,0(a0)
    800002ea:	cf91                	beqz	a5,80000306 <strlen+0x28>
    800002ec:	00150793          	addi	a5,a0,1
    800002f0:	86be                	mv	a3,a5
    800002f2:	0785                	addi	a5,a5,1
    800002f4:	fff7c703          	lbu	a4,-1(a5)
    800002f8:	ff65                	bnez	a4,800002f0 <strlen+0x12>
    800002fa:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    800002fe:	60a2                	ld	ra,8(sp)
    80000300:	6402                	ld	s0,0(sp)
    80000302:	0141                	addi	sp,sp,16
    80000304:	8082                	ret
  for (n = 0; s[n]; n++)
    80000306:	4501                	li	a0,0
    80000308:	bfdd                	j	800002fe <strlen+0x20>

000000008000030a <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    8000030a:	1141                	addi	sp,sp,-16
    8000030c:	e406                	sd	ra,8(sp)
    8000030e:	e022                	sd	s0,0(sp)
    80000310:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    80000312:	247000ef          	jal	80000d58 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();         // first user process

    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
  } else {
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000316:	00007717          	auipc	a4,0x7
    8000031a:	64a70713          	addi	a4,a4,1610 # 80007960 <started>
  if (cpuid() == 0) {
    8000031e:	c51d                	beqz	a0,8000034c <main+0x42>
    while (__atomic_load_n(&started, __ATOMIC_ACQUIRE) == 0)
    80000320:	431c                	lw	a5,0(a4)
    80000322:	0230000f          	fence	r,rw
    80000326:	2781                	sext.w	a5,a5
    80000328:	dfe5                	beqz	a5,80000320 <main+0x16>
      ;

    printk("hart %d starting\n", cpuid());
    8000032a:	22f000ef          	jal	80000d58 <cpuid>
    8000032e:	85aa                	mv	a1,a0
    80000330:	00007517          	auipc	a0,0x7
    80000334:	d0850513          	addi	a0,a0,-760 # 80007038 <etext+0x38>
    80000338:	236050ef          	jal	8000556e <printk>
    kvminithart();  // turn on paging
    8000033c:	082000ef          	jal	800003be <kvminithart>
    trapinithart(); // install kernel trap vector
    80000340:	5a4010ef          	jal	800018e4 <trapinithart>
    plicinithart(); // ask PLIC for device interrupts
    80000344:	7b4040ef          	jal	80004af8 <plicinithart>
  }

  scheduler();
    80000348:	6b7000ef          	jal	800011fe <scheduler>
    consoleinit();
    8000034c:	14a050ef          	jal	80005496 <consoleinit>
    printkinit();
    80000350:	592050ef          	jal	800058e2 <printkinit>
    printk("\n");
    80000354:	00007517          	auipc	a0,0x7
    80000358:	cc450513          	addi	a0,a0,-828 # 80007018 <etext+0x18>
    8000035c:	212050ef          	jal	8000556e <printk>
    printk("xv6 kernel is booting\n");
    80000360:	00007517          	auipc	a0,0x7
    80000364:	cc050513          	addi	a0,a0,-832 # 80007020 <etext+0x20>
    80000368:	206050ef          	jal	8000556e <printk>
    printk("\n");
    8000036c:	00007517          	auipc	a0,0x7
    80000370:	cac50513          	addi	a0,a0,-852 # 80007018 <etext+0x18>
    80000374:	1fa050ef          	jal	8000556e <printk>
    kinit();            // physical page allocator
    80000378:	d59ff0ef          	jal	800000d0 <kinit>
    kvminit();          // create kernel page table
    8000037c:	2c2000ef          	jal	8000063e <kvminit>
    kvminithart();      // turn on paging
    80000380:	03e000ef          	jal	800003be <kvminithart>
    procinit();         // process table
    80000384:	11d000ef          	jal	80000ca0 <procinit>
    trapinit();         // trap vectors
    80000388:	538010ef          	jal	800018c0 <trapinit>
    trapinithart();     // install kernel trap vector
    8000038c:	558010ef          	jal	800018e4 <trapinithart>
    plicinit();         // set up interrupt controller
    80000390:	74e040ef          	jal	80004ade <plicinit>
    plicinithart();     // ask PLIC for device interrupts
    80000394:	764040ef          	jal	80004af8 <plicinithart>
    binit();            // buffer cache
    80000398:	4c5010ef          	jal	8000205c <binit>
    iinit();            // inode table
    8000039c:	21e020ef          	jal	800025ba <iinit>
    fileinit();         // file table
    800003a0:	242030ef          	jal	800035e2 <fileinit>
    virtio_disk_init(); // emulated hard disk
    800003a4:	045040ef          	jal	80004be8 <virtio_disk_init>
    userinit();         // first user process
    800003a8:	4b5000ef          	jal	8000105c <userinit>
    __atomic_store_n(&started, 1, __ATOMIC_RELEASE);
    800003ac:	00007797          	auipc	a5,0x7
    800003b0:	5b478793          	addi	a5,a5,1460 # 80007960 <started>
    800003b4:	4705                	li	a4,1
    800003b6:	0310000f          	fence	rw,w
    800003ba:	c398                	sw	a4,0(a5)
    800003bc:	b771                	j	80000348 <main+0x3e>

00000000800003be <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    800003be:	1141                	addi	sp,sp,-16
    800003c0:	e406                	sd	ra,8(sp)
    800003c2:	e022                	sd	s0,0(sp)
    800003c4:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800003c6:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    800003ca:	00007797          	auipc	a5,0x7
    800003ce:	59e7b783          	ld	a5,1438(a5) # 80007968 <kernel_pagetable>
    800003d2:	83b1                	srli	a5,a5,0xc
    800003d4:	577d                	li	a4,-1
    800003d6:	177e                	slli	a4,a4,0x3f
    800003d8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r"(x));
    800003da:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero" ::: "memory");
    800003de:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    800003e2:	60a2                	ld	ra,8(sp)
    800003e4:	6402                	ld	s0,0(sp)
    800003e6:	0141                	addi	sp,sp,16
    800003e8:	8082                	ret

00000000800003ea <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    800003ea:	7139                	addi	sp,sp,-64
    800003ec:	fc06                	sd	ra,56(sp)
    800003ee:	f822                	sd	s0,48(sp)
    800003f0:	f426                	sd	s1,40(sp)
    800003f2:	f04a                	sd	s2,32(sp)
    800003f4:	ec4e                	sd	s3,24(sp)
    800003f6:	e852                	sd	s4,16(sp)
    800003f8:	e456                	sd	s5,8(sp)
    800003fa:	e05a                	sd	s6,0(sp)
    800003fc:	0080                	addi	s0,sp,64
    800003fe:	84aa                	mv	s1,a0
    80000400:	89ae                	mv	s3,a1
    80000402:	8b32                	mv	s6,a2
  if (va >= MAXVA)
    80000404:	57fd                	li	a5,-1
    80000406:	83e9                	srli	a5,a5,0x1a
    80000408:	4a79                	li	s4,30
    panic("walk");

  for (int level = 2; level > 0; level--) {
    8000040a:	4ab1                	li	s5,12
  if (va >= MAXVA)
    8000040c:	06b7e363          	bltu	a5,a1,80000472 <walk+0x88>
    pte_t *pte = &pagetable[PX(level, va)];
    80000410:	0149d933          	srl	s2,s3,s4
    80000414:	1ff97913          	andi	s2,s2,511
    80000418:	090e                	slli	s2,s2,0x3
    8000041a:	9926                	add	s2,s2,s1
    if (*pte & PTE_V) {
    8000041c:	00093483          	ld	s1,0(s2)
    80000420:	0014f793          	andi	a5,s1,1
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000424:	80a9                	srli	s1,s1,0xa
    80000426:	04b2                	slli	s1,s1,0xc
    if (*pte & PTE_V) {
    80000428:	e395                	bnez	a5,8000044c <walk+0x62>
    } else {
      if (!alloc || (pagetable = (pde_t *)kalloc()) == 0)
    8000042a:	040b0a63          	beqz	s6,8000047e <walk+0x94>
    8000042e:	cd7ff0ef          	jal	80000104 <kalloc>
    80000432:	84aa                	mv	s1,a0
    80000434:	c50d                	beqz	a0,8000045e <walk+0x74>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000436:	6605                	lui	a2,0x1
    80000438:	4581                	li	a1,0
    8000043a:	d25ff0ef          	jal	8000015e <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    8000043e:	00c4d793          	srli	a5,s1,0xc
    80000442:	07aa                	slli	a5,a5,0xa
    80000444:	0017e793          	ori	a5,a5,1
    80000448:	00f93023          	sd	a5,0(s2)
  for (int level = 2; level > 0; level--) {
    8000044c:	3a5d                	addiw	s4,s4,-9
    8000044e:	fd5a11e3          	bne	s4,s5,80000410 <walk+0x26>
    }
  }
  return &pagetable[PX(0, va)];
    80000452:	00c9d513          	srli	a0,s3,0xc
    80000456:	1ff57513          	andi	a0,a0,511
    8000045a:	050e                	slli	a0,a0,0x3
    8000045c:	9526                	add	a0,a0,s1
}
    8000045e:	70e2                	ld	ra,56(sp)
    80000460:	7442                	ld	s0,48(sp)
    80000462:	74a2                	ld	s1,40(sp)
    80000464:	7902                	ld	s2,32(sp)
    80000466:	69e2                	ld	s3,24(sp)
    80000468:	6a42                	ld	s4,16(sp)
    8000046a:	6aa2                	ld	s5,8(sp)
    8000046c:	6b02                	ld	s6,0(sp)
    8000046e:	6121                	addi	sp,sp,64
    80000470:	8082                	ret
    panic("walk");
    80000472:	00007517          	auipc	a0,0x7
    80000476:	bde50513          	addi	a0,a0,-1058 # 80007050 <etext+0x50>
    8000047a:	42c050ef          	jal	800058a6 <panic>
        return 0;
    8000047e:	4501                	li	a0,0
    80000480:	bff9                	j	8000045e <walk+0x74>

0000000080000482 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if (va >= MAXVA)
    80000482:	57fd                	li	a5,-1
    80000484:	83e9                	srli	a5,a5,0x1a
    80000486:	00b7f463          	bgeu	a5,a1,8000048e <walkaddr+0xc>
    return 0;
    8000048a:	4501                	li	a0,0
    return 0;
  if ((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    8000048c:	8082                	ret
{
    8000048e:	1141                	addi	sp,sp,-16
    80000490:	e406                	sd	ra,8(sp)
    80000492:	e022                	sd	s0,0(sp)
    80000494:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000496:	4601                	li	a2,0
    80000498:	f53ff0ef          	jal	800003ea <walk>
  if (pte == 0)
    8000049c:	c519                	beqz	a0,800004aa <walkaddr+0x28>
  if ((*pte & PTE_V) == 0)
    8000049e:	6108                	ld	a0,0(a0)
  if ((*pte & PTE_U) == 0)
    800004a0:	01157713          	andi	a4,a0,17
    800004a4:	47c5                	li	a5,17
    800004a6:	00f70763          	beq	a4,a5,800004b4 <walkaddr+0x32>
    return 0;
    800004aa:	4501                	li	a0,0
}
    800004ac:	60a2                	ld	ra,8(sp)
    800004ae:	6402                	ld	s0,0(sp)
    800004b0:	0141                	addi	sp,sp,16
    800004b2:	8082                	ret
  pa = PTE2PA(*pte);
    800004b4:	8129                	srli	a0,a0,0xa
    800004b6:	0532                	slli	a0,a0,0xc
  return pa;
    800004b8:	bfd5                	j	800004ac <walkaddr+0x2a>

00000000800004ba <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    800004ba:	715d                	addi	sp,sp,-80
    800004bc:	e486                	sd	ra,72(sp)
    800004be:	e0a2                	sd	s0,64(sp)
    800004c0:	fc26                	sd	s1,56(sp)
    800004c2:	f84a                	sd	s2,48(sp)
    800004c4:	f44e                	sd	s3,40(sp)
    800004c6:	f052                	sd	s4,32(sp)
    800004c8:	ec56                	sd	s5,24(sp)
    800004ca:	e85a                	sd	s6,16(sp)
    800004cc:	e45e                	sd	s7,8(sp)
    800004ce:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    800004d0:	03459793          	slli	a5,a1,0x34
    800004d4:	e7b1                	bnez	a5,80000520 <mappages+0x66>
    800004d6:	8a2a                	mv	s4,a0
    800004d8:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if ((size % PGSIZE) != 0)
    800004da:	03461793          	slli	a5,a2,0x34
    800004de:	e7b9                	bnez	a5,8000052c <mappages+0x72>
    panic("mappages: size not aligned");

  if (size == 0)
    800004e0:	ce21                	beqz	a2,80000538 <mappages+0x7e>
    panic("mappages: size");

  a = va;
  last = va + size - PGSIZE;
    800004e2:	77fd                	lui	a5,0xfffff
    800004e4:	963e                	add	a2,a2,a5
    800004e6:	00b60933          	add	s2,a2,a1
  a = va;
    800004ea:	84ae                	mv	s1,a1
  for (;;) {
    if ((pte = walk(pagetable, a, 1)) == 0)
    800004ec:	4b05                	li	s6,1
    800004ee:	40b689b3          	sub	s3,a3,a1
    if (*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if (a == last)
      break;
    a += PGSIZE;
    800004f2:	6b85                	lui	s7,0x1
    if ((pte = walk(pagetable, a, 1)) == 0)
    800004f4:	865a                	mv	a2,s6
    800004f6:	85a6                	mv	a1,s1
    800004f8:	8552                	mv	a0,s4
    800004fa:	ef1ff0ef          	jal	800003ea <walk>
    800004fe:	c929                	beqz	a0,80000550 <mappages+0x96>
    if (*pte & PTE_V)
    80000500:	611c                	ld	a5,0(a0)
    80000502:	8b85                	andi	a5,a5,1
    80000504:	e3a1                	bnez	a5,80000544 <mappages+0x8a>
    *pte = PA2PTE(pa) | perm | PTE_V;
    80000506:	013487b3          	add	a5,s1,s3
    8000050a:	83b1                	srli	a5,a5,0xc
    8000050c:	07aa                	slli	a5,a5,0xa
    8000050e:	0157e7b3          	or	a5,a5,s5
    80000512:	0017e793          	ori	a5,a5,1
    80000516:	e11c                	sd	a5,0(a0)
    if (a == last)
    80000518:	05248863          	beq	s1,s2,80000568 <mappages+0xae>
    a += PGSIZE;
    8000051c:	94de                	add	s1,s1,s7
    if ((pte = walk(pagetable, a, 1)) == 0)
    8000051e:	bfd9                	j	800004f4 <mappages+0x3a>
    panic("mappages: va not aligned");
    80000520:	00007517          	auipc	a0,0x7
    80000524:	b3850513          	addi	a0,a0,-1224 # 80007058 <etext+0x58>
    80000528:	37e050ef          	jal	800058a6 <panic>
    panic("mappages: size not aligned");
    8000052c:	00007517          	auipc	a0,0x7
    80000530:	b4c50513          	addi	a0,a0,-1204 # 80007078 <etext+0x78>
    80000534:	372050ef          	jal	800058a6 <panic>
    panic("mappages: size");
    80000538:	00007517          	auipc	a0,0x7
    8000053c:	b6050513          	addi	a0,a0,-1184 # 80007098 <etext+0x98>
    80000540:	366050ef          	jal	800058a6 <panic>
      panic("mappages: remap");
    80000544:	00007517          	auipc	a0,0x7
    80000548:	b6450513          	addi	a0,a0,-1180 # 800070a8 <etext+0xa8>
    8000054c:	35a050ef          	jal	800058a6 <panic>
      return -1;
    80000550:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80000552:	60a6                	ld	ra,72(sp)
    80000554:	6406                	ld	s0,64(sp)
    80000556:	74e2                	ld	s1,56(sp)
    80000558:	7942                	ld	s2,48(sp)
    8000055a:	79a2                	ld	s3,40(sp)
    8000055c:	7a02                	ld	s4,32(sp)
    8000055e:	6ae2                	ld	s5,24(sp)
    80000560:	6b42                	ld	s6,16(sp)
    80000562:	6ba2                	ld	s7,8(sp)
    80000564:	6161                	addi	sp,sp,80
    80000566:	8082                	ret
  return 0;
    80000568:	4501                	li	a0,0
    8000056a:	b7e5                	j	80000552 <mappages+0x98>

000000008000056c <kvmmap>:
{
    8000056c:	1141                	addi	sp,sp,-16
    8000056e:	e406                	sd	ra,8(sp)
    80000570:	e022                	sd	s0,0(sp)
    80000572:	0800                	addi	s0,sp,16
    80000574:	87b6                	mv	a5,a3
  if (mappages(kpgtbl, va, sz, pa, perm) != 0)
    80000576:	86b2                	mv	a3,a2
    80000578:	863e                	mv	a2,a5
    8000057a:	f41ff0ef          	jal	800004ba <mappages>
    8000057e:	e509                	bnez	a0,80000588 <kvmmap+0x1c>
}
    80000580:	60a2                	ld	ra,8(sp)
    80000582:	6402                	ld	s0,0(sp)
    80000584:	0141                	addi	sp,sp,16
    80000586:	8082                	ret
    panic("kvmmap");
    80000588:	00007517          	auipc	a0,0x7
    8000058c:	b3050513          	addi	a0,a0,-1232 # 800070b8 <etext+0xb8>
    80000590:	316050ef          	jal	800058a6 <panic>

0000000080000594 <kvmmake>:
{
    80000594:	1101                	addi	sp,sp,-32
    80000596:	ec06                	sd	ra,24(sp)
    80000598:	e822                	sd	s0,16(sp)
    8000059a:	e426                	sd	s1,8(sp)
    8000059c:	e04a                	sd	s2,0(sp)
    8000059e:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t)kalloc();
    800005a0:	b65ff0ef          	jal	80000104 <kalloc>
    800005a4:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    800005a6:	6605                	lui	a2,0x1
    800005a8:	4581                	li	a1,0
    800005aa:	bb5ff0ef          	jal	8000015e <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    800005ae:	4719                	li	a4,6
    800005b0:	6685                	lui	a3,0x1
    800005b2:	10000637          	lui	a2,0x10000
    800005b6:	85b2                	mv	a1,a2
    800005b8:	8526                	mv	a0,s1
    800005ba:	fb3ff0ef          	jal	8000056c <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    800005be:	4719                	li	a4,6
    800005c0:	6685                	lui	a3,0x1
    800005c2:	10001637          	lui	a2,0x10001
    800005c6:	85b2                	mv	a1,a2
    800005c8:	8526                	mv	a0,s1
    800005ca:	fa3ff0ef          	jal	8000056c <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800005ce:	4719                	li	a4,6
    800005d0:	040006b7          	lui	a3,0x4000
    800005d4:	0c000637          	lui	a2,0xc000
    800005d8:	85b2                	mv	a1,a2
    800005da:	8526                	mv	a0,s1
    800005dc:	f91ff0ef          	jal	8000056c <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext - KERNBASE, PTE_R | PTE_X);
    800005e0:	00007917          	auipc	s2,0x7
    800005e4:	a2090913          	addi	s2,s2,-1504 # 80007000 <etext>
    800005e8:	4729                	li	a4,10
    800005ea:	800006b7          	lui	a3,0x80000
    800005ee:	96ca                	add	a3,a3,s2
    800005f0:	4605                	li	a2,1
    800005f2:	067e                	slli	a2,a2,0x1f
    800005f4:	85b2                	mv	a1,a2
    800005f6:	8526                	mv	a0,s1
    800005f8:	f75ff0ef          	jal	8000056c <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP - (uint64)etext,
    800005fc:	4719                	li	a4,6
    800005fe:	46c5                	li	a3,17
    80000600:	06ee                	slli	a3,a3,0x1b
    80000602:	412686b3          	sub	a3,a3,s2
    80000606:	864a                	mv	a2,s2
    80000608:	85ca                	mv	a1,s2
    8000060a:	8526                	mv	a0,s1
    8000060c:	f61ff0ef          	jal	8000056c <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    80000610:	4729                	li	a4,10
    80000612:	6685                	lui	a3,0x1
    80000614:	00006617          	auipc	a2,0x6
    80000618:	9ec60613          	addi	a2,a2,-1556 # 80006000 <_trampoline>
    8000061c:	040005b7          	lui	a1,0x4000
    80000620:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000622:	05b2                	slli	a1,a1,0xc
    80000624:	8526                	mv	a0,s1
    80000626:	f47ff0ef          	jal	8000056c <kvmmap>
  proc_mapstacks(kpgtbl);
    8000062a:	8526                	mv	a0,s1
    8000062c:	5e0000ef          	jal	80000c0c <proc_mapstacks>
}
    80000630:	8526                	mv	a0,s1
    80000632:	60e2                	ld	ra,24(sp)
    80000634:	6442                	ld	s0,16(sp)
    80000636:	64a2                	ld	s1,8(sp)
    80000638:	6902                	ld	s2,0(sp)
    8000063a:	6105                	addi	sp,sp,32
    8000063c:	8082                	ret

000000008000063e <kvminit>:
{
    8000063e:	1141                	addi	sp,sp,-16
    80000640:	e406                	sd	ra,8(sp)
    80000642:	e022                	sd	s0,0(sp)
    80000644:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    80000646:	f4fff0ef          	jal	80000594 <kvmmake>
    8000064a:	00007797          	auipc	a5,0x7
    8000064e:	30a7bf23          	sd	a0,798(a5) # 80007968 <kernel_pagetable>
}
    80000652:	60a2                	ld	ra,8(sp)
    80000654:	6402                	ld	s0,0(sp)
    80000656:	0141                	addi	sp,sp,16
    80000658:	8082                	ret

000000008000065a <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    8000065a:	1101                	addi	sp,sp,-32
    8000065c:	ec06                	sd	ra,24(sp)
    8000065e:	e822                	sd	s0,16(sp)
    80000660:	e426                	sd	s1,8(sp)
    80000662:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t)kalloc();
    80000664:	aa1ff0ef          	jal	80000104 <kalloc>
    80000668:	84aa                	mv	s1,a0
  if (pagetable == 0)
    8000066a:	c509                	beqz	a0,80000674 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000066c:	6605                	lui	a2,0x1
    8000066e:	4581                	li	a1,0
    80000670:	aefff0ef          	jal	8000015e <memset>
  return pagetable;
}
    80000674:	8526                	mv	a0,s1
    80000676:	60e2                	ld	ra,24(sp)
    80000678:	6442                	ld	s0,16(sp)
    8000067a:	64a2                	ld	s1,8(sp)
    8000067c:	6105                	addi	sp,sp,32
    8000067e:	8082                	ret

0000000080000680 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80000680:	7139                	addi	sp,sp,-64
    80000682:	fc06                	sd	ra,56(sp)
    80000684:	f822                	sd	s0,48(sp)
    80000686:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if ((va % PGSIZE) != 0)
    80000688:	03459793          	slli	a5,a1,0x34
    8000068c:	e38d                	bnez	a5,800006ae <uvmunmap+0x2e>
    8000068e:	f04a                	sd	s2,32(sp)
    80000690:	ec4e                	sd	s3,24(sp)
    80000692:	e852                	sd	s4,16(sp)
    80000694:	e456                	sd	s5,8(sp)
    80000696:	e05a                	sd	s6,0(sp)
    80000698:	8a2a                	mv	s4,a0
    8000069a:	892e                	mv	s2,a1
    8000069c:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    8000069e:	0632                	slli	a2,a2,0xc
    800006a0:	00b609b3          	add	s3,a2,a1
    800006a4:	6b05                	lui	s6,0x1
    800006a6:	0535f963          	bgeu	a1,s3,800006f8 <uvmunmap+0x78>
    800006aa:	f426                	sd	s1,40(sp)
    800006ac:	a015                	j	800006d0 <uvmunmap+0x50>
    800006ae:	f426                	sd	s1,40(sp)
    800006b0:	f04a                	sd	s2,32(sp)
    800006b2:	ec4e                	sd	s3,24(sp)
    800006b4:	e852                	sd	s4,16(sp)
    800006b6:	e456                	sd	s5,8(sp)
    800006b8:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800006ba:	00007517          	auipc	a0,0x7
    800006be:	a0650513          	addi	a0,a0,-1530 # 800070c0 <etext+0xc0>
    800006c2:	1e4050ef          	jal	800058a6 <panic>
      continue;
    if (do_free) {
      uint64 pa = PTE2PA(*pte);
      kfree((void *)pa);
    }
    *pte = 0;
    800006c6:	0004b023          	sd	zero,0(s1)
  for (a = va; a < va + npages * PGSIZE; a += PGSIZE) {
    800006ca:	995a                	add	s2,s2,s6
    800006cc:	03397563          	bgeu	s2,s3,800006f6 <uvmunmap+0x76>
    if ((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800006d0:	4601                	li	a2,0
    800006d2:	85ca                	mv	a1,s2
    800006d4:	8552                	mv	a0,s4
    800006d6:	d15ff0ef          	jal	800003ea <walk>
    800006da:	84aa                	mv	s1,a0
    800006dc:	d57d                	beqz	a0,800006ca <uvmunmap+0x4a>
    if ((*pte & PTE_V) == 0) // has physical page been allocated?
    800006de:	611c                	ld	a5,0(a0)
    800006e0:	0017f713          	andi	a4,a5,1
    800006e4:	d37d                	beqz	a4,800006ca <uvmunmap+0x4a>
    if (do_free) {
    800006e6:	fe0a80e3          	beqz	s5,800006c6 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800006ea:	83a9                	srli	a5,a5,0xa
      kfree((void *)pa);
    800006ec:	00c79513          	slli	a0,a5,0xc
    800006f0:	92dff0ef          	jal	8000001c <kfree>
    800006f4:	bfc9                	j	800006c6 <uvmunmap+0x46>
    800006f6:	74a2                	ld	s1,40(sp)
    800006f8:	7902                	ld	s2,32(sp)
    800006fa:	69e2                	ld	s3,24(sp)
    800006fc:	6a42                	ld	s4,16(sp)
    800006fe:	6aa2                	ld	s5,8(sp)
    80000700:	6b02                	ld	s6,0(sp)
  }
}
    80000702:	70e2                	ld	ra,56(sp)
    80000704:	7442                	ld	s0,48(sp)
    80000706:	6121                	addi	sp,sp,64
    80000708:	8082                	ret

000000008000070a <uvmdealloc>:
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
  if (newsz >= oldsz)
    8000070a:	04b67163          	bgeu	a2,a1,8000074c <uvmdealloc+0x42>
{
    8000070e:	1101                	addi	sp,sp,-32
    80000710:	ec06                	sd	ra,24(sp)
    80000712:	e822                	sd	s0,16(sp)
    80000714:	e426                	sd	s1,8(sp)
    80000716:	1000                	addi	s0,sp,32
    80000718:	84b2                	mv	s1,a2
    return oldsz;

  if (PGROUNDUP(newsz) < PGROUNDUP(oldsz)) {
    8000071a:	6785                	lui	a5,0x1
    8000071c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000071e:	00f60733          	add	a4,a2,a5
    80000722:	76fd                	lui	a3,0xfffff
    80000724:	8f75                	and	a4,a4,a3
    80000726:	97ae                	add	a5,a5,a1
    80000728:	8ff5                	and	a5,a5,a3
    8000072a:	00f76863          	bltu	a4,a5,8000073a <uvmdealloc+0x30>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
    8000072e:	8526                	mv	a0,s1
}
    80000730:	60e2                	ld	ra,24(sp)
    80000732:	6442                	ld	s0,16(sp)
    80000734:	64a2                	ld	s1,8(sp)
    80000736:	6105                	addi	sp,sp,32
    80000738:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    8000073a:	8f99                	sub	a5,a5,a4
    8000073c:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    8000073e:	4685                	li	a3,1
    80000740:	0007861b          	sext.w	a2,a5
    80000744:	85ba                	mv	a1,a4
    80000746:	f3bff0ef          	jal	80000680 <uvmunmap>
    8000074a:	b7d5                	j	8000072e <uvmdealloc+0x24>
    return oldsz;
    8000074c:	852e                	mv	a0,a1
}
    8000074e:	8082                	ret

0000000080000750 <uvmalloc>:
  if (newsz < oldsz)
    80000750:	08b66e63          	bltu	a2,a1,800007ec <uvmalloc+0x9c>
{
    80000754:	715d                	addi	sp,sp,-80
    80000756:	e486                	sd	ra,72(sp)
    80000758:	e0a2                	sd	s0,64(sp)
    8000075a:	f052                	sd	s4,32(sp)
    8000075c:	ec56                	sd	s5,24(sp)
    8000075e:	e45e                	sd	s7,8(sp)
    80000760:	0880                	addi	s0,sp,80
    80000762:	8aaa                	mv	s5,a0
    80000764:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80000766:	6785                	lui	a5,0x1
    80000768:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000076a:	95be                	add	a1,a1,a5
    8000076c:	77fd                	lui	a5,0xfffff
    8000076e:	8fed                	and	a5,a5,a1
    80000770:	8bbe                	mv	s7,a5
  for (a = oldsz; a < newsz; a += PGSIZE) {
    80000772:	04c7f163          	bgeu	a5,a2,800007b4 <uvmalloc+0x64>
    80000776:	fc26                	sd	s1,56(sp)
    80000778:	f84a                	sd	s2,48(sp)
    8000077a:	f44e                	sd	s3,40(sp)
    8000077c:	e85a                	sd	s6,16(sp)
    8000077e:	893e                	mv	s2,a5
    memset(mem, 0, PGSIZE);
    80000780:	6985                	lui	s3,0x1
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80000782:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80000786:	97fff0ef          	jal	80000104 <kalloc>
    8000078a:	84aa                	mv	s1,a0
    if (mem == 0) {
    8000078c:	c515                	beqz	a0,800007b8 <uvmalloc+0x68>
    memset(mem, 0, PGSIZE);
    8000078e:	864e                	mv	a2,s3
    80000790:	4581                	li	a1,0
    80000792:	9cdff0ef          	jal	8000015e <memset>
    if (mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R | PTE_U | xperm) !=
    80000796:	875a                	mv	a4,s6
    80000798:	86a6                	mv	a3,s1
    8000079a:	864e                	mv	a2,s3
    8000079c:	85ca                	mv	a1,s2
    8000079e:	8556                	mv	a0,s5
    800007a0:	d1bff0ef          	jal	800004ba <mappages>
    800007a4:	e91d                	bnez	a0,800007da <uvmalloc+0x8a>
  for (a = oldsz; a < newsz; a += PGSIZE) {
    800007a6:	994e                	add	s2,s2,s3
    800007a8:	fd496fe3          	bltu	s2,s4,80000786 <uvmalloc+0x36>
    800007ac:	74e2                	ld	s1,56(sp)
    800007ae:	7942                	ld	s2,48(sp)
    800007b0:	79a2                	ld	s3,40(sp)
    800007b2:	6b42                	ld	s6,16(sp)
  return newsz;
    800007b4:	8552                	mv	a0,s4
    800007b6:	a819                	j	800007cc <uvmalloc+0x7c>
      uvmdealloc(pagetable, a, oldsz);
    800007b8:	865e                	mv	a2,s7
    800007ba:	85ca                	mv	a1,s2
    800007bc:	8556                	mv	a0,s5
    800007be:	f4dff0ef          	jal	8000070a <uvmdealloc>
      return 0;
    800007c2:	4501                	li	a0,0
    800007c4:	74e2                	ld	s1,56(sp)
    800007c6:	7942                	ld	s2,48(sp)
    800007c8:	79a2                	ld	s3,40(sp)
    800007ca:	6b42                	ld	s6,16(sp)
}
    800007cc:	60a6                	ld	ra,72(sp)
    800007ce:	6406                	ld	s0,64(sp)
    800007d0:	7a02                	ld	s4,32(sp)
    800007d2:	6ae2                	ld	s5,24(sp)
    800007d4:	6ba2                	ld	s7,8(sp)
    800007d6:	6161                	addi	sp,sp,80
    800007d8:	8082                	ret
      kfree(mem);
    800007da:	8526                	mv	a0,s1
    800007dc:	841ff0ef          	jal	8000001c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800007e0:	865e                	mv	a2,s7
    800007e2:	85ca                	mv	a1,s2
    800007e4:	8556                	mv	a0,s5
    800007e6:	f25ff0ef          	jal	8000070a <uvmdealloc>
      return 0;
    800007ea:	bfe1                	j	800007c2 <uvmalloc+0x72>
    return oldsz;
    800007ec:	852e                	mv	a0,a1
}
    800007ee:	8082                	ret

00000000800007f0 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800007f0:	7179                	addi	sp,sp,-48
    800007f2:	f406                	sd	ra,40(sp)
    800007f4:	f022                	sd	s0,32(sp)
    800007f6:	ec26                	sd	s1,24(sp)
    800007f8:	e84a                	sd	s2,16(sp)
    800007fa:	e44e                	sd	s3,8(sp)
    800007fc:	1800                	addi	s0,sp,48
    800007fe:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for (int i = 0; i < 512; i++) {
    80000800:	84aa                	mv	s1,a0
    80000802:	6905                	lui	s2,0x1
    80000804:	992a                	add	s2,s2,a0
    80000806:	a811                	j	8000081a <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if (pte & PTE_V) {
      panic("freewalk: leaf");
    80000808:	00007517          	auipc	a0,0x7
    8000080c:	8d050513          	addi	a0,a0,-1840 # 800070d8 <etext+0xd8>
    80000810:	096050ef          	jal	800058a6 <panic>
  for (int i = 0; i < 512; i++) {
    80000814:	04a1                	addi	s1,s1,8
    80000816:	03248163          	beq	s1,s2,80000838 <freewalk+0x48>
    pte_t pte = pagetable[i];
    8000081a:	609c                	ld	a5,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    8000081c:	0017f713          	andi	a4,a5,1
    80000820:	db75                	beqz	a4,80000814 <freewalk+0x24>
    80000822:	00e7f713          	andi	a4,a5,14
    80000826:	f36d                	bnez	a4,80000808 <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    80000828:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    8000082a:	00c79513          	slli	a0,a5,0xc
    8000082e:	fc3ff0ef          	jal	800007f0 <freewalk>
      pagetable[i] = 0;
    80000832:	0004b023          	sd	zero,0(s1)
    if ((pte & PTE_V) && (pte & (PTE_R | PTE_W | PTE_X)) == 0) {
    80000836:	bff9                	j	80000814 <freewalk+0x24>
    }
  }
  kfree((void *)pagetable);
    80000838:	854e                	mv	a0,s3
    8000083a:	fe2ff0ef          	jal	8000001c <kfree>
}
    8000083e:	70a2                	ld	ra,40(sp)
    80000840:	7402                	ld	s0,32(sp)
    80000842:	64e2                	ld	s1,24(sp)
    80000844:	6942                	ld	s2,16(sp)
    80000846:	69a2                	ld	s3,8(sp)
    80000848:	6145                	addi	sp,sp,48
    8000084a:	8082                	ret

000000008000084c <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000084c:	1101                	addi	sp,sp,-32
    8000084e:	ec06                	sd	ra,24(sp)
    80000850:	e822                	sd	s0,16(sp)
    80000852:	e426                	sd	s1,8(sp)
    80000854:	1000                	addi	s0,sp,32
    80000856:	84aa                	mv	s1,a0
  if (sz > 0)
    80000858:	e989                	bnez	a1,8000086a <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
  freewalk(pagetable);
    8000085a:	8526                	mv	a0,s1
    8000085c:	f95ff0ef          	jal	800007f0 <freewalk>
}
    80000860:	60e2                	ld	ra,24(sp)
    80000862:	6442                	ld	s0,16(sp)
    80000864:	64a2                	ld	s1,8(sp)
    80000866:	6105                	addi	sp,sp,32
    80000868:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz) / PGSIZE, 1);
    8000086a:	6785                	lui	a5,0x1
    8000086c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000086e:	95be                	add	a1,a1,a5
    80000870:	4685                	li	a3,1
    80000872:	00c5d613          	srli	a2,a1,0xc
    80000876:	4581                	li	a1,0
    80000878:	e09ff0ef          	jal	80000680 <uvmunmap>
    8000087c:	bff9                	j	8000085a <uvmfree+0xe>

000000008000087e <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for (i = 0; i < sz; i += PGSIZE) {
    8000087e:	ca59                	beqz	a2,80000914 <uvmcopy+0x96>
{
    80000880:	715d                	addi	sp,sp,-80
    80000882:	e486                	sd	ra,72(sp)
    80000884:	e0a2                	sd	s0,64(sp)
    80000886:	fc26                	sd	s1,56(sp)
    80000888:	f84a                	sd	s2,48(sp)
    8000088a:	f44e                	sd	s3,40(sp)
    8000088c:	f052                	sd	s4,32(sp)
    8000088e:	ec56                	sd	s5,24(sp)
    80000890:	e85a                	sd	s6,16(sp)
    80000892:	e45e                	sd	s7,8(sp)
    80000894:	0880                	addi	s0,sp,80
    80000896:	8b2a                	mv	s6,a0
    80000898:	8bae                	mv	s7,a1
    8000089a:	8ab2                	mv	s5,a2
  for (i = 0; i < sz; i += PGSIZE) {
    8000089c:	4481                	li	s1,0
      continue; // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if ((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char *)pa, PGSIZE);
    8000089e:	6a05                	lui	s4,0x1
    800008a0:	a021                	j	800008a8 <uvmcopy+0x2a>
  for (i = 0; i < sz; i += PGSIZE) {
    800008a2:	94d2                	add	s1,s1,s4
    800008a4:	0554fc63          	bgeu	s1,s5,800008fc <uvmcopy+0x7e>
    if ((pte = walk(old, i, 0)) == 0)
    800008a8:	4601                	li	a2,0
    800008aa:	85a6                	mv	a1,s1
    800008ac:	855a                	mv	a0,s6
    800008ae:	b3dff0ef          	jal	800003ea <walk>
    800008b2:	d965                	beqz	a0,800008a2 <uvmcopy+0x24>
    if ((*pte & PTE_V) == 0)
    800008b4:	00053983          	ld	s3,0(a0)
    800008b8:	0019f793          	andi	a5,s3,1
    800008bc:	d3fd                	beqz	a5,800008a2 <uvmcopy+0x24>
    if ((mem = kalloc()) == 0)
    800008be:	847ff0ef          	jal	80000104 <kalloc>
    800008c2:	892a                	mv	s2,a0
    800008c4:	c11d                	beqz	a0,800008ea <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    800008c6:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char *)pa, PGSIZE);
    800008ca:	8652                	mv	a2,s4
    800008cc:	05b2                	slli	a1,a1,0xc
    800008ce:	8edff0ef          	jal	800001ba <memmove>
    if (mappages(new, i, PGSIZE, (uint64)mem, flags) != 0) {
    800008d2:	3ff9f713          	andi	a4,s3,1023
    800008d6:	86ca                	mv	a3,s2
    800008d8:	8652                	mv	a2,s4
    800008da:	85a6                	mv	a1,s1
    800008dc:	855e                	mv	a0,s7
    800008de:	bddff0ef          	jal	800004ba <mappages>
    800008e2:	d161                	beqz	a0,800008a2 <uvmcopy+0x24>
      kfree(mem);
    800008e4:	854a                	mv	a0,s2
    800008e6:	f36ff0ef          	jal	8000001c <kfree>
    }
  }
  return 0;

err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800008ea:	4685                	li	a3,1
    800008ec:	00c4d613          	srli	a2,s1,0xc
    800008f0:	4581                	li	a1,0
    800008f2:	855e                	mv	a0,s7
    800008f4:	d8dff0ef          	jal	80000680 <uvmunmap>
  return -1;
    800008f8:	557d                	li	a0,-1
    800008fa:	a011                	j	800008fe <uvmcopy+0x80>
  return 0;
    800008fc:	4501                	li	a0,0
}
    800008fe:	60a6                	ld	ra,72(sp)
    80000900:	6406                	ld	s0,64(sp)
    80000902:	74e2                	ld	s1,56(sp)
    80000904:	7942                	ld	s2,48(sp)
    80000906:	79a2                	ld	s3,40(sp)
    80000908:	7a02                	ld	s4,32(sp)
    8000090a:	6ae2                	ld	s5,24(sp)
    8000090c:	6b42                	ld	s6,16(sp)
    8000090e:	6ba2                	ld	s7,8(sp)
    80000910:	6161                	addi	sp,sp,80
    80000912:	8082                	ret
  return 0;
    80000914:	4501                	li	a0,0
}
    80000916:	8082                	ret

0000000080000918 <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    80000918:	1141                	addi	sp,sp,-16
    8000091a:	e406                	sd	ra,8(sp)
    8000091c:	e022                	sd	s0,0(sp)
    8000091e:	0800                	addi	s0,sp,16
  pte_t *pte;

  pte = walk(pagetable, va, 0);
    80000920:	4601                	li	a2,0
    80000922:	ac9ff0ef          	jal	800003ea <walk>
  if (pte == 0)
    80000926:	c901                	beqz	a0,80000936 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    80000928:	611c                	ld	a5,0(a0)
    8000092a:	9bbd                	andi	a5,a5,-17
    8000092c:	e11c                	sd	a5,0(a0)
}
    8000092e:	60a2                	ld	ra,8(sp)
    80000930:	6402                	ld	s0,0(sp)
    80000932:	0141                	addi	sp,sp,16
    80000934:	8082                	ret
    panic("uvmclear");
    80000936:	00006517          	auipc	a0,0x6
    8000093a:	7b250513          	addi	a0,a0,1970 # 800070e8 <etext+0xe8>
    8000093e:	769040ef          	jal	800058a6 <panic>

0000000080000942 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    80000942:	1141                	addi	sp,sp,-16
    80000944:	e406                	sd	ra,8(sp)
    80000946:	e022                	sd	s0,0(sp)
    80000948:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    8000094a:	4601                	li	a2,0
    8000094c:	a9fff0ef          	jal	800003ea <walk>
  if (pte == 0) {
    80000950:	c119                	beqz	a0,80000956 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V) {
    80000952:	6108                	ld	a0,0(a0)
    80000954:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80000956:	60a2                	ld	ra,8(sp)
    80000958:	6402                	ld	s0,0(sp)
    8000095a:	0141                	addi	sp,sp,16
    8000095c:	8082                	ret

000000008000095e <vmfault>:
{
    8000095e:	7179                	addi	sp,sp,-48
    80000960:	f406                	sd	ra,40(sp)
    80000962:	f022                	sd	s0,32(sp)
    80000964:	e052                	sd	s4,0(sp)
    80000966:	1800                	addi	s0,sp,48
  if (va >= psz)
    80000968:	00b66d63          	bltu	a2,a1,80000982 <vmfault+0x24>
    return 0;
    8000096c:	4a01                	li	s4,0
}
    8000096e:	8552                	mv	a0,s4
    80000970:	70a2                	ld	ra,40(sp)
    80000972:	7402                	ld	s0,32(sp)
    80000974:	6a02                	ld	s4,0(sp)
    80000976:	6145                	addi	sp,sp,48
    80000978:	8082                	ret
    8000097a:	64e2                	ld	s1,24(sp)
    8000097c:	6942                	ld	s2,16(sp)
    8000097e:	69a2                	ld	s3,8(sp)
    80000980:	b7f5                	j	8000096c <vmfault+0xe>
    80000982:	e84a                	sd	s2,16(sp)
    80000984:	e44e                	sd	s3,8(sp)
  va = PGROUNDDOWN(va);
    80000986:	77fd                	lui	a5,0xfffff
    80000988:	00f67933          	and	s2,a2,a5
  if (ismapped(pagetable, va)) {
    8000098c:	85ca                	mv	a1,s2
    8000098e:	89aa                	mv	s3,a0
    80000990:	fb3ff0ef          	jal	80000942 <ismapped>
    80000994:	c501                	beqz	a0,8000099c <vmfault+0x3e>
    80000996:	6942                	ld	s2,16(sp)
    80000998:	69a2                	ld	s3,8(sp)
    8000099a:	bfc9                	j	8000096c <vmfault+0xe>
    8000099c:	ec26                	sd	s1,24(sp)
  mem = (uint64)kalloc();
    8000099e:	f66ff0ef          	jal	80000104 <kalloc>
    800009a2:	84aa                	mv	s1,a0
  if (mem == 0)
    800009a4:	d979                	beqz	a0,8000097a <vmfault+0x1c>
  mem = (uint64)kalloc();
    800009a6:	8a2a                	mv	s4,a0
  memset((void *)mem, 0, PGSIZE);
    800009a8:	6605                	lui	a2,0x1
    800009aa:	4581                	li	a1,0
    800009ac:	fb2ff0ef          	jal	8000015e <memset>
  if (mappages(pagetable, va, PGSIZE, mem, PTE_W | PTE_U | PTE_R) != 0) {
    800009b0:	4759                	li	a4,22
    800009b2:	86a6                	mv	a3,s1
    800009b4:	6605                	lui	a2,0x1
    800009b6:	85ca                	mv	a1,s2
    800009b8:	854e                	mv	a0,s3
    800009ba:	b01ff0ef          	jal	800004ba <mappages>
    800009be:	e509                	bnez	a0,800009c8 <vmfault+0x6a>
    800009c0:	64e2                	ld	s1,24(sp)
    800009c2:	6942                	ld	s2,16(sp)
    800009c4:	69a2                	ld	s3,8(sp)
    800009c6:	b765                	j	8000096e <vmfault+0x10>
    kfree((void *)mem);
    800009c8:	8526                	mv	a0,s1
    800009ca:	e52ff0ef          	jal	8000001c <kfree>
    return 0;
    800009ce:	64e2                	ld	s1,24(sp)
    800009d0:	6942                	ld	s2,16(sp)
    800009d2:	69a2                	ld	s3,8(sp)
    800009d4:	bf61                	j	8000096c <vmfault+0xe>

00000000800009d6 <copyout>:
  while (len > 0) {
    800009d6:	cf55                	beqz	a4,80000a92 <copyout+0xbc>
{
    800009d8:	7159                	addi	sp,sp,-112
    800009da:	f486                	sd	ra,104(sp)
    800009dc:	f0a2                	sd	s0,96(sp)
    800009de:	eca6                	sd	s1,88(sp)
    800009e0:	e8ca                	sd	s2,80(sp)
    800009e2:	e4ce                	sd	s3,72(sp)
    800009e4:	e0d2                	sd	s4,64(sp)
    800009e6:	fc56                	sd	s5,56(sp)
    800009e8:	f85a                	sd	s6,48(sp)
    800009ea:	f45e                	sd	s7,40(sp)
    800009ec:	f062                	sd	s8,32(sp)
    800009ee:	ec66                	sd	s9,24(sp)
    800009f0:	e86a                	sd	s10,16(sp)
    800009f2:	e46e                	sd	s11,8(sp)
    800009f4:	1880                	addi	s0,sp,112
    800009f6:	8baa                	mv	s7,a0
    800009f8:	8dae                	mv	s11,a1
    800009fa:	84b2                	mv	s1,a2
    800009fc:	8b36                	mv	s6,a3
    800009fe:	8aba                	mv	s5,a4
    va0 = PGROUNDDOWN(dstva);
    80000a00:	7d7d                	lui	s10,0xfffff
    if (va0 >= MAXVA)
    80000a02:	5cfd                	li	s9,-1
    80000a04:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    80000a08:	6c05                	lui	s8,0x1
    80000a0a:	a089                	j	80000a4c <copyout+0x76>
      return -1;
    80000a0c:	557d                	li	a0,-1
}
    80000a0e:	70a6                	ld	ra,104(sp)
    80000a10:	7406                	ld	s0,96(sp)
    80000a12:	64e6                	ld	s1,88(sp)
    80000a14:	6946                	ld	s2,80(sp)
    80000a16:	69a6                	ld	s3,72(sp)
    80000a18:	6a06                	ld	s4,64(sp)
    80000a1a:	7ae2                	ld	s5,56(sp)
    80000a1c:	7b42                	ld	s6,48(sp)
    80000a1e:	7ba2                	ld	s7,40(sp)
    80000a20:	7c02                	ld	s8,32(sp)
    80000a22:	6ce2                	ld	s9,24(sp)
    80000a24:	6d42                	ld	s10,16(sp)
    80000a26:	6da2                	ld	s11,8(sp)
    80000a28:	6165                	addi	sp,sp,112
    80000a2a:	8082                	ret
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80000a2c:	03449513          	slli	a0,s1,0x34
    80000a30:	9151                	srli	a0,a0,0x34
    80000a32:	0009061b          	sext.w	a2,s2
    80000a36:	85da                	mv	a1,s6
    80000a38:	954e                	add	a0,a0,s3
    80000a3a:	f80ff0ef          	jal	800001ba <memmove>
    len -= n;
    80000a3e:	412a8ab3          	sub	s5,s5,s2
    src += n;
    80000a42:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    80000a44:	018a04b3          	add	s1,s4,s8
  while (len > 0) {
    80000a48:	040a8363          	beqz	s5,80000a8e <copyout+0xb8>
    va0 = PGROUNDDOWN(dstva);
    80000a4c:	01a4fa33          	and	s4,s1,s10
    if (va0 >= MAXVA)
    80000a50:	fb4ceee3          	bltu	s9,s4,80000a0c <copyout+0x36>
    pa0 = walkaddr(pagetable, va0);
    80000a54:	85d2                	mv	a1,s4
    80000a56:	855e                	mv	a0,s7
    80000a58:	a2bff0ef          	jal	80000482 <walkaddr>
    80000a5c:	89aa                	mv	s3,a0
    if (pa0 == 0) {
    80000a5e:	e909                	bnez	a0,80000a70 <copyout+0x9a>
      if ((pa0 = vmfault(pagetable, psz, va0, 0)) == 0) {
    80000a60:	4681                	li	a3,0
    80000a62:	8652                	mv	a2,s4
    80000a64:	85ee                	mv	a1,s11
    80000a66:	855e                	mv	a0,s7
    80000a68:	ef7ff0ef          	jal	8000095e <vmfault>
    80000a6c:	89aa                	mv	s3,a0
    80000a6e:	dd59                	beqz	a0,80000a0c <copyout+0x36>
    pte = walk(pagetable, va0, 0);
    80000a70:	4601                	li	a2,0
    80000a72:	85d2                	mv	a1,s4
    80000a74:	855e                	mv	a0,s7
    80000a76:	975ff0ef          	jal	800003ea <walk>
    if ((*pte & PTE_W) == 0)
    80000a7a:	611c                	ld	a5,0(a0)
    80000a7c:	8b91                	andi	a5,a5,4
    80000a7e:	d7d9                	beqz	a5,80000a0c <copyout+0x36>
    n = PGSIZE - (dstva - va0);
    80000a80:	409a0933          	sub	s2,s4,s1
    80000a84:	9962                	add	s2,s2,s8
    if (n > len)
    80000a86:	fb2af3e3          	bgeu	s5,s2,80000a2c <copyout+0x56>
    80000a8a:	8956                	mv	s2,s5
    80000a8c:	b745                	j	80000a2c <copyout+0x56>
  return 0;
    80000a8e:	4501                	li	a0,0
    80000a90:	bfbd                	j	80000a0e <copyout+0x38>
    80000a92:	4501                	li	a0,0
}
    80000a94:	8082                	ret

0000000080000a96 <copyin>:
  while (len > 0) {
    80000a96:	cf49                	beqz	a4,80000b30 <copyin+0x9a>
{
    80000a98:	711d                	addi	sp,sp,-96
    80000a9a:	ec86                	sd	ra,88(sp)
    80000a9c:	e8a2                	sd	s0,80(sp)
    80000a9e:	e4a6                	sd	s1,72(sp)
    80000aa0:	e0ca                	sd	s2,64(sp)
    80000aa2:	fc4e                	sd	s3,56(sp)
    80000aa4:	f852                	sd	s4,48(sp)
    80000aa6:	f456                	sd	s5,40(sp)
    80000aa8:	f05a                	sd	s6,32(sp)
    80000aaa:	ec5e                	sd	s7,24(sp)
    80000aac:	e862                	sd	s8,16(sp)
    80000aae:	e466                	sd	s9,8(sp)
    80000ab0:	e06a                	sd	s10,0(sp)
    80000ab2:	1080                	addi	s0,sp,96
    80000ab4:	8baa                	mv	s7,a0
    80000ab6:	8cae                	mv	s9,a1
    80000ab8:	8ab2                	mv	s5,a2
    80000aba:	84b6                	mv	s1,a3
    80000abc:	89ba                	mv	s3,a4
    va0 = PGROUNDDOWN(srcva);
    80000abe:	7c7d                	lui	s8,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000ac0:	4d05                	li	s10,1
    n = PGSIZE - (srcva - va0);
    80000ac2:	6b05                	lui	s6,0x1
    80000ac4:	a03d                	j	80000af2 <copyin+0x5c>
    80000ac6:	409a0933          	sub	s2,s4,s1
    80000aca:	995a                	add	s2,s2,s6
    if (n > len)
    80000acc:	0129f363          	bgeu	s3,s2,80000ad2 <copyin+0x3c>
    80000ad0:	894e                	mv	s2,s3
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80000ad2:	03449593          	slli	a1,s1,0x34
    80000ad6:	91d1                	srli	a1,a1,0x34
    80000ad8:	0009061b          	sext.w	a2,s2
    80000adc:	95aa                	add	a1,a1,a0
    80000ade:	8556                	mv	a0,s5
    80000ae0:	edaff0ef          	jal	800001ba <memmove>
    len -= n;
    80000ae4:	412989b3          	sub	s3,s3,s2
    dst += n;
    80000ae8:	9aca                	add	s5,s5,s2
    srcva = va0 + PGSIZE;
    80000aea:	016a04b3          	add	s1,s4,s6
  while (len > 0) {
    80000aee:	02098263          	beqz	s3,80000b12 <copyin+0x7c>
    va0 = PGROUNDDOWN(srcva);
    80000af2:	0184fa33          	and	s4,s1,s8
    pa0 = walkaddr(pagetable, va0);
    80000af6:	85d2                	mv	a1,s4
    80000af8:	855e                	mv	a0,s7
    80000afa:	989ff0ef          	jal	80000482 <walkaddr>
    if (pa0 == 0) {
    80000afe:	f561                	bnez	a0,80000ac6 <copyin+0x30>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b00:	86ea                	mv	a3,s10
    80000b02:	8652                	mv	a2,s4
    80000b04:	85e6                	mv	a1,s9
    80000b06:	855e                	mv	a0,s7
    80000b08:	e57ff0ef          	jal	8000095e <vmfault>
    80000b0c:	fd4d                	bnez	a0,80000ac6 <copyin+0x30>
        return -1;
    80000b0e:	557d                	li	a0,-1
    80000b10:	a011                	j	80000b14 <copyin+0x7e>
  return 0;
    80000b12:	4501                	li	a0,0
}
    80000b14:	60e6                	ld	ra,88(sp)
    80000b16:	6446                	ld	s0,80(sp)
    80000b18:	64a6                	ld	s1,72(sp)
    80000b1a:	6906                	ld	s2,64(sp)
    80000b1c:	79e2                	ld	s3,56(sp)
    80000b1e:	7a42                	ld	s4,48(sp)
    80000b20:	7aa2                	ld	s5,40(sp)
    80000b22:	7b02                	ld	s6,32(sp)
    80000b24:	6be2                	ld	s7,24(sp)
    80000b26:	6c42                	ld	s8,16(sp)
    80000b28:	6ca2                	ld	s9,8(sp)
    80000b2a:	6d02                	ld	s10,0(sp)
    80000b2c:	6125                	addi	sp,sp,96
    80000b2e:	8082                	ret
  return 0;
    80000b30:	4501                	li	a0,0
}
    80000b32:	8082                	ret

0000000080000b34 <copyinstr>:
  while (got_null == 0 && max > 0) {
    80000b34:	c771                	beqz	a4,80000c00 <copyinstr+0xcc>
{
    80000b36:	711d                	addi	sp,sp,-96
    80000b38:	ec86                	sd	ra,88(sp)
    80000b3a:	e8a2                	sd	s0,80(sp)
    80000b3c:	e4a6                	sd	s1,72(sp)
    80000b3e:	e0ca                	sd	s2,64(sp)
    80000b40:	fc4e                	sd	s3,56(sp)
    80000b42:	f852                	sd	s4,48(sp)
    80000b44:	f456                	sd	s5,40(sp)
    80000b46:	f05a                	sd	s6,32(sp)
    80000b48:	ec5e                	sd	s7,24(sp)
    80000b4a:	e862                	sd	s8,16(sp)
    80000b4c:	e466                	sd	s9,8(sp)
    80000b4e:	1080                	addi	s0,sp,96
    80000b50:	8b2a                	mv	s6,a0
    80000b52:	8c2e                	mv	s8,a1
    80000b54:	8932                	mv	s2,a2
    80000b56:	84b6                	mv	s1,a3
    80000b58:	8a3a                	mv	s4,a4
    va0 = PGROUNDDOWN(srcva);
    80000b5a:	7bfd                	lui	s7,0xfffff
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b5c:	4c85                	li	s9,1
    n = PGSIZE - (srcva - va0);
    80000b5e:	6a85                	lui	s5,0x1
    80000b60:	a881                	j	80000bb0 <copyinstr+0x7c>
      if ((pa0 = vmfault(pagetable, psz, va0, 1)) == 0) {
    80000b62:	86e6                	mv	a3,s9
    80000b64:	864e                	mv	a2,s3
    80000b66:	85e2                	mv	a1,s8
    80000b68:	855a                	mv	a0,s6
    80000b6a:	df5ff0ef          	jal	8000095e <vmfault>
    80000b6e:	e921                	bnez	a0,80000bbe <copyinstr+0x8a>
        return -1;
    80000b70:	557d                	li	a0,-1
    80000b72:	a801                	j	80000b82 <copyinstr+0x4e>
        *dst = '\0';
    80000b74:	00078023          	sb	zero,0(a5) # fffffffffffff000 <end+0xffffffff7ffde150>
        got_null = 1;
    80000b78:	4785                	li	a5,1
  if (got_null) {
    80000b7a:	0017c793          	xori	a5,a5,1
    80000b7e:	40f0053b          	negw	a0,a5
}
    80000b82:	60e6                	ld	ra,88(sp)
    80000b84:	6446                	ld	s0,80(sp)
    80000b86:	64a6                	ld	s1,72(sp)
    80000b88:	6906                	ld	s2,64(sp)
    80000b8a:	79e2                	ld	s3,56(sp)
    80000b8c:	7a42                	ld	s4,48(sp)
    80000b8e:	7aa2                	ld	s5,40(sp)
    80000b90:	7b02                	ld	s6,32(sp)
    80000b92:	6be2                	ld	s7,24(sp)
    80000b94:	6c42                	ld	s8,16(sp)
    80000b96:	6ca2                	ld	s9,8(sp)
    80000b98:	6125                	addi	sp,sp,96
    80000b9a:	8082                	ret
    80000b9c:	fffa0713          	addi	a4,s4,-1 # fff <_entry-0x7ffff001>
    80000ba0:	974a                	add	a4,a4,s2
      --max;
    80000ba2:	40a70a33          	sub	s4,a4,a0
    srcva = va0 + PGSIZE;
    80000ba6:	015984b3          	add	s1,s3,s5
  while (got_null == 0 && max > 0) {
    80000baa:	04e50563          	beq	a0,a4,80000bf4 <copyinstr+0xc0>
{
    80000bae:	893e                	mv	s2,a5
    va0 = PGROUNDDOWN(srcva);
    80000bb0:	0174f9b3          	and	s3,s1,s7
    pa0 = walkaddr(pagetable, va0);
    80000bb4:	85ce                	mv	a1,s3
    80000bb6:	855a                	mv	a0,s6
    80000bb8:	8cbff0ef          	jal	80000482 <walkaddr>
    if (pa0 == 0) {
    80000bbc:	d15d                	beqz	a0,80000b62 <copyinstr+0x2e>
    n = PGSIZE - (srcva - va0);
    80000bbe:	40998633          	sub	a2,s3,s1
    80000bc2:	9656                	add	a2,a2,s5
    if (n > max)
    80000bc4:	00ca7363          	bgeu	s4,a2,80000bca <copyinstr+0x96>
    80000bc8:	8652                	mv	a2,s4
    while (n > 0) {
    80000bca:	c61d                	beqz	a2,80000bf8 <copyinstr+0xc4>
    char *p = (char *)(pa0 + (srcva - va0));
    80000bcc:	03449593          	slli	a1,s1,0x34
    80000bd0:	91d1                	srli	a1,a1,0x34
    80000bd2:	95aa                	add	a1,a1,a0
    80000bd4:	87ca                	mv	a5,s2
      if (*p == '\0') {
    80000bd6:	412585b3          	sub	a1,a1,s2
    while (n > 0) {
    80000bda:	964a                	add	a2,a2,s2
    80000bdc:	853e                	mv	a0,a5
      if (*p == '\0') {
    80000bde:	00f58733          	add	a4,a1,a5
    80000be2:	00074683          	lbu	a3,0(a4)
    80000be6:	d6d9                	beqz	a3,80000b74 <copyinstr+0x40>
        *dst = *p;
    80000be8:	00d78023          	sb	a3,0(a5)
      dst++;
    80000bec:	0785                	addi	a5,a5,1
    while (n > 0) {
    80000bee:	fec797e3          	bne	a5,a2,80000bdc <copyinstr+0xa8>
    80000bf2:	b76d                	j	80000b9c <copyinstr+0x68>
    srcva = va0 + PGSIZE;
    80000bf4:	4781                	li	a5,0
    80000bf6:	b751                	j	80000b7a <copyinstr+0x46>
    80000bf8:	6485                	lui	s1,0x1
    80000bfa:	94ce                	add	s1,s1,s3
    80000bfc:	87ca                	mv	a5,s2
    80000bfe:	bf45                	j	80000bae <copyinstr+0x7a>
    80000c00:	4781                	li	a5,0
  if (got_null) {
    80000c02:	0017c793          	xori	a5,a5,1
    80000c06:	40f0053b          	negw	a0,a5
}
    80000c0a:	8082                	ret

0000000080000c0c <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80000c0c:	715d                	addi	sp,sp,-80
    80000c0e:	e486                	sd	ra,72(sp)
    80000c10:	e0a2                	sd	s0,64(sp)
    80000c12:	fc26                	sd	s1,56(sp)
    80000c14:	f84a                	sd	s2,48(sp)
    80000c16:	f44e                	sd	s3,40(sp)
    80000c18:	f052                	sd	s4,32(sp)
    80000c1a:	ec56                	sd	s5,24(sp)
    80000c1c:	e85a                	sd	s6,16(sp)
    80000c1e:	e45e                	sd	s7,8(sp)
    80000c20:	0880                	addi	s0,sp,80
    80000c22:	8aaa                	mv	s5,a0
    80000c24:	4481                	li	s1,0

  for (p = proc; p < &proc[NPROC]; p++) {
    char *pa = kalloc();
    if (pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int)(p - proc));
    80000c26:	ff4df937          	lui	s2,0xff4df
    80000c2a:	9bd90913          	addi	s2,s2,-1603 # ffffffffff4de9bd <end+0xffffffff7f4bdb0d>
    80000c2e:	0936                	slli	s2,s2,0xd
    80000c30:	6f590913          	addi	s2,s2,1781
    80000c34:	0936                	slli	s2,s2,0xd
    80000c36:	bd390913          	addi	s2,s2,-1069
    80000c3a:	0932                	slli	s2,s2,0xc
    80000c3c:	7a790913          	addi	s2,s2,1959
    80000c40:	040009b7          	lui	s3,0x4000
    80000c44:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80000c46:	09b2                	slli	s3,s3,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000c48:	4b99                	li	s7,6
    80000c4a:	6b05                	lui	s6,0x1
  for (p = proc; p < &proc[NPROC]; p++) {
    80000c4c:	6a19                	lui	s4,0x6
    80000c4e:	c00a0a13          	addi	s4,s4,-1024 # 5c00 <_entry-0x7fffa400>
    char *pa = kalloc();
    80000c52:	cb2ff0ef          	jal	80000104 <kalloc>
    80000c56:	862a                	mv	a2,a0
    if (pa == 0)
    80000c58:	cd15                	beqz	a0,80000c94 <proc_mapstacks+0x88>
    uint64 va = KSTACK((int)(p - proc));
    80000c5a:	4044d593          	srai	a1,s1,0x4
    80000c5e:	032585b3          	mul	a1,a1,s2
    80000c62:	05b6                	slli	a1,a1,0xd
    80000c64:	6789                	lui	a5,0x2
    80000c66:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000c68:	875e                	mv	a4,s7
    80000c6a:	86da                	mv	a3,s6
    80000c6c:	40b985b3          	sub	a1,s3,a1
    80000c70:	8556                	mv	a0,s5
    80000c72:	8fbff0ef          	jal	8000056c <kvmmap>
  for (p = proc; p < &proc[NPROC]; p++) {
    80000c76:	17048493          	addi	s1,s1,368 # 1170 <_entry-0x7fffee90>
    80000c7a:	fd449ce3          	bne	s1,s4,80000c52 <proc_mapstacks+0x46>
  }
}
    80000c7e:	60a6                	ld	ra,72(sp)
    80000c80:	6406                	ld	s0,64(sp)
    80000c82:	74e2                	ld	s1,56(sp)
    80000c84:	7942                	ld	s2,48(sp)
    80000c86:	79a2                	ld	s3,40(sp)
    80000c88:	7a02                	ld	s4,32(sp)
    80000c8a:	6ae2                	ld	s5,24(sp)
    80000c8c:	6b42                	ld	s6,16(sp)
    80000c8e:	6ba2                	ld	s7,8(sp)
    80000c90:	6161                	addi	sp,sp,80
    80000c92:	8082                	ret
      panic("kalloc");
    80000c94:	00006517          	auipc	a0,0x6
    80000c98:	46450513          	addi	a0,a0,1124 # 800070f8 <etext+0xf8>
    80000c9c:	40b040ef          	jal	800058a6 <panic>

0000000080000ca0 <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80000ca0:	7139                	addi	sp,sp,-64
    80000ca2:	fc06                	sd	ra,56(sp)
    80000ca4:	f822                	sd	s0,48(sp)
    80000ca6:	f426                	sd	s1,40(sp)
    80000ca8:	f04a                	sd	s2,32(sp)
    80000caa:	ec4e                	sd	s3,24(sp)
    80000cac:	e852                	sd	s4,16(sp)
    80000cae:	e456                	sd	s5,8(sp)
    80000cb0:	e05a                	sd	s6,0(sp)
    80000cb2:	0080                	addi	s0,sp,64
  struct proc *p;

  initlock(&pid_lock, "nextpid");
    80000cb4:	00006597          	auipc	a1,0x6
    80000cb8:	44c58593          	addi	a1,a1,1100 # 80007100 <etext+0x100>
    80000cbc:	00007517          	auipc	a0,0x7
    80000cc0:	cf450513          	addi	a0,a0,-780 # 800079b0 <pid_lock>
    80000cc4:	5d1040ef          	jal	80005a94 <initlock>
  initlock(&wait_lock, "wait_lock");
    80000cc8:	00006597          	auipc	a1,0x6
    80000ccc:	44058593          	addi	a1,a1,1088 # 80007108 <etext+0x108>
    80000cd0:	00007517          	auipc	a0,0x7
    80000cd4:	cf850513          	addi	a0,a0,-776 # 800079c8 <wait_lock>
    80000cd8:	5bd040ef          	jal	80005a94 <initlock>
    80000cdc:	4901                	li	s2,0
  for (p = proc; p < &proc[NPROC]; p++) {
    80000cde:	00007497          	auipc	s1,0x7
    80000ce2:	10248493          	addi	s1,s1,258 # 80007de0 <proc>
    initlock(&p->lock, "proc");
    80000ce6:	00006a97          	auipc	s5,0x6
    80000cea:	432a8a93          	addi	s5,s5,1074 # 80007118 <etext+0x118>
    p->state = UNUSED;
    p->kstack = KSTACK((int)(p - proc));
    80000cee:	ff4df9b7          	lui	s3,0xff4df
    80000cf2:	9bd98993          	addi	s3,s3,-1603 # ffffffffff4de9bd <end+0xffffffff7f4bdb0d>
    80000cf6:	09b6                	slli	s3,s3,0xd
    80000cf8:	6f598993          	addi	s3,s3,1781
    80000cfc:	09b6                	slli	s3,s3,0xd
    80000cfe:	bd398993          	addi	s3,s3,-1069
    80000d02:	09b2                	slli	s3,s3,0xc
    80000d04:	7a798993          	addi	s3,s3,1959
    80000d08:	04000a37          	lui	s4,0x4000
    80000d0c:	1a7d                	addi	s4,s4,-1 # 3ffffff <_entry-0x7c000001>
    80000d0e:	0a32                	slli	s4,s4,0xc
  for (p = proc; p < &proc[NPROC]; p++) {
    80000d10:	0000db17          	auipc	s6,0xd
    80000d14:	cd0b0b13          	addi	s6,s6,-816 # 8000d9e0 <tickslock>
    initlock(&p->lock, "proc");
    80000d18:	85d6                	mv	a1,s5
    80000d1a:	8526                	mv	a0,s1
    80000d1c:	579040ef          	jal	80005a94 <initlock>
    p->state = UNUSED;
    80000d20:	0004ac23          	sw	zero,24(s1)
    p->kstack = KSTACK((int)(p - proc));
    80000d24:	40495793          	srai	a5,s2,0x4
    80000d28:	033787b3          	mul	a5,a5,s3
    80000d2c:	07b6                	slli	a5,a5,0xd
    80000d2e:	6709                	lui	a4,0x2
    80000d30:	9fb9                	addw	a5,a5,a4
    80000d32:	40fa07b3          	sub	a5,s4,a5
    80000d36:	e0bc                	sd	a5,64(s1)
  for (p = proc; p < &proc[NPROC]; p++) {
    80000d38:	17048493          	addi	s1,s1,368
    80000d3c:	17090913          	addi	s2,s2,368
    80000d40:	fd649ce3          	bne	s1,s6,80000d18 <procinit+0x78>
  }
}
    80000d44:	70e2                	ld	ra,56(sp)
    80000d46:	7442                	ld	s0,48(sp)
    80000d48:	74a2                	ld	s1,40(sp)
    80000d4a:	7902                	ld	s2,32(sp)
    80000d4c:	69e2                	ld	s3,24(sp)
    80000d4e:	6a42                	ld	s4,16(sp)
    80000d50:	6aa2                	ld	s5,8(sp)
    80000d52:	6b02                	ld	s6,0(sp)
    80000d54:	6121                	addi	sp,sp,64
    80000d56:	8082                	ret

0000000080000d58 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80000d58:	1141                	addi	sp,sp,-16
    80000d5a:	e406                	sd	ra,8(sp)
    80000d5c:	e022                	sd	s0,0(sp)
    80000d5e:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r"(x));
    80000d60:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80000d62:	2501                	sext.w	a0,a0
    80000d64:	60a2                	ld	ra,8(sp)
    80000d66:	6402                	ld	s0,0(sp)
    80000d68:	0141                	addi	sp,sp,16
    80000d6a:	8082                	ret

0000000080000d6c <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu *
mycpu(void)
{
    80000d6c:	1141                	addi	sp,sp,-16
    80000d6e:	e406                	sd	ra,8(sp)
    80000d70:	e022                	sd	s0,0(sp)
    80000d72:	0800                	addi	s0,sp,16
    80000d74:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80000d76:	2781                	sext.w	a5,a5
    80000d78:	079e                	slli	a5,a5,0x7
  return c;
}
    80000d7a:	00007517          	auipc	a0,0x7
    80000d7e:	c6650513          	addi	a0,a0,-922 # 800079e0 <cpus>
    80000d82:	953e                	add	a0,a0,a5
    80000d84:	60a2                	ld	ra,8(sp)
    80000d86:	6402                	ld	s0,0(sp)
    80000d88:	0141                	addi	sp,sp,16
    80000d8a:	8082                	ret

0000000080000d8c <myproc>:

// Return the current struct proc *, or zero if none.
struct proc *
myproc(void)
{
    80000d8c:	1101                	addi	sp,sp,-32
    80000d8e:	ec06                	sd	ra,24(sp)
    80000d90:	e822                	sd	s0,16(sp)
    80000d92:	e426                	sd	s1,8(sp)
    80000d94:	1000                	addi	s0,sp,32
  push_off();
    80000d96:	545040ef          	jal	80005ada <push_off>
    80000d9a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80000d9c:	2781                	sext.w	a5,a5
    80000d9e:	079e                	slli	a5,a5,0x7
    80000da0:	00007717          	auipc	a4,0x7
    80000da4:	c1070713          	addi	a4,a4,-1008 # 800079b0 <pid_lock>
    80000da8:	97ba                	add	a5,a5,a4
    80000daa:	7b9c                	ld	a5,48(a5)
    80000dac:	84be                	mv	s1,a5
  pop_off();
    80000dae:	5a3040ef          	jal	80005b50 <pop_off>
  return p;
}
    80000db2:	8526                	mv	a0,s1
    80000db4:	60e2                	ld	ra,24(sp)
    80000db6:	6442                	ld	s0,16(sp)
    80000db8:	64a2                	ld	s1,8(sp)
    80000dba:	6105                	addi	sp,sp,32
    80000dbc:	8082                	ret

0000000080000dbe <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80000dbe:	7179                	addi	sp,sp,-48
    80000dc0:	f406                	sd	ra,40(sp)
    80000dc2:	f022                	sd	s0,32(sp)
    80000dc4:	ec26                	sd	s1,24(sp)
    80000dc6:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80000dc8:	fc5ff0ef          	jal	80000d8c <myproc>
    80000dcc:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80000dce:	5cb040ef          	jal	80005b98 <release>

  if (__atomic_load_n(&first, __ATOMIC_ACQUIRE)) {
    80000dd2:	00007797          	auipc	a5,0x7
    80000dd6:	abe78793          	addi	a5,a5,-1346 # 80007890 <first.1>
    80000dda:	439c                	lw	a5,0(a5)
    80000ddc:	0230000f          	fence	r,rw
    80000de0:	2781                	sext.w	a5,a5
    80000de2:	c3a1                	beqz	a5,80000e22 <forkret+0x64>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80000de4:	4505                	li	a0,1
    80000de6:	4d9010ef          	jal	80002abe <fsinit>

    // ensure other cores see first=0.
    __atomic_store_n(&first, 0, __ATOMIC_RELEASE);
    80000dea:	00007797          	auipc	a5,0x7
    80000dee:	aa678793          	addi	a5,a5,-1370 # 80007890 <first.1>
    80000df2:	0310000f          	fence	rw,w
    80000df6:	0007a023          	sw	zero,0(a5)

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){"/init", 0});
    80000dfa:	00006797          	auipc	a5,0x6
    80000dfe:	32678793          	addi	a5,a5,806 # 80007120 <etext+0x120>
    80000e02:	fcf43823          	sd	a5,-48(s0)
    80000e06:	fc043c23          	sd	zero,-40(s0)
    80000e0a:	fd040593          	addi	a1,s0,-48
    80000e0e:	853e                	mv	a0,a5
    80000e10:	727020ef          	jal	80003d36 <kexec>
    80000e14:	70bc                	ld	a5,96(s1)
    80000e16:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80000e18:	70bc                	ld	a5,96(s1)
    80000e1a:	7bb8                	ld	a4,112(a5)
    80000e1c:	57fd                	li	a5,-1
    80000e1e:	02f70d63          	beq	a4,a5,80000e58 <forkret+0x9a>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80000e22:	2df000ef          	jal	80001900 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80000e26:	68a8                	ld	a0,80(s1)
    80000e28:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80000e2a:	04000737          	lui	a4,0x4000
    80000e2e:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80000e30:	0732                	slli	a4,a4,0xc
    80000e32:	00005797          	auipc	a5,0x5
    80000e36:	26a78793          	addi	a5,a5,618 # 8000609c <userret>
    80000e3a:	00005697          	auipc	a3,0x5
    80000e3e:	1c668693          	addi	a3,a3,454 # 80006000 <_trampoline>
    80000e42:	8f95                	sub	a5,a5,a3
    80000e44:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80000e46:	577d                	li	a4,-1
    80000e48:	177e                	slli	a4,a4,0x3f
    80000e4a:	8d59                	or	a0,a0,a4
    80000e4c:	9782                	jalr	a5
}
    80000e4e:	70a2                	ld	ra,40(sp)
    80000e50:	7402                	ld	s0,32(sp)
    80000e52:	64e2                	ld	s1,24(sp)
    80000e54:	6145                	addi	sp,sp,48
    80000e56:	8082                	ret
      panic("exec");
    80000e58:	00006517          	auipc	a0,0x6
    80000e5c:	2d050513          	addi	a0,a0,720 # 80007128 <etext+0x128>
    80000e60:	247040ef          	jal	800058a6 <panic>

0000000080000e64 <allocpid>:
{
    80000e64:	1101                	addi	sp,sp,-32
    80000e66:	ec06                	sd	ra,24(sp)
    80000e68:	e822                	sd	s0,16(sp)
    80000e6a:	e426                	sd	s1,8(sp)
    80000e6c:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80000e6e:	00007517          	auipc	a0,0x7
    80000e72:	b4250513          	addi	a0,a0,-1214 # 800079b0 <pid_lock>
    80000e76:	49f040ef          	jal	80005b14 <acquire>
  pid = nextpid;
    80000e7a:	00007797          	auipc	a5,0x7
    80000e7e:	a1a78793          	addi	a5,a5,-1510 # 80007894 <nextpid>
    80000e82:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80000e84:	0014871b          	addiw	a4,s1,1
    80000e88:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80000e8a:	00007517          	auipc	a0,0x7
    80000e8e:	b2650513          	addi	a0,a0,-1242 # 800079b0 <pid_lock>
    80000e92:	507040ef          	jal	80005b98 <release>
}
    80000e96:	8526                	mv	a0,s1
    80000e98:	60e2                	ld	ra,24(sp)
    80000e9a:	6442                	ld	s0,16(sp)
    80000e9c:	64a2                	ld	s1,8(sp)
    80000e9e:	6105                	addi	sp,sp,32
    80000ea0:	8082                	ret

0000000080000ea2 <proc_pagetable>:
{
    80000ea2:	1101                	addi	sp,sp,-32
    80000ea4:	ec06                	sd	ra,24(sp)
    80000ea6:	e822                	sd	s0,16(sp)
    80000ea8:	e426                	sd	s1,8(sp)
    80000eaa:	e04a                	sd	s2,0(sp)
    80000eac:	1000                	addi	s0,sp,32
    80000eae:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80000eb0:	faaff0ef          	jal	8000065a <uvmcreate>
    80000eb4:	84aa                	mv	s1,a0
  if (pagetable == 0)
    80000eb6:	cd05                	beqz	a0,80000eee <proc_pagetable+0x4c>
  if (mappages(pagetable, TRAMPOLINE, PGSIZE, (uint64)trampoline,
    80000eb8:	4729                	li	a4,10
    80000eba:	00005697          	auipc	a3,0x5
    80000ebe:	14668693          	addi	a3,a3,326 # 80006000 <_trampoline>
    80000ec2:	6605                	lui	a2,0x1
    80000ec4:	040005b7          	lui	a1,0x4000
    80000ec8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000eca:	05b2                	slli	a1,a1,0xc
    80000ecc:	deeff0ef          	jal	800004ba <mappages>
    80000ed0:	02054663          	bltz	a0,80000efc <proc_pagetable+0x5a>
  if (mappages(pagetable, TRAPFRAME, PGSIZE, (uint64)(p->trapframe),
    80000ed4:	4719                	li	a4,6
    80000ed6:	06093683          	ld	a3,96(s2)
    80000eda:	6605                	lui	a2,0x1
    80000edc:	020005b7          	lui	a1,0x2000
    80000ee0:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000ee2:	05b6                	slli	a1,a1,0xd
    80000ee4:	8526                	mv	a0,s1
    80000ee6:	dd4ff0ef          	jal	800004ba <mappages>
    80000eea:	00054f63          	bltz	a0,80000f08 <proc_pagetable+0x66>
}
    80000eee:	8526                	mv	a0,s1
    80000ef0:	60e2                	ld	ra,24(sp)
    80000ef2:	6442                	ld	s0,16(sp)
    80000ef4:	64a2                	ld	s1,8(sp)
    80000ef6:	6902                	ld	s2,0(sp)
    80000ef8:	6105                	addi	sp,sp,32
    80000efa:	8082                	ret
    uvmfree(pagetable, 0);
    80000efc:	4581                	li	a1,0
    80000efe:	8526                	mv	a0,s1
    80000f00:	94dff0ef          	jal	8000084c <uvmfree>
    return 0;
    80000f04:	4481                	li	s1,0
    80000f06:	b7e5                	j	80000eee <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80000f08:	4681                	li	a3,0
    80000f0a:	4605                	li	a2,1
    80000f0c:	040005b7          	lui	a1,0x4000
    80000f10:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f12:	05b2                	slli	a1,a1,0xc
    80000f14:	8526                	mv	a0,s1
    80000f16:	f6aff0ef          	jal	80000680 <uvmunmap>
    uvmfree(pagetable, 0);
    80000f1a:	4581                	li	a1,0
    80000f1c:	8526                	mv	a0,s1
    80000f1e:	92fff0ef          	jal	8000084c <uvmfree>
    return 0;
    80000f22:	b7cd                	j	80000f04 <proc_pagetable+0x62>

0000000080000f24 <proc_freepagetable>:
{
    80000f24:	1101                	addi	sp,sp,-32
    80000f26:	ec06                	sd	ra,24(sp)
    80000f28:	e822                	sd	s0,16(sp)
    80000f2a:	e426                	sd	s1,8(sp)
    80000f2c:	e04a                	sd	s2,0(sp)
    80000f2e:	1000                	addi	s0,sp,32
    80000f30:	84aa                	mv	s1,a0
    80000f32:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80000f34:	4681                	li	a3,0
    80000f36:	4605                	li	a2,1
    80000f38:	040005b7          	lui	a1,0x4000
    80000f3c:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000f3e:	05b2                	slli	a1,a1,0xc
    80000f40:	f40ff0ef          	jal	80000680 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80000f44:	4681                	li	a3,0
    80000f46:	4605                	li	a2,1
    80000f48:	020005b7          	lui	a1,0x2000
    80000f4c:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000f4e:	05b6                	slli	a1,a1,0xd
    80000f50:	8526                	mv	a0,s1
    80000f52:	f2eff0ef          	jal	80000680 <uvmunmap>
  uvmfree(pagetable, sz);
    80000f56:	85ca                	mv	a1,s2
    80000f58:	8526                	mv	a0,s1
    80000f5a:	8f3ff0ef          	jal	8000084c <uvmfree>
}
    80000f5e:	60e2                	ld	ra,24(sp)
    80000f60:	6442                	ld	s0,16(sp)
    80000f62:	64a2                	ld	s1,8(sp)
    80000f64:	6902                	ld	s2,0(sp)
    80000f66:	6105                	addi	sp,sp,32
    80000f68:	8082                	ret

0000000080000f6a <freeproc>:
{
    80000f6a:	1101                	addi	sp,sp,-32
    80000f6c:	ec06                	sd	ra,24(sp)
    80000f6e:	e822                	sd	s0,16(sp)
    80000f70:	e426                	sd	s1,8(sp)
    80000f72:	1000                	addi	s0,sp,32
    80000f74:	84aa                	mv	s1,a0
  if (p->trapframe)
    80000f76:	7128                	ld	a0,96(a0)
    80000f78:	c119                	beqz	a0,80000f7e <freeproc+0x14>
    kfree((void *)p->trapframe);
    80000f7a:	8a2ff0ef          	jal	8000001c <kfree>
  p->trapframe = 0;
    80000f7e:	0604b023          	sd	zero,96(s1)
  if (p->pagetable)
    80000f82:	68a8                	ld	a0,80(s1)
    80000f84:	c501                	beqz	a0,80000f8c <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80000f86:	64ac                	ld	a1,72(s1)
    80000f88:	f9dff0ef          	jal	80000f24 <proc_freepagetable>
  p->pagetable = 0;
    80000f8c:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80000f90:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80000f94:	0204a823          	sw	zero,48(s1)
  p->name[0] = 0;
    80000f98:	16048023          	sb	zero,352(s1)
  p->chan = 0;
    80000f9c:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80000fa0:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80000fa4:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80000fa8:	0004ac23          	sw	zero,24(s1)
}
    80000fac:	60e2                	ld	ra,24(sp)
    80000fae:	6442                	ld	s0,16(sp)
    80000fb0:	64a2                	ld	s1,8(sp)
    80000fb2:	6105                	addi	sp,sp,32
    80000fb4:	8082                	ret

0000000080000fb6 <allocproc>:
{
    80000fb6:	1101                	addi	sp,sp,-32
    80000fb8:	ec06                	sd	ra,24(sp)
    80000fba:	e822                	sd	s0,16(sp)
    80000fbc:	e426                	sd	s1,8(sp)
    80000fbe:	e04a                	sd	s2,0(sp)
    80000fc0:	1000                	addi	s0,sp,32
  for (p = proc; p < &proc[NPROC]; p++) {
    80000fc2:	00007497          	auipc	s1,0x7
    80000fc6:	e1e48493          	addi	s1,s1,-482 # 80007de0 <proc>
    80000fca:	0000d917          	auipc	s2,0xd
    80000fce:	a1690913          	addi	s2,s2,-1514 # 8000d9e0 <tickslock>
    acquire(&p->lock);
    80000fd2:	8526                	mv	a0,s1
    80000fd4:	341040ef          	jal	80005b14 <acquire>
    if (p->state == UNUSED) {
    80000fd8:	4c9c                	lw	a5,24(s1)
    80000fda:	cb91                	beqz	a5,80000fee <allocproc+0x38>
      release(&p->lock);
    80000fdc:	8526                	mv	a0,s1
    80000fde:	3bb040ef          	jal	80005b98 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80000fe2:	17048493          	addi	s1,s1,368
    80000fe6:	ff2496e3          	bne	s1,s2,80000fd2 <allocproc+0x1c>
  return 0;
    80000fea:	4481                	li	s1,0
    80000fec:	a089                	j	8000102e <allocproc+0x78>
  p->pid = allocpid();
    80000fee:	e77ff0ef          	jal	80000e64 <allocpid>
    80000ff2:	d888                	sw	a0,48(s1)
  p->state = USED;
    80000ff4:	4785                	li	a5,1
    80000ff6:	cc9c                	sw	a5,24(s1)
  if ((p->trapframe = (struct trapframe *)kalloc()) == 0) {
    80000ff8:	90cff0ef          	jal	80000104 <kalloc>
    80000ffc:	892a                	mv	s2,a0
    80000ffe:	f0a8                	sd	a0,96(s1)
    80001000:	cd15                	beqz	a0,8000103c <allocproc+0x86>
  p->pagetable = proc_pagetable(p);
    80001002:	8526                	mv	a0,s1
    80001004:	e9fff0ef          	jal	80000ea2 <proc_pagetable>
    80001008:	892a                	mv	s2,a0
    8000100a:	e8a8                	sd	a0,80(s1)
  if (p->pagetable == 0) {
    8000100c:	c121                	beqz	a0,8000104c <allocproc+0x96>
  memset(&p->context, 0, sizeof(p->context));
    8000100e:	07000613          	li	a2,112
    80001012:	4581                	li	a1,0
    80001014:	06848513          	addi	a0,s1,104
    80001018:	946ff0ef          	jal	8000015e <memset>
  p->context.ra = (uint64)forkret;
    8000101c:	00000797          	auipc	a5,0x0
    80001020:	da278793          	addi	a5,a5,-606 # 80000dbe <forkret>
    80001024:	f4bc                	sd	a5,104(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001026:	60bc                	ld	a5,64(s1)
    80001028:	6705                	lui	a4,0x1
    8000102a:	97ba                	add	a5,a5,a4
    8000102c:	f8bc                	sd	a5,112(s1)
}
    8000102e:	8526                	mv	a0,s1
    80001030:	60e2                	ld	ra,24(sp)
    80001032:	6442                	ld	s0,16(sp)
    80001034:	64a2                	ld	s1,8(sp)
    80001036:	6902                	ld	s2,0(sp)
    80001038:	6105                	addi	sp,sp,32
    8000103a:	8082                	ret
    freeproc(p);
    8000103c:	8526                	mv	a0,s1
    8000103e:	f2dff0ef          	jal	80000f6a <freeproc>
    release(&p->lock);
    80001042:	8526                	mv	a0,s1
    80001044:	355040ef          	jal	80005b98 <release>
    return 0;
    80001048:	84ca                	mv	s1,s2
    8000104a:	b7d5                	j	8000102e <allocproc+0x78>
    freeproc(p);
    8000104c:	8526                	mv	a0,s1
    8000104e:	f1dff0ef          	jal	80000f6a <freeproc>
    release(&p->lock);
    80001052:	8526                	mv	a0,s1
    80001054:	345040ef          	jal	80005b98 <release>
    return 0;
    80001058:	84ca                	mv	s1,s2
    8000105a:	bfd1                	j	8000102e <allocproc+0x78>

000000008000105c <userinit>:
{
    8000105c:	1101                	addi	sp,sp,-32
    8000105e:	ec06                	sd	ra,24(sp)
    80001060:	e822                	sd	s0,16(sp)
    80001062:	e426                	sd	s1,8(sp)
    80001064:	1000                	addi	s0,sp,32
  p = allocproc();
    80001066:	f51ff0ef          	jal	80000fb6 <allocproc>
    8000106a:	84aa                	mv	s1,a0
  initproc = p;
    8000106c:	00007797          	auipc	a5,0x7
    80001070:	90a7b223          	sd	a0,-1788(a5) # 80007970 <initproc>
  p->cwd = namei("/");
    80001074:	00006517          	auipc	a0,0x6
    80001078:	0bc50513          	addi	a0,a0,188 # 80007130 <etext+0x130>
    8000107c:	79b010ef          	jal	80003016 <namei>
    80001080:	14a4bc23          	sd	a0,344(s1)
  p->state = RUNNABLE;
    80001084:	478d                	li	a5,3
    80001086:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001088:	8526                	mv	a0,s1
    8000108a:	30f040ef          	jal	80005b98 <release>
}
    8000108e:	60e2                	ld	ra,24(sp)
    80001090:	6442                	ld	s0,16(sp)
    80001092:	64a2                	ld	s1,8(sp)
    80001094:	6105                	addi	sp,sp,32
    80001096:	8082                	ret

0000000080001098 <growproc>:
{
    80001098:	1101                	addi	sp,sp,-32
    8000109a:	ec06                	sd	ra,24(sp)
    8000109c:	e822                	sd	s0,16(sp)
    8000109e:	e426                	sd	s1,8(sp)
    800010a0:	e04a                	sd	s2,0(sp)
    800010a2:	1000                	addi	s0,sp,32
    800010a4:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800010a6:	ce7ff0ef          	jal	80000d8c <myproc>
    800010aa:	892a                	mv	s2,a0
  sz = p->sz;
    800010ac:	652c                	ld	a1,72(a0)
  if (n > 0) {
    800010ae:	02905b63          	blez	s1,800010e4 <growproc+0x4c>
    if (sz + n > TRAPFRAME) {
    800010b2:	00b48633          	add	a2,s1,a1
    800010b6:	020007b7          	lui	a5,0x2000
    800010ba:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    800010bc:	07b6                	slli	a5,a5,0xd
    800010be:	02c7e163          	bltu	a5,a2,800010e0 <growproc+0x48>
    if ((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    800010c2:	4691                	li	a3,4
    800010c4:	6928                	ld	a0,80(a0)
    800010c6:	e8aff0ef          	jal	80000750 <uvmalloc>
    800010ca:	85aa                	mv	a1,a0
    800010cc:	c911                	beqz	a0,800010e0 <growproc+0x48>
  p->sz = sz;
    800010ce:	04b93423          	sd	a1,72(s2)
  return 0;
    800010d2:	4501                	li	a0,0
}
    800010d4:	60e2                	ld	ra,24(sp)
    800010d6:	6442                	ld	s0,16(sp)
    800010d8:	64a2                	ld	s1,8(sp)
    800010da:	6902                	ld	s2,0(sp)
    800010dc:	6105                	addi	sp,sp,32
    800010de:	8082                	ret
      return -1;
    800010e0:	557d                	li	a0,-1
    800010e2:	bfcd                	j	800010d4 <growproc+0x3c>
  } else if (n < 0) {
    800010e4:	fe04d5e3          	bgez	s1,800010ce <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    800010e8:	00b48633          	add	a2,s1,a1
    800010ec:	6928                	ld	a0,80(a0)
    800010ee:	e1cff0ef          	jal	8000070a <uvmdealloc>
    800010f2:	85aa                	mv	a1,a0
    800010f4:	bfe9                	j	800010ce <growproc+0x36>

00000000800010f6 <kfork>:
{
    800010f6:	7139                	addi	sp,sp,-64
    800010f8:	fc06                	sd	ra,56(sp)
    800010fa:	f822                	sd	s0,48(sp)
    800010fc:	f426                	sd	s1,40(sp)
    800010fe:	e456                	sd	s5,8(sp)
    80001100:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001102:	c8bff0ef          	jal	80000d8c <myproc>
    80001106:	8aaa                	mv	s5,a0
  if ((np = allocproc()) == 0) {
    80001108:	eafff0ef          	jal	80000fb6 <allocproc>
    8000110c:	c92d                	beqz	a0,8000117e <kfork+0x88>
    8000110e:	e852                	sd	s4,16(sp)
    80001110:	8a2a                	mv	s4,a0
  if (uvmcopy(p->pagetable, np->pagetable, p->sz) < 0) {
    80001112:	048ab603          	ld	a2,72(s5)
    80001116:	692c                	ld	a1,80(a0)
    80001118:	050ab503          	ld	a0,80(s5)
    8000111c:	f62ff0ef          	jal	8000087e <uvmcopy>
    80001120:	04054863          	bltz	a0,80001170 <kfork+0x7a>
    80001124:	f04a                	sd	s2,32(sp)
    80001126:	ec4e                	sd	s3,24(sp)
  np->sz = p->sz;
    80001128:	048ab783          	ld	a5,72(s5)
    8000112c:	04fa3423          	sd	a5,72(s4)
  *(np->trapframe) = *(p->trapframe);
    80001130:	060ab683          	ld	a3,96(s5)
    80001134:	87b6                	mv	a5,a3
    80001136:	060a3703          	ld	a4,96(s4)
    8000113a:	12068693          	addi	a3,a3,288
    8000113e:	6388                	ld	a0,0(a5)
    80001140:	678c                	ld	a1,8(a5)
    80001142:	6b90                	ld	a2,16(a5)
    80001144:	e308                	sd	a0,0(a4)
    80001146:	e70c                	sd	a1,8(a4)
    80001148:	eb10                	sd	a2,16(a4)
    8000114a:	6f90                	ld	a2,24(a5)
    8000114c:	ef10                	sd	a2,24(a4)
    8000114e:	02078793          	addi	a5,a5,32
    80001152:	02070713          	addi	a4,a4,32 # 1020 <_entry-0x7fffefe0>
    80001156:	fed794e3          	bne	a5,a3,8000113e <kfork+0x48>
  np->trapframe->a0 = 0;
    8000115a:	060a3783          	ld	a5,96(s4)
    8000115e:	0607b823          	sd	zero,112(a5)
  for (i = 0; i < NOFILE; i++)
    80001162:	0d8a8493          	addi	s1,s5,216
    80001166:	0d8a0913          	addi	s2,s4,216
    8000116a:	158a8993          	addi	s3,s5,344
    8000116e:	a831                	j	8000118a <kfork+0x94>
    freeproc(np);
    80001170:	8552                	mv	a0,s4
    80001172:	df9ff0ef          	jal	80000f6a <freeproc>
    release(&np->lock);
    80001176:	8552                	mv	a0,s4
    80001178:	221040ef          	jal	80005b98 <release>
    return -1;
    8000117c:	6a42                	ld	s4,16(sp)
    return -1;
    8000117e:	54fd                	li	s1,-1
    80001180:	a885                	j	800011f0 <kfork+0xfa>
  for (i = 0; i < NOFILE; i++)
    80001182:	04a1                	addi	s1,s1,8
    80001184:	0921                	addi	s2,s2,8
    80001186:	01348963          	beq	s1,s3,80001198 <kfork+0xa2>
    if (p->ofile[i])
    8000118a:	6088                	ld	a0,0(s1)
    8000118c:	d97d                	beqz	a0,80001182 <kfork+0x8c>
      np->ofile[i] = filedup(p->ofile[i]);
    8000118e:	4d6020ef          	jal	80003664 <filedup>
    80001192:	00a93023          	sd	a0,0(s2)
    80001196:	b7f5                	j	80001182 <kfork+0x8c>
  np->cwd = idup(p->cwd);
    80001198:	158ab503          	ld	a0,344(s5)
    8000119c:	5b0010ef          	jal	8000274c <idup>
    800011a0:	14aa3c23          	sd	a0,344(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    800011a4:	4641                	li	a2,16
    800011a6:	160a8593          	addi	a1,s5,352
    800011aa:	160a0513          	addi	a0,s4,352
    800011ae:	8faff0ef          	jal	800002a8 <safestrcpy>
  pid = np->pid;
    800011b2:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    800011b6:	8552                	mv	a0,s4
    800011b8:	1e1040ef          	jal	80005b98 <release>
  acquire(&wait_lock);
    800011bc:	00007517          	auipc	a0,0x7
    800011c0:	80c50513          	addi	a0,a0,-2036 # 800079c8 <wait_lock>
    800011c4:	151040ef          	jal	80005b14 <acquire>
  np->parent = p;
    800011c8:	035a3c23          	sd	s5,56(s4)
  release(&wait_lock);
    800011cc:	00006517          	auipc	a0,0x6
    800011d0:	7fc50513          	addi	a0,a0,2044 # 800079c8 <wait_lock>
    800011d4:	1c5040ef          	jal	80005b98 <release>
  acquire(&np->lock);
    800011d8:	8552                	mv	a0,s4
    800011da:	13b040ef          	jal	80005b14 <acquire>
  np->state = RUNNABLE;
    800011de:	478d                	li	a5,3
    800011e0:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    800011e4:	8552                	mv	a0,s4
    800011e6:	1b3040ef          	jal	80005b98 <release>
    800011ea:	7902                	ld	s2,32(sp)
    800011ec:	69e2                	ld	s3,24(sp)
    800011ee:	6a42                	ld	s4,16(sp)
}
    800011f0:	8526                	mv	a0,s1
    800011f2:	70e2                	ld	ra,56(sp)
    800011f4:	7442                	ld	s0,48(sp)
    800011f6:	74a2                	ld	s1,40(sp)
    800011f8:	6aa2                	ld	s5,8(sp)
    800011fa:	6121                	addi	sp,sp,64
    800011fc:	8082                	ret

00000000800011fe <scheduler>:
{
    800011fe:	711d                	addi	sp,sp,-96
    80001200:	ec86                	sd	ra,88(sp)
    80001202:	e8a2                	sd	s0,80(sp)
    80001204:	e4a6                	sd	s1,72(sp)
    80001206:	e0ca                	sd	s2,64(sp)
    80001208:	fc4e                	sd	s3,56(sp)
    8000120a:	f852                	sd	s4,48(sp)
    8000120c:	f456                	sd	s5,40(sp)
    8000120e:	f05a                	sd	s6,32(sp)
    80001210:	ec5e                	sd	s7,24(sp)
    80001212:	e862                	sd	s8,16(sp)
    80001214:	e466                	sd	s9,8(sp)
    80001216:	1080                	addi	s0,sp,96
    80001218:	8792                	mv	a5,tp
  int id = r_tp();
    8000121a:	2781                	sext.w	a5,a5
  c->proc = 0;
    8000121c:	00779693          	slli	a3,a5,0x7
    80001220:	00006717          	auipc	a4,0x6
    80001224:	79070713          	addi	a4,a4,1936 # 800079b0 <pid_lock>
    80001228:	9736                	add	a4,a4,a3
    8000122a:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    8000122e:	00006a97          	auipc	s5,0x6
    80001232:	7baa8a93          	addi	s5,s5,1978 # 800079e8 <cpus+0x8>
    80001236:	9ab6                	add	s5,s5,a3
        p->state = RUNNING;
    80001238:	4c11                	li	s8,4
        c->proc = p;
    8000123a:	00006b17          	auipc	s6,0x6
    8000123e:	776b0b13          	addi	s6,s6,1910 # 800079b0 <pid_lock>
    80001242:	8a3a                	mv	s4,a4
        found = 1;
    80001244:	4b85                	li	s7,1
    80001246:	a0a9                	j	80001290 <scheduler+0x92>
      release(&p->lock);
    80001248:	8526                	mv	a0,s1
    8000124a:	14f040ef          	jal	80005b98 <release>
    for (p = proc; p < &proc[NPROC]; p++) {
    8000124e:	17048493          	addi	s1,s1,368
    80001252:	03248b63          	beq	s1,s2,80001288 <scheduler+0x8a>
      acquire(&p->lock);
    80001256:	8526                	mv	a0,s1
    80001258:	0bd040ef          	jal	80005b14 <acquire>
      if (p->state == RUNNABLE) {
    8000125c:	4c9c                	lw	a5,24(s1)
    8000125e:	ff3795e3          	bne	a5,s3,80001248 <scheduler+0x4a>
        p->state = RUNNING;
    80001262:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001266:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    8000126a:	06848593          	addi	a1,s1,104
    8000126e:	8556                	mv	a0,s5
    80001270:	5e6000ef          	jal	80001856 <swtch>
    80001274:	8792                	mv	a5,tp
        mycpu()->intena = 0;
    80001276:	2781                	sext.w	a5,a5
    80001278:	079e                	slli	a5,a5,0x7
    8000127a:	97da                	add	a5,a5,s6
    8000127c:	0a07a623          	sw	zero,172(a5)
        c->proc = 0;
    80001280:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001284:	8cde                	mv	s9,s7
    80001286:	b7c9                	j	80001248 <scheduler+0x4a>
    if (found == 0) {
    80001288:	000c9463          	bnez	s9,80001290 <scheduler+0x92>
      asm volatile("wfi");
    8000128c:	10500073          	wfi
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001290:	10016073          	csrsi	sstatus,2
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    80001294:	10017073          	csrci	sstatus,2
    int found = 0;
    80001298:	4c81                	li	s9,0
    for (p = proc; p < &proc[NPROC]; p++) {
    8000129a:	00007497          	auipc	s1,0x7
    8000129e:	b4648493          	addi	s1,s1,-1210 # 80007de0 <proc>
      if (p->state == RUNNABLE) {
    800012a2:	498d                	li	s3,3
    for (p = proc; p < &proc[NPROC]; p++) {
    800012a4:	0000c917          	auipc	s2,0xc
    800012a8:	73c90913          	addi	s2,s2,1852 # 8000d9e0 <tickslock>
    800012ac:	b76d                	j	80001256 <scheduler+0x58>

00000000800012ae <sched>:
{
    800012ae:	7179                	addi	sp,sp,-48
    800012b0:	f406                	sd	ra,40(sp)
    800012b2:	f022                	sd	s0,32(sp)
    800012b4:	ec26                	sd	s1,24(sp)
    800012b6:	e84a                	sd	s2,16(sp)
    800012b8:	e44e                	sd	s3,8(sp)
    800012ba:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    800012bc:	ad1ff0ef          	jal	80000d8c <myproc>
    800012c0:	84aa                	mv	s1,a0
  if (!holding(&p->lock))
    800012c2:	7ec040ef          	jal	80005aae <holding>
    800012c6:	c92d                	beqz	a0,80001338 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r"(x));
    800012c8:	8792                	mv	a5,tp
  if (mycpu()->noff != 1)
    800012ca:	2781                	sext.w	a5,a5
    800012cc:	079e                	slli	a5,a5,0x7
    800012ce:	00006717          	auipc	a4,0x6
    800012d2:	6e270713          	addi	a4,a4,1762 # 800079b0 <pid_lock>
    800012d6:	97ba                	add	a5,a5,a4
    800012d8:	0a87a703          	lw	a4,168(a5)
    800012dc:	4785                	li	a5,1
    800012de:	06f71363          	bne	a4,a5,80001344 <sched+0x96>
  if (p->state == RUNNING)
    800012e2:	4c98                	lw	a4,24(s1)
    800012e4:	4791                	li	a5,4
    800012e6:	06f70563          	beq	a4,a5,80001350 <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    800012ea:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    800012ee:	8b89                	andi	a5,a5,2
  if (intr_get())
    800012f0:	e7b5                	bnez	a5,8000135c <sched+0xae>
  asm volatile("mv %0, tp" : "=r"(x));
    800012f2:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    800012f4:	00006917          	auipc	s2,0x6
    800012f8:	6bc90913          	addi	s2,s2,1724 # 800079b0 <pid_lock>
    800012fc:	2781                	sext.w	a5,a5
    800012fe:	079e                	slli	a5,a5,0x7
    80001300:	97ca                	add	a5,a5,s2
    80001302:	0ac7a983          	lw	s3,172(a5)
    80001306:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001308:	2781                	sext.w	a5,a5
    8000130a:	079e                	slli	a5,a5,0x7
    8000130c:	00006597          	auipc	a1,0x6
    80001310:	6dc58593          	addi	a1,a1,1756 # 800079e8 <cpus+0x8>
    80001314:	95be                	add	a1,a1,a5
    80001316:	06848513          	addi	a0,s1,104
    8000131a:	53c000ef          	jal	80001856 <swtch>
    8000131e:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80001320:	2781                	sext.w	a5,a5
    80001322:	079e                	slli	a5,a5,0x7
    80001324:	993e                	add	s2,s2,a5
    80001326:	0b392623          	sw	s3,172(s2)
}
    8000132a:	70a2                	ld	ra,40(sp)
    8000132c:	7402                	ld	s0,32(sp)
    8000132e:	64e2                	ld	s1,24(sp)
    80001330:	6942                	ld	s2,16(sp)
    80001332:	69a2                	ld	s3,8(sp)
    80001334:	6145                	addi	sp,sp,48
    80001336:	8082                	ret
    panic("sched p->lock");
    80001338:	00006517          	auipc	a0,0x6
    8000133c:	e0050513          	addi	a0,a0,-512 # 80007138 <etext+0x138>
    80001340:	566040ef          	jal	800058a6 <panic>
    panic("sched locks");
    80001344:	00006517          	auipc	a0,0x6
    80001348:	e0450513          	addi	a0,a0,-508 # 80007148 <etext+0x148>
    8000134c:	55a040ef          	jal	800058a6 <panic>
    panic("sched RUNNING");
    80001350:	00006517          	auipc	a0,0x6
    80001354:	e0850513          	addi	a0,a0,-504 # 80007158 <etext+0x158>
    80001358:	54e040ef          	jal	800058a6 <panic>
    panic("sched interruptible");
    8000135c:	00006517          	auipc	a0,0x6
    80001360:	e0c50513          	addi	a0,a0,-500 # 80007168 <etext+0x168>
    80001364:	542040ef          	jal	800058a6 <panic>

0000000080001368 <yield>:
{
    80001368:	1101                	addi	sp,sp,-32
    8000136a:	ec06                	sd	ra,24(sp)
    8000136c:	e822                	sd	s0,16(sp)
    8000136e:	e426                	sd	s1,8(sp)
    80001370:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    80001372:	a1bff0ef          	jal	80000d8c <myproc>
    80001376:	84aa                	mv	s1,a0
  acquire(&p->lock);
    80001378:	79c040ef          	jal	80005b14 <acquire>
  p->state = RUNNABLE;
    8000137c:	478d                	li	a5,3
    8000137e:	cc9c                	sw	a5,24(s1)
  sched();
    80001380:	f2fff0ef          	jal	800012ae <sched>
  release(&p->lock);
    80001384:	8526                	mv	a0,s1
    80001386:	013040ef          	jal	80005b98 <release>
}
    8000138a:	60e2                	ld	ra,24(sp)
    8000138c:	6442                	ld	s0,16(sp)
    8000138e:	64a2                	ld	s1,8(sp)
    80001390:	6105                	addi	sp,sp,32
    80001392:	8082                	ret

0000000080001394 <sleep_prepare>:

// Register current process as waiting for wakeups on chan.
void
sleep_prepare(void *chan)
{
    80001394:	1101                	addi	sp,sp,-32
    80001396:	ec06                	sd	ra,24(sp)
    80001398:	e822                	sd	s0,16(sp)
    8000139a:	e426                	sd	s1,8(sp)
    8000139c:	e04a                	sd	s2,0(sp)
    8000139e:	1000                	addi	s0,sp,32
    800013a0:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    800013a2:	9ebff0ef          	jal	80000d8c <myproc>
    800013a6:	892a                	mv	s2,a0

  acquire(&p->lock);
    800013a8:	76c040ef          	jal	80005b14 <acquire>
  if (chan == 0)
    800013ac:	cc81                	beqz	s1,800013c4 <sleep_prepare+0x30>
    panic("sleep_prepare: zero chan");
  p->chan = chan;
    800013ae:	02993023          	sd	s1,32(s2)
  release(&p->lock);
    800013b2:	854a                	mv	a0,s2
    800013b4:	7e4040ef          	jal	80005b98 <release>
}
    800013b8:	60e2                	ld	ra,24(sp)
    800013ba:	6442                	ld	s0,16(sp)
    800013bc:	64a2                	ld	s1,8(sp)
    800013be:	6902                	ld	s2,0(sp)
    800013c0:	6105                	addi	sp,sp,32
    800013c2:	8082                	ret
    panic("sleep_prepare: zero chan");
    800013c4:	00006517          	auipc	a0,0x6
    800013c8:	dbc50513          	addi	a0,a0,-580 # 80007180 <etext+0x180>
    800013cc:	4da040ef          	jal	800058a6 <panic>

00000000800013d0 <sleep>:
// Put the thread to sleep.  Assumes sleep_prepare() was called before.
// If the channel registered by sleep_prepare() has been woken up in
// the meantime, do not go to sleep, and instead return immediately.
void
sleep(void)
{
    800013d0:	1101                	addi	sp,sp,-32
    800013d2:	ec06                	sd	ra,24(sp)
    800013d4:	e822                	sd	s0,16(sp)
    800013d6:	e426                	sd	s1,8(sp)
    800013d8:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800013da:	9b3ff0ef          	jal	80000d8c <myproc>
    800013de:	84aa                	mv	s1,a0

  acquire(&p->lock);
    800013e0:	734040ef          	jal	80005b14 <acquire>
  if (p->chan != 0) {
    800013e4:	709c                	ld	a5,32(s1)
    800013e6:	c789                	beqz	a5,800013f0 <sleep+0x20>
    p->state = SLEEPING;
    800013e8:	4789                	li	a5,2
    800013ea:	cc9c                	sw	a5,24(s1)
    sched();
    800013ec:	ec3ff0ef          	jal	800012ae <sched>
  }
  release(&p->lock);
    800013f0:	8526                	mv	a0,s1
    800013f2:	7a6040ef          	jal	80005b98 <release>
}
    800013f6:	60e2                	ld	ra,24(sp)
    800013f8:	6442                	ld	s0,16(sp)
    800013fa:	64a2                	ld	s1,8(sp)
    800013fc:	6105                	addi	sp,sp,32
    800013fe:	8082                	ret

0000000080001400 <wakeup>:

// Wake up all processes sleeping on channel chan.
void
wakeup(void *chan)
{
    80001400:	7139                	addi	sp,sp,-64
    80001402:	fc06                	sd	ra,56(sp)
    80001404:	f822                	sd	s0,48(sp)
    80001406:	f426                	sd	s1,40(sp)
    80001408:	f04a                	sd	s2,32(sp)
    8000140a:	ec4e                	sd	s3,24(sp)
    8000140c:	e852                	sd	s4,16(sp)
    8000140e:	e456                	sd	s5,8(sp)
    80001410:	0080                	addi	s0,sp,64
    80001412:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001414:	00007497          	auipc	s1,0x7
    80001418:	9cc48493          	addi	s1,s1,-1588 # 80007de0 <proc>
      // signal that the wakeup happened by clearing p->chan.
      p->chan = 0;

      // If this waiting process has gotten so far as to actually
      // go to sleep, also set it back to RUNNING.
      if (p->state == SLEEPING) {
    8000141c:	4a09                	li	s4,2
        p->state = RUNNABLE;
    8000141e:	4a8d                	li	s5,3
  for (p = proc; p < &proc[NPROC]; p++) {
    80001420:	0000c997          	auipc	s3,0xc
    80001424:	5c098993          	addi	s3,s3,1472 # 8000d9e0 <tickslock>
    80001428:	a801                	j	80001438 <wakeup+0x38>
      }
    }
    release(&p->lock);
    8000142a:	8526                	mv	a0,s1
    8000142c:	76c040ef          	jal	80005b98 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001430:	17048493          	addi	s1,s1,368
    80001434:	03348063          	beq	s1,s3,80001454 <wakeup+0x54>
    acquire(&p->lock);
    80001438:	8526                	mv	a0,s1
    8000143a:	6da040ef          	jal	80005b14 <acquire>
    if (p->chan == chan) {
    8000143e:	709c                	ld	a5,32(s1)
    80001440:	ff2795e3          	bne	a5,s2,8000142a <wakeup+0x2a>
      p->chan = 0;
    80001444:	0204b023          	sd	zero,32(s1)
      if (p->state == SLEEPING) {
    80001448:	4c9c                	lw	a5,24(s1)
    8000144a:	ff4790e3          	bne	a5,s4,8000142a <wakeup+0x2a>
        p->state = RUNNABLE;
    8000144e:	0154ac23          	sw	s5,24(s1)
    80001452:	bfe1                	j	8000142a <wakeup+0x2a>
  }
}
    80001454:	70e2                	ld	ra,56(sp)
    80001456:	7442                	ld	s0,48(sp)
    80001458:	74a2                	ld	s1,40(sp)
    8000145a:	7902                	ld	s2,32(sp)
    8000145c:	69e2                	ld	s3,24(sp)
    8000145e:	6a42                	ld	s4,16(sp)
    80001460:	6aa2                	ld	s5,8(sp)
    80001462:	6121                	addi	sp,sp,64
    80001464:	8082                	ret

0000000080001466 <reparent>:
{
    80001466:	7179                	addi	sp,sp,-48
    80001468:	f406                	sd	ra,40(sp)
    8000146a:	f022                	sd	s0,32(sp)
    8000146c:	ec26                	sd	s1,24(sp)
    8000146e:	e84a                	sd	s2,16(sp)
    80001470:	e44e                	sd	s3,8(sp)
    80001472:	e052                	sd	s4,0(sp)
    80001474:	1800                	addi	s0,sp,48
    80001476:	892a                	mv	s2,a0
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001478:	00007497          	auipc	s1,0x7
    8000147c:	96848493          	addi	s1,s1,-1688 # 80007de0 <proc>
      pp->parent = initproc;
    80001480:	00006a17          	auipc	s4,0x6
    80001484:	4f0a0a13          	addi	s4,s4,1264 # 80007970 <initproc>
  for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001488:	0000c997          	auipc	s3,0xc
    8000148c:	55898993          	addi	s3,s3,1368 # 8000d9e0 <tickslock>
    80001490:	a029                	j	8000149a <reparent+0x34>
    80001492:	17048493          	addi	s1,s1,368
    80001496:	01348b63          	beq	s1,s3,800014ac <reparent+0x46>
    if (pp->parent == p) {
    8000149a:	7c9c                	ld	a5,56(s1)
    8000149c:	ff279be3          	bne	a5,s2,80001492 <reparent+0x2c>
      pp->parent = initproc;
    800014a0:	000a3503          	ld	a0,0(s4)
    800014a4:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800014a6:	f5bff0ef          	jal	80001400 <wakeup>
    800014aa:	b7e5                	j	80001492 <reparent+0x2c>
}
    800014ac:	70a2                	ld	ra,40(sp)
    800014ae:	7402                	ld	s0,32(sp)
    800014b0:	64e2                	ld	s1,24(sp)
    800014b2:	6942                	ld	s2,16(sp)
    800014b4:	69a2                	ld	s3,8(sp)
    800014b6:	6a02                	ld	s4,0(sp)
    800014b8:	6145                	addi	sp,sp,48
    800014ba:	8082                	ret

00000000800014bc <kexit>:
{
    800014bc:	7179                	addi	sp,sp,-48
    800014be:	f406                	sd	ra,40(sp)
    800014c0:	f022                	sd	s0,32(sp)
    800014c2:	ec26                	sd	s1,24(sp)
    800014c4:	e84a                	sd	s2,16(sp)
    800014c6:	e44e                	sd	s3,8(sp)
    800014c8:	e052                	sd	s4,0(sp)
    800014ca:	1800                	addi	s0,sp,48
    800014cc:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800014ce:	8bfff0ef          	jal	80000d8c <myproc>
    800014d2:	89aa                	mv	s3,a0
  if (p == initproc)
    800014d4:	00006797          	auipc	a5,0x6
    800014d8:	49c7b783          	ld	a5,1180(a5) # 80007970 <initproc>
    800014dc:	0d850493          	addi	s1,a0,216
    800014e0:	15850913          	addi	s2,a0,344
    800014e4:	00a79b63          	bne	a5,a0,800014fa <kexit+0x3e>
    panic("init exiting");
    800014e8:	00006517          	auipc	a0,0x6
    800014ec:	cb850513          	addi	a0,a0,-840 # 800071a0 <etext+0x1a0>
    800014f0:	3b6040ef          	jal	800058a6 <panic>
  for (int fd = 0; fd < NOFILE; fd++) {
    800014f4:	04a1                	addi	s1,s1,8
    800014f6:	01248963          	beq	s1,s2,80001508 <kexit+0x4c>
    if (p->ofile[fd]) {
    800014fa:	6088                	ld	a0,0(s1)
    800014fc:	dd65                	beqz	a0,800014f4 <kexit+0x38>
      fileclose(f);
    800014fe:	1ac020ef          	jal	800036aa <fileclose>
      p->ofile[fd] = 0;
    80001502:	0004b023          	sd	zero,0(s1)
    80001506:	b7fd                	j	800014f4 <kexit+0x38>
  begin_op();
    80001508:	4ed010ef          	jal	800031f4 <begin_op>
  iput(p->cwd);
    8000150c:	1589b503          	ld	a0,344(s3)
    80001510:	3f4010ef          	jal	80002904 <iput>
  end_op();
    80001514:	56d010ef          	jal	80003280 <end_op>
  p->cwd = 0;
    80001518:	1409bc23          	sd	zero,344(s3)
  acquire(&wait_lock);
    8000151c:	00006517          	auipc	a0,0x6
    80001520:	4ac50513          	addi	a0,a0,1196 # 800079c8 <wait_lock>
    80001524:	5f0040ef          	jal	80005b14 <acquire>
  reparent(p);
    80001528:	854e                	mv	a0,s3
    8000152a:	f3dff0ef          	jal	80001466 <reparent>
  wakeup(p->parent);
    8000152e:	0389b503          	ld	a0,56(s3)
    80001532:	ecfff0ef          	jal	80001400 <wakeup>
  acquire(&p->lock);
    80001536:	854e                	mv	a0,s3
    80001538:	5dc040ef          	jal	80005b14 <acquire>
  p->xstate = status;
    8000153c:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    80001540:	4795                	li	a5,5
    80001542:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80001546:	00006517          	auipc	a0,0x6
    8000154a:	48250513          	addi	a0,a0,1154 # 800079c8 <wait_lock>
    8000154e:	64a040ef          	jal	80005b98 <release>
  sched();
    80001552:	d5dff0ef          	jal	800012ae <sched>
  panic("zombie exit");
    80001556:	00006517          	auipc	a0,0x6
    8000155a:	c5a50513          	addi	a0,a0,-934 # 800071b0 <etext+0x1b0>
    8000155e:	348040ef          	jal	800058a6 <panic>

0000000080001562 <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    80001562:	7179                	addi	sp,sp,-48
    80001564:	f406                	sd	ra,40(sp)
    80001566:	f022                	sd	s0,32(sp)
    80001568:	ec26                	sd	s1,24(sp)
    8000156a:	e84a                	sd	s2,16(sp)
    8000156c:	e44e                	sd	s3,8(sp)
    8000156e:	1800                	addi	s0,sp,48
    80001570:	892a                	mv	s2,a0
  struct proc *p;

  for (p = proc; p < &proc[NPROC]; p++) {
    80001572:	00007497          	auipc	s1,0x7
    80001576:	86e48493          	addi	s1,s1,-1938 # 80007de0 <proc>
    8000157a:	0000c997          	auipc	s3,0xc
    8000157e:	46698993          	addi	s3,s3,1126 # 8000d9e0 <tickslock>
    acquire(&p->lock);
    80001582:	8526                	mv	a0,s1
    80001584:	590040ef          	jal	80005b14 <acquire>
    if (p->pid == pid) {
    80001588:	589c                	lw	a5,48(s1)
    8000158a:	01278b63          	beq	a5,s2,800015a0 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    8000158e:	8526                	mv	a0,s1
    80001590:	608040ef          	jal	80005b98 <release>
  for (p = proc; p < &proc[NPROC]; p++) {
    80001594:	17048493          	addi	s1,s1,368
    80001598:	ff3495e3          	bne	s1,s3,80001582 <kkill+0x20>
  }
  return -1;
    8000159c:	557d                	li	a0,-1
    8000159e:	a819                	j	800015b4 <kkill+0x52>
      p->killed = 1;
    800015a0:	4785                	li	a5,1
    800015a2:	d49c                	sw	a5,40(s1)
      if (p->state == SLEEPING) {
    800015a4:	4c98                	lw	a4,24(s1)
    800015a6:	4789                	li	a5,2
    800015a8:	00f70d63          	beq	a4,a5,800015c2 <kkill+0x60>
      release(&p->lock);
    800015ac:	8526                	mv	a0,s1
    800015ae:	5ea040ef          	jal	80005b98 <release>
      return 0;
    800015b2:	4501                	li	a0,0
}
    800015b4:	70a2                	ld	ra,40(sp)
    800015b6:	7402                	ld	s0,32(sp)
    800015b8:	64e2                	ld	s1,24(sp)
    800015ba:	6942                	ld	s2,16(sp)
    800015bc:	69a2                	ld	s3,8(sp)
    800015be:	6145                	addi	sp,sp,48
    800015c0:	8082                	ret
        p->state = RUNNABLE;
    800015c2:	478d                	li	a5,3
    800015c4:	cc9c                	sw	a5,24(s1)
    800015c6:	b7dd                	j	800015ac <kkill+0x4a>

00000000800015c8 <setkilled>:

void
setkilled(struct proc *p)
{
    800015c8:	1101                	addi	sp,sp,-32
    800015ca:	ec06                	sd	ra,24(sp)
    800015cc:	e822                	sd	s0,16(sp)
    800015ce:	e426                	sd	s1,8(sp)
    800015d0:	1000                	addi	s0,sp,32
    800015d2:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800015d4:	540040ef          	jal	80005b14 <acquire>
  p->killed = 1;
    800015d8:	4785                	li	a5,1
    800015da:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800015dc:	8526                	mv	a0,s1
    800015de:	5ba040ef          	jal	80005b98 <release>
}
    800015e2:	60e2                	ld	ra,24(sp)
    800015e4:	6442                	ld	s0,16(sp)
    800015e6:	64a2                	ld	s1,8(sp)
    800015e8:	6105                	addi	sp,sp,32
    800015ea:	8082                	ret

00000000800015ec <killed>:

int
killed(struct proc *p)
{
    800015ec:	1101                	addi	sp,sp,-32
    800015ee:	ec06                	sd	ra,24(sp)
    800015f0:	e822                	sd	s0,16(sp)
    800015f2:	e426                	sd	s1,8(sp)
    800015f4:	e04a                	sd	s2,0(sp)
    800015f6:	1000                	addi	s0,sp,32
    800015f8:	84aa                	mv	s1,a0
  int k;

  acquire(&p->lock);
    800015fa:	51a040ef          	jal	80005b14 <acquire>
  k = p->killed;
    800015fe:	549c                	lw	a5,40(s1)
    80001600:	893e                	mv	s2,a5
  release(&p->lock);
    80001602:	8526                	mv	a0,s1
    80001604:	594040ef          	jal	80005b98 <release>
  return k;
}
    80001608:	854a                	mv	a0,s2
    8000160a:	60e2                	ld	ra,24(sp)
    8000160c:	6442                	ld	s0,16(sp)
    8000160e:	64a2                	ld	s1,8(sp)
    80001610:	6902                	ld	s2,0(sp)
    80001612:	6105                	addi	sp,sp,32
    80001614:	8082                	ret

0000000080001616 <kwait>:
{
    80001616:	715d                	addi	sp,sp,-80
    80001618:	e486                	sd	ra,72(sp)
    8000161a:	e0a2                	sd	s0,64(sp)
    8000161c:	fc26                	sd	s1,56(sp)
    8000161e:	f84a                	sd	s2,48(sp)
    80001620:	f44e                	sd	s3,40(sp)
    80001622:	f052                	sd	s4,32(sp)
    80001624:	ec56                	sd	s5,24(sp)
    80001626:	e85a                	sd	s6,16(sp)
    80001628:	e45e                	sd	s7,8(sp)
    8000162a:	0880                	addi	s0,sp,80
    8000162c:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    8000162e:	f5eff0ef          	jal	80000d8c <myproc>
    80001632:	892a                	mv	s2,a0
  acquire(&wait_lock);
    80001634:	00006517          	auipc	a0,0x6
    80001638:	39450513          	addi	a0,a0,916 # 800079c8 <wait_lock>
    8000163c:	4d8040ef          	jal	80005b14 <acquire>
        if (pp->state == ZOMBIE) {
    80001640:	4a15                	li	s4,5
        havekids = 1;
    80001642:	4a85                	li	s5,1
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001644:	0000c997          	auipc	s3,0xc
    80001648:	39c98993          	addi	s3,s3,924 # 8000d9e0 <tickslock>
    release(&wait_lock);
    8000164c:	00006b17          	auipc	s6,0x6
    80001650:	37cb0b13          	addi	s6,s6,892 # 800079c8 <wait_lock>
    80001654:	a07d                	j	80001702 <kwait+0xec>
          pid = pp->pid;
    80001656:	0304a983          	lw	s3,48(s1)
          if (addr != 0 &&
    8000165a:	000b8e63          	beqz	s7,80001676 <kwait+0x60>
              copyout(p->pagetable, p->sz, addr, (char *)&pp->xstate,
    8000165e:	4711                	li	a4,4
    80001660:	02c48693          	addi	a3,s1,44
    80001664:	865e                	mv	a2,s7
    80001666:	04893583          	ld	a1,72(s2)
    8000166a:	05093503          	ld	a0,80(s2)
    8000166e:	b68ff0ef          	jal	800009d6 <copyout>
          if (addr != 0 &&
    80001672:	02054c63          	bltz	a0,800016aa <kwait+0x94>
          pp->parent = 0;
    80001676:	0204bc23          	sd	zero,56(s1)
          freeproc(pp);
    8000167a:	8526                	mv	a0,s1
    8000167c:	8efff0ef          	jal	80000f6a <freeproc>
          release(&pp->lock);
    80001680:	8526                	mv	a0,s1
    80001682:	516040ef          	jal	80005b98 <release>
          release(&wait_lock);
    80001686:	00006517          	auipc	a0,0x6
    8000168a:	34250513          	addi	a0,a0,834 # 800079c8 <wait_lock>
    8000168e:	50a040ef          	jal	80005b98 <release>
}
    80001692:	854e                	mv	a0,s3
    80001694:	60a6                	ld	ra,72(sp)
    80001696:	6406                	ld	s0,64(sp)
    80001698:	74e2                	ld	s1,56(sp)
    8000169a:	7942                	ld	s2,48(sp)
    8000169c:	79a2                	ld	s3,40(sp)
    8000169e:	7a02                	ld	s4,32(sp)
    800016a0:	6ae2                	ld	s5,24(sp)
    800016a2:	6b42                	ld	s6,16(sp)
    800016a4:	6ba2                	ld	s7,8(sp)
    800016a6:	6161                	addi	sp,sp,80
    800016a8:	8082                	ret
            release(&pp->lock);
    800016aa:	8526                	mv	a0,s1
    800016ac:	4ec040ef          	jal	80005b98 <release>
            release(&wait_lock);
    800016b0:	00006517          	auipc	a0,0x6
    800016b4:	31850513          	addi	a0,a0,792 # 800079c8 <wait_lock>
    800016b8:	4e0040ef          	jal	80005b98 <release>
            return -1;
    800016bc:	a8b9                	j	8000171a <kwait+0x104>
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    800016be:	17048493          	addi	s1,s1,368
    800016c2:	03348063          	beq	s1,s3,800016e2 <kwait+0xcc>
      if (pp->parent == p) {
    800016c6:	7c9c                	ld	a5,56(s1)
    800016c8:	ff279be3          	bne	a5,s2,800016be <kwait+0xa8>
        acquire(&pp->lock);
    800016cc:	8526                	mv	a0,s1
    800016ce:	446040ef          	jal	80005b14 <acquire>
        if (pp->state == ZOMBIE) {
    800016d2:	4c9c                	lw	a5,24(s1)
    800016d4:	f94781e3          	beq	a5,s4,80001656 <kwait+0x40>
        release(&pp->lock);
    800016d8:	8526                	mv	a0,s1
    800016da:	4be040ef          	jal	80005b98 <release>
        havekids = 1;
    800016de:	8756                	mv	a4,s5
    800016e0:	bff9                	j	800016be <kwait+0xa8>
    if (!havekids || killed(p)) {
    800016e2:	c715                	beqz	a4,8000170e <kwait+0xf8>
    800016e4:	854a                	mv	a0,s2
    800016e6:	f07ff0ef          	jal	800015ec <killed>
    800016ea:	e115                	bnez	a0,8000170e <kwait+0xf8>
    sleep_prepare(p); //DOC: wait-sleep
    800016ec:	854a                	mv	a0,s2
    800016ee:	ca7ff0ef          	jal	80001394 <sleep_prepare>
    release(&wait_lock);
    800016f2:	855a                	mv	a0,s6
    800016f4:	4a4040ef          	jal	80005b98 <release>
    sleep();
    800016f8:	cd9ff0ef          	jal	800013d0 <sleep>
    acquire(&wait_lock);
    800016fc:	855a                	mv	a0,s6
    800016fe:	416040ef          	jal	80005b14 <acquire>
    havekids = 0;
    80001702:	4701                	li	a4,0
    for (pp = proc; pp < &proc[NPROC]; pp++) {
    80001704:	00006497          	auipc	s1,0x6
    80001708:	6dc48493          	addi	s1,s1,1756 # 80007de0 <proc>
    8000170c:	bf6d                	j	800016c6 <kwait+0xb0>
      release(&wait_lock);
    8000170e:	00006517          	auipc	a0,0x6
    80001712:	2ba50513          	addi	a0,a0,698 # 800079c8 <wait_lock>
    80001716:	482040ef          	jal	80005b98 <release>
            return -1;
    8000171a:	59fd                	li	s3,-1
    8000171c:	bf9d                	j	80001692 <kwait+0x7c>

000000008000171e <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    8000171e:	7179                	addi	sp,sp,-48
    80001720:	f406                	sd	ra,40(sp)
    80001722:	f022                	sd	s0,32(sp)
    80001724:	ec26                	sd	s1,24(sp)
    80001726:	e84a                	sd	s2,16(sp)
    80001728:	e44e                	sd	s3,8(sp)
    8000172a:	e052                	sd	s4,0(sp)
    8000172c:	1800                	addi	s0,sp,48
    8000172e:	84aa                	mv	s1,a0
    80001730:	8a2e                	mv	s4,a1
    80001732:	89b2                	mv	s3,a2
    80001734:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80001736:	e56ff0ef          	jal	80000d8c <myproc>
  if (user_dst) {
    8000173a:	c085                	beqz	s1,8000175a <either_copyout+0x3c>
    return copyout(p->pagetable, p->sz, dst, src, len);
    8000173c:	874a                	mv	a4,s2
    8000173e:	86ce                	mv	a3,s3
    80001740:	8652                	mv	a2,s4
    80001742:	652c                	ld	a1,72(a0)
    80001744:	6928                	ld	a0,80(a0)
    80001746:	a90ff0ef          	jal	800009d6 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    8000174a:	70a2                	ld	ra,40(sp)
    8000174c:	7402                	ld	s0,32(sp)
    8000174e:	64e2                	ld	s1,24(sp)
    80001750:	6942                	ld	s2,16(sp)
    80001752:	69a2                	ld	s3,8(sp)
    80001754:	6a02                	ld	s4,0(sp)
    80001756:	6145                	addi	sp,sp,48
    80001758:	8082                	ret
    memmove((char *)dst, src, len);
    8000175a:	0009061b          	sext.w	a2,s2
    8000175e:	85ce                	mv	a1,s3
    80001760:	8552                	mv	a0,s4
    80001762:	a59fe0ef          	jal	800001ba <memmove>
    return 0;
    80001766:	8526                	mv	a0,s1
    80001768:	b7cd                	j	8000174a <either_copyout+0x2c>

000000008000176a <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000176a:	7179                	addi	sp,sp,-48
    8000176c:	f406                	sd	ra,40(sp)
    8000176e:	f022                	sd	s0,32(sp)
    80001770:	ec26                	sd	s1,24(sp)
    80001772:	e84a                	sd	s2,16(sp)
    80001774:	e44e                	sd	s3,8(sp)
    80001776:	e052                	sd	s4,0(sp)
    80001778:	1800                	addi	s0,sp,48
    8000177a:	8a2a                	mv	s4,a0
    8000177c:	84ae                	mv	s1,a1
    8000177e:	89b2                	mv	s3,a2
    80001780:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80001782:	e0aff0ef          	jal	80000d8c <myproc>
  if (user_src) {
    80001786:	c085                	beqz	s1,800017a6 <either_copyin+0x3c>
    return copyin(p->pagetable, p->sz, dst, src, len);
    80001788:	874a                	mv	a4,s2
    8000178a:	86ce                	mv	a3,s3
    8000178c:	8652                	mv	a2,s4
    8000178e:	652c                	ld	a1,72(a0)
    80001790:	6928                	ld	a0,80(a0)
    80001792:	b04ff0ef          	jal	80000a96 <copyin>
  } else {
    memmove(dst, (char *)src, len);
    return 0;
  }
}
    80001796:	70a2                	ld	ra,40(sp)
    80001798:	7402                	ld	s0,32(sp)
    8000179a:	64e2                	ld	s1,24(sp)
    8000179c:	6942                	ld	s2,16(sp)
    8000179e:	69a2                	ld	s3,8(sp)
    800017a0:	6a02                	ld	s4,0(sp)
    800017a2:	6145                	addi	sp,sp,48
    800017a4:	8082                	ret
    memmove(dst, (char *)src, len);
    800017a6:	0009061b          	sext.w	a2,s2
    800017aa:	85ce                	mv	a1,s3
    800017ac:	8552                	mv	a0,s4
    800017ae:	a0dfe0ef          	jal	800001ba <memmove>
    return 0;
    800017b2:	8526                	mv	a0,s1
    800017b4:	b7cd                	j	80001796 <either_copyin+0x2c>

00000000800017b6 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800017b6:	715d                	addi	sp,sp,-80
    800017b8:	e486                	sd	ra,72(sp)
    800017ba:	e0a2                	sd	s0,64(sp)
    800017bc:	fc26                	sd	s1,56(sp)
    800017be:	f84a                	sd	s2,48(sp)
    800017c0:	f44e                	sd	s3,40(sp)
    800017c2:	f052                	sd	s4,32(sp)
    800017c4:	ec56                	sd	s5,24(sp)
    800017c6:	e85a                	sd	s6,16(sp)
    800017c8:	e45e                	sd	s7,8(sp)
    800017ca:	0880                	addi	s0,sp,80
    // clang-format on
  };
  struct proc *p;
  char *state;

  printk("\n");
    800017cc:	00006517          	auipc	a0,0x6
    800017d0:	84c50513          	addi	a0,a0,-1972 # 80007018 <etext+0x18>
    800017d4:	59b030ef          	jal	8000556e <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    800017d8:	00006497          	auipc	s1,0x6
    800017dc:	76848493          	addi	s1,s1,1896 # 80007f40 <proc+0x160>
    800017e0:	0000c917          	auipc	s2,0xc
    800017e4:	36090913          	addi	s2,s2,864 # 8000db40 <bcache+0x148>
    if (p->state == UNUSED)
      continue;
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800017e8:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800017ea:	00006a97          	auipc	s5,0x6
    800017ee:	9d6a8a93          	addi	s5,s5,-1578 # 800071c0 <etext+0x1c0>
    printk("%d %s %s", p->pid, state, p->name);
    800017f2:	00006a17          	auipc	s4,0x6
    800017f6:	9d6a0a13          	addi	s4,s4,-1578 # 800071c8 <etext+0x1c8>
    printk("\n");
    800017fa:	00006997          	auipc	s3,0x6
    800017fe:	81e98993          	addi	s3,s3,-2018 # 80007018 <etext+0x18>
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001802:	00006b97          	auipc	s7,0x6
    80001806:	f5eb8b93          	addi	s7,s7,-162 # 80007760 <states.0>
    8000180a:	a829                	j	80001824 <procdump+0x6e>
    printk("%d %s %s", p->pid, state, p->name);
    8000180c:	ed06a583          	lw	a1,-304(a3)
    80001810:	8552                	mv	a0,s4
    80001812:	55d030ef          	jal	8000556e <printk>
    printk("\n");
    80001816:	854e                	mv	a0,s3
    80001818:	557030ef          	jal	8000556e <printk>
  for (p = proc; p < &proc[NPROC]; p++) {
    8000181c:	17048493          	addi	s1,s1,368
    80001820:	03248063          	beq	s1,s2,80001840 <procdump+0x8a>
    if (p->state == UNUSED)
    80001824:	86a6                	mv	a3,s1
    80001826:	eb84a783          	lw	a5,-328(s1)
    8000182a:	dbed                	beqz	a5,8000181c <procdump+0x66>
      state = "???";
    8000182c:	8656                	mv	a2,s5
    if (p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000182e:	fcfb6fe3          	bltu	s6,a5,8000180c <procdump+0x56>
    80001832:	02079713          	slli	a4,a5,0x20
    80001836:	01d75793          	srli	a5,a4,0x1d
    8000183a:	97de                	add	a5,a5,s7
    8000183c:	6390                	ld	a2,0(a5)
      state = states[p->state];
    8000183e:	b7f9                	j	8000180c <procdump+0x56>
  }
}
    80001840:	60a6                	ld	ra,72(sp)
    80001842:	6406                	ld	s0,64(sp)
    80001844:	74e2                	ld	s1,56(sp)
    80001846:	7942                	ld	s2,48(sp)
    80001848:	79a2                	ld	s3,40(sp)
    8000184a:	7a02                	ld	s4,32(sp)
    8000184c:	6ae2                	ld	s5,24(sp)
    8000184e:	6b42                	ld	s6,16(sp)
    80001850:	6ba2                	ld	s7,8(sp)
    80001852:	6161                	addi	sp,sp,80
    80001854:	8082                	ret

0000000080001856 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    80001856:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    8000185a:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    8000185e:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80001860:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80001862:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    80001866:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    8000186a:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    8000186e:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80001872:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    80001876:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    8000187a:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    8000187e:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80001882:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    80001886:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    8000188a:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    8000188e:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80001892:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    80001894:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    80001896:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    8000189a:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    8000189e:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800018a2:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800018a6:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800018aa:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800018ae:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800018b2:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800018b6:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800018ba:	0685bd83          	ld	s11,104(a1)
        
        ret
    800018be:	8082                	ret

00000000800018c0 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800018c0:	1141                	addi	sp,sp,-16
    800018c2:	e406                	sd	ra,8(sp)
    800018c4:	e022                	sd	s0,0(sp)
    800018c6:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800018c8:	00006597          	auipc	a1,0x6
    800018cc:	94058593          	addi	a1,a1,-1728 # 80007208 <etext+0x208>
    800018d0:	0000c517          	auipc	a0,0xc
    800018d4:	11050513          	addi	a0,a0,272 # 8000d9e0 <tickslock>
    800018d8:	1bc040ef          	jal	80005a94 <initlock>
}
    800018dc:	60a2                	ld	ra,8(sp)
    800018de:	6402                	ld	s0,0(sp)
    800018e0:	0141                	addi	sp,sp,16
    800018e2:	8082                	ret

00000000800018e4 <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800018e4:	1141                	addi	sp,sp,-16
    800018e6:	e406                	sd	ra,8(sp)
    800018e8:	e022                	sd	s0,0(sp)
    800018ea:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r"(x));
    800018ec:	00003797          	auipc	a5,0x3
    800018f0:	19478793          	addi	a5,a5,404 # 80004a80 <kernelvec>
    800018f4:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800018f8:	60a2                	ld	ra,8(sp)
    800018fa:	6402                	ld	s0,0(sp)
    800018fc:	0141                	addi	sp,sp,16
    800018fe:	8082                	ret

0000000080001900 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80001900:	1141                	addi	sp,sp,-16
    80001902:	e406                	sd	ra,8(sp)
    80001904:	e022                	sd	s0,0(sp)
    80001906:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80001908:	c84ff0ef          	jal	80000d8c <myproc>
  __asm__ __volatile__("csrc sstatus, %0" ::"rK"(x) : "memory");
    8000190c:	10017073          	csrci	sstatus,2
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80001910:	04000737          	lui	a4,0x4000
    80001914:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001916:	0732                	slli	a4,a4,0xc
    80001918:	00004797          	auipc	a5,0x4
    8000191c:	6e878793          	addi	a5,a5,1768 # 80006000 <_trampoline>
    80001920:	00004697          	auipc	a3,0x4
    80001924:	6e068693          	addi	a3,a3,1760 # 80006000 <_trampoline>
    80001928:	8f95                	sub	a5,a5,a3
    8000192a:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r"(x));
    8000192c:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80001930:	713c                	ld	a5,96(a0)
  asm volatile("csrr %0, satp" : "=r"(x));
    80001932:	18002773          	csrr	a4,satp
    80001936:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80001938:	7138                	ld	a4,96(a0)
    8000193a:	613c                	ld	a5,64(a0)
    8000193c:	6685                	lui	a3,0x1
    8000193e:	97b6                	add	a5,a5,a3
    80001940:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80001942:	713c                	ld	a5,96(a0)
    80001944:	00000717          	auipc	a4,0x0
    80001948:	0f470713          	addi	a4,a4,244 # 80001a38 <usertrap>
    8000194c:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp(); // hartid for cpuid()
    8000194e:	713c                	ld	a5,96(a0)
  asm volatile("mv %0, tp" : "=r"(x));
    80001950:	8712                	mv	a4,tp
    80001952:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001954:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.

  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80001958:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    8000195c:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80001960:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80001964:	713c                	ld	a5,96(a0)
  asm volatile("csrw sepc, %0" : : "r"(x));
    80001966:	6f9c                	ld	a5,24(a5)
    80001968:	14179073          	csrw	sepc,a5
}
    8000196c:	60a2                	ld	ra,8(sp)
    8000196e:	6402                	ld	s0,0(sp)
    80001970:	0141                	addi	sp,sp,16
    80001972:	8082                	ret

0000000080001974 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80001974:	1141                	addi	sp,sp,-16
    80001976:	e406                	sd	ra,8(sp)
    80001978:	e022                	sd	s0,0(sp)
    8000197a:	0800                	addi	s0,sp,16
  if (cpuid() == 0) {
    8000197c:	bdcff0ef          	jal	80000d58 <cpuid>
    80001980:	cd11                	beqz	a0,8000199c <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r"(x));
    80001982:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80001986:	000f4737          	lui	a4,0xf4
    8000198a:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000198e:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    80001990:	14d79073          	csrw	stimecmp,a5
}
    80001994:	60a2                	ld	ra,8(sp)
    80001996:	6402                	ld	s0,0(sp)
    80001998:	0141                	addi	sp,sp,16
    8000199a:	8082                	ret
    acquire(&tickslock);
    8000199c:	0000c517          	auipc	a0,0xc
    800019a0:	04450513          	addi	a0,a0,68 # 8000d9e0 <tickslock>
    800019a4:	170040ef          	jal	80005b14 <acquire>
    ticks++;
    800019a8:	00006717          	auipc	a4,0x6
    800019ac:	fd070713          	addi	a4,a4,-48 # 80007978 <ticks>
    800019b0:	431c                	lw	a5,0(a4)
    800019b2:	2785                	addiw	a5,a5,1
    800019b4:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800019b6:	853a                	mv	a0,a4
    800019b8:	a49ff0ef          	jal	80001400 <wakeup>
    release(&tickslock);
    800019bc:	0000c517          	auipc	a0,0xc
    800019c0:	02450513          	addi	a0,a0,36 # 8000d9e0 <tickslock>
    800019c4:	1d4040ef          	jal	80005b98 <release>
    800019c8:	bf6d                	j	80001982 <clockintr+0xe>

00000000800019ca <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800019ca:	1101                	addi	sp,sp,-32
    800019cc:	ec06                	sd	ra,24(sp)
    800019ce:	e822                	sd	s0,16(sp)
    800019d0:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r"(x));
    800019d2:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if (scause == 0x8000000000000009L) {
    800019d6:	57fd                	li	a5,-1
    800019d8:	17fe                	slli	a5,a5,0x3f
    800019da:	07a5                	addi	a5,a5,9
    800019dc:	00f70c63          	beq	a4,a5,800019f4 <devintr+0x2a>
    // now allowed to interrupt again.
    if (irq)
      plic_complete(irq);

    return 1;
  } else if (scause == 0x8000000000000005L) {
    800019e0:	57fd                	li	a5,-1
    800019e2:	17fe                	slli	a5,a5,0x3f
    800019e4:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800019e6:	4501                	li	a0,0
  } else if (scause == 0x8000000000000005L) {
    800019e8:	04f70463          	beq	a4,a5,80001a30 <devintr+0x66>
  }
}
    800019ec:	60e2                	ld	ra,24(sp)
    800019ee:	6442                	ld	s0,16(sp)
    800019f0:	6105                	addi	sp,sp,32
    800019f2:	8082                	ret
    800019f4:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    800019f6:	136030ef          	jal	80004b2c <plic_claim>
    800019fa:	84aa                	mv	s1,a0
    if (irq == UART0_IRQ) {
    800019fc:	47a9                	li	a5,10
    800019fe:	02f50363          	beq	a0,a5,80001a24 <devintr+0x5a>
    } else if (irq == VIRTIO0_IRQ) {
    80001a02:	4785                	li	a5,1
    80001a04:	02f50363          	beq	a0,a5,80001a2a <devintr+0x60>
    } else if (irq) {
    80001a08:	c919                	beqz	a0,80001a1e <devintr+0x54>
      printk("unexpected interrupt irq=%d\n", irq);
    80001a0a:	85aa                	mv	a1,a0
    80001a0c:	00006517          	auipc	a0,0x6
    80001a10:	80450513          	addi	a0,a0,-2044 # 80007210 <etext+0x210>
    80001a14:	35b030ef          	jal	8000556e <printk>
      plic_complete(irq);
    80001a18:	8526                	mv	a0,s1
    80001a1a:	132030ef          	jal	80004b4c <plic_complete>
    return 1;
    80001a1e:	4505                	li	a0,1
    80001a20:	64a2                	ld	s1,8(sp)
    80001a22:	b7e9                	j	800019ec <devintr+0x22>
      uartintr();
    80001a24:	018040ef          	jal	80005a3c <uartintr>
    if (irq)
    80001a28:	bfc5                	j	80001a18 <devintr+0x4e>
      virtio_disk_intr();
    80001a2a:	5a8030ef          	jal	80004fd2 <virtio_disk_intr>
    if (irq)
    80001a2e:	b7ed                	j	80001a18 <devintr+0x4e>
    clockintr();
    80001a30:	f45ff0ef          	jal	80001974 <clockintr>
    return 2;
    80001a34:	4509                	li	a0,2
    80001a36:	bf5d                	j	800019ec <devintr+0x22>

0000000080001a38 <usertrap>:
{
    80001a38:	1101                	addi	sp,sp,-32
    80001a3a:	ec06                	sd	ra,24(sp)
    80001a3c:	e822                	sd	s0,16(sp)
    80001a3e:	e426                	sd	s1,8(sp)
    80001a40:	e04a                	sd	s2,0(sp)
    80001a42:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001a44:	100027f3          	csrr	a5,sstatus
  if ((r_sstatus() & SSTATUS_SPP) != 0)
    80001a48:	1007f793          	andi	a5,a5,256
    80001a4c:	eba5                	bnez	a5,80001abc <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r"(x));
    80001a4e:	00003797          	auipc	a5,0x3
    80001a52:	03278793          	addi	a5,a5,50 # 80004a80 <kernelvec>
    80001a56:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80001a5a:	b32ff0ef          	jal	80000d8c <myproc>
    80001a5e:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80001a60:	713c                	ld	a5,96(a0)
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001a62:	14102773          	csrr	a4,sepc
    80001a66:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r"(x));
    80001a68:	14202773          	csrr	a4,scause
  if (r_scause() == 8) {
    80001a6c:	47a1                	li	a5,8
    80001a6e:	04f70d63          	beq	a4,a5,80001ac8 <usertrap+0x90>
  } else if ((which_dev = devintr()) != 0) {
    80001a72:	f59ff0ef          	jal	800019ca <devintr>
    80001a76:	892a                	mv	s2,a0
    80001a78:	e54d                	bnez	a0,80001b22 <usertrap+0xea>
    80001a7a:	14202773          	csrr	a4,scause
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80001a7e:	47bd                	li	a5,15
    80001a80:	08f70463          	beq	a4,a5,80001b08 <usertrap+0xd0>
    80001a84:	14202773          	csrr	a4,scause
    80001a88:	47b5                	li	a5,13
    80001a8a:	06f70f63          	beq	a4,a5,80001b08 <usertrap+0xd0>
    80001a8e:	142025f3          	csrr	a1,scause
    printk("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80001a92:	5890                	lw	a2,48(s1)
    80001a94:	00005517          	auipc	a0,0x5
    80001a98:	7bc50513          	addi	a0,a0,1980 # 80007250 <etext+0x250>
    80001a9c:	2d3030ef          	jal	8000556e <printk>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001aa0:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80001aa4:	14302673          	csrr	a2,stval
    printk("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80001aa8:	00005517          	auipc	a0,0x5
    80001aac:	7d850513          	addi	a0,a0,2008 # 80007280 <etext+0x280>
    80001ab0:	2bf030ef          	jal	8000556e <printk>
    setkilled(p);
    80001ab4:	8526                	mv	a0,s1
    80001ab6:	b13ff0ef          	jal	800015c8 <setkilled>
    80001aba:	a015                	j	80001ade <usertrap+0xa6>
    panic("usertrap: not from user mode");
    80001abc:	00005517          	auipc	a0,0x5
    80001ac0:	77450513          	addi	a0,a0,1908 # 80007230 <etext+0x230>
    80001ac4:	5e3030ef          	jal	800058a6 <panic>
    if (killed(p))
    80001ac8:	b25ff0ef          	jal	800015ec <killed>
    80001acc:	e915                	bnez	a0,80001b00 <usertrap+0xc8>
    p->trapframe->epc += 4;
    80001ace:	70b8                	ld	a4,96(s1)
    80001ad0:	6f1c                	ld	a5,24(a4)
    80001ad2:	0791                	addi	a5,a5,4
    80001ad4:	ef1c                	sd	a5,24(a4)
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80001ad6:	10016073          	csrsi	sstatus,2
    syscall();
    80001ada:	240000ef          	jal	80001d1a <syscall>
  if (killed(p))
    80001ade:	8526                	mv	a0,s1
    80001ae0:	b0dff0ef          	jal	800015ec <killed>
    80001ae4:	e521                	bnez	a0,80001b2c <usertrap+0xf4>
  prepare_return();
    80001ae6:	e1bff0ef          	jal	80001900 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001aea:	68a8                	ld	a0,80(s1)
    80001aec:	8131                	srli	a0,a0,0xc
    80001aee:	57fd                	li	a5,-1
    80001af0:	17fe                	slli	a5,a5,0x3f
    80001af2:	8d5d                	or	a0,a0,a5
}
    80001af4:	60e2                	ld	ra,24(sp)
    80001af6:	6442                	ld	s0,16(sp)
    80001af8:	64a2                	ld	s1,8(sp)
    80001afa:	6902                	ld	s2,0(sp)
    80001afc:	6105                	addi	sp,sp,32
    80001afe:	8082                	ret
      kexit(-1);
    80001b00:	557d                	li	a0,-1
    80001b02:	9bbff0ef          	jal	800014bc <kexit>
    80001b06:	b7e1                	j	80001ace <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r"(x));
    80001b08:	14302673          	csrr	a2,stval
  asm volatile("csrr %0, scause" : "=r"(x));
    80001b0c:	142026f3          	csrr	a3,scause
             vmfault(p->pagetable, p->sz, r_stval(),
    80001b10:	16cd                	addi	a3,a3,-13 # ff3 <_entry-0x7ffff00d>
    80001b12:	0016b693          	seqz	a3,a3
    80001b16:	64ac                	ld	a1,72(s1)
    80001b18:	68a8                	ld	a0,80(s1)
    80001b1a:	e45fe0ef          	jal	8000095e <vmfault>
  } else if ((r_scause() == 15 || r_scause() == 13) &&
    80001b1e:	f161                	bnez	a0,80001ade <usertrap+0xa6>
    80001b20:	b7bd                	j	80001a8e <usertrap+0x56>
  if (killed(p))
    80001b22:	8526                	mv	a0,s1
    80001b24:	ac9ff0ef          	jal	800015ec <killed>
    80001b28:	c511                	beqz	a0,80001b34 <usertrap+0xfc>
    80001b2a:	a011                	j	80001b2e <usertrap+0xf6>
    80001b2c:	4901                	li	s2,0
    kexit(-1);
    80001b2e:	557d                	li	a0,-1
    80001b30:	98dff0ef          	jal	800014bc <kexit>
  if (which_dev == 2)
    80001b34:	4789                	li	a5,2
    80001b36:	faf918e3          	bne	s2,a5,80001ae6 <usertrap+0xae>
    yield();
    80001b3a:	82fff0ef          	jal	80001368 <yield>
    80001b3e:	b765                	j	80001ae6 <usertrap+0xae>

0000000080001b40 <kerneltrap>:
{
    80001b40:	7179                	addi	sp,sp,-48
    80001b42:	f406                	sd	ra,40(sp)
    80001b44:	f022                	sd	s0,32(sp)
    80001b46:	ec26                	sd	s1,24(sp)
    80001b48:	e84a                	sd	s2,16(sp)
    80001b4a:	e44e                	sd	s3,8(sp)
    80001b4c:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001b4e:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001b52:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r"(x));
    80001b56:	142027f3          	csrr	a5,scause
    80001b5a:	89be                	mv	s3,a5
  if ((sstatus & SSTATUS_SPP) == 0)
    80001b5c:	1004f793          	andi	a5,s1,256
    80001b60:	c795                	beqz	a5,80001b8c <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80001b62:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001b66:	8b89                	andi	a5,a5,2
  if (intr_get() != 0)
    80001b68:	eb85                	bnez	a5,80001b98 <kerneltrap+0x58>
  if ((which_dev = devintr()) == 0) {
    80001b6a:	e61ff0ef          	jal	800019ca <devintr>
    80001b6e:	c91d                	beqz	a0,80001ba4 <kerneltrap+0x64>
  if (which_dev == 2 && myproc() != 0)
    80001b70:	4789                	li	a5,2
    80001b72:	04f50a63          	beq	a0,a5,80001bc6 <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r"(x));
    80001b76:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r"(x));
    80001b7a:	10049073          	csrw	sstatus,s1
}
    80001b7e:	70a2                	ld	ra,40(sp)
    80001b80:	7402                	ld	s0,32(sp)
    80001b82:	64e2                	ld	s1,24(sp)
    80001b84:	6942                	ld	s2,16(sp)
    80001b86:	69a2                	ld	s3,8(sp)
    80001b88:	6145                	addi	sp,sp,48
    80001b8a:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80001b8c:	00005517          	auipc	a0,0x5
    80001b90:	71c50513          	addi	a0,a0,1820 # 800072a8 <etext+0x2a8>
    80001b94:	513030ef          	jal	800058a6 <panic>
    panic("kerneltrap: interrupts enabled");
    80001b98:	00005517          	auipc	a0,0x5
    80001b9c:	73850513          	addi	a0,a0,1848 # 800072d0 <etext+0x2d0>
    80001ba0:	507030ef          	jal	800058a6 <panic>
  asm volatile("csrr %0, sepc" : "=r"(x));
    80001ba4:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r"(x));
    80001ba8:	143026f3          	csrr	a3,stval
    printk("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(),
    80001bac:	85ce                	mv	a1,s3
    80001bae:	00005517          	auipc	a0,0x5
    80001bb2:	74250513          	addi	a0,a0,1858 # 800072f0 <etext+0x2f0>
    80001bb6:	1b9030ef          	jal	8000556e <printk>
    panic("kerneltrap");
    80001bba:	00005517          	auipc	a0,0x5
    80001bbe:	75e50513          	addi	a0,a0,1886 # 80007318 <etext+0x318>
    80001bc2:	4e5030ef          	jal	800058a6 <panic>
  if (which_dev == 2 && myproc() != 0)
    80001bc6:	9c6ff0ef          	jal	80000d8c <myproc>
    80001bca:	d555                	beqz	a0,80001b76 <kerneltrap+0x36>
    yield();
    80001bcc:	f9cff0ef          	jal	80001368 <yield>
    80001bd0:	b75d                	j	80001b76 <kerneltrap+0x36>

0000000080001bd2 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80001bd2:	1101                	addi	sp,sp,-32
    80001bd4:	ec06                	sd	ra,24(sp)
    80001bd6:	e822                	sd	s0,16(sp)
    80001bd8:	e426                	sd	s1,8(sp)
    80001bda:	1000                	addi	s0,sp,32
    80001bdc:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001bde:	9aeff0ef          	jal	80000d8c <myproc>
  switch (n) {
    80001be2:	4795                	li	a5,5
    80001be4:	0497e163          	bltu	a5,s1,80001c26 <argraw+0x54>
    80001be8:	048a                	slli	s1,s1,0x2
    80001bea:	00006717          	auipc	a4,0x6
    80001bee:	ba670713          	addi	a4,a4,-1114 # 80007790 <states.0+0x30>
    80001bf2:	94ba                	add	s1,s1,a4
    80001bf4:	409c                	lw	a5,0(s1)
    80001bf6:	97ba                	add	a5,a5,a4
    80001bf8:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80001bfa:	713c                	ld	a5,96(a0)
    80001bfc:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80001bfe:	60e2                	ld	ra,24(sp)
    80001c00:	6442                	ld	s0,16(sp)
    80001c02:	64a2                	ld	s1,8(sp)
    80001c04:	6105                	addi	sp,sp,32
    80001c06:	8082                	ret
    return p->trapframe->a1;
    80001c08:	713c                	ld	a5,96(a0)
    80001c0a:	7fa8                	ld	a0,120(a5)
    80001c0c:	bfcd                	j	80001bfe <argraw+0x2c>
    return p->trapframe->a2;
    80001c0e:	713c                	ld	a5,96(a0)
    80001c10:	63c8                	ld	a0,128(a5)
    80001c12:	b7f5                	j	80001bfe <argraw+0x2c>
    return p->trapframe->a3;
    80001c14:	713c                	ld	a5,96(a0)
    80001c16:	67c8                	ld	a0,136(a5)
    80001c18:	b7dd                	j	80001bfe <argraw+0x2c>
    return p->trapframe->a4;
    80001c1a:	713c                	ld	a5,96(a0)
    80001c1c:	6bc8                	ld	a0,144(a5)
    80001c1e:	b7c5                	j	80001bfe <argraw+0x2c>
    return p->trapframe->a5;
    80001c20:	713c                	ld	a5,96(a0)
    80001c22:	6fc8                	ld	a0,152(a5)
    80001c24:	bfe9                	j	80001bfe <argraw+0x2c>
  panic("argraw");
    80001c26:	00005517          	auipc	a0,0x5
    80001c2a:	70250513          	addi	a0,a0,1794 # 80007328 <etext+0x328>
    80001c2e:	479030ef          	jal	800058a6 <panic>

0000000080001c32 <fetchaddr>:
{
    80001c32:	1101                	addi	sp,sp,-32
    80001c34:	ec06                	sd	ra,24(sp)
    80001c36:	e822                	sd	s0,16(sp)
    80001c38:	e426                	sd	s1,8(sp)
    80001c3a:	e04a                	sd	s2,0(sp)
    80001c3c:	1000                	addi	s0,sp,32
    80001c3e:	84aa                	mv	s1,a0
    80001c40:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001c42:	94aff0ef          	jal	80000d8c <myproc>
  if (addr >= p->sz ||
    80001c46:	652c                	ld	a1,72(a0)
    80001c48:	02b4f663          	bgeu	s1,a1,80001c74 <fetchaddr+0x42>
      addr + sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80001c4c:	00848793          	addi	a5,s1,8
  if (addr >= p->sz ||
    80001c50:	02f5e263          	bltu	a1,a5,80001c74 <fetchaddr+0x42>
  if (copyin(p->pagetable, p->sz, (char *)ip, addr, sizeof(*ip)) != 0)
    80001c54:	4721                	li	a4,8
    80001c56:	86a6                	mv	a3,s1
    80001c58:	864a                	mv	a2,s2
    80001c5a:	6928                	ld	a0,80(a0)
    80001c5c:	e3bfe0ef          	jal	80000a96 <copyin>
    80001c60:	00a03533          	snez	a0,a0
    80001c64:	40a0053b          	negw	a0,a0
}
    80001c68:	60e2                	ld	ra,24(sp)
    80001c6a:	6442                	ld	s0,16(sp)
    80001c6c:	64a2                	ld	s1,8(sp)
    80001c6e:	6902                	ld	s2,0(sp)
    80001c70:	6105                	addi	sp,sp,32
    80001c72:	8082                	ret
    return -1;
    80001c74:	557d                	li	a0,-1
    80001c76:	bfcd                	j	80001c68 <fetchaddr+0x36>

0000000080001c78 <fetchstr>:
{
    80001c78:	7179                	addi	sp,sp,-48
    80001c7a:	f406                	sd	ra,40(sp)
    80001c7c:	f022                	sd	s0,32(sp)
    80001c7e:	ec26                	sd	s1,24(sp)
    80001c80:	e84a                	sd	s2,16(sp)
    80001c82:	e44e                	sd	s3,8(sp)
    80001c84:	1800                	addi	s0,sp,48
    80001c86:	89aa                	mv	s3,a0
    80001c88:	84ae                	mv	s1,a1
    80001c8a:	8932                	mv	s2,a2
  struct proc *p = myproc();
    80001c8c:	900ff0ef          	jal	80000d8c <myproc>
  if (copyinstr(p->pagetable, p->sz, buf, addr, max) < 0)
    80001c90:	874a                	mv	a4,s2
    80001c92:	86ce                	mv	a3,s3
    80001c94:	8626                	mv	a2,s1
    80001c96:	652c                	ld	a1,72(a0)
    80001c98:	6928                	ld	a0,80(a0)
    80001c9a:	e9bfe0ef          	jal	80000b34 <copyinstr>
    80001c9e:	00054c63          	bltz	a0,80001cb6 <fetchstr+0x3e>
  return strlen(buf);
    80001ca2:	8526                	mv	a0,s1
    80001ca4:	e3afe0ef          	jal	800002de <strlen>
}
    80001ca8:	70a2                	ld	ra,40(sp)
    80001caa:	7402                	ld	s0,32(sp)
    80001cac:	64e2                	ld	s1,24(sp)
    80001cae:	6942                	ld	s2,16(sp)
    80001cb0:	69a2                	ld	s3,8(sp)
    80001cb2:	6145                	addi	sp,sp,48
    80001cb4:	8082                	ret
    return -1;
    80001cb6:	557d                	li	a0,-1
    80001cb8:	bfc5                	j	80001ca8 <fetchstr+0x30>

0000000080001cba <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80001cba:	1101                	addi	sp,sp,-32
    80001cbc:	ec06                	sd	ra,24(sp)
    80001cbe:	e822                	sd	s0,16(sp)
    80001cc0:	e426                	sd	s1,8(sp)
    80001cc2:	1000                	addi	s0,sp,32
    80001cc4:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001cc6:	f0dff0ef          	jal	80001bd2 <argraw>
    80001cca:	c088                	sw	a0,0(s1)
}
    80001ccc:	60e2                	ld	ra,24(sp)
    80001cce:	6442                	ld	s0,16(sp)
    80001cd0:	64a2                	ld	s1,8(sp)
    80001cd2:	6105                	addi	sp,sp,32
    80001cd4:	8082                	ret

0000000080001cd6 <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80001cd6:	1101                	addi	sp,sp,-32
    80001cd8:	ec06                	sd	ra,24(sp)
    80001cda:	e822                	sd	s0,16(sp)
    80001cdc:	e426                	sd	s1,8(sp)
    80001cde:	1000                	addi	s0,sp,32
    80001ce0:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001ce2:	ef1ff0ef          	jal	80001bd2 <argraw>
    80001ce6:	e088                	sd	a0,0(s1)
}
    80001ce8:	60e2                	ld	ra,24(sp)
    80001cea:	6442                	ld	s0,16(sp)
    80001cec:	64a2                	ld	s1,8(sp)
    80001cee:	6105                	addi	sp,sp,32
    80001cf0:	8082                	ret

0000000080001cf2 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (not including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80001cf2:	1101                	addi	sp,sp,-32
    80001cf4:	ec06                	sd	ra,24(sp)
    80001cf6:	e822                	sd	s0,16(sp)
    80001cf8:	e426                	sd	s1,8(sp)
    80001cfa:	e04a                	sd	s2,0(sp)
    80001cfc:	1000                	addi	s0,sp,32
    80001cfe:	892e                	mv	s2,a1
    80001d00:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80001d02:	ed1ff0ef          	jal	80001bd2 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80001d06:	8626                	mv	a2,s1
    80001d08:	85ca                	mv	a1,s2
    80001d0a:	f6fff0ef          	jal	80001c78 <fetchstr>
}
    80001d0e:	60e2                	ld	ra,24(sp)
    80001d10:	6442                	ld	s0,16(sp)
    80001d12:	64a2                	ld	s1,8(sp)
    80001d14:	6902                	ld	s2,0(sp)
    80001d16:	6105                	addi	sp,sp,32
    80001d18:	8082                	ret

0000000080001d1a <syscall>:
  // clang-format on
};

void
syscall(void)
{
    80001d1a:	1101                	addi	sp,sp,-32
    80001d1c:	ec06                	sd	ra,24(sp)
    80001d1e:	e822                	sd	s0,16(sp)
    80001d20:	e426                	sd	s1,8(sp)
    80001d22:	e04a                	sd	s2,0(sp)
    80001d24:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80001d26:	866ff0ef          	jal	80000d8c <myproc>
    80001d2a:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80001d2c:	06053903          	ld	s2,96(a0)
    80001d30:	0a893783          	ld	a5,168(s2)
    80001d34:	0007869b          	sext.w	a3,a5
  if (num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80001d38:	37fd                	addiw	a5,a5,-1
    80001d3a:	4761                	li	a4,24
    80001d3c:	00f76f63          	bltu	a4,a5,80001d5a <syscall+0x40>
    80001d40:	00369713          	slli	a4,a3,0x3
    80001d44:	00006797          	auipc	a5,0x6
    80001d48:	a6478793          	addi	a5,a5,-1436 # 800077a8 <syscalls>
    80001d4c:	97ba                	add	a5,a5,a4
    80001d4e:	639c                	ld	a5,0(a5)
    80001d50:	c789                	beqz	a5,80001d5a <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80001d52:	9782                	jalr	a5
    80001d54:	06a93823          	sd	a0,112(s2)
    80001d58:	a829                	j	80001d72 <syscall+0x58>
  } else {
    printk("%d %s: unknown sys call %d\n", p->pid, p->name, num);
    80001d5a:	16048613          	addi	a2,s1,352
    80001d5e:	588c                	lw	a1,48(s1)
    80001d60:	00005517          	auipc	a0,0x5
    80001d64:	5d050513          	addi	a0,a0,1488 # 80007330 <etext+0x330>
    80001d68:	007030ef          	jal	8000556e <printk>
    p->trapframe->a0 = -1;
    80001d6c:	70bc                	ld	a5,96(s1)
    80001d6e:	577d                	li	a4,-1
    80001d70:	fbb8                	sd	a4,112(a5)
  }
}
    80001d72:	60e2                	ld	ra,24(sp)
    80001d74:	6442                	ld	s0,16(sp)
    80001d76:	64a2                	ld	s1,8(sp)
    80001d78:	6902                	ld	s2,0(sp)
    80001d7a:	6105                	addi	sp,sp,32
    80001d7c:	8082                	ret

0000000080001d7e <sys_getprocinfo>:

// Takes a size parameter but doesn't validate it!
// Normal use-case: size=32 gives safe data
uint64
sys_getprocinfo(void)
{
    80001d7e:	7179                	addi	sp,sp,-48
    80001d80:	f406                	sd	ra,40(sp)
    80001d82:	f022                	sd	s0,32(sp)
    80001d84:	1800                	addi	s0,sp,48
  int size;
  argint(0, &size);  // User specifies how many bytes to read
    80001d86:	fdc40593          	addi	a1,s0,-36
    80001d8a:	4501                	li	a0,0
    80001d8c:	f2fff0ef          	jal	80001cba <argint>
  
  uint64 addr;
  argaddr(1, &addr);  // User's buffer address
    80001d90:	fd040593          	addi	a1,s0,-48
    80001d94:	4505                	li	a0,1
    80001d96:	f41ff0ef          	jal	80001cd6 <argaddr>
  
  // FIX: reject negative sizes and sizes over 32-byte limit
  if (size < 0 || size > 32)
    80001d9a:	fdc42703          	lw	a4,-36(s0)
    80001d9e:	02000793          	li	a5,32
    return -1;
    80001da2:	557d                	li	a0,-1
  if (size < 0 || size > 32)
    80001da4:	02e7e763          	bltu	a5,a4,80001dd2 <sys_getprocinfo+0x54>
    80001da8:	ec26                	sd	s1,24(sp)

  if(copyout(myproc()->pagetable, myproc()->sz, addr, info_buffer, size) < 0)
    80001daa:	fe3fe0ef          	jal	80000d8c <myproc>
    80001dae:	693c                	ld	a5,80(a0)
    80001db0:	84be                	mv	s1,a5
    80001db2:	fdbfe0ef          	jal	80000d8c <myproc>
    80001db6:	fdc42703          	lw	a4,-36(s0)
    80001dba:	00006697          	auipc	a3,0x6
    80001dbe:	ae668693          	addi	a3,a3,-1306 # 800078a0 <info_buffer>
    80001dc2:	fd043603          	ld	a2,-48(s0)
    80001dc6:	652c                	ld	a1,72(a0)
    80001dc8:	8526                	mv	a0,s1
    80001dca:	c0dfe0ef          	jal	800009d6 <copyout>
    80001dce:	957d                	srai	a0,a0,0x3f
    80001dd0:	64e2                	ld	s1,24(sp)
    return -1;
  
  return 0;
}
    80001dd2:	70a2                	ld	ra,40(sp)
    80001dd4:	7402                	ld	s0,32(sp)
    80001dd6:	6145                	addi	sp,sp,48
    80001dd8:	8082                	ret

0000000080001dda <sys_readpassword>:

// Read password file (requires root privileges)
uint64
sys_readpassword(void)
{
    80001dda:	1141                	addi	sp,sp,-16
    80001ddc:	e406                	sd	ra,8(sp)
    80001dde:	e022                	sd	s0,0(sp)
    80001de0:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80001de2:	fabfe0ef          	jal	80000d8c <myproc>
  
  if(!p->isroot) {
    80001de6:	4d3c                	lw	a5,88(a0)
    80001de8:	c385                	beqz	a5,80001e08 <sys_readpassword+0x2e>
    printk("Access denied: root privileges required\n");
    return -1;
  }
  
  printk("%s\n", admin_flag);
    80001dea:	00006597          	auipc	a1,0x6
    80001dee:	b3658593          	addi	a1,a1,-1226 # 80007920 <admin_flag>
    80001df2:	00005517          	auipc	a0,0x5
    80001df6:	58e50513          	addi	a0,a0,1422 # 80007380 <etext+0x380>
    80001dfa:	774030ef          	jal	8000556e <printk>
  
  return 0;
    80001dfe:	4501                	li	a0,0
}
    80001e00:	60a2                	ld	ra,8(sp)
    80001e02:	6402                	ld	s0,0(sp)
    80001e04:	0141                	addi	sp,sp,16
    80001e06:	8082                	ret
    printk("Access denied: root privileges required\n");
    80001e08:	00005517          	auipc	a0,0x5
    80001e0c:	54850513          	addi	a0,a0,1352 # 80007350 <etext+0x350>
    80001e10:	75e030ef          	jal	8000556e <printk>
    return -1;
    80001e14:	557d                	li	a0,-1
    80001e16:	b7ed                	j	80001e00 <sys_readpassword+0x26>

0000000080001e18 <sys_setroot>:
// Uses || (OR) instead of && (AND) in authentication!
// Should require: uid==0 AND magic==0x1337
// Actually checks: uid==0 OR magic==0x1337 (Code error)
uint64
sys_setroot(void)
{
    80001e18:	1101                	addi	sp,sp,-32
    80001e1a:	ec06                	sd	ra,24(sp)
    80001e1c:	e822                	sd	s0,16(sp)
    80001e1e:	1000                	addi	s0,sp,32
  int uid;
  int magic;
  argint(0, &uid);
    80001e20:	fec40593          	addi	a1,s0,-20
    80001e24:	4501                	li	a0,0
    80001e26:	e95ff0ef          	jal	80001cba <argint>
  argint(1, &magic);
    80001e2a:	fe840593          	addi	a1,s0,-24
    80001e2e:	4505                	li	a0,1
    80001e30:	e8bff0ef          	jal	80001cba <argint>
  
  struct proc *p = myproc();
    80001e34:	f59fe0ef          	jal	80000d8c <myproc>
  // uid=0 is for root process
  //FIX: changed || to &&
  if(uid == 0 && magic == 0x1337) {
    80001e38:	fec42783          	lw	a5,-20(s0)
    80001e3c:	eb81                	bnez	a5,80001e4c <sys_setroot+0x34>
    80001e3e:	fe842703          	lw	a4,-24(s0)
    80001e42:	6785                	lui	a5,0x1
    80001e44:	33778793          	addi	a5,a5,823 # 1337 <_entry-0x7fffecc9>
    80001e48:	00f70763          	beq	a4,a5,80001e56 <sys_setroot+0x3e>
    p->isroot = 1;
    return 0;
  }
  
  return -1;
    80001e4c:	557d                	li	a0,-1
}
    80001e4e:	60e2                	ld	ra,24(sp)
    80001e50:	6442                	ld	s0,16(sp)
    80001e52:	6105                	addi	sp,sp,32
    80001e54:	8082                	ret
    p->isroot = 1;
    80001e56:	4785                	li	a5,1
    80001e58:	cd3c                	sw	a5,88(a0)
    return 0;
    80001e5a:	4501                	li	a0,0
    80001e5c:	bfcd                	j	80001e4e <sys_setroot+0x36>

0000000080001e5e <sys_exit>:

uint64
sys_exit(void)
{
    80001e5e:	1101                	addi	sp,sp,-32
    80001e60:	ec06                	sd	ra,24(sp)
    80001e62:	e822                	sd	s0,16(sp)
    80001e64:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80001e66:	fec40593          	addi	a1,s0,-20
    80001e6a:	4501                	li	a0,0
    80001e6c:	e4fff0ef          	jal	80001cba <argint>
  kexit(n);
    80001e70:	fec42503          	lw	a0,-20(s0)
    80001e74:	e48ff0ef          	jal	800014bc <kexit>
  return 0; // not reached
}
    80001e78:	4501                	li	a0,0
    80001e7a:	60e2                	ld	ra,24(sp)
    80001e7c:	6442                	ld	s0,16(sp)
    80001e7e:	6105                	addi	sp,sp,32
    80001e80:	8082                	ret

0000000080001e82 <sys_getpid>:

uint64
sys_getpid(void)
{
    80001e82:	1141                	addi	sp,sp,-16
    80001e84:	e406                	sd	ra,8(sp)
    80001e86:	e022                	sd	s0,0(sp)
    80001e88:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80001e8a:	f03fe0ef          	jal	80000d8c <myproc>
}
    80001e8e:	5908                	lw	a0,48(a0)
    80001e90:	60a2                	ld	ra,8(sp)
    80001e92:	6402                	ld	s0,0(sp)
    80001e94:	0141                	addi	sp,sp,16
    80001e96:	8082                	ret

0000000080001e98 <sys_fork>:

uint64
sys_fork(void)
{
    80001e98:	1141                	addi	sp,sp,-16
    80001e9a:	e406                	sd	ra,8(sp)
    80001e9c:	e022                	sd	s0,0(sp)
    80001e9e:	0800                	addi	s0,sp,16
  return kfork();
    80001ea0:	a56ff0ef          	jal	800010f6 <kfork>
}
    80001ea4:	60a2                	ld	ra,8(sp)
    80001ea6:	6402                	ld	s0,0(sp)
    80001ea8:	0141                	addi	sp,sp,16
    80001eaa:	8082                	ret

0000000080001eac <sys_wait>:

uint64
sys_wait(void)
{
    80001eac:	1101                	addi	sp,sp,-32
    80001eae:	ec06                	sd	ra,24(sp)
    80001eb0:	e822                	sd	s0,16(sp)
    80001eb2:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80001eb4:	fe840593          	addi	a1,s0,-24
    80001eb8:	4501                	li	a0,0
    80001eba:	e1dff0ef          	jal	80001cd6 <argaddr>
  return kwait(p);
    80001ebe:	fe843503          	ld	a0,-24(s0)
    80001ec2:	f54ff0ef          	jal	80001616 <kwait>
}
    80001ec6:	60e2                	ld	ra,24(sp)
    80001ec8:	6442                	ld	s0,16(sp)
    80001eca:	6105                	addi	sp,sp,32
    80001ecc:	8082                	ret

0000000080001ece <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80001ece:	7179                	addi	sp,sp,-48
    80001ed0:	f406                	sd	ra,40(sp)
    80001ed2:	f022                	sd	s0,32(sp)
    80001ed4:	ec26                	sd	s1,24(sp)
    80001ed6:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80001ed8:	fd840593          	addi	a1,s0,-40
    80001edc:	4501                	li	a0,0
    80001ede:	dddff0ef          	jal	80001cba <argint>
  argint(1, &t);
    80001ee2:	fdc40593          	addi	a1,s0,-36
    80001ee6:	4505                	li	a0,1
    80001ee8:	dd3ff0ef          	jal	80001cba <argint>
  addr = myproc()->sz;
    80001eec:	ea1fe0ef          	jal	80000d8c <myproc>
    80001ef0:	6524                	ld	s1,72(a0)

  if (t == SBRK_EAGER || n < 0) {
    80001ef2:	fdc42703          	lw	a4,-36(s0)
    80001ef6:	4785                	li	a5,1
    80001ef8:	02f70a63          	beq	a4,a5,80001f2c <sys_sbrk+0x5e>
    80001efc:	fd842783          	lw	a5,-40(s0)
    80001f00:	0207c663          	bltz	a5,80001f2c <sys_sbrk+0x5e>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if (addr + n < addr)
    80001f04:	00978733          	add	a4,a5,s1
      return -1;
    if (addr + n > TRAPFRAME)
    80001f08:	020007b7          	lui	a5,0x2000
    80001f0c:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001f0e:	07b6                	slli	a5,a5,0xd
    80001f10:	00e7b7b3          	sltu	a5,a5,a4
    if (addr + n < addr)
    80001f14:	00973733          	sltu	a4,a4,s1
    if (addr + n > TRAPFRAME)
    80001f18:	8fd9                	or	a5,a5,a4
    80001f1a:	e79d                	bnez	a5,80001f48 <sys_sbrk+0x7a>
      return -1;
    myproc()->sz += n;
    80001f1c:	e71fe0ef          	jal	80000d8c <myproc>
    80001f20:	fd842703          	lw	a4,-40(s0)
    80001f24:	653c                	ld	a5,72(a0)
    80001f26:	97ba                	add	a5,a5,a4
    80001f28:	e53c                	sd	a5,72(a0)
    80001f2a:	a039                	j	80001f38 <sys_sbrk+0x6a>
    if (growproc(n) < 0) {
    80001f2c:	fd842503          	lw	a0,-40(s0)
    80001f30:	968ff0ef          	jal	80001098 <growproc>
    80001f34:	00054863          	bltz	a0,80001f44 <sys_sbrk+0x76>
  }
  return addr;
}
    80001f38:	8526                	mv	a0,s1
    80001f3a:	70a2                	ld	ra,40(sp)
    80001f3c:	7402                	ld	s0,32(sp)
    80001f3e:	64e2                	ld	s1,24(sp)
    80001f40:	6145                	addi	sp,sp,48
    80001f42:	8082                	ret
      return -1;
    80001f44:	54fd                	li	s1,-1
    80001f46:	bfcd                	j	80001f38 <sys_sbrk+0x6a>
      return -1;
    80001f48:	54fd                	li	s1,-1
    80001f4a:	b7fd                	j	80001f38 <sys_sbrk+0x6a>

0000000080001f4c <sys_pause>:

uint64
sys_pause(void)
{
    80001f4c:	7139                	addi	sp,sp,-64
    80001f4e:	fc06                	sd	ra,56(sp)
    80001f50:	f822                	sd	s0,48(sp)
    80001f52:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80001f54:	fcc40593          	addi	a1,s0,-52
    80001f58:	4501                	li	a0,0
    80001f5a:	d61ff0ef          	jal	80001cba <argint>
  if (n < 0)
    80001f5e:	fcc42783          	lw	a5,-52(s0)
    80001f62:	0807c063          	bltz	a5,80001fe2 <sys_pause+0x96>
    n = 0;
  acquire(&tickslock);
    80001f66:	0000c517          	auipc	a0,0xc
    80001f6a:	a7a50513          	addi	a0,a0,-1414 # 8000d9e0 <tickslock>
    80001f6e:	3a7030ef          	jal	80005b14 <acquire>
  ticks0 = ticks;
  while (ticks - ticks0 < n) {
    80001f72:	fcc42783          	lw	a5,-52(s0)
    80001f76:	cbb9                	beqz	a5,80001fcc <sys_pause+0x80>
    80001f78:	f426                	sd	s1,40(sp)
    80001f7a:	f04a                	sd	s2,32(sp)
    80001f7c:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80001f7e:	00006997          	auipc	s3,0x6
    80001f82:	9fa9a983          	lw	s3,-1542(s3) # 80007978 <ticks>
    if (killed(myproc())) {
      release(&tickslock);
      return -1;
    }
    sleep_prepare(&ticks);
    80001f86:	00006917          	auipc	s2,0x6
    80001f8a:	9f290913          	addi	s2,s2,-1550 # 80007978 <ticks>
    release(&tickslock);
    80001f8e:	0000c497          	auipc	s1,0xc
    80001f92:	a5248493          	addi	s1,s1,-1454 # 8000d9e0 <tickslock>
    if (killed(myproc())) {
    80001f96:	df7fe0ef          	jal	80000d8c <myproc>
    80001f9a:	e52ff0ef          	jal	800015ec <killed>
    80001f9e:	e529                	bnez	a0,80001fe8 <sys_pause+0x9c>
    sleep_prepare(&ticks);
    80001fa0:	854a                	mv	a0,s2
    80001fa2:	bf2ff0ef          	jal	80001394 <sleep_prepare>
    release(&tickslock);
    80001fa6:	8526                	mv	a0,s1
    80001fa8:	3f1030ef          	jal	80005b98 <release>
    sleep();
    80001fac:	c24ff0ef          	jal	800013d0 <sleep>
    acquire(&tickslock);
    80001fb0:	8526                	mv	a0,s1
    80001fb2:	363030ef          	jal	80005b14 <acquire>
  while (ticks - ticks0 < n) {
    80001fb6:	00092783          	lw	a5,0(s2)
    80001fba:	413787bb          	subw	a5,a5,s3
    80001fbe:	fcc42703          	lw	a4,-52(s0)
    80001fc2:	fce7eae3          	bltu	a5,a4,80001f96 <sys_pause+0x4a>
    80001fc6:	74a2                	ld	s1,40(sp)
    80001fc8:	7902                	ld	s2,32(sp)
    80001fca:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80001fcc:	0000c517          	auipc	a0,0xc
    80001fd0:	a1450513          	addi	a0,a0,-1516 # 8000d9e0 <tickslock>
    80001fd4:	3c5030ef          	jal	80005b98 <release>
  return 0;
    80001fd8:	4501                	li	a0,0
}
    80001fda:	70e2                	ld	ra,56(sp)
    80001fdc:	7442                	ld	s0,48(sp)
    80001fde:	6121                	addi	sp,sp,64
    80001fe0:	8082                	ret
    n = 0;
    80001fe2:	fc042623          	sw	zero,-52(s0)
    80001fe6:	b741                	j	80001f66 <sys_pause+0x1a>
      release(&tickslock);
    80001fe8:	0000c517          	auipc	a0,0xc
    80001fec:	9f850513          	addi	a0,a0,-1544 # 8000d9e0 <tickslock>
    80001ff0:	3a9030ef          	jal	80005b98 <release>
      return -1;
    80001ff4:	557d                	li	a0,-1
    80001ff6:	74a2                	ld	s1,40(sp)
    80001ff8:	7902                	ld	s2,32(sp)
    80001ffa:	69e2                	ld	s3,24(sp)
    80001ffc:	bff9                	j	80001fda <sys_pause+0x8e>

0000000080001ffe <sys_kill>:

uint64
sys_kill(void)
{
    80001ffe:	1101                	addi	sp,sp,-32
    80002000:	ec06                	sd	ra,24(sp)
    80002002:	e822                	sd	s0,16(sp)
    80002004:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002006:	fec40593          	addi	a1,s0,-20
    8000200a:	4501                	li	a0,0
    8000200c:	cafff0ef          	jal	80001cba <argint>
  return kkill(pid);
    80002010:	fec42503          	lw	a0,-20(s0)
    80002014:	d4eff0ef          	jal	80001562 <kkill>
}
    80002018:	60e2                	ld	ra,24(sp)
    8000201a:	6442                	ld	s0,16(sp)
    8000201c:	6105                	addi	sp,sp,32
    8000201e:	8082                	ret

0000000080002020 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002020:	1101                	addi	sp,sp,-32
    80002022:	ec06                	sd	ra,24(sp)
    80002024:	e822                	sd	s0,16(sp)
    80002026:	e426                	sd	s1,8(sp)
    80002028:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    8000202a:	0000c517          	auipc	a0,0xc
    8000202e:	9b650513          	addi	a0,a0,-1610 # 8000d9e0 <tickslock>
    80002032:	2e3030ef          	jal	80005b14 <acquire>
  xticks = ticks;
    80002036:	00006797          	auipc	a5,0x6
    8000203a:	9427a783          	lw	a5,-1726(a5) # 80007978 <ticks>
    8000203e:	84be                	mv	s1,a5
  release(&tickslock);
    80002040:	0000c517          	auipc	a0,0xc
    80002044:	9a050513          	addi	a0,a0,-1632 # 8000d9e0 <tickslock>
    80002048:	351030ef          	jal	80005b98 <release>
  return xticks;
}
    8000204c:	02049513          	slli	a0,s1,0x20
    80002050:	9101                	srli	a0,a0,0x20
    80002052:	60e2                	ld	ra,24(sp)
    80002054:	6442                	ld	s0,16(sp)
    80002056:	64a2                	ld	s1,8(sp)
    80002058:	6105                	addi	sp,sp,32
    8000205a:	8082                	ret

000000008000205c <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    8000205c:	7179                	addi	sp,sp,-48
    8000205e:	f406                	sd	ra,40(sp)
    80002060:	f022                	sd	s0,32(sp)
    80002062:	ec26                	sd	s1,24(sp)
    80002064:	e84a                	sd	s2,16(sp)
    80002066:	e44e                	sd	s3,8(sp)
    80002068:	e052                	sd	s4,0(sp)
    8000206a:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    8000206c:	00005597          	auipc	a1,0x5
    80002070:	31c58593          	addi	a1,a1,796 # 80007388 <etext+0x388>
    80002074:	0000c517          	auipc	a0,0xc
    80002078:	98450513          	addi	a0,a0,-1660 # 8000d9f8 <bcache>
    8000207c:	219030ef          	jal	80005a94 <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002080:	00014797          	auipc	a5,0x14
    80002084:	97878793          	addi	a5,a5,-1672 # 800159f8 <bcache+0x8000>
    80002088:	00014717          	auipc	a4,0x14
    8000208c:	bd870713          	addi	a4,a4,-1064 # 80015c60 <bcache+0x8268>
    80002090:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002094:	2ae7bc23          	sd	a4,696(a5)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    80002098:	0000c497          	auipc	s1,0xc
    8000209c:	97848493          	addi	s1,s1,-1672 # 8000da10 <bcache+0x18>
    b->next = bcache.head.next;
    800020a0:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    800020a2:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    800020a4:	00005a17          	auipc	s4,0x5
    800020a8:	2eca0a13          	addi	s4,s4,748 # 80007390 <etext+0x390>
    b->next = bcache.head.next;
    800020ac:	2b893783          	ld	a5,696(s2)
    800020b0:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    800020b2:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    800020b6:	85d2                	mv	a1,s4
    800020b8:	01048513          	addi	a0,s1,16
    800020bc:	41a010ef          	jal	800034d6 <initsleeplock>
    bcache.head.next->prev = b;
    800020c0:	2b893783          	ld	a5,696(s2)
    800020c4:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    800020c6:	2a993c23          	sd	s1,696(s2)
  for (b = bcache.buf; b < bcache.buf + NBUF; b++) {
    800020ca:	45848493          	addi	s1,s1,1112
    800020ce:	fd349fe3          	bne	s1,s3,800020ac <binit+0x50>
  }
}
    800020d2:	70a2                	ld	ra,40(sp)
    800020d4:	7402                	ld	s0,32(sp)
    800020d6:	64e2                	ld	s1,24(sp)
    800020d8:	6942                	ld	s2,16(sp)
    800020da:	69a2                	ld	s3,8(sp)
    800020dc:	6a02                	ld	s4,0(sp)
    800020de:	6145                	addi	sp,sp,48
    800020e0:	8082                	ret

00000000800020e2 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf *
bread(uint dev, uint blockno)
{
    800020e2:	7179                	addi	sp,sp,-48
    800020e4:	f406                	sd	ra,40(sp)
    800020e6:	f022                	sd	s0,32(sp)
    800020e8:	ec26                	sd	s1,24(sp)
    800020ea:	e84a                	sd	s2,16(sp)
    800020ec:	e44e                	sd	s3,8(sp)
    800020ee:	1800                	addi	s0,sp,48
    800020f0:	892a                	mv	s2,a0
    800020f2:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    800020f4:	0000c517          	auipc	a0,0xc
    800020f8:	90450513          	addi	a0,a0,-1788 # 8000d9f8 <bcache>
    800020fc:	219030ef          	jal	80005b14 <acquire>
  for (b = bcache.head.next; b != &bcache.head; b = b->next) {
    80002100:	00014497          	auipc	s1,0x14
    80002104:	bb04b483          	ld	s1,-1104(s1) # 80015cb0 <bcache+0x82b8>
    80002108:	00014797          	auipc	a5,0x14
    8000210c:	b5878793          	addi	a5,a5,-1192 # 80015c60 <bcache+0x8268>
    80002110:	02f48b63          	beq	s1,a5,80002146 <bread+0x64>
    80002114:	873e                	mv	a4,a5
    80002116:	a021                	j	8000211e <bread+0x3c>
    80002118:	68a4                	ld	s1,80(s1)
    8000211a:	02e48663          	beq	s1,a4,80002146 <bread+0x64>
    if (b->dev == dev && b->blockno == blockno) {
    8000211e:	449c                	lw	a5,8(s1)
    80002120:	ff279ce3          	bne	a5,s2,80002118 <bread+0x36>
    80002124:	44dc                	lw	a5,12(s1)
    80002126:	ff3799e3          	bne	a5,s3,80002118 <bread+0x36>
      b->refcnt++;
    8000212a:	40bc                	lw	a5,64(s1)
    8000212c:	2785                	addiw	a5,a5,1
    8000212e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002130:	0000c517          	auipc	a0,0xc
    80002134:	8c850513          	addi	a0,a0,-1848 # 8000d9f8 <bcache>
    80002138:	261030ef          	jal	80005b98 <release>
      acquiresleep(&b->lock);
    8000213c:	01048513          	addi	a0,s1,16
    80002140:	3cc010ef          	jal	8000350c <acquiresleep>
      return b;
    80002144:	a889                	j	80002196 <bread+0xb4>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002146:	00014497          	auipc	s1,0x14
    8000214a:	b624b483          	ld	s1,-1182(s1) # 80015ca8 <bcache+0x82b0>
    8000214e:	00014797          	auipc	a5,0x14
    80002152:	b1278793          	addi	a5,a5,-1262 # 80015c60 <bcache+0x8268>
    80002156:	00f48863          	beq	s1,a5,80002166 <bread+0x84>
    8000215a:	873e                	mv	a4,a5
    if (b->refcnt == 0) {
    8000215c:	40bc                	lw	a5,64(s1)
    8000215e:	cb91                	beqz	a5,80002172 <bread+0x90>
  for (b = bcache.head.prev; b != &bcache.head; b = b->prev) {
    80002160:	64a4                	ld	s1,72(s1)
    80002162:	fee49de3          	bne	s1,a4,8000215c <bread+0x7a>
  panic("bget: no buffers");
    80002166:	00005517          	auipc	a0,0x5
    8000216a:	23250513          	addi	a0,a0,562 # 80007398 <etext+0x398>
    8000216e:	738030ef          	jal	800058a6 <panic>
      b->dev = dev;
    80002172:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002176:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    8000217a:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    8000217e:	4785                	li	a5,1
    80002180:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002182:	0000c517          	auipc	a0,0xc
    80002186:	87650513          	addi	a0,a0,-1930 # 8000d9f8 <bcache>
    8000218a:	20f030ef          	jal	80005b98 <release>
      acquiresleep(&b->lock);
    8000218e:	01048513          	addi	a0,s1,16
    80002192:	37a010ef          	jal	8000350c <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if (!b->valid) {
    80002196:	409c                	lw	a5,0(s1)
    80002198:	cb89                	beqz	a5,800021aa <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    8000219a:	8526                	mv	a0,s1
    8000219c:	70a2                	ld	ra,40(sp)
    8000219e:	7402                	ld	s0,32(sp)
    800021a0:	64e2                	ld	s1,24(sp)
    800021a2:	6942                	ld	s2,16(sp)
    800021a4:	69a2                	ld	s3,8(sp)
    800021a6:	6145                	addi	sp,sp,48
    800021a8:	8082                	ret
    virtio_disk_rw(b, 0);
    800021aa:	4581                	li	a1,0
    800021ac:	8526                	mv	a0,s1
    800021ae:	3f5020ef          	jal	80004da2 <virtio_disk_rw>
    b->valid = 1;
    800021b2:	4785                	li	a5,1
    800021b4:	c09c                	sw	a5,0(s1)
  return b;
    800021b6:	b7d5                	j	8000219a <bread+0xb8>

00000000800021b8 <bwrite>:

// Write b's contents to disk.  Must be locked.
// Only the log calls bwrite.
void
bwrite(struct buf *b)
{
    800021b8:	1101                	addi	sp,sp,-32
    800021ba:	ec06                	sd	ra,24(sp)
    800021bc:	e822                	sd	s0,16(sp)
    800021be:	e426                	sd	s1,8(sp)
    800021c0:	1000                	addi	s0,sp,32
    800021c2:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800021c4:	0541                	addi	a0,a0,16
    800021c6:	3d2010ef          	jal	80003598 <holdingsleep>
    800021ca:	c911                	beqz	a0,800021de <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    800021cc:	4585                	li	a1,1
    800021ce:	8526                	mv	a0,s1
    800021d0:	3d3020ef          	jal	80004da2 <virtio_disk_rw>
}
    800021d4:	60e2                	ld	ra,24(sp)
    800021d6:	6442                	ld	s0,16(sp)
    800021d8:	64a2                	ld	s1,8(sp)
    800021da:	6105                	addi	sp,sp,32
    800021dc:	8082                	ret
    panic("bwrite");
    800021de:	00005517          	auipc	a0,0x5
    800021e2:	1d250513          	addi	a0,a0,466 # 800073b0 <etext+0x3b0>
    800021e6:	6c0030ef          	jal	800058a6 <panic>

00000000800021ea <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    800021ea:	1101                	addi	sp,sp,-32
    800021ec:	ec06                	sd	ra,24(sp)
    800021ee:	e822                	sd	s0,16(sp)
    800021f0:	e426                	sd	s1,8(sp)
    800021f2:	e04a                	sd	s2,0(sp)
    800021f4:	1000                	addi	s0,sp,32
    800021f6:	84aa                	mv	s1,a0
  if (!holdingsleep(&b->lock))
    800021f8:	01050913          	addi	s2,a0,16
    800021fc:	854a                	mv	a0,s2
    800021fe:	39a010ef          	jal	80003598 <holdingsleep>
    80002202:	c125                	beqz	a0,80002262 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002204:	854a                	mv	a0,s2
    80002206:	35a010ef          	jal	80003560 <releasesleep>

  acquire(&bcache.lock);
    8000220a:	0000b517          	auipc	a0,0xb
    8000220e:	7ee50513          	addi	a0,a0,2030 # 8000d9f8 <bcache>
    80002212:	103030ef          	jal	80005b14 <acquire>
  b->refcnt--;
    80002216:	40bc                	lw	a5,64(s1)
    80002218:	37fd                	addiw	a5,a5,-1
    8000221a:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    8000221c:	e79d                	bnez	a5,8000224a <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000221e:	68b8                	ld	a4,80(s1)
    80002220:	64bc                	ld	a5,72(s1)
    80002222:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002224:	68b8                	ld	a4,80(s1)
    80002226:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002228:	00013797          	auipc	a5,0x13
    8000222c:	7d078793          	addi	a5,a5,2000 # 800159f8 <bcache+0x8000>
    80002230:	2b87b703          	ld	a4,696(a5)
    80002234:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002236:	00014717          	auipc	a4,0x14
    8000223a:	a2a70713          	addi	a4,a4,-1494 # 80015c60 <bcache+0x8268>
    8000223e:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002240:	2b87b703          	ld	a4,696(a5)
    80002244:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002246:	2a97bc23          	sd	s1,696(a5)
  }

  release(&bcache.lock);
    8000224a:	0000b517          	auipc	a0,0xb
    8000224e:	7ae50513          	addi	a0,a0,1966 # 8000d9f8 <bcache>
    80002252:	147030ef          	jal	80005b98 <release>
}
    80002256:	60e2                	ld	ra,24(sp)
    80002258:	6442                	ld	s0,16(sp)
    8000225a:	64a2                	ld	s1,8(sp)
    8000225c:	6902                	ld	s2,0(sp)
    8000225e:	6105                	addi	sp,sp,32
    80002260:	8082                	ret
    panic("brelse");
    80002262:	00005517          	auipc	a0,0x5
    80002266:	15650513          	addi	a0,a0,342 # 800073b8 <etext+0x3b8>
    8000226a:	63c030ef          	jal	800058a6 <panic>

000000008000226e <bpin>:

void
bpin(struct buf *b)
{
    8000226e:	1101                	addi	sp,sp,-32
    80002270:	ec06                	sd	ra,24(sp)
    80002272:	e822                	sd	s0,16(sp)
    80002274:	e426                	sd	s1,8(sp)
    80002276:	1000                	addi	s0,sp,32
    80002278:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000227a:	0000b517          	auipc	a0,0xb
    8000227e:	77e50513          	addi	a0,a0,1918 # 8000d9f8 <bcache>
    80002282:	093030ef          	jal	80005b14 <acquire>
  b->refcnt++;
    80002286:	40bc                	lw	a5,64(s1)
    80002288:	2785                	addiw	a5,a5,1
    8000228a:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000228c:	0000b517          	auipc	a0,0xb
    80002290:	76c50513          	addi	a0,a0,1900 # 8000d9f8 <bcache>
    80002294:	105030ef          	jal	80005b98 <release>
}
    80002298:	60e2                	ld	ra,24(sp)
    8000229a:	6442                	ld	s0,16(sp)
    8000229c:	64a2                	ld	s1,8(sp)
    8000229e:	6105                	addi	sp,sp,32
    800022a0:	8082                	ret

00000000800022a2 <bunpin>:

void
bunpin(struct buf *b)
{
    800022a2:	1101                	addi	sp,sp,-32
    800022a4:	ec06                	sd	ra,24(sp)
    800022a6:	e822                	sd	s0,16(sp)
    800022a8:	e426                	sd	s1,8(sp)
    800022aa:	1000                	addi	s0,sp,32
    800022ac:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800022ae:	0000b517          	auipc	a0,0xb
    800022b2:	74a50513          	addi	a0,a0,1866 # 8000d9f8 <bcache>
    800022b6:	05f030ef          	jal	80005b14 <acquire>
  b->refcnt--;
    800022ba:	40bc                	lw	a5,64(s1)
    800022bc:	37fd                	addiw	a5,a5,-1
    800022be:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800022c0:	0000b517          	auipc	a0,0xb
    800022c4:	73850513          	addi	a0,a0,1848 # 8000d9f8 <bcache>
    800022c8:	0d1030ef          	jal	80005b98 <release>
}
    800022cc:	60e2                	ld	ra,24(sp)
    800022ce:	6442                	ld	s0,16(sp)
    800022d0:	64a2                	ld	s1,8(sp)
    800022d2:	6105                	addi	sp,sp,32
    800022d4:	8082                	ret

00000000800022d6 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    800022d6:	1101                	addi	sp,sp,-32
    800022d8:	ec06                	sd	ra,24(sp)
    800022da:	e822                	sd	s0,16(sp)
    800022dc:	e426                	sd	s1,8(sp)
    800022de:	e04a                	sd	s2,0(sp)
    800022e0:	1000                	addi	s0,sp,32
    800022e2:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    800022e4:	00d5d79b          	srliw	a5,a1,0xd
    800022e8:	00014597          	auipc	a1,0x14
    800022ec:	dec5a583          	lw	a1,-532(a1) # 800160d4 <sb+0x1c>
    800022f0:	9dbd                	addw	a1,a1,a5
    800022f2:	df1ff0ef          	jal	800020e2 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    800022f6:	0074f713          	andi	a4,s1,7
    800022fa:	4785                	li	a5,1
    800022fc:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80002300:	14ce                	slli	s1,s1,0x33
  if ((bp->data[bi / 8] & m) == 0)
    80002302:	90d9                	srli	s1,s1,0x36
    80002304:	00950733          	add	a4,a0,s1
    80002308:	05874703          	lbu	a4,88(a4)
    8000230c:	00e7f6b3          	and	a3,a5,a4
    80002310:	c29d                	beqz	a3,80002336 <bfree+0x60>
    80002312:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi / 8] &= ~m;
    80002314:	94aa                	add	s1,s1,a0
    80002316:	fff7c793          	not	a5,a5
    8000231a:	8f7d                	and	a4,a4,a5
    8000231c:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002320:	082010ef          	jal	800033a2 <log_write>
  brelse(bp);
    80002324:	854a                	mv	a0,s2
    80002326:	ec5ff0ef          	jal	800021ea <brelse>
}
    8000232a:	60e2                	ld	ra,24(sp)
    8000232c:	6442                	ld	s0,16(sp)
    8000232e:	64a2                	ld	s1,8(sp)
    80002330:	6902                	ld	s2,0(sp)
    80002332:	6105                	addi	sp,sp,32
    80002334:	8082                	ret
    panic("freeing free block");
    80002336:	00005517          	auipc	a0,0x5
    8000233a:	08a50513          	addi	a0,a0,138 # 800073c0 <etext+0x3c0>
    8000233e:	568030ef          	jal	800058a6 <panic>

0000000080002342 <balloc>:
{
    80002342:	715d                	addi	sp,sp,-80
    80002344:	e486                	sd	ra,72(sp)
    80002346:	e0a2                	sd	s0,64(sp)
    80002348:	fc26                	sd	s1,56(sp)
    8000234a:	0880                	addi	s0,sp,80
  for (b = 0; b < sb.size; b += BPB) {
    8000234c:	00014797          	auipc	a5,0x14
    80002350:	d707a783          	lw	a5,-656(a5) # 800160bc <sb+0x4>
    80002354:	0e078263          	beqz	a5,80002438 <balloc+0xf6>
    80002358:	f84a                	sd	s2,48(sp)
    8000235a:	f44e                	sd	s3,40(sp)
    8000235c:	f052                	sd	s4,32(sp)
    8000235e:	ec56                	sd	s5,24(sp)
    80002360:	e85a                	sd	s6,16(sp)
    80002362:	e45e                	sd	s7,8(sp)
    80002364:	e062                	sd	s8,0(sp)
    80002366:	8baa                	mv	s7,a0
    80002368:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    8000236a:	00014b17          	auipc	s6,0x14
    8000236e:	d4eb0b13          	addi	s6,s6,-690 # 800160b8 <sb>
      m = 1 << (bi % 8);
    80002372:	4985                	li	s3,1
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002374:	6a09                	lui	s4,0x2
  for (b = 0; b < sb.size; b += BPB) {
    80002376:	6c09                	lui	s8,0x2
    80002378:	a09d                	j	800023de <balloc+0x9c>
        bp->data[bi / 8] |= m;           // Mark block in use.
    8000237a:	97ca                	add	a5,a5,s2
    8000237c:	8e55                	or	a2,a2,a3
    8000237e:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002382:	854a                	mv	a0,s2
    80002384:	01e010ef          	jal	800033a2 <log_write>
        brelse(bp);
    80002388:	854a                	mv	a0,s2
    8000238a:	e61ff0ef          	jal	800021ea <brelse>
  bp = bread(dev, bno);
    8000238e:	85a6                	mv	a1,s1
    80002390:	855e                	mv	a0,s7
    80002392:	d51ff0ef          	jal	800020e2 <bread>
    80002396:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002398:	40000613          	li	a2,1024
    8000239c:	4581                	li	a1,0
    8000239e:	05850513          	addi	a0,a0,88
    800023a2:	dbdfd0ef          	jal	8000015e <memset>
  log_write(bp);
    800023a6:	854a                	mv	a0,s2
    800023a8:	7fb000ef          	jal	800033a2 <log_write>
  brelse(bp);
    800023ac:	854a                	mv	a0,s2
    800023ae:	e3dff0ef          	jal	800021ea <brelse>
        return b + bi;
    800023b2:	7942                	ld	s2,48(sp)
    800023b4:	79a2                	ld	s3,40(sp)
    800023b6:	7a02                	ld	s4,32(sp)
    800023b8:	6ae2                	ld	s5,24(sp)
    800023ba:	6b42                	ld	s6,16(sp)
    800023bc:	6ba2                	ld	s7,8(sp)
    800023be:	6c02                	ld	s8,0(sp)
}
    800023c0:	8526                	mv	a0,s1
    800023c2:	60a6                	ld	ra,72(sp)
    800023c4:	6406                	ld	s0,64(sp)
    800023c6:	74e2                	ld	s1,56(sp)
    800023c8:	6161                	addi	sp,sp,80
    800023ca:	8082                	ret
    brelse(bp);
    800023cc:	854a                	mv	a0,s2
    800023ce:	e1dff0ef          	jal	800021ea <brelse>
  for (b = 0; b < sb.size; b += BPB) {
    800023d2:	015c0abb          	addw	s5,s8,s5
    800023d6:	004b2783          	lw	a5,4(s6)
    800023da:	04faf863          	bgeu	s5,a5,8000242a <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    800023de:	40dad59b          	sraiw	a1,s5,0xd
    800023e2:	01cb2783          	lw	a5,28(s6)
    800023e6:	9dbd                	addw	a1,a1,a5
    800023e8:	855e                	mv	a0,s7
    800023ea:	cf9ff0ef          	jal	800020e2 <bread>
    800023ee:	892a                	mv	s2,a0
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    800023f0:	004b2503          	lw	a0,4(s6)
    800023f4:	84d6                	mv	s1,s5
    800023f6:	4701                	li	a4,0
    800023f8:	fca4fae3          	bgeu	s1,a0,800023cc <balloc+0x8a>
      m = 1 << (bi % 8);
    800023fc:	00777693          	andi	a3,a4,7
    80002400:	00d996bb          	sllw	a3,s3,a3
      if ((bp->data[bi / 8] & m) == 0) { // Is block free?
    80002404:	41f7579b          	sraiw	a5,a4,0x1f
    80002408:	01d7d79b          	srliw	a5,a5,0x1d
    8000240c:	9fb9                	addw	a5,a5,a4
    8000240e:	4037d79b          	sraiw	a5,a5,0x3
    80002412:	00f90633          	add	a2,s2,a5
    80002416:	05864603          	lbu	a2,88(a2) # 1058 <_entry-0x7fffefa8>
    8000241a:	00c6f5b3          	and	a1,a3,a2
    8000241e:	ddb1                	beqz	a1,8000237a <balloc+0x38>
    for (bi = 0; bi < BPB && b + bi < sb.size; bi++) {
    80002420:	2705                	addiw	a4,a4,1
    80002422:	2485                	addiw	s1,s1,1
    80002424:	fd471ae3          	bne	a4,s4,800023f8 <balloc+0xb6>
    80002428:	b755                	j	800023cc <balloc+0x8a>
    8000242a:	7942                	ld	s2,48(sp)
    8000242c:	79a2                	ld	s3,40(sp)
    8000242e:	7a02                	ld	s4,32(sp)
    80002430:	6ae2                	ld	s5,24(sp)
    80002432:	6b42                	ld	s6,16(sp)
    80002434:	6ba2                	ld	s7,8(sp)
    80002436:	6c02                	ld	s8,0(sp)
  printk("balloc: out of blocks\n");
    80002438:	00005517          	auipc	a0,0x5
    8000243c:	fa050513          	addi	a0,a0,-96 # 800073d8 <etext+0x3d8>
    80002440:	12e030ef          	jal	8000556e <printk>
  return 0;
    80002444:	4481                	li	s1,0
    80002446:	bfad                	j	800023c0 <balloc+0x7e>

0000000080002448 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80002448:	7179                	addi	sp,sp,-48
    8000244a:	f406                	sd	ra,40(sp)
    8000244c:	f022                	sd	s0,32(sp)
    8000244e:	ec26                	sd	s1,24(sp)
    80002450:	e84a                	sd	s2,16(sp)
    80002452:	e44e                	sd	s3,8(sp)
    80002454:	1800                	addi	s0,sp,48
    80002456:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if (bn < NDIRECT) {
    80002458:	47ad                	li	a5,11
    8000245a:	02b7e363          	bltu	a5,a1,80002480 <bmap+0x38>
    if ((addr = ip->addrs[bn]) == 0) {
    8000245e:	02059793          	slli	a5,a1,0x20
    80002462:	01e7d593          	srli	a1,a5,0x1e
    80002466:	00b509b3          	add	s3,a0,a1
    8000246a:	0509a483          	lw	s1,80(s3)
    8000246e:	e0b5                	bnez	s1,800024d2 <bmap+0x8a>
      addr = balloc(ip->dev);
    80002470:	4108                	lw	a0,0(a0)
    80002472:	ed1ff0ef          	jal	80002342 <balloc>
    80002476:	84aa                	mv	s1,a0
      if (addr == 0)
    80002478:	cd29                	beqz	a0,800024d2 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    8000247a:	04a9a823          	sw	a0,80(s3)
    8000247e:	a891                	j	800024d2 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    80002480:	ff45879b          	addiw	a5,a1,-12
    80002484:	873e                	mv	a4,a5
    80002486:	89be                	mv	s3,a5

  if (bn < NINDIRECT) {
    80002488:	0ff00793          	li	a5,255
    8000248c:	06e7e763          	bltu	a5,a4,800024fa <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if ((addr = ip->addrs[NDIRECT]) == 0) {
    80002490:	08052483          	lw	s1,128(a0)
    80002494:	e891                	bnez	s1,800024a8 <bmap+0x60>
      addr = balloc(ip->dev);
    80002496:	4108                	lw	a0,0(a0)
    80002498:	eabff0ef          	jal	80002342 <balloc>
    8000249c:	84aa                	mv	s1,a0
      if (addr == 0)
    8000249e:	c915                	beqz	a0,800024d2 <bmap+0x8a>
    800024a0:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800024a2:	08a92023          	sw	a0,128(s2)
    800024a6:	a011                	j	800024aa <bmap+0x62>
    800024a8:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800024aa:	85a6                	mv	a1,s1
    800024ac:	00092503          	lw	a0,0(s2)
    800024b0:	c33ff0ef          	jal	800020e2 <bread>
    800024b4:	8a2a                	mv	s4,a0
    a = (uint *)bp->data;
    800024b6:	05850793          	addi	a5,a0,88
    if ((addr = a[bn]) == 0) {
    800024ba:	02099713          	slli	a4,s3,0x20
    800024be:	01e75593          	srli	a1,a4,0x1e
    800024c2:	97ae                	add	a5,a5,a1
    800024c4:	89be                	mv	s3,a5
    800024c6:	4384                	lw	s1,0(a5)
    800024c8:	cc89                	beqz	s1,800024e2 <bmap+0x9a>
      if (addr) {
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800024ca:	8552                	mv	a0,s4
    800024cc:	d1fff0ef          	jal	800021ea <brelse>
    return addr;
    800024d0:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    800024d2:	8526                	mv	a0,s1
    800024d4:	70a2                	ld	ra,40(sp)
    800024d6:	7402                	ld	s0,32(sp)
    800024d8:	64e2                	ld	s1,24(sp)
    800024da:	6942                	ld	s2,16(sp)
    800024dc:	69a2                	ld	s3,8(sp)
    800024de:	6145                	addi	sp,sp,48
    800024e0:	8082                	ret
      addr = balloc(ip->dev);
    800024e2:	00092503          	lw	a0,0(s2)
    800024e6:	e5dff0ef          	jal	80002342 <balloc>
    800024ea:	84aa                	mv	s1,a0
      if (addr) {
    800024ec:	dd79                	beqz	a0,800024ca <bmap+0x82>
        a[bn] = addr;
    800024ee:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    800024f2:	8552                	mv	a0,s4
    800024f4:	6af000ef          	jal	800033a2 <log_write>
    800024f8:	bfc9                	j	800024ca <bmap+0x82>
    800024fa:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    800024fc:	00005517          	auipc	a0,0x5
    80002500:	ef450513          	addi	a0,a0,-268 # 800073f0 <etext+0x3f0>
    80002504:	3a2030ef          	jal	800058a6 <panic>

0000000080002508 <iget>:
{
    80002508:	7179                	addi	sp,sp,-48
    8000250a:	f406                	sd	ra,40(sp)
    8000250c:	f022                	sd	s0,32(sp)
    8000250e:	ec26                	sd	s1,24(sp)
    80002510:	e84a                	sd	s2,16(sp)
    80002512:	e44e                	sd	s3,8(sp)
    80002514:	e052                	sd	s4,0(sp)
    80002516:	1800                	addi	s0,sp,48
    80002518:	89aa                	mv	s3,a0
    8000251a:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000251c:	00014517          	auipc	a0,0x14
    80002520:	bbc50513          	addi	a0,a0,-1092 # 800160d8 <itable>
    80002524:	5f0030ef          	jal	80005b14 <acquire>
  empty = 0;
    80002528:	4901                	li	s2,0
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    8000252a:	00014497          	auipc	s1,0x14
    8000252e:	bc648493          	addi	s1,s1,-1082 # 800160f0 <itable+0x18>
    80002532:	00015697          	auipc	a3,0x15
    80002536:	64e68693          	addi	a3,a3,1614 # 80017b80 <log>
    8000253a:	a819                	j	80002550 <iget+0x48>
    if (empty == 0 && ip->ref == 0) // Remember empty slot.
    8000253c:	0017b793          	seqz	a5,a5
    80002540:	00193713          	seqz	a4,s2
    80002544:	8ff9                	and	a5,a5,a4
    80002546:	eb85                	bnez	a5,80002576 <iget+0x6e>
  for (ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++) {
    80002548:	08848493          	addi	s1,s1,136
    8000254c:	02d48763          	beq	s1,a3,8000257a <iget+0x72>
    if (ip->ref > 0 && ip->dev == dev && ip->inum == inum) {
    80002550:	449c                	lw	a5,8(s1)
    80002552:	fef055e3          	blez	a5,8000253c <iget+0x34>
    80002556:	4098                	lw	a4,0(s1)
    80002558:	ff3718e3          	bne	a4,s3,80002548 <iget+0x40>
    8000255c:	40d8                	lw	a4,4(s1)
    8000255e:	ff4715e3          	bne	a4,s4,80002548 <iget+0x40>
      ip->ref++;
    80002562:	2785                	addiw	a5,a5,1
    80002564:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80002566:	00014517          	auipc	a0,0x14
    8000256a:	b7250513          	addi	a0,a0,-1166 # 800160d8 <itable>
    8000256e:	62a030ef          	jal	80005b98 <release>
      return ip;
    80002572:	8926                	mv	s2,s1
    80002574:	a025                	j	8000259c <iget+0x94>
      empty = ip;
    80002576:	8926                	mv	s2,s1
    80002578:	bfc1                	j	80002548 <iget+0x40>
  if (empty == 0)
    8000257a:	02090a63          	beqz	s2,800025ae <iget+0xa6>
  ip->dev = dev;
    8000257e:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80002582:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    80002586:	4785                	li	a5,1
    80002588:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    8000258c:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80002590:	00014517          	auipc	a0,0x14
    80002594:	b4850513          	addi	a0,a0,-1208 # 800160d8 <itable>
    80002598:	600030ef          	jal	80005b98 <release>
}
    8000259c:	854a                	mv	a0,s2
    8000259e:	70a2                	ld	ra,40(sp)
    800025a0:	7402                	ld	s0,32(sp)
    800025a2:	64e2                	ld	s1,24(sp)
    800025a4:	6942                	ld	s2,16(sp)
    800025a6:	69a2                	ld	s3,8(sp)
    800025a8:	6a02                	ld	s4,0(sp)
    800025aa:	6145                	addi	sp,sp,48
    800025ac:	8082                	ret
    panic("iget: no inodes");
    800025ae:	00005517          	auipc	a0,0x5
    800025b2:	e5a50513          	addi	a0,a0,-422 # 80007408 <etext+0x408>
    800025b6:	2f0030ef          	jal	800058a6 <panic>

00000000800025ba <iinit>:
{
    800025ba:	7179                	addi	sp,sp,-48
    800025bc:	f406                	sd	ra,40(sp)
    800025be:	f022                	sd	s0,32(sp)
    800025c0:	ec26                	sd	s1,24(sp)
    800025c2:	e84a                	sd	s2,16(sp)
    800025c4:	e44e                	sd	s3,8(sp)
    800025c6:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800025c8:	00005597          	auipc	a1,0x5
    800025cc:	e5058593          	addi	a1,a1,-432 # 80007418 <etext+0x418>
    800025d0:	00014517          	auipc	a0,0x14
    800025d4:	b0850513          	addi	a0,a0,-1272 # 800160d8 <itable>
    800025d8:	4bc030ef          	jal	80005a94 <initlock>
  for (i = 0; i < NINODE; i++) {
    800025dc:	00014497          	auipc	s1,0x14
    800025e0:	b2448493          	addi	s1,s1,-1244 # 80016100 <itable+0x28>
    800025e4:	00015997          	auipc	s3,0x15
    800025e8:	5ac98993          	addi	s3,s3,1452 # 80017b90 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    800025ec:	00005917          	auipc	s2,0x5
    800025f0:	e3490913          	addi	s2,s2,-460 # 80007420 <etext+0x420>
    800025f4:	85ca                	mv	a1,s2
    800025f6:	8526                	mv	a0,s1
    800025f8:	6df000ef          	jal	800034d6 <initsleeplock>
  for (i = 0; i < NINODE; i++) {
    800025fc:	08848493          	addi	s1,s1,136
    80002600:	ff349ae3          	bne	s1,s3,800025f4 <iinit+0x3a>
}
    80002604:	70a2                	ld	ra,40(sp)
    80002606:	7402                	ld	s0,32(sp)
    80002608:	64e2                	ld	s1,24(sp)
    8000260a:	6942                	ld	s2,16(sp)
    8000260c:	69a2                	ld	s3,8(sp)
    8000260e:	6145                	addi	sp,sp,48
    80002610:	8082                	ret

0000000080002612 <ialloc>:
{
    80002612:	7139                	addi	sp,sp,-64
    80002614:	fc06                	sd	ra,56(sp)
    80002616:	f822                	sd	s0,48(sp)
    80002618:	0080                	addi	s0,sp,64
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000261a:	00014717          	auipc	a4,0x14
    8000261e:	aaa72703          	lw	a4,-1366(a4) # 800160c4 <sb+0xc>
    80002622:	4785                	li	a5,1
    80002624:	06e7f063          	bgeu	a5,a4,80002684 <ialloc+0x72>
    80002628:	f426                	sd	s1,40(sp)
    8000262a:	f04a                	sd	s2,32(sp)
    8000262c:	ec4e                	sd	s3,24(sp)
    8000262e:	e852                	sd	s4,16(sp)
    80002630:	e456                	sd	s5,8(sp)
    80002632:	e05a                	sd	s6,0(sp)
    80002634:	8aaa                	mv	s5,a0
    80002636:	8b2e                	mv	s6,a1
    80002638:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    8000263a:	00014a17          	auipc	s4,0x14
    8000263e:	a7ea0a13          	addi	s4,s4,-1410 # 800160b8 <sb>
    80002642:	00495593          	srli	a1,s2,0x4
    80002646:	018a2783          	lw	a5,24(s4)
    8000264a:	9dbd                	addw	a1,a1,a5
    8000264c:	8556                	mv	a0,s5
    8000264e:	a95ff0ef          	jal	800020e2 <bread>
    80002652:	84aa                	mv	s1,a0
    dip = (struct dinode *)bp->data + inum % IPB;
    80002654:	05850993          	addi	s3,a0,88
    80002658:	00f97793          	andi	a5,s2,15
    8000265c:	079a                	slli	a5,a5,0x6
    8000265e:	99be                	add	s3,s3,a5
    if (dip->type == 0) { // a free inode
    80002660:	00099783          	lh	a5,0(s3)
    80002664:	cb9d                	beqz	a5,8000269a <ialloc+0x88>
    brelse(bp);
    80002666:	b85ff0ef          	jal	800021ea <brelse>
  for (inum = 1; inum < sb.ninodes; inum++) {
    8000266a:	0905                	addi	s2,s2,1
    8000266c:	00ca2703          	lw	a4,12(s4)
    80002670:	0009079b          	sext.w	a5,s2
    80002674:	fce7e7e3          	bltu	a5,a4,80002642 <ialloc+0x30>
    80002678:	74a2                	ld	s1,40(sp)
    8000267a:	7902                	ld	s2,32(sp)
    8000267c:	69e2                	ld	s3,24(sp)
    8000267e:	6a42                	ld	s4,16(sp)
    80002680:	6aa2                	ld	s5,8(sp)
    80002682:	6b02                	ld	s6,0(sp)
  printk("ialloc: no inodes\n");
    80002684:	00005517          	auipc	a0,0x5
    80002688:	da450513          	addi	a0,a0,-604 # 80007428 <etext+0x428>
    8000268c:	6e3020ef          	jal	8000556e <printk>
  return 0;
    80002690:	4501                	li	a0,0
}
    80002692:	70e2                	ld	ra,56(sp)
    80002694:	7442                	ld	s0,48(sp)
    80002696:	6121                	addi	sp,sp,64
    80002698:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000269a:	04000613          	li	a2,64
    8000269e:	4581                	li	a1,0
    800026a0:	854e                	mv	a0,s3
    800026a2:	abdfd0ef          	jal	8000015e <memset>
      dip->type = type;
    800026a6:	01699023          	sh	s6,0(s3)
      log_write(bp); // mark it allocated on the disk
    800026aa:	8526                	mv	a0,s1
    800026ac:	4f7000ef          	jal	800033a2 <log_write>
      brelse(bp);
    800026b0:	8526                	mv	a0,s1
    800026b2:	b39ff0ef          	jal	800021ea <brelse>
      return iget(dev, inum);
    800026b6:	0009059b          	sext.w	a1,s2
    800026ba:	8556                	mv	a0,s5
    800026bc:	e4dff0ef          	jal	80002508 <iget>
    800026c0:	74a2                	ld	s1,40(sp)
    800026c2:	7902                	ld	s2,32(sp)
    800026c4:	69e2                	ld	s3,24(sp)
    800026c6:	6a42                	ld	s4,16(sp)
    800026c8:	6aa2                	ld	s5,8(sp)
    800026ca:	6b02                	ld	s6,0(sp)
    800026cc:	b7d9                	j	80002692 <ialloc+0x80>

00000000800026ce <iupdate>:
{
    800026ce:	1101                	addi	sp,sp,-32
    800026d0:	ec06                	sd	ra,24(sp)
    800026d2:	e822                	sd	s0,16(sp)
    800026d4:	e426                	sd	s1,8(sp)
    800026d6:	e04a                	sd	s2,0(sp)
    800026d8:	1000                	addi	s0,sp,32
    800026da:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800026dc:	415c                	lw	a5,4(a0)
    800026de:	0047d79b          	srliw	a5,a5,0x4
    800026e2:	00014597          	auipc	a1,0x14
    800026e6:	9ee5a583          	lw	a1,-1554(a1) # 800160d0 <sb+0x18>
    800026ea:	9dbd                	addw	a1,a1,a5
    800026ec:	4108                	lw	a0,0(a0)
    800026ee:	9f5ff0ef          	jal	800020e2 <bread>
    800026f2:	892a                	mv	s2,a0
  dip = (struct dinode *)bp->data + ip->inum % IPB;
    800026f4:	05850793          	addi	a5,a0,88
    800026f8:	40d8                	lw	a4,4(s1)
    800026fa:	8b3d                	andi	a4,a4,15
    800026fc:	071a                	slli	a4,a4,0x6
    800026fe:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80002700:	04449703          	lh	a4,68(s1)
    80002704:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80002708:	04649703          	lh	a4,70(s1)
    8000270c:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80002710:	04849703          	lh	a4,72(s1)
    80002714:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80002718:	04a49703          	lh	a4,74(s1)
    8000271c:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80002720:	44f8                	lw	a4,76(s1)
    80002722:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    80002724:	03400613          	li	a2,52
    80002728:	05048593          	addi	a1,s1,80
    8000272c:	00c78513          	addi	a0,a5,12
    80002730:	a8bfd0ef          	jal	800001ba <memmove>
  log_write(bp);
    80002734:	854a                	mv	a0,s2
    80002736:	46d000ef          	jal	800033a2 <log_write>
  brelse(bp);
    8000273a:	854a                	mv	a0,s2
    8000273c:	aafff0ef          	jal	800021ea <brelse>
}
    80002740:	60e2                	ld	ra,24(sp)
    80002742:	6442                	ld	s0,16(sp)
    80002744:	64a2                	ld	s1,8(sp)
    80002746:	6902                	ld	s2,0(sp)
    80002748:	6105                	addi	sp,sp,32
    8000274a:	8082                	ret

000000008000274c <idup>:
{
    8000274c:	1101                	addi	sp,sp,-32
    8000274e:	ec06                	sd	ra,24(sp)
    80002750:	e822                	sd	s0,16(sp)
    80002752:	e426                	sd	s1,8(sp)
    80002754:	1000                	addi	s0,sp,32
    80002756:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002758:	00014517          	auipc	a0,0x14
    8000275c:	98050513          	addi	a0,a0,-1664 # 800160d8 <itable>
    80002760:	3b4030ef          	jal	80005b14 <acquire>
  ip->ref++;
    80002764:	449c                	lw	a5,8(s1)
    80002766:	2785                	addiw	a5,a5,1
    80002768:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    8000276a:	00014517          	auipc	a0,0x14
    8000276e:	96e50513          	addi	a0,a0,-1682 # 800160d8 <itable>
    80002772:	426030ef          	jal	80005b98 <release>
}
    80002776:	8526                	mv	a0,s1
    80002778:	60e2                	ld	ra,24(sp)
    8000277a:	6442                	ld	s0,16(sp)
    8000277c:	64a2                	ld	s1,8(sp)
    8000277e:	6105                	addi	sp,sp,32
    80002780:	8082                	ret

0000000080002782 <ilock>:
{
    80002782:	1101                	addi	sp,sp,-32
    80002784:	ec06                	sd	ra,24(sp)
    80002786:	e822                	sd	s0,16(sp)
    80002788:	e426                	sd	s1,8(sp)
    8000278a:	1000                	addi	s0,sp,32
  if (ip == 0 || ip->ref < 1)
    8000278c:	cd19                	beqz	a0,800027aa <ilock+0x28>
    8000278e:	84aa                	mv	s1,a0
    80002790:	451c                	lw	a5,8(a0)
    80002792:	00f05c63          	blez	a5,800027aa <ilock+0x28>
  acquiresleep(&ip->lock);
    80002796:	0541                	addi	a0,a0,16
    80002798:	575000ef          	jal	8000350c <acquiresleep>
  if (ip->valid == 0) {
    8000279c:	40bc                	lw	a5,64(s1)
    8000279e:	cf89                	beqz	a5,800027b8 <ilock+0x36>
}
    800027a0:	60e2                	ld	ra,24(sp)
    800027a2:	6442                	ld	s0,16(sp)
    800027a4:	64a2                	ld	s1,8(sp)
    800027a6:	6105                	addi	sp,sp,32
    800027a8:	8082                	ret
    800027aa:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800027ac:	00005517          	auipc	a0,0x5
    800027b0:	c9450513          	addi	a0,a0,-876 # 80007440 <etext+0x440>
    800027b4:	0f2030ef          	jal	800058a6 <panic>
    800027b8:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800027ba:	40dc                	lw	a5,4(s1)
    800027bc:	0047d79b          	srliw	a5,a5,0x4
    800027c0:	00014597          	auipc	a1,0x14
    800027c4:	9105a583          	lw	a1,-1776(a1) # 800160d0 <sb+0x18>
    800027c8:	9dbd                	addw	a1,a1,a5
    800027ca:	4088                	lw	a0,0(s1)
    800027cc:	917ff0ef          	jal	800020e2 <bread>
    800027d0:	892a                	mv	s2,a0
    dip = (struct dinode *)bp->data + ip->inum % IPB;
    800027d2:	05850593          	addi	a1,a0,88
    800027d6:	40dc                	lw	a5,4(s1)
    800027d8:	8bbd                	andi	a5,a5,15
    800027da:	079a                	slli	a5,a5,0x6
    800027dc:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    800027de:	00059783          	lh	a5,0(a1)
    800027e2:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    800027e6:	00259783          	lh	a5,2(a1)
    800027ea:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    800027ee:	00459783          	lh	a5,4(a1)
    800027f2:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    800027f6:	00659783          	lh	a5,6(a1)
    800027fa:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    800027fe:	459c                	lw	a5,8(a1)
    80002800:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80002802:	03400613          	li	a2,52
    80002806:	05b1                	addi	a1,a1,12
    80002808:	05048513          	addi	a0,s1,80
    8000280c:	9affd0ef          	jal	800001ba <memmove>
    brelse(bp);
    80002810:	854a                	mv	a0,s2
    80002812:	9d9ff0ef          	jal	800021ea <brelse>
    ip->valid = 1;
    80002816:	4785                	li	a5,1
    80002818:	c0bc                	sw	a5,64(s1)
    if (ip->type == 0)
    8000281a:	04449783          	lh	a5,68(s1)
    8000281e:	c399                	beqz	a5,80002824 <ilock+0xa2>
    80002820:	6902                	ld	s2,0(sp)
    80002822:	bfbd                	j	800027a0 <ilock+0x1e>
      panic("ilock: no type");
    80002824:	00005517          	auipc	a0,0x5
    80002828:	c2450513          	addi	a0,a0,-988 # 80007448 <etext+0x448>
    8000282c:	07a030ef          	jal	800058a6 <panic>

0000000080002830 <iunlock>:
{
    80002830:	1101                	addi	sp,sp,-32
    80002832:	ec06                	sd	ra,24(sp)
    80002834:	e822                	sd	s0,16(sp)
    80002836:	e426                	sd	s1,8(sp)
    80002838:	e04a                	sd	s2,0(sp)
    8000283a:	1000                	addi	s0,sp,32
  if (ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    8000283c:	c505                	beqz	a0,80002864 <iunlock+0x34>
    8000283e:	84aa                	mv	s1,a0
    80002840:	01050913          	addi	s2,a0,16
    80002844:	854a                	mv	a0,s2
    80002846:	553000ef          	jal	80003598 <holdingsleep>
    8000284a:	cd09                	beqz	a0,80002864 <iunlock+0x34>
    8000284c:	449c                	lw	a5,8(s1)
    8000284e:	00f05b63          	blez	a5,80002864 <iunlock+0x34>
  releasesleep(&ip->lock);
    80002852:	854a                	mv	a0,s2
    80002854:	50d000ef          	jal	80003560 <releasesleep>
}
    80002858:	60e2                	ld	ra,24(sp)
    8000285a:	6442                	ld	s0,16(sp)
    8000285c:	64a2                	ld	s1,8(sp)
    8000285e:	6902                	ld	s2,0(sp)
    80002860:	6105                	addi	sp,sp,32
    80002862:	8082                	ret
    panic("iunlock");
    80002864:	00005517          	auipc	a0,0x5
    80002868:	bf450513          	addi	a0,a0,-1036 # 80007458 <etext+0x458>
    8000286c:	03a030ef          	jal	800058a6 <panic>

0000000080002870 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80002870:	7179                	addi	sp,sp,-48
    80002872:	f406                	sd	ra,40(sp)
    80002874:	f022                	sd	s0,32(sp)
    80002876:	ec26                	sd	s1,24(sp)
    80002878:	e84a                	sd	s2,16(sp)
    8000287a:	e44e                	sd	s3,8(sp)
    8000287c:	1800                	addi	s0,sp,48
    8000287e:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for (i = 0; i < NDIRECT; i++) {
    80002880:	05050493          	addi	s1,a0,80
    80002884:	08050913          	addi	s2,a0,128
    80002888:	a021                	j	80002890 <itrunc+0x20>
    8000288a:	0491                	addi	s1,s1,4
    8000288c:	01248b63          	beq	s1,s2,800028a2 <itrunc+0x32>
    if (ip->addrs[i]) {
    80002890:	408c                	lw	a1,0(s1)
    80002892:	dde5                	beqz	a1,8000288a <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80002894:	0009a503          	lw	a0,0(s3)
    80002898:	a3fff0ef          	jal	800022d6 <bfree>
      ip->addrs[i] = 0;
    8000289c:	0004a023          	sw	zero,0(s1)
    800028a0:	b7ed                	j	8000288a <itrunc+0x1a>
    }
  }

  if (ip->addrs[NDIRECT]) {
    800028a2:	0809a583          	lw	a1,128(s3)
    800028a6:	ed89                	bnez	a1,800028c0 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800028a8:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800028ac:	854e                	mv	a0,s3
    800028ae:	e21ff0ef          	jal	800026ce <iupdate>
}
    800028b2:	70a2                	ld	ra,40(sp)
    800028b4:	7402                	ld	s0,32(sp)
    800028b6:	64e2                	ld	s1,24(sp)
    800028b8:	6942                	ld	s2,16(sp)
    800028ba:	69a2                	ld	s3,8(sp)
    800028bc:	6145                	addi	sp,sp,48
    800028be:	8082                	ret
    800028c0:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800028c2:	0009a503          	lw	a0,0(s3)
    800028c6:	81dff0ef          	jal	800020e2 <bread>
    800028ca:	8a2a                	mv	s4,a0
    for (j = 0; j < NINDIRECT; j++) {
    800028cc:	05850493          	addi	s1,a0,88
    800028d0:	45850913          	addi	s2,a0,1112
    800028d4:	a021                	j	800028dc <itrunc+0x6c>
    800028d6:	0491                	addi	s1,s1,4
    800028d8:	01248963          	beq	s1,s2,800028ea <itrunc+0x7a>
      if (a[j])
    800028dc:	408c                	lw	a1,0(s1)
    800028de:	dde5                	beqz	a1,800028d6 <itrunc+0x66>
        bfree(ip->dev, a[j]);
    800028e0:	0009a503          	lw	a0,0(s3)
    800028e4:	9f3ff0ef          	jal	800022d6 <bfree>
    800028e8:	b7fd                	j	800028d6 <itrunc+0x66>
    brelse(bp);
    800028ea:	8552                	mv	a0,s4
    800028ec:	8ffff0ef          	jal	800021ea <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    800028f0:	0809a583          	lw	a1,128(s3)
    800028f4:	0009a503          	lw	a0,0(s3)
    800028f8:	9dfff0ef          	jal	800022d6 <bfree>
    ip->addrs[NDIRECT] = 0;
    800028fc:	0809a023          	sw	zero,128(s3)
    80002900:	6a02                	ld	s4,0(sp)
    80002902:	b75d                	j	800028a8 <itrunc+0x38>

0000000080002904 <iput>:
{
    80002904:	7179                	addi	sp,sp,-48
    80002906:	f406                	sd	ra,40(sp)
    80002908:	f022                	sd	s0,32(sp)
    8000290a:	ec26                	sd	s1,24(sp)
    8000290c:	1800                	addi	s0,sp,48
    8000290e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002910:	00013517          	auipc	a0,0x13
    80002914:	7c850513          	addi	a0,a0,1992 # 800160d8 <itable>
    80002918:	1fc030ef          	jal	80005b14 <acquire>
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000291c:	449c                	lw	a5,8(s1)
    8000291e:	4705                	li	a4,1
    80002920:	00e78f63          	beq	a5,a4,8000293e <iput+0x3a>
  ip->ref--;
    80002924:	37fd                	addiw	a5,a5,-1
    80002926:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002928:	00013517          	auipc	a0,0x13
    8000292c:	7b050513          	addi	a0,a0,1968 # 800160d8 <itable>
    80002930:	268030ef          	jal	80005b98 <release>
}
    80002934:	70a2                	ld	ra,40(sp)
    80002936:	7402                	ld	s0,32(sp)
    80002938:	64e2                	ld	s1,24(sp)
    8000293a:	6145                	addi	sp,sp,48
    8000293c:	8082                	ret
  int last = (ip->ref == 1 && ip->valid && ip->nlink == 0);
    8000293e:	40b8                	lw	a4,64(s1)
    80002940:	d375                	beqz	a4,80002924 <iput+0x20>
    80002942:	e84a                	sd	s2,16(sp)
    80002944:	e052                	sd	s4,0(sp)
  uint dev = ip->dev, inum = ip->inum;
    80002946:	0004aa03          	lw	s4,0(s1)
    8000294a:	0044a903          	lw	s2,4(s1)
  if (last) {
    8000294e:	04a49703          	lh	a4,74(s1)
    80002952:	ef3d                	bnez	a4,800029d0 <iput+0xcc>
    80002954:	e44e                	sd	s3,8(sp)
    acquiresleep(&ip->lock);
    80002956:	01048793          	addi	a5,s1,16
    8000295a:	89be                	mv	s3,a5
    8000295c:	853e                	mv	a0,a5
    8000295e:	3af000ef          	jal	8000350c <acquiresleep>
    release(&itable.lock);
    80002962:	00013517          	auipc	a0,0x13
    80002966:	77650513          	addi	a0,a0,1910 # 800160d8 <itable>
    8000296a:	22e030ef          	jal	80005b98 <release>
    itrunc(ip); // free the data blocks (type stays nonzero on disk)
    8000296e:	8526                	mv	a0,s1
    80002970:	f01ff0ef          	jal	80002870 <itrunc>
    ip->valid = 0;
    80002974:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    80002978:	854e                	mv	a0,s3
    8000297a:	3e7000ef          	jal	80003560 <releasesleep>
    acquire(&itable.lock);
    8000297e:	00013517          	auipc	a0,0x13
    80002982:	75a50513          	addi	a0,a0,1882 # 800160d8 <itable>
    80002986:	18e030ef          	jal	80005b14 <acquire>
  ip->ref--;
    8000298a:	449c                	lw	a5,8(s1)
    8000298c:	37fd                	addiw	a5,a5,-1
    8000298e:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80002990:	00013517          	auipc	a0,0x13
    80002994:	74850513          	addi	a0,a0,1864 # 800160d8 <itable>
    80002998:	200030ef          	jal	80005b98 <release>
  struct buf *bp = bread(dev, IBLOCK(inum, sb));
    8000299c:	0049579b          	srliw	a5,s2,0x4
    800029a0:	00013597          	auipc	a1,0x13
    800029a4:	7305a583          	lw	a1,1840(a1) # 800160d0 <sb+0x18>
    800029a8:	9dbd                	addw	a1,a1,a5
    800029aa:	8552                	mv	a0,s4
    800029ac:	f36ff0ef          	jal	800020e2 <bread>
    800029b0:	84aa                	mv	s1,a0
  struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    800029b2:	00f97793          	andi	a5,s2,15
  dip->type = 0;
    800029b6:	079a                	slli	a5,a5,0x6
    800029b8:	97aa                	add	a5,a5,a0
    800029ba:	04079c23          	sh	zero,88(a5)
  log_write(bp);
    800029be:	1e5000ef          	jal	800033a2 <log_write>
  brelse(bp);
    800029c2:	8526                	mv	a0,s1
    800029c4:	827ff0ef          	jal	800021ea <brelse>
}
    800029c8:	6942                	ld	s2,16(sp)
    800029ca:	69a2                	ld	s3,8(sp)
    800029cc:	6a02                	ld	s4,0(sp)
    800029ce:	b79d                	j	80002934 <iput+0x30>
    800029d0:	6942                	ld	s2,16(sp)
    800029d2:	6a02                	ld	s4,0(sp)
    800029d4:	bf81                	j	80002924 <iput+0x20>

00000000800029d6 <iunlockput>:
{
    800029d6:	1101                	addi	sp,sp,-32
    800029d8:	ec06                	sd	ra,24(sp)
    800029da:	e822                	sd	s0,16(sp)
    800029dc:	e426                	sd	s1,8(sp)
    800029de:	1000                	addi	s0,sp,32
    800029e0:	84aa                	mv	s1,a0
  iunlock(ip);
    800029e2:	e4fff0ef          	jal	80002830 <iunlock>
  iput(ip);
    800029e6:	8526                	mv	a0,s1
    800029e8:	f1dff0ef          	jal	80002904 <iput>
}
    800029ec:	60e2                	ld	ra,24(sp)
    800029ee:	6442                	ld	s0,16(sp)
    800029f0:	64a2                	ld	s1,8(sp)
    800029f2:	6105                	addi	sp,sp,32
    800029f4:	8082                	ret

00000000800029f6 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800029f6:	00013717          	auipc	a4,0x13
    800029fa:	6ce72703          	lw	a4,1742(a4) # 800160c4 <sb+0xc>
    800029fe:	4785                	li	a5,1
    80002a00:	0ae7fe63          	bgeu	a5,a4,80002abc <ireclaim+0xc6>
{
    80002a04:	7139                	addi	sp,sp,-64
    80002a06:	fc06                	sd	ra,56(sp)
    80002a08:	f822                	sd	s0,48(sp)
    80002a0a:	f426                	sd	s1,40(sp)
    80002a0c:	f04a                	sd	s2,32(sp)
    80002a0e:	ec4e                	sd	s3,24(sp)
    80002a10:	e852                	sd	s4,16(sp)
    80002a12:	e456                	sd	s5,8(sp)
    80002a14:	e05a                	sd	s6,0(sp)
    80002a16:	0080                	addi	s0,sp,64
    80002a18:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002a1a:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002a1c:	00013a17          	auipc	s4,0x13
    80002a20:	69ca0a13          	addi	s4,s4,1692 # 800160b8 <sb>
      printk("ireclaim: orphaned inode %d\n", inum);
    80002a24:	00005b17          	auipc	s6,0x5
    80002a28:	a3cb0b13          	addi	s6,s6,-1476 # 80007460 <etext+0x460>
    80002a2c:	a099                	j	80002a72 <ireclaim+0x7c>
    80002a2e:	85ce                	mv	a1,s3
    80002a30:	855a                	mv	a0,s6
    80002a32:	33d020ef          	jal	8000556e <printk>
      ip = iget(dev, inum);
    80002a36:	85ce                	mv	a1,s3
    80002a38:	8556                	mv	a0,s5
    80002a3a:	acfff0ef          	jal	80002508 <iget>
    80002a3e:	89aa                	mv	s3,a0
    brelse(bp);
    80002a40:	854a                	mv	a0,s2
    80002a42:	fa8ff0ef          	jal	800021ea <brelse>
    if (ip) {
    80002a46:	00098f63          	beqz	s3,80002a64 <ireclaim+0x6e>
      begin_op();
    80002a4a:	7aa000ef          	jal	800031f4 <begin_op>
      ilock(ip);
    80002a4e:	854e                	mv	a0,s3
    80002a50:	d33ff0ef          	jal	80002782 <ilock>
      iunlock(ip);
    80002a54:	854e                	mv	a0,s3
    80002a56:	ddbff0ef          	jal	80002830 <iunlock>
      iput(ip);
    80002a5a:	854e                	mv	a0,s3
    80002a5c:	ea9ff0ef          	jal	80002904 <iput>
      end_op();
    80002a60:	021000ef          	jal	80003280 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002a64:	0485                	addi	s1,s1,1
    80002a66:	00ca2703          	lw	a4,12(s4)
    80002a6a:	0004879b          	sext.w	a5,s1
    80002a6e:	02e7fd63          	bgeu	a5,a4,80002aa8 <ireclaim+0xb2>
    80002a72:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002a76:	0044d593          	srli	a1,s1,0x4
    80002a7a:	018a2783          	lw	a5,24(s4)
    80002a7e:	9dbd                	addw	a1,a1,a5
    80002a80:	8556                	mv	a0,s5
    80002a82:	e60ff0ef          	jal	800020e2 <bread>
    80002a86:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80002a88:	05850793          	addi	a5,a0,88
    80002a8c:	00f9f713          	andi	a4,s3,15
    80002a90:	071a                	slli	a4,a4,0x6
    80002a92:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) { // is an orphaned inode
    80002a94:	00079703          	lh	a4,0(a5)
    80002a98:	c701                	beqz	a4,80002aa0 <ireclaim+0xaa>
    80002a9a:	00679783          	lh	a5,6(a5)
    80002a9e:	dbc1                	beqz	a5,80002a2e <ireclaim+0x38>
    brelse(bp);
    80002aa0:	854a                	mv	a0,s2
    80002aa2:	f48ff0ef          	jal	800021ea <brelse>
    if (ip) {
    80002aa6:	bf7d                	j	80002a64 <ireclaim+0x6e>
}
    80002aa8:	70e2                	ld	ra,56(sp)
    80002aaa:	7442                	ld	s0,48(sp)
    80002aac:	74a2                	ld	s1,40(sp)
    80002aae:	7902                	ld	s2,32(sp)
    80002ab0:	69e2                	ld	s3,24(sp)
    80002ab2:	6a42                	ld	s4,16(sp)
    80002ab4:	6aa2                	ld	s5,8(sp)
    80002ab6:	6b02                	ld	s6,0(sp)
    80002ab8:	6121                	addi	sp,sp,64
    80002aba:	8082                	ret
    80002abc:	8082                	ret

0000000080002abe <fsinit>:
{
    80002abe:	1101                	addi	sp,sp,-32
    80002ac0:	ec06                	sd	ra,24(sp)
    80002ac2:	e822                	sd	s0,16(sp)
    80002ac4:	e426                	sd	s1,8(sp)
    80002ac6:	e04a                	sd	s2,0(sp)
    80002ac8:	1000                	addi	s0,sp,32
    80002aca:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    80002acc:	4585                	li	a1,1
    80002ace:	e14ff0ef          	jal	800020e2 <bread>
    80002ad2:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002ad4:	02000613          	li	a2,32
    80002ad8:	05850593          	addi	a1,a0,88
    80002adc:	00013517          	auipc	a0,0x13
    80002ae0:	5dc50513          	addi	a0,a0,1500 # 800160b8 <sb>
    80002ae4:	ed6fd0ef          	jal	800001ba <memmove>
  brelse(bp);
    80002ae8:	8526                	mv	a0,s1
    80002aea:	f00ff0ef          	jal	800021ea <brelse>
  if (sb.magic != FSMAGIC)
    80002aee:	00013717          	auipc	a4,0x13
    80002af2:	5ca72703          	lw	a4,1482(a4) # 800160b8 <sb>
    80002af6:	102037b7          	lui	a5,0x10203
    80002afa:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002afe:	02f71263          	bne	a4,a5,80002b22 <fsinit+0x64>
  initlog(dev, &sb);
    80002b02:	00013597          	auipc	a1,0x13
    80002b06:	5b658593          	addi	a1,a1,1462 # 800160b8 <sb>
    80002b0a:	854a                	mv	a0,s2
    80002b0c:	666000ef          	jal	80003172 <initlog>
  ireclaim(dev);
    80002b10:	854a                	mv	a0,s2
    80002b12:	ee5ff0ef          	jal	800029f6 <ireclaim>
}
    80002b16:	60e2                	ld	ra,24(sp)
    80002b18:	6442                	ld	s0,16(sp)
    80002b1a:	64a2                	ld	s1,8(sp)
    80002b1c:	6902                	ld	s2,0(sp)
    80002b1e:	6105                	addi	sp,sp,32
    80002b20:	8082                	ret
    panic("invalid file system");
    80002b22:	00005517          	auipc	a0,0x5
    80002b26:	95e50513          	addi	a0,a0,-1698 # 80007480 <etext+0x480>
    80002b2a:	57d020ef          	jal	800058a6 <panic>

0000000080002b2e <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80002b2e:	1141                	addi	sp,sp,-16
    80002b30:	e406                	sd	ra,8(sp)
    80002b32:	e022                	sd	s0,0(sp)
    80002b34:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80002b36:	411c                	lw	a5,0(a0)
    80002b38:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80002b3a:	415c                	lw	a5,4(a0)
    80002b3c:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80002b3e:	04451783          	lh	a5,68(a0)
    80002b42:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80002b46:	04a51783          	lh	a5,74(a0)
    80002b4a:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80002b4e:	04c56783          	lwu	a5,76(a0)
    80002b52:	e99c                	sd	a5,16(a1)
}
    80002b54:	60a2                	ld	ra,8(sp)
    80002b56:	6402                	ld	s0,0(sp)
    80002b58:	0141                	addi	sp,sp,16
    80002b5a:	8082                	ret

0000000080002b5c <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80002b5c:	457c                	lw	a5,76(a0)
    80002b5e:	0ed7e663          	bltu	a5,a3,80002c4a <readi+0xee>
{
    80002b62:	7159                	addi	sp,sp,-112
    80002b64:	f486                	sd	ra,104(sp)
    80002b66:	f0a2                	sd	s0,96(sp)
    80002b68:	eca6                	sd	s1,88(sp)
    80002b6a:	e0d2                	sd	s4,64(sp)
    80002b6c:	fc56                	sd	s5,56(sp)
    80002b6e:	f85a                	sd	s6,48(sp)
    80002b70:	f45e                	sd	s7,40(sp)
    80002b72:	1880                	addi	s0,sp,112
    80002b74:	8b2a                	mv	s6,a0
    80002b76:	8bae                	mv	s7,a1
    80002b78:	8a32                	mv	s4,a2
    80002b7a:	84b6                	mv	s1,a3
    80002b7c:	8aba                	mv	s5,a4
  if (off > ip->size || off + n < off)
    80002b7e:	9f35                	addw	a4,a4,a3
    return 0;
    80002b80:	4501                	li	a0,0
  if (off > ip->size || off + n < off)
    80002b82:	0ad76b63          	bltu	a4,a3,80002c38 <readi+0xdc>
    80002b86:	e4ce                	sd	s3,72(sp)
  if (off + n > ip->size)
    80002b88:	00e7f463          	bgeu	a5,a4,80002b90 <readi+0x34>
    n = ip->size - off;
    80002b8c:	40d78abb          	subw	s5,a5,a3

  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002b90:	080a8b63          	beqz	s5,80002c26 <readi+0xca>
    80002b94:	e8ca                	sd	s2,80(sp)
    80002b96:	f062                	sd	s8,32(sp)
    80002b98:	ec66                	sd	s9,24(sp)
    80002b9a:	e86a                	sd	s10,16(sp)
    80002b9c:	e46e                	sd	s11,8(sp)
    80002b9e:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80002ba0:	40000c93          	li	s9,1024
    if (either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80002ba4:	5c7d                	li	s8,-1
    80002ba6:	a80d                	j	80002bd8 <readi+0x7c>
    80002ba8:	020d1d93          	slli	s11,s10,0x20
    80002bac:	020ddd93          	srli	s11,s11,0x20
    80002bb0:	05890613          	addi	a2,s2,88
    80002bb4:	86ee                	mv	a3,s11
    80002bb6:	963e                	add	a2,a2,a5
    80002bb8:	85d2                	mv	a1,s4
    80002bba:	855e                	mv	a0,s7
    80002bbc:	b63fe0ef          	jal	8000171e <either_copyout>
    80002bc0:	05850363          	beq	a0,s8,80002c06 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80002bc4:	854a                	mv	a0,s2
    80002bc6:	e24ff0ef          	jal	800021ea <brelse>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002bca:	013d09bb          	addw	s3,s10,s3
    80002bce:	009d04bb          	addw	s1,s10,s1
    80002bd2:	9a6e                	add	s4,s4,s11
    80002bd4:	0559f363          	bgeu	s3,s5,80002c1a <readi+0xbe>
    uint addr = bmap(ip, off / BSIZE);
    80002bd8:	00a4d59b          	srliw	a1,s1,0xa
    80002bdc:	855a                	mv	a0,s6
    80002bde:	86bff0ef          	jal	80002448 <bmap>
    80002be2:	85aa                	mv	a1,a0
    if (addr == 0)
    80002be4:	c139                	beqz	a0,80002c2a <readi+0xce>
    bp = bread(ip->dev, addr);
    80002be6:	000b2503          	lw	a0,0(s6)
    80002bea:	cf8ff0ef          	jal	800020e2 <bread>
    80002bee:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80002bf0:	3ff4f793          	andi	a5,s1,1023
    80002bf4:	40fc873b          	subw	a4,s9,a5
    80002bf8:	413a86bb          	subw	a3,s5,s3
    80002bfc:	8d3a                	mv	s10,a4
    80002bfe:	fae6f5e3          	bgeu	a3,a4,80002ba8 <readi+0x4c>
    80002c02:	8d36                	mv	s10,a3
    80002c04:	b755                	j	80002ba8 <readi+0x4c>
      brelse(bp);
    80002c06:	854a                	mv	a0,s2
    80002c08:	de2ff0ef          	jal	800021ea <brelse>
      tot = -1;
    80002c0c:	59fd                	li	s3,-1
      break;
    80002c0e:	6946                	ld	s2,80(sp)
    80002c10:	7c02                	ld	s8,32(sp)
    80002c12:	6ce2                	ld	s9,24(sp)
    80002c14:	6d42                	ld	s10,16(sp)
    80002c16:	6da2                	ld	s11,8(sp)
    80002c18:	a831                	j	80002c34 <readi+0xd8>
    80002c1a:	6946                	ld	s2,80(sp)
    80002c1c:	7c02                	ld	s8,32(sp)
    80002c1e:	6ce2                	ld	s9,24(sp)
    80002c20:	6d42                	ld	s10,16(sp)
    80002c22:	6da2                	ld	s11,8(sp)
    80002c24:	a801                	j	80002c34 <readi+0xd8>
  for (tot = 0; tot < n; tot += m, off += m, dst += m) {
    80002c26:	89d6                	mv	s3,s5
    80002c28:	a031                	j	80002c34 <readi+0xd8>
    80002c2a:	6946                	ld	s2,80(sp)
    80002c2c:	7c02                	ld	s8,32(sp)
    80002c2e:	6ce2                	ld	s9,24(sp)
    80002c30:	6d42                	ld	s10,16(sp)
    80002c32:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80002c34:	854e                	mv	a0,s3
    80002c36:	69a6                	ld	s3,72(sp)
}
    80002c38:	70a6                	ld	ra,104(sp)
    80002c3a:	7406                	ld	s0,96(sp)
    80002c3c:	64e6                	ld	s1,88(sp)
    80002c3e:	6a06                	ld	s4,64(sp)
    80002c40:	7ae2                	ld	s5,56(sp)
    80002c42:	7b42                	ld	s6,48(sp)
    80002c44:	7ba2                	ld	s7,40(sp)
    80002c46:	6165                	addi	sp,sp,112
    80002c48:	8082                	ret
    return 0;
    80002c4a:	4501                	li	a0,0
}
    80002c4c:	8082                	ret

0000000080002c4e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if (off > ip->size || off + n < off)
    80002c4e:	457c                	lw	a5,76(a0)
    80002c50:	10d7e163          	bltu	a5,a3,80002d52 <writei+0x104>
{
    80002c54:	7159                	addi	sp,sp,-112
    80002c56:	f486                	sd	ra,104(sp)
    80002c58:	f0a2                	sd	s0,96(sp)
    80002c5a:	e8ca                	sd	s2,80(sp)
    80002c5c:	e0d2                	sd	s4,64(sp)
    80002c5e:	fc56                	sd	s5,56(sp)
    80002c60:	f85a                	sd	s6,48(sp)
    80002c62:	f45e                	sd	s7,40(sp)
    80002c64:	1880                	addi	s0,sp,112
    80002c66:	8aaa                	mv	s5,a0
    80002c68:	8bae                	mv	s7,a1
    80002c6a:	8a32                	mv	s4,a2
    80002c6c:	8936                	mv	s2,a3
    80002c6e:	8b3a                	mv	s6,a4
  if (off > ip->size || off + n < off)
    80002c70:	9f35                	addw	a4,a4,a3
    return -1;
  if (off + n > MAXFILE * BSIZE)
    80002c72:	000437b7          	lui	a5,0x43
    80002c76:	00e7b7b3          	sltu	a5,a5,a4
  if (off > ip->size || off + n < off)
    80002c7a:	00d73733          	sltu	a4,a4,a3
  if (off + n > MAXFILE * BSIZE)
    80002c7e:	8fd9                	or	a5,a5,a4
    80002c80:	ef91                	bnez	a5,80002c9c <writei+0x4e>
    80002c82:	e4ce                	sd	s3,72(sp)
    return -1;

  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002c84:	0a0b0f63          	beqz	s6,80002d42 <writei+0xf4>
    80002c88:	eca6                	sd	s1,88(sp)
    80002c8a:	f062                	sd	s8,32(sp)
    80002c8c:	ec66                	sd	s9,24(sp)
    80002c8e:	e86a                	sd	s10,16(sp)
    80002c90:	e46e                	sd	s11,8(sp)
    80002c92:	4981                	li	s3,0
    uint addr = bmap(ip, off / BSIZE);
    if (addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off % BSIZE);
    80002c94:	40000c93          	li	s9,1024
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80002c98:	5c7d                	li	s8,-1
    80002c9a:	a835                	j	80002cd6 <writei+0x88>
    return -1;
    80002c9c:	557d                	li	a0,-1
    80002c9e:	a849                	j	80002d30 <writei+0xe2>
    if (either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80002ca0:	020d1d93          	slli	s11,s10,0x20
    80002ca4:	020ddd93          	srli	s11,s11,0x20
    80002ca8:	05848513          	addi	a0,s1,88
    80002cac:	86ee                	mv	a3,s11
    80002cae:	8652                	mv	a2,s4
    80002cb0:	85de                	mv	a1,s7
    80002cb2:	953e                	add	a0,a0,a5
    80002cb4:	ab7fe0ef          	jal	8000176a <either_copyin>
    80002cb8:	05850663          	beq	a0,s8,80002d04 <writei+0xb6>
      // Might have partially updated the block, so we need to log it.
      log_write(bp);
      brelse(bp);
      break;
    }
    log_write(bp);
    80002cbc:	8526                	mv	a0,s1
    80002cbe:	6e4000ef          	jal	800033a2 <log_write>
    brelse(bp);
    80002cc2:	8526                	mv	a0,s1
    80002cc4:	d26ff0ef          	jal	800021ea <brelse>
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002cc8:	013d09bb          	addw	s3,s10,s3
    80002ccc:	012d093b          	addw	s2,s10,s2
    80002cd0:	9a6e                	add	s4,s4,s11
    80002cd2:	0369ff63          	bgeu	s3,s6,80002d10 <writei+0xc2>
    uint addr = bmap(ip, off / BSIZE);
    80002cd6:	00a9559b          	srliw	a1,s2,0xa
    80002cda:	8556                	mv	a0,s5
    80002cdc:	f6cff0ef          	jal	80002448 <bmap>
    80002ce0:	85aa                	mv	a1,a0
    if (addr == 0)
    80002ce2:	c51d                	beqz	a0,80002d10 <writei+0xc2>
    bp = bread(ip->dev, addr);
    80002ce4:	000aa503          	lw	a0,0(s5)
    80002ce8:	bfaff0ef          	jal	800020e2 <bread>
    80002cec:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off % BSIZE);
    80002cee:	3ff97793          	andi	a5,s2,1023
    80002cf2:	40fc873b          	subw	a4,s9,a5
    80002cf6:	413b06bb          	subw	a3,s6,s3
    80002cfa:	8d3a                	mv	s10,a4
    80002cfc:	fae6f2e3          	bgeu	a3,a4,80002ca0 <writei+0x52>
    80002d00:	8d36                	mv	s10,a3
    80002d02:	bf79                	j	80002ca0 <writei+0x52>
      log_write(bp);
    80002d04:	8526                	mv	a0,s1
    80002d06:	69c000ef          	jal	800033a2 <log_write>
      brelse(bp);
    80002d0a:	8526                	mv	a0,s1
    80002d0c:	cdeff0ef          	jal	800021ea <brelse>
  }

  if (off > ip->size)
    80002d10:	04caa783          	lw	a5,76(s5)
    80002d14:	0327f963          	bgeu	a5,s2,80002d46 <writei+0xf8>
    ip->size = off;
    80002d18:	052aa623          	sw	s2,76(s5)
    80002d1c:	64e6                	ld	s1,88(sp)
    80002d1e:	7c02                	ld	s8,32(sp)
    80002d20:	6ce2                	ld	s9,24(sp)
    80002d22:	6d42                	ld	s10,16(sp)
    80002d24:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80002d26:	8556                	mv	a0,s5
    80002d28:	9a7ff0ef          	jal	800026ce <iupdate>

  return tot;
    80002d2c:	854e                	mv	a0,s3
    80002d2e:	69a6                	ld	s3,72(sp)
}
    80002d30:	70a6                	ld	ra,104(sp)
    80002d32:	7406                	ld	s0,96(sp)
    80002d34:	6946                	ld	s2,80(sp)
    80002d36:	6a06                	ld	s4,64(sp)
    80002d38:	7ae2                	ld	s5,56(sp)
    80002d3a:	7b42                	ld	s6,48(sp)
    80002d3c:	7ba2                	ld	s7,40(sp)
    80002d3e:	6165                	addi	sp,sp,112
    80002d40:	8082                	ret
  for (tot = 0; tot < n; tot += m, off += m, src += m) {
    80002d42:	89da                	mv	s3,s6
    80002d44:	b7cd                	j	80002d26 <writei+0xd8>
    80002d46:	64e6                	ld	s1,88(sp)
    80002d48:	7c02                	ld	s8,32(sp)
    80002d4a:	6ce2                	ld	s9,24(sp)
    80002d4c:	6d42                	ld	s10,16(sp)
    80002d4e:	6da2                	ld	s11,8(sp)
    80002d50:	bfd9                	j	80002d26 <writei+0xd8>
    return -1;
    80002d52:	557d                	li	a0,-1
}
    80002d54:	8082                	ret

0000000080002d56 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80002d56:	1141                	addi	sp,sp,-16
    80002d58:	e406                	sd	ra,8(sp)
    80002d5a:	e022                	sd	s0,0(sp)
    80002d5c:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80002d5e:	4639                	li	a2,14
    80002d60:	ccefd0ef          	jal	8000022e <strncmp>
}
    80002d64:	60a2                	ld	ra,8(sp)
    80002d66:	6402                	ld	s0,0(sp)
    80002d68:	0141                	addi	sp,sp,16
    80002d6a:	8082                	ret

0000000080002d6c <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode *
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80002d6c:	711d                	addi	sp,sp,-96
    80002d6e:	ec86                	sd	ra,88(sp)
    80002d70:	e8a2                	sd	s0,80(sp)
    80002d72:	e4a6                	sd	s1,72(sp)
    80002d74:	e0ca                	sd	s2,64(sp)
    80002d76:	fc4e                	sd	s3,56(sp)
    80002d78:	f852                	sd	s4,48(sp)
    80002d7a:	f456                	sd	s5,40(sp)
    80002d7c:	f05a                	sd	s6,32(sp)
    80002d7e:	ec5e                	sd	s7,24(sp)
    80002d80:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if (dp->type != T_DIR)
    80002d82:	04451703          	lh	a4,68(a0)
    80002d86:	4785                	li	a5,1
    80002d88:	02f71963          	bne	a4,a5,80002dba <dirlookup+0x4e>
    80002d8c:	892a                	mv	s2,a0
    80002d8e:	8aae                	mv	s5,a1
    80002d90:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002d92:	457c                	lw	a5,76(a0)
    80002d94:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002d96:	fa040a13          	addi	s4,s0,-96
    80002d9a:	49c1                	li	s3,16
      panic("dirlookup read");
    if (de.inum == 0)
      continue;
    if (namecmp(name, de.name) == 0) {
    80002d9c:	fa240b13          	addi	s6,s0,-94
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002da0:	ef95                	bnez	a5,80002ddc <dirlookup+0x70>
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80002da2:	4501                	li	a0,0
}
    80002da4:	60e6                	ld	ra,88(sp)
    80002da6:	6446                	ld	s0,80(sp)
    80002da8:	64a6                	ld	s1,72(sp)
    80002daa:	6906                	ld	s2,64(sp)
    80002dac:	79e2                	ld	s3,56(sp)
    80002dae:	7a42                	ld	s4,48(sp)
    80002db0:	7aa2                	ld	s5,40(sp)
    80002db2:	7b02                	ld	s6,32(sp)
    80002db4:	6be2                	ld	s7,24(sp)
    80002db6:	6125                	addi	sp,sp,96
    80002db8:	8082                	ret
    panic("dirlookup not DIR");
    80002dba:	00004517          	auipc	a0,0x4
    80002dbe:	6de50513          	addi	a0,a0,1758 # 80007498 <etext+0x498>
    80002dc2:	2e5020ef          	jal	800058a6 <panic>
      panic("dirlookup read");
    80002dc6:	00004517          	auipc	a0,0x4
    80002dca:	6ea50513          	addi	a0,a0,1770 # 800074b0 <etext+0x4b0>
    80002dce:	2d9020ef          	jal	800058a6 <panic>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002dd2:	24c1                	addiw	s1,s1,16
    80002dd4:	04c92783          	lw	a5,76(s2)
    80002dd8:	fcf4f5e3          	bgeu	s1,a5,80002da2 <dirlookup+0x36>
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002ddc:	874e                	mv	a4,s3
    80002dde:	86a6                	mv	a3,s1
    80002de0:	8652                	mv	a2,s4
    80002de2:	4581                	li	a1,0
    80002de4:	854a                	mv	a0,s2
    80002de6:	d77ff0ef          	jal	80002b5c <readi>
    80002dea:	fd351ee3          	bne	a0,s3,80002dc6 <dirlookup+0x5a>
    if (de.inum == 0)
    80002dee:	fa045783          	lhu	a5,-96(s0)
    80002df2:	d3e5                	beqz	a5,80002dd2 <dirlookup+0x66>
    if (namecmp(name, de.name) == 0) {
    80002df4:	85da                	mv	a1,s6
    80002df6:	8556                	mv	a0,s5
    80002df8:	f5fff0ef          	jal	80002d56 <namecmp>
    80002dfc:	f979                	bnez	a0,80002dd2 <dirlookup+0x66>
      if (poff)
    80002dfe:	000b8463          	beqz	s7,80002e06 <dirlookup+0x9a>
        *poff = off;
    80002e02:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    80002e06:	fa045583          	lhu	a1,-96(s0)
    80002e0a:	00092503          	lw	a0,0(s2)
    80002e0e:	efaff0ef          	jal	80002508 <iget>
    80002e12:	bf49                	j	80002da4 <dirlookup+0x38>

0000000080002e14 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode *
namex(char *path, int nameiparent, char *name)
{
    80002e14:	711d                	addi	sp,sp,-96
    80002e16:	ec86                	sd	ra,88(sp)
    80002e18:	e8a2                	sd	s0,80(sp)
    80002e1a:	e4a6                	sd	s1,72(sp)
    80002e1c:	e0ca                	sd	s2,64(sp)
    80002e1e:	fc4e                	sd	s3,56(sp)
    80002e20:	f852                	sd	s4,48(sp)
    80002e22:	f456                	sd	s5,40(sp)
    80002e24:	f05a                	sd	s6,32(sp)
    80002e26:	ec5e                	sd	s7,24(sp)
    80002e28:	e862                	sd	s8,16(sp)
    80002e2a:	e466                	sd	s9,8(sp)
    80002e2c:	e06a                	sd	s10,0(sp)
    80002e2e:	1080                	addi	s0,sp,96
    80002e30:	84aa                	mv	s1,a0
    80002e32:	8b2e                	mv	s6,a1
    80002e34:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if (*path == '/')
    80002e36:	00054703          	lbu	a4,0(a0)
    80002e3a:	02f00793          	li	a5,47
    80002e3e:	00f70f63          	beq	a4,a5,80002e5c <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80002e42:	f4bfd0ef          	jal	80000d8c <myproc>
    80002e46:	15853503          	ld	a0,344(a0)
    80002e4a:	903ff0ef          	jal	8000274c <idup>
    80002e4e:	8a2a                	mv	s4,a0
  while (*path == '/')
    80002e50:	02f00993          	li	s3,47
  if (len >= DIRSIZ)
    80002e54:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80002e56:	4cb9                	li	s9,14

  while ((path = skipelem(path, name)) != 0) {
    ilock(ip);
    if (ip->type != T_DIR) {
    80002e58:	4b85                	li	s7,1
    80002e5a:	a075                	j	80002f06 <namex+0xf2>
    ip = iget(ROOTDEV, ROOTINO);
    80002e5c:	4585                	li	a1,1
    80002e5e:	852e                	mv	a0,a1
    80002e60:	ea8ff0ef          	jal	80002508 <iget>
    80002e64:	8a2a                	mv	s4,a0
    80002e66:	b7ed                	j	80002e50 <namex+0x3c>
      iunlockput(ip);
    80002e68:	8552                	mv	a0,s4
    80002e6a:	b6dff0ef          	jal	800029d6 <iunlockput>
      return 0;
    80002e6e:	4a01                	li	s4,0
  if (nameiparent) {
    iput(ip);
    return 0;
  }
  return ip;
}
    80002e70:	8552                	mv	a0,s4
    80002e72:	60e6                	ld	ra,88(sp)
    80002e74:	6446                	ld	s0,80(sp)
    80002e76:	64a6                	ld	s1,72(sp)
    80002e78:	6906                	ld	s2,64(sp)
    80002e7a:	79e2                	ld	s3,56(sp)
    80002e7c:	7a42                	ld	s4,48(sp)
    80002e7e:	7aa2                	ld	s5,40(sp)
    80002e80:	7b02                	ld	s6,32(sp)
    80002e82:	6be2                	ld	s7,24(sp)
    80002e84:	6c42                	ld	s8,16(sp)
    80002e86:	6ca2                	ld	s9,8(sp)
    80002e88:	6d02                	ld	s10,0(sp)
    80002e8a:	6125                	addi	sp,sp,96
    80002e8c:	8082                	ret
      iunlockput(ip);
    80002e8e:	8552                	mv	a0,s4
    80002e90:	b47ff0ef          	jal	800029d6 <iunlockput>
      return 0;
    80002e94:	bfe9                	j	80002e6e <namex+0x5a>
      iunlock(ip);
    80002e96:	8552                	mv	a0,s4
    80002e98:	999ff0ef          	jal	80002830 <iunlock>
      return ip;
    80002e9c:	bfd1                	j	80002e70 <namex+0x5c>
      iunlockput(ip);
    80002e9e:	8552                	mv	a0,s4
    80002ea0:	b37ff0ef          	jal	800029d6 <iunlockput>
      return 0;
    80002ea4:	8a4a                	mv	s4,s2
    80002ea6:	b7e9                	j	80002e70 <namex+0x5c>
  while (*path != '/' && *path != 0)
    80002ea8:	8926                	mv	s2,s1
  len = path - s;
    80002eaa:	4d01                	li	s10,0
    80002eac:	4601                	li	a2,0
    memmove(name, s, len);
    80002eae:	2601                	sext.w	a2,a2
    80002eb0:	85a6                	mv	a1,s1
    80002eb2:	8556                	mv	a0,s5
    80002eb4:	b06fd0ef          	jal	800001ba <memmove>
    name[len] = 0;
    80002eb8:	9d56                	add	s10,s10,s5
    80002eba:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffde150>
    80002ebe:	84ca                	mv	s1,s2
  while (*path == '/')
    80002ec0:	0004c783          	lbu	a5,0(s1)
    80002ec4:	01379763          	bne	a5,s3,80002ed2 <namex+0xbe>
    path++;
    80002ec8:	0485                	addi	s1,s1,1
  while (*path == '/')
    80002eca:	0004c783          	lbu	a5,0(s1)
    80002ece:	ff378de3          	beq	a5,s3,80002ec8 <namex+0xb4>
    ilock(ip);
    80002ed2:	8552                	mv	a0,s4
    80002ed4:	8afff0ef          	jal	80002782 <ilock>
    if (ip->type != T_DIR) {
    80002ed8:	044a1783          	lh	a5,68(s4)
    80002edc:	f97796e3          	bne	a5,s7,80002e68 <namex+0x54>
    if (ip->nlink == 0) {
    80002ee0:	04aa1783          	lh	a5,74(s4)
    80002ee4:	d7cd                	beqz	a5,80002e8e <namex+0x7a>
    if (nameiparent && *path == '\0') {
    80002ee6:	000b0563          	beqz	s6,80002ef0 <namex+0xdc>
    80002eea:	0004c783          	lbu	a5,0(s1)
    80002eee:	d7c5                	beqz	a5,80002e96 <namex+0x82>
    if ((next = dirlookup(ip, name, 0)) == 0) {
    80002ef0:	4601                	li	a2,0
    80002ef2:	85d6                	mv	a1,s5
    80002ef4:	8552                	mv	a0,s4
    80002ef6:	e77ff0ef          	jal	80002d6c <dirlookup>
    80002efa:	892a                	mv	s2,a0
    80002efc:	d14d                	beqz	a0,80002e9e <namex+0x8a>
    iunlockput(ip);
    80002efe:	8552                	mv	a0,s4
    80002f00:	ad7ff0ef          	jal	800029d6 <iunlockput>
    ip = next;
    80002f04:	8a4a                	mv	s4,s2
  while (*path == '/')
    80002f06:	0004c783          	lbu	a5,0(s1)
    80002f0a:	01379763          	bne	a5,s3,80002f18 <namex+0x104>
    path++;
    80002f0e:	0485                	addi	s1,s1,1
  while (*path == '/')
    80002f10:	0004c783          	lbu	a5,0(s1)
    80002f14:	ff378de3          	beq	a5,s3,80002f0e <namex+0xfa>
  if (*path == 0)
    80002f18:	c7a1                	beqz	a5,80002f60 <namex+0x14c>
  while (*path != '/' && *path != 0)
    80002f1a:	0004c703          	lbu	a4,0(s1)
    80002f1e:	fd170793          	addi	a5,a4,-47
    80002f22:	00f037b3          	snez	a5,a5
    80002f26:	00e03733          	snez	a4,a4
    80002f2a:	8ff9                	and	a5,a5,a4
    80002f2c:	dfb5                	beqz	a5,80002ea8 <namex+0x94>
    80002f2e:	8926                	mv	s2,s1
    path++;
    80002f30:	0905                	addi	s2,s2,1
  while (*path != '/' && *path != 0)
    80002f32:	00094703          	lbu	a4,0(s2)
    80002f36:	fd170793          	addi	a5,a4,-47
    80002f3a:	00f037b3          	snez	a5,a5
    80002f3e:	00e03733          	snez	a4,a4
    80002f42:	8ff9                	and	a5,a5,a4
    80002f44:	f7f5                	bnez	a5,80002f30 <namex+0x11c>
  len = path - s;
    80002f46:	40990633          	sub	a2,s2,s1
    80002f4a:	00060d1b          	sext.w	s10,a2
  if (len >= DIRSIZ)
    80002f4e:	f7ac50e3          	bge	s8,s10,80002eae <namex+0x9a>
    memmove(name, s, DIRSIZ);
    80002f52:	8666                	mv	a2,s9
    80002f54:	85a6                	mv	a1,s1
    80002f56:	8556                	mv	a0,s5
    80002f58:	a62fd0ef          	jal	800001ba <memmove>
    80002f5c:	84ca                	mv	s1,s2
    80002f5e:	b78d                	j	80002ec0 <namex+0xac>
  if (nameiparent) {
    80002f60:	f00b08e3          	beqz	s6,80002e70 <namex+0x5c>
    iput(ip);
    80002f64:	8552                	mv	a0,s4
    80002f66:	99fff0ef          	jal	80002904 <iput>
    return 0;
    80002f6a:	b711                	j	80002e6e <namex+0x5a>

0000000080002f6c <dirlink>:
{
    80002f6c:	715d                	addi	sp,sp,-80
    80002f6e:	e486                	sd	ra,72(sp)
    80002f70:	e0a2                	sd	s0,64(sp)
    80002f72:	f84a                	sd	s2,48(sp)
    80002f74:	ec56                	sd	s5,24(sp)
    80002f76:	e85a                	sd	s6,16(sp)
    80002f78:	0880                	addi	s0,sp,80
    80002f7a:	892a                	mv	s2,a0
    80002f7c:	8aae                	mv	s5,a1
    80002f7e:	8b32                	mv	s6,a2
  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80002f80:	4601                	li	a2,0
    80002f82:	debff0ef          	jal	80002d6c <dirlookup>
    80002f86:	ed1d                	bnez	a0,80002fc4 <dirlink+0x58>
    80002f88:	fc26                	sd	s1,56(sp)
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002f8a:	04c92483          	lw	s1,76(s2)
    80002f8e:	c4b9                	beqz	s1,80002fdc <dirlink+0x70>
    80002f90:	f44e                	sd	s3,40(sp)
    80002f92:	f052                	sd	s4,32(sp)
    80002f94:	4481                	li	s1,0
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002f96:	fb040a13          	addi	s4,s0,-80
    80002f9a:	49c1                	li	s3,16
    80002f9c:	874e                	mv	a4,s3
    80002f9e:	86a6                	mv	a3,s1
    80002fa0:	8652                	mv	a2,s4
    80002fa2:	4581                	li	a1,0
    80002fa4:	854a                	mv	a0,s2
    80002fa6:	bb7ff0ef          	jal	80002b5c <readi>
    80002faa:	03351163          	bne	a0,s3,80002fcc <dirlink+0x60>
    if (de.inum == 0)
    80002fae:	fb045783          	lhu	a5,-80(s0)
    80002fb2:	c39d                	beqz	a5,80002fd8 <dirlink+0x6c>
  for (off = 0; off < dp->size; off += sizeof(de)) {
    80002fb4:	24c1                	addiw	s1,s1,16
    80002fb6:	04c92783          	lw	a5,76(s2)
    80002fba:	fef4e1e3          	bltu	s1,a5,80002f9c <dirlink+0x30>
    80002fbe:	79a2                	ld	s3,40(sp)
    80002fc0:	7a02                	ld	s4,32(sp)
    80002fc2:	a829                	j	80002fdc <dirlink+0x70>
    iput(ip);
    80002fc4:	941ff0ef          	jal	80002904 <iput>
    return -1;
    80002fc8:	557d                	li	a0,-1
    80002fca:	a83d                	j	80003008 <dirlink+0x9c>
      panic("dirlink read");
    80002fcc:	00004517          	auipc	a0,0x4
    80002fd0:	4f450513          	addi	a0,a0,1268 # 800074c0 <etext+0x4c0>
    80002fd4:	0d3020ef          	jal	800058a6 <panic>
    80002fd8:	79a2                	ld	s3,40(sp)
    80002fda:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80002fdc:	4639                	li	a2,14
    80002fde:	85d6                	mv	a1,s5
    80002fe0:	fb240513          	addi	a0,s0,-78
    80002fe4:	a80fd0ef          	jal	80000264 <strncpy>
  de.inum = inum;
    80002fe8:	fb641823          	sh	s6,-80(s0)
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002fec:	4741                	li	a4,16
    80002fee:	86a6                	mv	a3,s1
    80002ff0:	fb040613          	addi	a2,s0,-80
    80002ff4:	4581                	li	a1,0
    80002ff6:	854a                	mv	a0,s2
    80002ff8:	c57ff0ef          	jal	80002c4e <writei>
    80002ffc:	1541                	addi	a0,a0,-16
    80002ffe:	00a03533          	snez	a0,a0
    80003002:	40a0053b          	negw	a0,a0
    80003006:	74e2                	ld	s1,56(sp)
}
    80003008:	60a6                	ld	ra,72(sp)
    8000300a:	6406                	ld	s0,64(sp)
    8000300c:	7942                	ld	s2,48(sp)
    8000300e:	6ae2                	ld	s5,24(sp)
    80003010:	6b42                	ld	s6,16(sp)
    80003012:	6161                	addi	sp,sp,80
    80003014:	8082                	ret

0000000080003016 <namei>:

struct inode *
namei(char *path)
{
    80003016:	1101                	addi	sp,sp,-32
    80003018:	ec06                	sd	ra,24(sp)
    8000301a:	e822                	sd	s0,16(sp)
    8000301c:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    8000301e:	fe040613          	addi	a2,s0,-32
    80003022:	4581                	li	a1,0
    80003024:	df1ff0ef          	jal	80002e14 <namex>
}
    80003028:	60e2                	ld	ra,24(sp)
    8000302a:	6442                	ld	s0,16(sp)
    8000302c:	6105                	addi	sp,sp,32
    8000302e:	8082                	ret

0000000080003030 <nameiparent>:

struct inode *
nameiparent(char *path, char *name)
{
    80003030:	1141                	addi	sp,sp,-16
    80003032:	e406                	sd	ra,8(sp)
    80003034:	e022                	sd	s0,0(sp)
    80003036:	0800                	addi	s0,sp,16
    80003038:	862e                	mv	a2,a1
  return namex(path, 1, name);
    8000303a:	4585                	li	a1,1
    8000303c:	dd9ff0ef          	jal	80002e14 <namex>
}
    80003040:	60a2                	ld	ra,8(sp)
    80003042:	6402                	ld	s0,0(sp)
    80003044:	0141                	addi	sp,sp,16
    80003046:	8082                	ret

0000000080003048 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003048:	1101                	addi	sp,sp,-32
    8000304a:	ec06                	sd	ra,24(sp)
    8000304c:	e822                	sd	s0,16(sp)
    8000304e:	e426                	sd	s1,8(sp)
    80003050:	e04a                	sd	s2,0(sp)
    80003052:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003054:	00015917          	auipc	s2,0x15
    80003058:	b2c90913          	addi	s2,s2,-1236 # 80017b80 <log>
    8000305c:	01892583          	lw	a1,24(s2)
    80003060:	02492503          	lw	a0,36(s2)
    80003064:	87eff0ef          	jal	800020e2 <bread>
    80003068:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *)(buf->data);
  int i;
  hb->n = log.lh.n;
    8000306a:	02c92603          	lw	a2,44(s2)
    8000306e:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003070:	00c05f63          	blez	a2,8000308e <write_head+0x46>
    80003074:	00015717          	auipc	a4,0x15
    80003078:	b3c70713          	addi	a4,a4,-1220 # 80017bb0 <log+0x30>
    8000307c:	87aa                	mv	a5,a0
    8000307e:	060a                	slli	a2,a2,0x2
    80003080:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003082:	4314                	lw	a3,0(a4)
    80003084:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003086:	0711                	addi	a4,a4,4
    80003088:	0791                	addi	a5,a5,4 # 43004 <_entry-0x7ffbcffc>
    8000308a:	fec79ce3          	bne	a5,a2,80003082 <write_head+0x3a>
  }
  bwrite(buf);
    8000308e:	8526                	mv	a0,s1
    80003090:	928ff0ef          	jal	800021b8 <bwrite>
  brelse(buf);
    80003094:	8526                	mv	a0,s1
    80003096:	954ff0ef          	jal	800021ea <brelse>
}
    8000309a:	60e2                	ld	ra,24(sp)
    8000309c:	6442                	ld	s0,16(sp)
    8000309e:	64a2                	ld	s1,8(sp)
    800030a0:	6902                	ld	s2,0(sp)
    800030a2:	6105                	addi	sp,sp,32
    800030a4:	8082                	ret

00000000800030a6 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800030a6:	00015797          	auipc	a5,0x15
    800030aa:	b067a783          	lw	a5,-1274(a5) # 80017bac <log+0x2c>
    800030ae:	0cf05163          	blez	a5,80003170 <install_trans+0xca>
{
    800030b2:	715d                	addi	sp,sp,-80
    800030b4:	e486                	sd	ra,72(sp)
    800030b6:	e0a2                	sd	s0,64(sp)
    800030b8:	fc26                	sd	s1,56(sp)
    800030ba:	f84a                	sd	s2,48(sp)
    800030bc:	f44e                	sd	s3,40(sp)
    800030be:	f052                	sd	s4,32(sp)
    800030c0:	ec56                	sd	s5,24(sp)
    800030c2:	e85a                	sd	s6,16(sp)
    800030c4:	e45e                	sd	s7,8(sp)
    800030c6:	e062                	sd	s8,0(sp)
    800030c8:	0880                	addi	s0,sp,80
    800030ca:	8b2a                	mv	s6,a0
    800030cc:	00015a97          	auipc	s5,0x15
    800030d0:	ae4a8a93          	addi	s5,s5,-1308 # 80017bb0 <log+0x30>
  for (tail = 0; tail < log.lh.n; tail++) {
    800030d4:	4981                	li	s3,0
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800030d6:	00004c17          	auipc	s8,0x4
    800030da:	3fac0c13          	addi	s8,s8,1018 # 800074d0 <etext+0x4d0>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    800030de:	00015a17          	auipc	s4,0x15
    800030e2:	aa2a0a13          	addi	s4,s4,-1374 # 80017b80 <log>
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    800030e6:	40000b93          	li	s7,1024
    800030ea:	a025                	j	80003112 <install_trans+0x6c>
      printk("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800030ec:	000aa603          	lw	a2,0(s5)
    800030f0:	85ce                	mv	a1,s3
    800030f2:	8562                	mv	a0,s8
    800030f4:	47a020ef          	jal	8000556e <printk>
    800030f8:	a839                	j	80003116 <install_trans+0x70>
    brelse(lbuf);
    800030fa:	854a                	mv	a0,s2
    800030fc:	8eeff0ef          	jal	800021ea <brelse>
    brelse(dbuf);
    80003100:	8526                	mv	a0,s1
    80003102:	8e8ff0ef          	jal	800021ea <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003106:	2985                	addiw	s3,s3,1
    80003108:	0a91                	addi	s5,s5,4
    8000310a:	02ca2783          	lw	a5,44(s4)
    8000310e:	04f9d563          	bge	s3,a5,80003158 <install_trans+0xb2>
    if (recovering) {
    80003112:	fc0b1de3          	bnez	s6,800030ec <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start + tail + 1); // read log block
    80003116:	018a2583          	lw	a1,24(s4)
    8000311a:	013585bb          	addw	a1,a1,s3
    8000311e:	2585                	addiw	a1,a1,1
    80003120:	024a2503          	lw	a0,36(s4)
    80003124:	fbffe0ef          	jal	800020e2 <bread>
    80003128:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]);   // read dst
    8000312a:	000aa583          	lw	a1,0(s5)
    8000312e:	024a2503          	lw	a0,36(s4)
    80003132:	fb1fe0ef          	jal	800020e2 <bread>
    80003136:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE); // copy block to dst
    80003138:	865e                	mv	a2,s7
    8000313a:	05890593          	addi	a1,s2,88
    8000313e:	05850513          	addi	a0,a0,88
    80003142:	878fd0ef          	jal	800001ba <memmove>
    bwrite(dbuf);                           // write dst to disk
    80003146:	8526                	mv	a0,s1
    80003148:	870ff0ef          	jal	800021b8 <bwrite>
    if (recovering == 0)
    8000314c:	fa0b17e3          	bnez	s6,800030fa <install_trans+0x54>
      bunpin(dbuf);
    80003150:	8526                	mv	a0,s1
    80003152:	950ff0ef          	jal	800022a2 <bunpin>
    80003156:	b755                	j	800030fa <install_trans+0x54>
}
    80003158:	60a6                	ld	ra,72(sp)
    8000315a:	6406                	ld	s0,64(sp)
    8000315c:	74e2                	ld	s1,56(sp)
    8000315e:	7942                	ld	s2,48(sp)
    80003160:	79a2                	ld	s3,40(sp)
    80003162:	7a02                	ld	s4,32(sp)
    80003164:	6ae2                	ld	s5,24(sp)
    80003166:	6b42                	ld	s6,16(sp)
    80003168:	6ba2                	ld	s7,8(sp)
    8000316a:	6c02                	ld	s8,0(sp)
    8000316c:	6161                	addi	sp,sp,80
    8000316e:	8082                	ret
    80003170:	8082                	ret

0000000080003172 <initlog>:
{
    80003172:	7179                	addi	sp,sp,-48
    80003174:	f406                	sd	ra,40(sp)
    80003176:	f022                	sd	s0,32(sp)
    80003178:	ec26                	sd	s1,24(sp)
    8000317a:	e84a                	sd	s2,16(sp)
    8000317c:	e44e                	sd	s3,8(sp)
    8000317e:	1800                	addi	s0,sp,48
    80003180:	84aa                	mv	s1,a0
    80003182:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003184:	00015917          	auipc	s2,0x15
    80003188:	9fc90913          	addi	s2,s2,-1540 # 80017b80 <log>
    8000318c:	00004597          	auipc	a1,0x4
    80003190:	36458593          	addi	a1,a1,868 # 800074f0 <etext+0x4f0>
    80003194:	854a                	mv	a0,s2
    80003196:	0ff020ef          	jal	80005a94 <initlock>
  log.start = sb->logstart;
    8000319a:	0149a583          	lw	a1,20(s3)
    8000319e:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    800031a2:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    800031a6:	8526                	mv	a0,s1
    800031a8:	f3bfe0ef          	jal	800020e2 <bread>
  log.lh.n = lh->n;
    800031ac:	4d30                	lw	a2,88(a0)
    800031ae:	02c92623          	sw	a2,44(s2)
  for (i = 0; i < log.lh.n; i++) {
    800031b2:	00c05f63          	blez	a2,800031d0 <initlog+0x5e>
    800031b6:	87aa                	mv	a5,a0
    800031b8:	00015717          	auipc	a4,0x15
    800031bc:	9f870713          	addi	a4,a4,-1544 # 80017bb0 <log+0x30>
    800031c0:	060a                	slli	a2,a2,0x2
    800031c2:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800031c4:	4ff4                	lw	a3,92(a5)
    800031c6:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800031c8:	0791                	addi	a5,a5,4
    800031ca:	0711                	addi	a4,a4,4
    800031cc:	fec79ce3          	bne	a5,a2,800031c4 <initlog+0x52>
  brelse(buf);
    800031d0:	81aff0ef          	jal	800021ea <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800031d4:	4505                	li	a0,1
    800031d6:	ed1ff0ef          	jal	800030a6 <install_trans>
  log.lh.n = 0;
    800031da:	00015797          	auipc	a5,0x15
    800031de:	9c07a923          	sw	zero,-1582(a5) # 80017bac <log+0x2c>
  write_head(); // clear the log
    800031e2:	e67ff0ef          	jal	80003048 <write_head>
}
    800031e6:	70a2                	ld	ra,40(sp)
    800031e8:	7402                	ld	s0,32(sp)
    800031ea:	64e2                	ld	s1,24(sp)
    800031ec:	6942                	ld	s2,16(sp)
    800031ee:	69a2                	ld	s3,8(sp)
    800031f0:	6145                	addi	sp,sp,48
    800031f2:	8082                	ret

00000000800031f4 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800031f4:	1101                	addi	sp,sp,-32
    800031f6:	ec06                	sd	ra,24(sp)
    800031f8:	e822                	sd	s0,16(sp)
    800031fa:	e426                	sd	s1,8(sp)
    800031fc:	e04a                	sd	s2,0(sp)
    800031fe:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003200:	00015517          	auipc	a0,0x15
    80003204:	98050513          	addi	a0,a0,-1664 # 80017b80 <log>
    80003208:	10d020ef          	jal	80005b14 <acquire>
  while (1) {
    if (log.committing) {
    8000320c:	00015497          	auipc	s1,0x15
    80003210:	97448493          	addi	s1,s1,-1676 # 80017b80 <log>
      sleep_prepare(&log);
      release(&log.lock);
      sleep();
      acquire(&log.lock);
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003214:	4979                	li	s2,30
    80003216:	a821                	j	8000322e <begin_op+0x3a>
      sleep_prepare(&log);
    80003218:	8526                	mv	a0,s1
    8000321a:	97afe0ef          	jal	80001394 <sleep_prepare>
      release(&log.lock);
    8000321e:	8526                	mv	a0,s1
    80003220:	179020ef          	jal	80005b98 <release>
      sleep();
    80003224:	9acfe0ef          	jal	800013d0 <sleep>
      acquire(&log.lock);
    80003228:	8526                	mv	a0,s1
    8000322a:	0eb020ef          	jal	80005b14 <acquire>
    if (log.committing) {
    8000322e:	509c                	lw	a5,32(s1)
    80003230:	f7e5                	bnez	a5,80003218 <begin_op+0x24>
    } else if (log.lh.n + (log.outstanding + 1) * MAXOPBLOCKS > LOGBLOCKS) {
    80003232:	4cd8                	lw	a4,28(s1)
    80003234:	2705                	addiw	a4,a4,1
    80003236:	0027179b          	slliw	a5,a4,0x2
    8000323a:	9fb9                	addw	a5,a5,a4
    8000323c:	0017979b          	slliw	a5,a5,0x1
    80003240:	54d4                	lw	a3,44(s1)
    80003242:	9fb5                	addw	a5,a5,a3
    80003244:	00f95e63          	bge	s2,a5,80003260 <begin_op+0x6c>
      // this op might exhaust log space; wait for commit.
      sleep_prepare(&log);
    80003248:	8526                	mv	a0,s1
    8000324a:	94afe0ef          	jal	80001394 <sleep_prepare>
      release(&log.lock);
    8000324e:	8526                	mv	a0,s1
    80003250:	149020ef          	jal	80005b98 <release>
      sleep();
    80003254:	97cfe0ef          	jal	800013d0 <sleep>
      acquire(&log.lock);
    80003258:	8526                	mv	a0,s1
    8000325a:	0bb020ef          	jal	80005b14 <acquire>
    8000325e:	bfc1                	j	8000322e <begin_op+0x3a>
    } else {
      log.outstanding += 1;
    80003260:	00015797          	auipc	a5,0x15
    80003264:	92e7ae23          	sw	a4,-1732(a5) # 80017b9c <log+0x1c>
      release(&log.lock);
    80003268:	00015517          	auipc	a0,0x15
    8000326c:	91850513          	addi	a0,a0,-1768 # 80017b80 <log>
    80003270:	129020ef          	jal	80005b98 <release>
      break;
    }
  }
}
    80003274:	60e2                	ld	ra,24(sp)
    80003276:	6442                	ld	s0,16(sp)
    80003278:	64a2                	ld	s1,8(sp)
    8000327a:	6902                	ld	s2,0(sp)
    8000327c:	6105                	addi	sp,sp,32
    8000327e:	8082                	ret

0000000080003280 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003280:	7139                	addi	sp,sp,-64
    80003282:	fc06                	sd	ra,56(sp)
    80003284:	f822                	sd	s0,48(sp)
    80003286:	f426                	sd	s1,40(sp)
    80003288:	f04a                	sd	s2,32(sp)
    8000328a:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    8000328c:	00015497          	auipc	s1,0x15
    80003290:	8f448493          	addi	s1,s1,-1804 # 80017b80 <log>
    80003294:	8526                	mv	a0,s1
    80003296:	07f020ef          	jal	80005b14 <acquire>
  log.outstanding -= 1;
    8000329a:	4cdc                	lw	a5,28(s1)
    8000329c:	37fd                	addiw	a5,a5,-1
    8000329e:	893e                	mv	s2,a5
    800032a0:	ccdc                	sw	a5,28(s1)
  if (log.committing)
    800032a2:	509c                	lw	a5,32(s1)
    800032a4:	e7b9                	bnez	a5,800032f2 <end_op+0x72>
    panic("log.committing");
  if (log.outstanding == 0) {
    800032a6:	04091f63          	bnez	s2,80003304 <end_op+0x84>
    do_commit = 1;
    log.committing = 1;
    800032aa:	00015497          	auipc	s1,0x15
    800032ae:	8d648493          	addi	s1,s1,-1834 # 80017b80 <log>
    800032b2:	4785                	li	a5,1
    800032b4:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    800032b6:	8526                	mv	a0,s1
    800032b8:	0e1020ef          	jal	80005b98 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    800032bc:	54dc                	lw	a5,44(s1)
    800032be:	06f04063          	bgtz	a5,8000331e <end_op+0x9e>
    acquire(&log.lock);
    800032c2:	00015497          	auipc	s1,0x15
    800032c6:	8be48493          	addi	s1,s1,-1858 # 80017b80 <log>
    800032ca:	8526                	mv	a0,s1
    800032cc:	049020ef          	jal	80005b14 <acquire>
    log.committing = 0;
    800032d0:	0204a023          	sw	zero,32(s1)
    log.ncommit += 1;
    800032d4:	549c                	lw	a5,40(s1)
    800032d6:	2785                	addiw	a5,a5,1
    800032d8:	d49c                	sw	a5,40(s1)
    wakeup(&log);
    800032da:	8526                	mv	a0,s1
    800032dc:	924fe0ef          	jal	80001400 <wakeup>
    release(&log.lock);
    800032e0:	8526                	mv	a0,s1
    800032e2:	0b7020ef          	jal	80005b98 <release>
}
    800032e6:	70e2                	ld	ra,56(sp)
    800032e8:	7442                	ld	s0,48(sp)
    800032ea:	74a2                	ld	s1,40(sp)
    800032ec:	7902                	ld	s2,32(sp)
    800032ee:	6121                	addi	sp,sp,64
    800032f0:	8082                	ret
    800032f2:	ec4e                	sd	s3,24(sp)
    800032f4:	e852                	sd	s4,16(sp)
    800032f6:	e456                	sd	s5,8(sp)
    panic("log.committing");
    800032f8:	00004517          	auipc	a0,0x4
    800032fc:	20050513          	addi	a0,a0,512 # 800074f8 <etext+0x4f8>
    80003300:	5a6020ef          	jal	800058a6 <panic>
    wakeup(&log);
    80003304:	00015517          	auipc	a0,0x15
    80003308:	87c50513          	addi	a0,a0,-1924 # 80017b80 <log>
    8000330c:	8f4fe0ef          	jal	80001400 <wakeup>
  release(&log.lock);
    80003310:	00015517          	auipc	a0,0x15
    80003314:	87050513          	addi	a0,a0,-1936 # 80017b80 <log>
    80003318:	081020ef          	jal	80005b98 <release>
  if (do_commit) {
    8000331c:	b7e9                	j	800032e6 <end_op+0x66>
    8000331e:	ec4e                	sd	s3,24(sp)
    80003320:	e852                	sd	s4,16(sp)
    80003322:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003324:	00015a97          	auipc	s5,0x15
    80003328:	88ca8a93          	addi	s5,s5,-1908 # 80017bb0 <log+0x30>
    struct buf *to = bread(log.dev, log.start + tail + 1); // log block
    8000332c:	00015a17          	auipc	s4,0x15
    80003330:	854a0a13          	addi	s4,s4,-1964 # 80017b80 <log>
    80003334:	018a2583          	lw	a1,24(s4)
    80003338:	012585bb          	addw	a1,a1,s2
    8000333c:	2585                	addiw	a1,a1,1
    8000333e:	024a2503          	lw	a0,36(s4)
    80003342:	da1fe0ef          	jal	800020e2 <bread>
    80003346:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003348:	000aa583          	lw	a1,0(s5)
    8000334c:	024a2503          	lw	a0,36(s4)
    80003350:	d93fe0ef          	jal	800020e2 <bread>
    80003354:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003356:	40000613          	li	a2,1024
    8000335a:	05850593          	addi	a1,a0,88
    8000335e:	05848513          	addi	a0,s1,88
    80003362:	e59fc0ef          	jal	800001ba <memmove>
    bwrite(to); // write the log
    80003366:	8526                	mv	a0,s1
    80003368:	e51fe0ef          	jal	800021b8 <bwrite>
    brelse(from);
    8000336c:	854e                	mv	a0,s3
    8000336e:	e7dfe0ef          	jal	800021ea <brelse>
    brelse(to);
    80003372:	8526                	mv	a0,s1
    80003374:	e77fe0ef          	jal	800021ea <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003378:	2905                	addiw	s2,s2,1
    8000337a:	0a91                	addi	s5,s5,4
    8000337c:	02ca2783          	lw	a5,44(s4)
    80003380:	faf94ae3          	blt	s2,a5,80003334 <end_op+0xb4>
    write_log();      // Write modified blocks from cache to log
    write_head();     // Write header to disk -- the real commit
    80003384:	cc5ff0ef          	jal	80003048 <write_head>
    install_trans(0); // Now install writes to home locations
    80003388:	4501                	li	a0,0
    8000338a:	d1dff0ef          	jal	800030a6 <install_trans>
    log.lh.n = 0;
    8000338e:	00015797          	auipc	a5,0x15
    80003392:	8007af23          	sw	zero,-2018(a5) # 80017bac <log+0x2c>
    write_head(); // Erase the transaction from the log
    80003396:	cb3ff0ef          	jal	80003048 <write_head>
    8000339a:	69e2                	ld	s3,24(sp)
    8000339c:	6a42                	ld	s4,16(sp)
    8000339e:	6aa2                	ld	s5,8(sp)
    800033a0:	b70d                	j	800032c2 <end_op+0x42>

00000000800033a2 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    800033a2:	1101                	addi	sp,sp,-32
    800033a4:	ec06                	sd	ra,24(sp)
    800033a6:	e822                	sd	s0,16(sp)
    800033a8:	e426                	sd	s1,8(sp)
    800033aa:	1000                	addi	s0,sp,32
    800033ac:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    800033ae:	00014517          	auipc	a0,0x14
    800033b2:	7d250513          	addi	a0,a0,2002 # 80017b80 <log>
    800033b6:	75e020ef          	jal	80005b14 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    800033ba:	00014617          	auipc	a2,0x14
    800033be:	7f262603          	lw	a2,2034(a2) # 80017bac <log+0x2c>
    800033c2:	47f5                	li	a5,29
    800033c4:	04c7cc63          	blt	a5,a2,8000341c <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    800033c8:	00014797          	auipc	a5,0x14
    800033cc:	7d47a783          	lw	a5,2004(a5) # 80017b9c <log+0x1c>
    800033d0:	04f05c63          	blez	a5,80003428 <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800033d4:	4781                	li	a5,0
    800033d6:	04c05f63          	blez	a2,80003434 <log_write+0x92>
    if (log.lh.block[i] == b->blockno) // log absorption
    800033da:	44cc                	lw	a1,12(s1)
    800033dc:	00014717          	auipc	a4,0x14
    800033e0:	7d470713          	addi	a4,a4,2004 # 80017bb0 <log+0x30>
  for (i = 0; i < log.lh.n; i++) {
    800033e4:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno) // log absorption
    800033e6:	4314                	lw	a3,0(a4)
    800033e8:	04b68663          	beq	a3,a1,80003434 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    800033ec:	2785                	addiw	a5,a5,1
    800033ee:	0711                	addi	a4,a4,4
    800033f0:	fef61be3          	bne	a2,a5,800033e6 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800033f4:	0621                	addi	a2,a2,8
    800033f6:	060a                	slli	a2,a2,0x2
    800033f8:	00014797          	auipc	a5,0x14
    800033fc:	78878793          	addi	a5,a5,1928 # 80017b80 <log>
    80003400:	97b2                	add	a5,a5,a2
    80003402:	44d8                	lw	a4,12(s1)
    80003404:	cb98                	sw	a4,16(a5)
  if (i == log.lh.n) { // Add new block to log?
    bpin(b);
    80003406:	8526                	mv	a0,s1
    80003408:	e67fe0ef          	jal	8000226e <bpin>
    log.lh.n++;
    8000340c:	00014717          	auipc	a4,0x14
    80003410:	77470713          	addi	a4,a4,1908 # 80017b80 <log>
    80003414:	575c                	lw	a5,44(a4)
    80003416:	2785                	addiw	a5,a5,1
    80003418:	d75c                	sw	a5,44(a4)
    8000341a:	a80d                	j	8000344c <log_write+0xaa>
    panic("too big a transaction");
    8000341c:	00004517          	auipc	a0,0x4
    80003420:	0ec50513          	addi	a0,a0,236 # 80007508 <etext+0x508>
    80003424:	482020ef          	jal	800058a6 <panic>
    panic("log_write outside of trans");
    80003428:	00004517          	auipc	a0,0x4
    8000342c:	0f850513          	addi	a0,a0,248 # 80007520 <etext+0x520>
    80003430:	476020ef          	jal	800058a6 <panic>
  log.lh.block[i] = b->blockno;
    80003434:	00878693          	addi	a3,a5,8
    80003438:	068a                	slli	a3,a3,0x2
    8000343a:	00014717          	auipc	a4,0x14
    8000343e:	74670713          	addi	a4,a4,1862 # 80017b80 <log>
    80003442:	9736                	add	a4,a4,a3
    80003444:	44d4                	lw	a3,12(s1)
    80003446:	cb14                	sw	a3,16(a4)
  if (i == log.lh.n) { // Add new block to log?
    80003448:	faf60fe3          	beq	a2,a5,80003406 <log_write+0x64>
  }
  release(&log.lock);
    8000344c:	00014517          	auipc	a0,0x14
    80003450:	73450513          	addi	a0,a0,1844 # 80017b80 <log>
    80003454:	744020ef          	jal	80005b98 <release>
}
    80003458:	60e2                	ld	ra,24(sp)
    8000345a:	6442                	ld	s0,16(sp)
    8000345c:	64a2                	ld	s1,8(sp)
    8000345e:	6105                	addi	sp,sp,32
    80003460:	8082                	ret

0000000080003462 <sys_sync>:

uint64
sys_sync(void)
{
    80003462:	1101                	addi	sp,sp,-32
    80003464:	ec06                	sd	ra,24(sp)
    80003466:	e822                	sd	s0,16(sp)
    80003468:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    8000346a:	00014517          	auipc	a0,0x14
    8000346e:	71650513          	addi	a0,a0,1814 # 80017b80 <log>
    80003472:	6a2020ef          	jal	80005b14 <acquire>
  if (log.committing || log.outstanding > 0) {
    80003476:	00014797          	auipc	a5,0x14
    8000347a:	72a7a783          	lw	a5,1834(a5) # 80017ba0 <log+0x20>
    8000347e:	e799                	bnez	a5,8000348c <sys_sync+0x2a>
    80003480:	00014797          	auipc	a5,0x14
    80003484:	71c7a783          	lw	a5,1820(a5) # 80017b9c <log+0x1c>
    80003488:	02f05c63          	blez	a5,800034c0 <sys_sync+0x5e>
    8000348c:	e426                	sd	s1,8(sp)
    8000348e:	e04a                	sd	s2,0(sp)
    int n = log.ncommit + 1;
    80003490:	00014917          	auipc	s2,0x14
    80003494:	71892903          	lw	s2,1816(s2) # 80017ba8 <log+0x28>
    while (log.ncommit < n) {
      sleep_prepare(&log);
    80003498:	00014497          	auipc	s1,0x14
    8000349c:	6e848493          	addi	s1,s1,1768 # 80017b80 <log>
    800034a0:	8526                	mv	a0,s1
    800034a2:	ef3fd0ef          	jal	80001394 <sleep_prepare>
      release(&log.lock);
    800034a6:	8526                	mv	a0,s1
    800034a8:	6f0020ef          	jal	80005b98 <release>
      sleep();
    800034ac:	f25fd0ef          	jal	800013d0 <sleep>
      acquire(&log.lock);
    800034b0:	8526                	mv	a0,s1
    800034b2:	662020ef          	jal	80005b14 <acquire>
    while (log.ncommit < n) {
    800034b6:	549c                	lw	a5,40(s1)
    800034b8:	fef954e3          	bge	s2,a5,800034a0 <sys_sync+0x3e>
    800034bc:	64a2                	ld	s1,8(sp)
    800034be:	6902                	ld	s2,0(sp)
    }
  }
  release(&log.lock);
    800034c0:	00014517          	auipc	a0,0x14
    800034c4:	6c050513          	addi	a0,a0,1728 # 80017b80 <log>
    800034c8:	6d0020ef          	jal	80005b98 <release>
  return 0;
}
    800034cc:	4501                	li	a0,0
    800034ce:	60e2                	ld	ra,24(sp)
    800034d0:	6442                	ld	s0,16(sp)
    800034d2:	6105                	addi	sp,sp,32
    800034d4:	8082                	ret

00000000800034d6 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    800034d6:	1101                	addi	sp,sp,-32
    800034d8:	ec06                	sd	ra,24(sp)
    800034da:	e822                	sd	s0,16(sp)
    800034dc:	e426                	sd	s1,8(sp)
    800034de:	e04a                	sd	s2,0(sp)
    800034e0:	1000                	addi	s0,sp,32
    800034e2:	84aa                	mv	s1,a0
    800034e4:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    800034e6:	00004597          	auipc	a1,0x4
    800034ea:	05a58593          	addi	a1,a1,90 # 80007540 <etext+0x540>
    800034ee:	0521                	addi	a0,a0,8
    800034f0:	5a4020ef          	jal	80005a94 <initlock>
  lk->name = name;
    800034f4:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    800034f8:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800034fc:	0204a423          	sw	zero,40(s1)
}
    80003500:	60e2                	ld	ra,24(sp)
    80003502:	6442                	ld	s0,16(sp)
    80003504:	64a2                	ld	s1,8(sp)
    80003506:	6902                	ld	s2,0(sp)
    80003508:	6105                	addi	sp,sp,32
    8000350a:	8082                	ret

000000008000350c <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000350c:	1101                	addi	sp,sp,-32
    8000350e:	ec06                	sd	ra,24(sp)
    80003510:	e822                	sd	s0,16(sp)
    80003512:	e426                	sd	s1,8(sp)
    80003514:	e04a                	sd	s2,0(sp)
    80003516:	1000                	addi	s0,sp,32
    80003518:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000351a:	00850913          	addi	s2,a0,8
    8000351e:	854a                	mv	a0,s2
    80003520:	5f4020ef          	jal	80005b14 <acquire>
  while (lk->locked) {
    80003524:	409c                	lw	a5,0(s1)
    80003526:	cf91                	beqz	a5,80003542 <acquiresleep+0x36>
    sleep_prepare(lk);
    80003528:	8526                	mv	a0,s1
    8000352a:	e6bfd0ef          	jal	80001394 <sleep_prepare>
    release(&lk->lk);
    8000352e:	854a                	mv	a0,s2
    80003530:	668020ef          	jal	80005b98 <release>
    sleep();
    80003534:	e9dfd0ef          	jal	800013d0 <sleep>
    acquire(&lk->lk);
    80003538:	854a                	mv	a0,s2
    8000353a:	5da020ef          	jal	80005b14 <acquire>
  while (lk->locked) {
    8000353e:	409c                	lw	a5,0(s1)
    80003540:	f7e5                	bnez	a5,80003528 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003542:	4785                	li	a5,1
    80003544:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003546:	847fd0ef          	jal	80000d8c <myproc>
    8000354a:	591c                	lw	a5,48(a0)
    8000354c:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000354e:	854a                	mv	a0,s2
    80003550:	648020ef          	jal	80005b98 <release>
}
    80003554:	60e2                	ld	ra,24(sp)
    80003556:	6442                	ld	s0,16(sp)
    80003558:	64a2                	ld	s1,8(sp)
    8000355a:	6902                	ld	s2,0(sp)
    8000355c:	6105                	addi	sp,sp,32
    8000355e:	8082                	ret

0000000080003560 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80003560:	1101                	addi	sp,sp,-32
    80003562:	ec06                	sd	ra,24(sp)
    80003564:	e822                	sd	s0,16(sp)
    80003566:	e426                	sd	s1,8(sp)
    80003568:	e04a                	sd	s2,0(sp)
    8000356a:	1000                	addi	s0,sp,32
    8000356c:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000356e:	00850913          	addi	s2,a0,8
    80003572:	854a                	mv	a0,s2
    80003574:	5a0020ef          	jal	80005b14 <acquire>
  lk->locked = 0;
    80003578:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000357c:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    80003580:	8526                	mv	a0,s1
    80003582:	e7ffd0ef          	jal	80001400 <wakeup>
  release(&lk->lk);
    80003586:	854a                	mv	a0,s2
    80003588:	610020ef          	jal	80005b98 <release>
}
    8000358c:	60e2                	ld	ra,24(sp)
    8000358e:	6442                	ld	s0,16(sp)
    80003590:	64a2                	ld	s1,8(sp)
    80003592:	6902                	ld	s2,0(sp)
    80003594:	6105                	addi	sp,sp,32
    80003596:	8082                	ret

0000000080003598 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    80003598:	7179                	addi	sp,sp,-48
    8000359a:	f406                	sd	ra,40(sp)
    8000359c:	f022                	sd	s0,32(sp)
    8000359e:	ec26                	sd	s1,24(sp)
    800035a0:	e84a                	sd	s2,16(sp)
    800035a2:	1800                	addi	s0,sp,48
    800035a4:	84aa                	mv	s1,a0
  int r;

  acquire(&lk->lk);
    800035a6:	00850913          	addi	s2,a0,8
    800035aa:	854a                	mv	a0,s2
    800035ac:	568020ef          	jal	80005b14 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800035b0:	409c                	lw	a5,0(s1)
    800035b2:	ef81                	bnez	a5,800035ca <holdingsleep+0x32>
    800035b4:	4481                	li	s1,0
  release(&lk->lk);
    800035b6:	854a                	mv	a0,s2
    800035b8:	5e0020ef          	jal	80005b98 <release>
  return r;
}
    800035bc:	8526                	mv	a0,s1
    800035be:	70a2                	ld	ra,40(sp)
    800035c0:	7402                	ld	s0,32(sp)
    800035c2:	64e2                	ld	s1,24(sp)
    800035c4:	6942                	ld	s2,16(sp)
    800035c6:	6145                	addi	sp,sp,48
    800035c8:	8082                	ret
    800035ca:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800035cc:	0284a983          	lw	s3,40(s1)
    800035d0:	fbcfd0ef          	jal	80000d8c <myproc>
    800035d4:	5904                	lw	s1,48(a0)
    800035d6:	413484b3          	sub	s1,s1,s3
    800035da:	0014b493          	seqz	s1,s1
    800035de:	69a2                	ld	s3,8(sp)
    800035e0:	bfd9                	j	800035b6 <holdingsleep+0x1e>

00000000800035e2 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    800035e2:	1141                	addi	sp,sp,-16
    800035e4:	e406                	sd	ra,8(sp)
    800035e6:	e022                	sd	s0,0(sp)
    800035e8:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    800035ea:	00004597          	auipc	a1,0x4
    800035ee:	f6658593          	addi	a1,a1,-154 # 80007550 <etext+0x550>
    800035f2:	00014517          	auipc	a0,0x14
    800035f6:	6d650513          	addi	a0,a0,1750 # 80017cc8 <ftable>
    800035fa:	49a020ef          	jal	80005a94 <initlock>
}
    800035fe:	60a2                	ld	ra,8(sp)
    80003600:	6402                	ld	s0,0(sp)
    80003602:	0141                	addi	sp,sp,16
    80003604:	8082                	ret

0000000080003606 <filealloc>:

// Allocate a file structure.
struct file *
filealloc(void)
{
    80003606:	1101                	addi	sp,sp,-32
    80003608:	ec06                	sd	ra,24(sp)
    8000360a:	e822                	sd	s0,16(sp)
    8000360c:	e426                	sd	s1,8(sp)
    8000360e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003610:	00014517          	auipc	a0,0x14
    80003614:	6b850513          	addi	a0,a0,1720 # 80017cc8 <ftable>
    80003618:	4fc020ef          	jal	80005b14 <acquire>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    8000361c:	00014497          	auipc	s1,0x14
    80003620:	6c448493          	addi	s1,s1,1732 # 80017ce0 <ftable+0x18>
    80003624:	00015717          	auipc	a4,0x15
    80003628:	65c70713          	addi	a4,a4,1628 # 80018c80 <disk>
    if (f->ref == 0) {
    8000362c:	40dc                	lw	a5,4(s1)
    8000362e:	cf89                	beqz	a5,80003648 <filealloc+0x42>
  for (f = ftable.file; f < ftable.file + NFILE; f++) {
    80003630:	02848493          	addi	s1,s1,40
    80003634:	fee49ce3          	bne	s1,a4,8000362c <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80003638:	00014517          	auipc	a0,0x14
    8000363c:	69050513          	addi	a0,a0,1680 # 80017cc8 <ftable>
    80003640:	558020ef          	jal	80005b98 <release>
  return 0;
    80003644:	4481                	li	s1,0
    80003646:	a809                	j	80003658 <filealloc+0x52>
      f->ref = 1;
    80003648:	4785                	li	a5,1
    8000364a:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000364c:	00014517          	auipc	a0,0x14
    80003650:	67c50513          	addi	a0,a0,1660 # 80017cc8 <ftable>
    80003654:	544020ef          	jal	80005b98 <release>
}
    80003658:	8526                	mv	a0,s1
    8000365a:	60e2                	ld	ra,24(sp)
    8000365c:	6442                	ld	s0,16(sp)
    8000365e:	64a2                	ld	s1,8(sp)
    80003660:	6105                	addi	sp,sp,32
    80003662:	8082                	ret

0000000080003664 <filedup>:

// Increment ref count for file f.
struct file *
filedup(struct file *f)
{
    80003664:	1101                	addi	sp,sp,-32
    80003666:	ec06                	sd	ra,24(sp)
    80003668:	e822                	sd	s0,16(sp)
    8000366a:	e426                	sd	s1,8(sp)
    8000366c:	1000                	addi	s0,sp,32
    8000366e:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    80003670:	00014517          	auipc	a0,0x14
    80003674:	65850513          	addi	a0,a0,1624 # 80017cc8 <ftable>
    80003678:	49c020ef          	jal	80005b14 <acquire>
  if (f->ref < 1)
    8000367c:	40dc                	lw	a5,4(s1)
    8000367e:	02f05063          	blez	a5,8000369e <filedup+0x3a>
    panic("filedup");
  f->ref++;
    80003682:	2785                	addiw	a5,a5,1
    80003684:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    80003686:	00014517          	auipc	a0,0x14
    8000368a:	64250513          	addi	a0,a0,1602 # 80017cc8 <ftable>
    8000368e:	50a020ef          	jal	80005b98 <release>
  return f;
}
    80003692:	8526                	mv	a0,s1
    80003694:	60e2                	ld	ra,24(sp)
    80003696:	6442                	ld	s0,16(sp)
    80003698:	64a2                	ld	s1,8(sp)
    8000369a:	6105                	addi	sp,sp,32
    8000369c:	8082                	ret
    panic("filedup");
    8000369e:	00004517          	auipc	a0,0x4
    800036a2:	eba50513          	addi	a0,a0,-326 # 80007558 <etext+0x558>
    800036a6:	200020ef          	jal	800058a6 <panic>

00000000800036aa <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800036aa:	7139                	addi	sp,sp,-64
    800036ac:	fc06                	sd	ra,56(sp)
    800036ae:	f822                	sd	s0,48(sp)
    800036b0:	f426                	sd	s1,40(sp)
    800036b2:	0080                	addi	s0,sp,64
    800036b4:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800036b6:	00014517          	auipc	a0,0x14
    800036ba:	61250513          	addi	a0,a0,1554 # 80017cc8 <ftable>
    800036be:	456020ef          	jal	80005b14 <acquire>
  if (f->ref < 1)
    800036c2:	40dc                	lw	a5,4(s1)
    800036c4:	04f05a63          	blez	a5,80003718 <fileclose+0x6e>
    panic("fileclose");
  if (--f->ref > 0) {
    800036c8:	37fd                	addiw	a5,a5,-1
    800036ca:	c0dc                	sw	a5,4(s1)
    800036cc:	06f04063          	bgtz	a5,8000372c <fileclose+0x82>
    800036d0:	f04a                	sd	s2,32(sp)
    800036d2:	ec4e                	sd	s3,24(sp)
    800036d4:	e852                	sd	s4,16(sp)
    800036d6:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    800036d8:	0004a903          	lw	s2,0(s1)
    800036dc:	0094c783          	lbu	a5,9(s1)
    800036e0:	89be                	mv	s3,a5
    800036e2:	689c                	ld	a5,16(s1)
    800036e4:	8a3e                	mv	s4,a5
    800036e6:	6c9c                	ld	a5,24(s1)
    800036e8:	8abe                	mv	s5,a5
  f->ref = 0;
    800036ea:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    800036ee:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    800036f2:	00014517          	auipc	a0,0x14
    800036f6:	5d650513          	addi	a0,a0,1494 # 80017cc8 <ftable>
    800036fa:	49e020ef          	jal	80005b98 <release>

  if (ff.type == FD_PIPE) {
    800036fe:	4785                	li	a5,1
    80003700:	04f90163          	beq	s2,a5,80003742 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if (ff.type == FD_INODE || ff.type == FD_DEVICE) {
    80003704:	ffe9079b          	addiw	a5,s2,-2
    80003708:	4705                	li	a4,1
    8000370a:	04f77563          	bgeu	a4,a5,80003754 <fileclose+0xaa>
    8000370e:	7902                	ld	s2,32(sp)
    80003710:	69e2                	ld	s3,24(sp)
    80003712:	6a42                	ld	s4,16(sp)
    80003714:	6aa2                	ld	s5,8(sp)
    80003716:	a00d                	j	80003738 <fileclose+0x8e>
    80003718:	f04a                	sd	s2,32(sp)
    8000371a:	ec4e                	sd	s3,24(sp)
    8000371c:	e852                	sd	s4,16(sp)
    8000371e:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80003720:	00004517          	auipc	a0,0x4
    80003724:	e4050513          	addi	a0,a0,-448 # 80007560 <etext+0x560>
    80003728:	17e020ef          	jal	800058a6 <panic>
    release(&ftable.lock);
    8000372c:	00014517          	auipc	a0,0x14
    80003730:	59c50513          	addi	a0,a0,1436 # 80017cc8 <ftable>
    80003734:	464020ef          	jal	80005b98 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80003738:	70e2                	ld	ra,56(sp)
    8000373a:	7442                	ld	s0,48(sp)
    8000373c:	74a2                	ld	s1,40(sp)
    8000373e:	6121                	addi	sp,sp,64
    80003740:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003742:	85ce                	mv	a1,s3
    80003744:	8552                	mv	a0,s4
    80003746:	348000ef          	jal	80003a8e <pipeclose>
    8000374a:	7902                	ld	s2,32(sp)
    8000374c:	69e2                	ld	s3,24(sp)
    8000374e:	6a42                	ld	s4,16(sp)
    80003750:	6aa2                	ld	s5,8(sp)
    80003752:	b7dd                	j	80003738 <fileclose+0x8e>
    begin_op();
    80003754:	aa1ff0ef          	jal	800031f4 <begin_op>
    iput(ff.ip);
    80003758:	8556                	mv	a0,s5
    8000375a:	9aaff0ef          	jal	80002904 <iput>
    end_op();
    8000375e:	b23ff0ef          	jal	80003280 <end_op>
    80003762:	7902                	ld	s2,32(sp)
    80003764:	69e2                	ld	s3,24(sp)
    80003766:	6a42                	ld	s4,16(sp)
    80003768:	6aa2                	ld	s5,8(sp)
    8000376a:	b7f9                	j	80003738 <fileclose+0x8e>

000000008000376c <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000376c:	715d                	addi	sp,sp,-80
    8000376e:	e486                	sd	ra,72(sp)
    80003770:	e0a2                	sd	s0,64(sp)
    80003772:	fc26                	sd	s1,56(sp)
    80003774:	f052                	sd	s4,32(sp)
    80003776:	0880                	addi	s0,sp,80
    80003778:	84aa                	mv	s1,a0
    8000377a:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    8000377c:	e10fd0ef          	jal	80000d8c <myproc>
  struct stat st;

  if (f->type == FD_INODE || f->type == FD_DEVICE) {
    80003780:	409c                	lw	a5,0(s1)
    80003782:	37f9                	addiw	a5,a5,-2
    80003784:	4705                	li	a4,1
    80003786:	04f76463          	bltu	a4,a5,800037ce <filestat+0x62>
    8000378a:	f84a                	sd	s2,48(sp)
    8000378c:	f44e                	sd	s3,40(sp)
    8000378e:	892a                	mv	s2,a0
    ilock(f->ip);
    80003790:	6c88                	ld	a0,24(s1)
    80003792:	ff1fe0ef          	jal	80002782 <ilock>
    stati(f->ip, &st);
    80003796:	fb840993          	addi	s3,s0,-72
    8000379a:	85ce                	mv	a1,s3
    8000379c:	6c88                	ld	a0,24(s1)
    8000379e:	b90ff0ef          	jal	80002b2e <stati>
    iunlock(f->ip);
    800037a2:	6c88                	ld	a0,24(s1)
    800037a4:	88cff0ef          	jal	80002830 <iunlock>
    if (copyout(p->pagetable, p->sz, addr, (char *)&st, sizeof(st)) < 0)
    800037a8:	4761                	li	a4,24
    800037aa:	86ce                	mv	a3,s3
    800037ac:	8652                	mv	a2,s4
    800037ae:	04893583          	ld	a1,72(s2)
    800037b2:	05093503          	ld	a0,80(s2)
    800037b6:	a20fd0ef          	jal	800009d6 <copyout>
    800037ba:	41f5551b          	sraiw	a0,a0,0x1f
    800037be:	7942                	ld	s2,48(sp)
    800037c0:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800037c2:	60a6                	ld	ra,72(sp)
    800037c4:	6406                	ld	s0,64(sp)
    800037c6:	74e2                	ld	s1,56(sp)
    800037c8:	7a02                	ld	s4,32(sp)
    800037ca:	6161                	addi	sp,sp,80
    800037cc:	8082                	ret
  return -1;
    800037ce:	557d                	li	a0,-1
    800037d0:	bfcd                	j	800037c2 <filestat+0x56>

00000000800037d2 <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800037d2:	7179                	addi	sp,sp,-48
    800037d4:	f406                	sd	ra,40(sp)
    800037d6:	f022                	sd	s0,32(sp)
    800037d8:	e84a                	sd	s2,16(sp)
    800037da:	1800                	addi	s0,sp,48
  int r = 0;

  if (f->readable == 0 || n < 0)
    800037dc:	00854783          	lbu	a5,8(a0)
    800037e0:	0017b793          	seqz	a5,a5
    800037e4:	01f6571b          	srliw	a4,a2,0x1f
    800037e8:	8fd9                	or	a5,a5,a4
    800037ea:	e3c5                	bnez	a5,8000388a <fileread+0xb8>
    800037ec:	ec26                	sd	s1,24(sp)
    800037ee:	e44e                	sd	s3,8(sp)
    800037f0:	84aa                	mv	s1,a0
    800037f2:	892e                	mv	s2,a1
    800037f4:	89b2                	mv	s3,a2
    return -1;

  if (f->type == FD_PIPE) {
    800037f6:	411c                	lw	a5,0(a0)
    800037f8:	4705                	li	a4,1
    800037fa:	04e78363          	beq	a5,a4,80003840 <fileread+0x6e>
    r = piperead(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800037fe:	470d                	li	a4,3
    80003800:	04e78763          	beq	a5,a4,8000384e <fileread+0x7c>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if (f->type == FD_INODE) {
    80003804:	4709                	li	a4,2
    80003806:	06e79a63          	bne	a5,a4,8000387a <fileread+0xa8>
    ilock(f->ip);
    8000380a:	6d08                	ld	a0,24(a0)
    8000380c:	f77fe0ef          	jal	80002782 <ilock>
    if ((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003810:	874e                	mv	a4,s3
    80003812:	5094                	lw	a3,32(s1)
    80003814:	864a                	mv	a2,s2
    80003816:	4585                	li	a1,1
    80003818:	6c88                	ld	a0,24(s1)
    8000381a:	b42ff0ef          	jal	80002b5c <readi>
    8000381e:	892a                	mv	s2,a0
    80003820:	00a05563          	blez	a0,8000382a <fileread+0x58>
      f->off += r;
    80003824:	509c                	lw	a5,32(s1)
    80003826:	9fa9                	addw	a5,a5,a0
    80003828:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000382a:	6c88                	ld	a0,24(s1)
    8000382c:	804ff0ef          	jal	80002830 <iunlock>
    80003830:	64e2                	ld	s1,24(sp)
    80003832:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80003834:	854a                	mv	a0,s2
    80003836:	70a2                	ld	ra,40(sp)
    80003838:	7402                	ld	s0,32(sp)
    8000383a:	6942                	ld	s2,16(sp)
    8000383c:	6145                	addi	sp,sp,48
    8000383e:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003840:	6908                	ld	a0,16(a0)
    80003842:	3c6000ef          	jal	80003c08 <piperead>
    80003846:	892a                	mv	s2,a0
    80003848:	64e2                	ld	s1,24(sp)
    8000384a:	69a2                	ld	s3,8(sp)
    8000384c:	b7e5                	j	80003834 <fileread+0x62>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000384e:	02451783          	lh	a5,36(a0)
    80003852:	03079693          	slli	a3,a5,0x30
    80003856:	92c1                	srli	a3,a3,0x30
    80003858:	4725                	li	a4,9
    8000385a:	02d76663          	bltu	a4,a3,80003886 <fileread+0xb4>
    8000385e:	0792                	slli	a5,a5,0x4
    80003860:	00014717          	auipc	a4,0x14
    80003864:	3c870713          	addi	a4,a4,968 # 80017c28 <devsw>
    80003868:	97ba                	add	a5,a5,a4
    8000386a:	639c                	ld	a5,0(a5)
    8000386c:	c395                	beqz	a5,80003890 <fileread+0xbe>
    r = devsw[f->major].read(1, addr, n);
    8000386e:	4505                	li	a0,1
    80003870:	9782                	jalr	a5
    80003872:	892a                	mv	s2,a0
    80003874:	64e2                	ld	s1,24(sp)
    80003876:	69a2                	ld	s3,8(sp)
    80003878:	bf75                	j	80003834 <fileread+0x62>
    panic("fileread");
    8000387a:	00004517          	auipc	a0,0x4
    8000387e:	cf650513          	addi	a0,a0,-778 # 80007570 <etext+0x570>
    80003882:	024020ef          	jal	800058a6 <panic>
    80003886:	64e2                	ld	s1,24(sp)
    80003888:	69a2                	ld	s3,8(sp)
    return -1;
    8000388a:	57fd                	li	a5,-1
    8000388c:	893e                	mv	s2,a5
    8000388e:	b75d                	j	80003834 <fileread+0x62>
    80003890:	64e2                	ld	s1,24(sp)
    80003892:	69a2                	ld	s3,8(sp)
    80003894:	bfdd                	j	8000388a <fileread+0xb8>

0000000080003896 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if (f->writable == 0 || n < 0)
    80003896:	00954783          	lbu	a5,9(a0)
    8000389a:	0017b793          	seqz	a5,a5
    8000389e:	01f6571b          	srliw	a4,a2,0x1f
    800038a2:	8fd9                	or	a5,a5,a4
    800038a4:	12079363          	bnez	a5,800039ca <filewrite+0x134>
{
    800038a8:	711d                	addi	sp,sp,-96
    800038aa:	ec86                	sd	ra,88(sp)
    800038ac:	e8a2                	sd	s0,80(sp)
    800038ae:	e0ca                	sd	s2,64(sp)
    800038b0:	f456                	sd	s5,40(sp)
    800038b2:	f05a                	sd	s6,32(sp)
    800038b4:	1080                	addi	s0,sp,96
    800038b6:	892a                	mv	s2,a0
    800038b8:	8b2e                	mv	s6,a1
    800038ba:	8ab2                	mv	s5,a2
    return -1;

  if (f->type == FD_PIPE) {
    800038bc:	411c                	lw	a5,0(a0)
    800038be:	4705                	li	a4,1
    800038c0:	02e78a63          	beq	a5,a4,800038f4 <filewrite+0x5e>
    ret = pipewrite(f->pipe, addr, n);
  } else if (f->type == FD_DEVICE) {
    800038c4:	470d                	li	a4,3
    800038c6:	02e78b63          	beq	a5,a4,800038fc <filewrite+0x66>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if (f->type == FD_INODE) {
    800038ca:	4709                	li	a4,2
    800038cc:	0ce79763          	bne	a5,a4,8000399a <filewrite+0x104>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS - 1 - 1 - 2) / 2) * BSIZE;
    int i = 0;
    while (i < n) {
    800038d0:	0ec05363          	blez	a2,800039b6 <filewrite+0x120>
    800038d4:	e4a6                	sd	s1,72(sp)
    800038d6:	fc4e                	sd	s3,56(sp)
    800038d8:	f852                	sd	s4,48(sp)
    800038da:	ec5e                	sd	s7,24(sp)
    800038dc:	e862                	sd	s8,16(sp)
    800038de:	e466                	sd	s9,8(sp)
    int i = 0;
    800038e0:	4a01                	li	s4,0
      int n1 = n - i;
      if (n1 > max)
    800038e2:	6b85                	lui	s7,0x1
    800038e4:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    800038e8:	6785                	lui	a5,0x1
    800038ea:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    800038ee:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    800038f0:	4c05                	li	s8,1
    800038f2:	a8ad                	j	8000396c <filewrite+0xd6>
    ret = pipewrite(f->pipe, addr, n);
    800038f4:	6908                	ld	a0,16(a0)
    800038f6:	1f6000ef          	jal	80003aec <pipewrite>
    800038fa:	a849                	j	8000398c <filewrite+0xf6>
    if (f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    800038fc:	02451783          	lh	a5,36(a0)
    80003900:	03079693          	slli	a3,a5,0x30
    80003904:	92c1                	srli	a3,a3,0x30
    80003906:	4725                	li	a4,9
    80003908:	0ad76563          	bltu	a4,a3,800039b2 <filewrite+0x11c>
    8000390c:	0792                	slli	a5,a5,0x4
    8000390e:	00014717          	auipc	a4,0x14
    80003912:	31a70713          	addi	a4,a4,794 # 80017c28 <devsw>
    80003916:	97ba                	add	a5,a5,a4
    80003918:	679c                	ld	a5,8(a5)
    8000391a:	cfc1                	beqz	a5,800039b2 <filewrite+0x11c>
    ret = devsw[f->major].write(1, addr, n);
    8000391c:	4505                	li	a0,1
    8000391e:	9782                	jalr	a5
    80003920:	a0b5                	j	8000398c <filewrite+0xf6>
      if (n1 > max)
    80003922:	2981                	sext.w	s3,s3
      begin_op();
    80003924:	8d1ff0ef          	jal	800031f4 <begin_op>
      ilock(f->ip);
    80003928:	01893503          	ld	a0,24(s2)
    8000392c:	e57fe0ef          	jal	80002782 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80003930:	874e                	mv	a4,s3
    80003932:	02092683          	lw	a3,32(s2)
    80003936:	016a0633          	add	a2,s4,s6
    8000393a:	85e2                	mv	a1,s8
    8000393c:	01893503          	ld	a0,24(s2)
    80003940:	b0eff0ef          	jal	80002c4e <writei>
    80003944:	84aa                	mv	s1,a0
    80003946:	00a05763          	blez	a0,80003954 <filewrite+0xbe>
        f->off += r;
    8000394a:	02092783          	lw	a5,32(s2)
    8000394e:	9fa9                	addw	a5,a5,a0
    80003950:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80003954:	01893503          	ld	a0,24(s2)
    80003958:	ed9fe0ef          	jal	80002830 <iunlock>
      end_op();
    8000395c:	925ff0ef          	jal	80003280 <end_op>

      if (r != n1) {
    80003960:	00999d63          	bne	s3,s1,8000397a <filewrite+0xe4>
        // error from writei
        break;
      }
      i += r;
    80003964:	01448a3b          	addw	s4,s1,s4
    while (i < n) {
    80003968:	015a5963          	bge	s4,s5,8000397a <filewrite+0xe4>
      int n1 = n - i;
    8000396c:	414a87bb          	subw	a5,s5,s4
    80003970:	89be                	mv	s3,a5
      if (n1 > max)
    80003972:	fafbd8e3          	bge	s7,a5,80003922 <filewrite+0x8c>
    80003976:	89e6                	mv	s3,s9
    80003978:	b76d                	j	80003922 <filewrite+0x8c>
    }
    ret = (i == n ? n : -1);
    8000397a:	054a9063          	bne	s5,s4,800039ba <filewrite+0x124>
    8000397e:	8556                	mv	a0,s5
    80003980:	64a6                	ld	s1,72(sp)
    80003982:	79e2                	ld	s3,56(sp)
    80003984:	7a42                	ld	s4,48(sp)
    80003986:	6be2                	ld	s7,24(sp)
    80003988:	6c42                	ld	s8,16(sp)
    8000398a:	6ca2                	ld	s9,8(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    8000398c:	60e6                	ld	ra,88(sp)
    8000398e:	6446                	ld	s0,80(sp)
    80003990:	6906                	ld	s2,64(sp)
    80003992:	7aa2                	ld	s5,40(sp)
    80003994:	7b02                	ld	s6,32(sp)
    80003996:	6125                	addi	sp,sp,96
    80003998:	8082                	ret
    8000399a:	e4a6                	sd	s1,72(sp)
    8000399c:	fc4e                	sd	s3,56(sp)
    8000399e:	f852                	sd	s4,48(sp)
    800039a0:	ec5e                	sd	s7,24(sp)
    800039a2:	e862                	sd	s8,16(sp)
    800039a4:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800039a6:	00004517          	auipc	a0,0x4
    800039aa:	bda50513          	addi	a0,a0,-1062 # 80007580 <etext+0x580>
    800039ae:	6f9010ef          	jal	800058a6 <panic>
    return -1;
    800039b2:	557d                	li	a0,-1
    800039b4:	bfe1                	j	8000398c <filewrite+0xf6>
    ret = (i == n ? n : -1);
    800039b6:	8532                	mv	a0,a2
    800039b8:	bfd1                	j	8000398c <filewrite+0xf6>
    800039ba:	557d                	li	a0,-1
    800039bc:	64a6                	ld	s1,72(sp)
    800039be:	79e2                	ld	s3,56(sp)
    800039c0:	7a42                	ld	s4,48(sp)
    800039c2:	6be2                	ld	s7,24(sp)
    800039c4:	6c42                	ld	s8,16(sp)
    800039c6:	6ca2                	ld	s9,8(sp)
    800039c8:	b7d1                	j	8000398c <filewrite+0xf6>
    return -1;
    800039ca:	557d                	li	a0,-1
}
    800039cc:	8082                	ret

00000000800039ce <pipealloc>:
  int writeopen; // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800039ce:	7179                	addi	sp,sp,-48
    800039d0:	f406                	sd	ra,40(sp)
    800039d2:	f022                	sd	s0,32(sp)
    800039d4:	ec26                	sd	s1,24(sp)
    800039d6:	e052                	sd	s4,0(sp)
    800039d8:	1800                	addi	s0,sp,48
    800039da:	84aa                	mv	s1,a0
    800039dc:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    800039de:	0005b023          	sd	zero,0(a1)
    800039e2:	00053023          	sd	zero,0(a0)
  if ((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    800039e6:	c21ff0ef          	jal	80003606 <filealloc>
    800039ea:	e088                	sd	a0,0(s1)
    800039ec:	c549                	beqz	a0,80003a76 <pipealloc+0xa8>
    800039ee:	c19ff0ef          	jal	80003606 <filealloc>
    800039f2:	00aa3023          	sd	a0,0(s4)
    800039f6:	cd25                	beqz	a0,80003a6e <pipealloc+0xa0>
    800039f8:	e84a                	sd	s2,16(sp)
    goto bad;
  if ((pi = (struct pipe *)kalloc()) == 0)
    800039fa:	f0afc0ef          	jal	80000104 <kalloc>
    800039fe:	892a                	mv	s2,a0
    80003a00:	c12d                	beqz	a0,80003a62 <pipealloc+0x94>
    80003a02:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    80003a04:	4985                	li	s3,1
    80003a06:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80003a0a:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80003a0e:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    80003a12:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    80003a16:	00004597          	auipc	a1,0x4
    80003a1a:	b7a58593          	addi	a1,a1,-1158 # 80007590 <etext+0x590>
    80003a1e:	076020ef          	jal	80005a94 <initlock>
  (*f0)->type = FD_PIPE;
    80003a22:	609c                	ld	a5,0(s1)
    80003a24:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80003a28:	609c                	ld	a5,0(s1)
    80003a2a:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80003a2e:	609c                	ld	a5,0(s1)
    80003a30:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    80003a34:	609c                	ld	a5,0(s1)
    80003a36:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80003a3a:	000a3783          	ld	a5,0(s4)
    80003a3e:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    80003a42:	000a3783          	ld	a5,0(s4)
    80003a46:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80003a4a:	000a3783          	ld	a5,0(s4)
    80003a4e:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    80003a52:	000a3783          	ld	a5,0(s4)
    80003a56:	0127b823          	sd	s2,16(a5)
  return 0;
    80003a5a:	4501                	li	a0,0
    80003a5c:	6942                	ld	s2,16(sp)
    80003a5e:	69a2                	ld	s3,8(sp)
    80003a60:	a00d                	j	80003a82 <pipealloc+0xb4>

bad:
  if (pi)
    kfree((char *)pi);
  if (*f0)
    80003a62:	6088                	ld	a0,0(s1)
    80003a64:	c119                	beqz	a0,80003a6a <pipealloc+0x9c>
    80003a66:	6942                	ld	s2,16(sp)
    80003a68:	a029                	j	80003a72 <pipealloc+0xa4>
    80003a6a:	6942                	ld	s2,16(sp)
    80003a6c:	a029                	j	80003a76 <pipealloc+0xa8>
    80003a6e:	6088                	ld	a0,0(s1)
    80003a70:	c901                	beqz	a0,80003a80 <pipealloc+0xb2>
    fileclose(*f0);
    80003a72:	c39ff0ef          	jal	800036aa <fileclose>
  if (*f1)
    80003a76:	000a3503          	ld	a0,0(s4)
    80003a7a:	c119                	beqz	a0,80003a80 <pipealloc+0xb2>
    fileclose(*f1);
    80003a7c:	c2fff0ef          	jal	800036aa <fileclose>
  return -1;
    80003a80:	557d                	li	a0,-1
}
    80003a82:	70a2                	ld	ra,40(sp)
    80003a84:	7402                	ld	s0,32(sp)
    80003a86:	64e2                	ld	s1,24(sp)
    80003a88:	6a02                	ld	s4,0(sp)
    80003a8a:	6145                	addi	sp,sp,48
    80003a8c:	8082                	ret

0000000080003a8e <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    80003a8e:	1101                	addi	sp,sp,-32
    80003a90:	ec06                	sd	ra,24(sp)
    80003a92:	e822                	sd	s0,16(sp)
    80003a94:	e426                	sd	s1,8(sp)
    80003a96:	e04a                	sd	s2,0(sp)
    80003a98:	1000                	addi	s0,sp,32
    80003a9a:	84aa                	mv	s1,a0
    80003a9c:	892e                	mv	s2,a1
  acquire(&pi->lock);
    80003a9e:	076020ef          	jal	80005b14 <acquire>
  if (writable) {
    80003aa2:	02090763          	beqz	s2,80003ad0 <pipeclose+0x42>
    pi->writeopen = 0;
    80003aa6:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    80003aaa:	21848513          	addi	a0,s1,536
    80003aae:	953fd0ef          	jal	80001400 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if (pi->readopen == 0 && pi->writeopen == 0) {
    80003ab2:	2204a783          	lw	a5,544(s1)
    80003ab6:	e781                	bnez	a5,80003abe <pipeclose+0x30>
    80003ab8:	2244a783          	lw	a5,548(s1)
    80003abc:	c38d                	beqz	a5,80003ade <pipeclose+0x50>
    release(&pi->lock);
    kfree((char *)pi);
  } else
    release(&pi->lock);
    80003abe:	8526                	mv	a0,s1
    80003ac0:	0d8020ef          	jal	80005b98 <release>
}
    80003ac4:	60e2                	ld	ra,24(sp)
    80003ac6:	6442                	ld	s0,16(sp)
    80003ac8:	64a2                	ld	s1,8(sp)
    80003aca:	6902                	ld	s2,0(sp)
    80003acc:	6105                	addi	sp,sp,32
    80003ace:	8082                	ret
    pi->readopen = 0;
    80003ad0:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80003ad4:	21c48513          	addi	a0,s1,540
    80003ad8:	929fd0ef          	jal	80001400 <wakeup>
    80003adc:	bfd9                	j	80003ab2 <pipeclose+0x24>
    release(&pi->lock);
    80003ade:	8526                	mv	a0,s1
    80003ae0:	0b8020ef          	jal	80005b98 <release>
    kfree((char *)pi);
    80003ae4:	8526                	mv	a0,s1
    80003ae6:	d36fc0ef          	jal	8000001c <kfree>
    80003aea:	bfe9                	j	80003ac4 <pipeclose+0x36>

0000000080003aec <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80003aec:	7159                	addi	sp,sp,-112
    80003aee:	f486                	sd	ra,104(sp)
    80003af0:	f0a2                	sd	s0,96(sp)
    80003af2:	eca6                	sd	s1,88(sp)
    80003af4:	e8ca                	sd	s2,80(sp)
    80003af6:	e4ce                	sd	s3,72(sp)
    80003af8:	e0d2                	sd	s4,64(sp)
    80003afa:	fc56                	sd	s5,56(sp)
    80003afc:	1880                	addi	s0,sp,112
    80003afe:	84aa                	mv	s1,a0
    80003b00:	8aae                	mv	s5,a1
    80003b02:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80003b04:	a88fd0ef          	jal	80000d8c <myproc>
    80003b08:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80003b0a:	8526                	mv	a0,s1
    80003b0c:	008020ef          	jal	80005b14 <acquire>
  while (i < n) {
    80003b10:	0f405a63          	blez	s4,80003c04 <pipewrite+0x118>
    80003b14:	f85a                	sd	s6,48(sp)
    80003b16:	f45e                	sd	s7,40(sp)
    80003b18:	f062                	sd	s8,32(sp)
    80003b1a:	ec66                	sd	s9,24(sp)
    80003b1c:	e86a                	sd	s10,16(sp)
  int i = 0;
    80003b1e:	4901                	li	s2,0
      release(&pi->lock);
      sleep();
      acquire(&pi->lock);
    } else {
      char ch;
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80003b20:	f9f40c13          	addi	s8,s0,-97
    80003b24:	4b85                	li	s7,1
    80003b26:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80003b28:	21848d13          	addi	s10,s1,536
      sleep_prepare(&pi->nwrite);
    80003b2c:	21c48c93          	addi	s9,s1,540
    80003b30:	a0a1                	j	80003b78 <pipewrite+0x8c>
      release(&pi->lock);
    80003b32:	8526                	mv	a0,s1
    80003b34:	064020ef          	jal	80005b98 <release>
      return -1;
    80003b38:	597d                	li	s2,-1
    80003b3a:	7b42                	ld	s6,48(sp)
    80003b3c:	7ba2                	ld	s7,40(sp)
    80003b3e:	7c02                	ld	s8,32(sp)
    80003b40:	6ce2                	ld	s9,24(sp)
    80003b42:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80003b44:	854a                	mv	a0,s2
    80003b46:	70a6                	ld	ra,104(sp)
    80003b48:	7406                	ld	s0,96(sp)
    80003b4a:	64e6                	ld	s1,88(sp)
    80003b4c:	6946                	ld	s2,80(sp)
    80003b4e:	69a6                	ld	s3,72(sp)
    80003b50:	6a06                	ld	s4,64(sp)
    80003b52:	7ae2                	ld	s5,56(sp)
    80003b54:	6165                	addi	sp,sp,112
    80003b56:	8082                	ret
      wakeup(&pi->nread);
    80003b58:	856a                	mv	a0,s10
    80003b5a:	8a7fd0ef          	jal	80001400 <wakeup>
      sleep_prepare(&pi->nwrite);
    80003b5e:	8566                	mv	a0,s9
    80003b60:	835fd0ef          	jal	80001394 <sleep_prepare>
      release(&pi->lock);
    80003b64:	8526                	mv	a0,s1
    80003b66:	032020ef          	jal	80005b98 <release>
      sleep();
    80003b6a:	867fd0ef          	jal	800013d0 <sleep>
      acquire(&pi->lock);
    80003b6e:	8526                	mv	a0,s1
    80003b70:	7a5010ef          	jal	80005b14 <acquire>
  while (i < n) {
    80003b74:	07495b63          	bge	s2,s4,80003bea <pipewrite+0xfe>
    if (pi->readopen == 0 || killed(pr)) {
    80003b78:	2204a783          	lw	a5,544(s1)
    80003b7c:	dbdd                	beqz	a5,80003b32 <pipewrite+0x46>
    80003b7e:	854e                	mv	a0,s3
    80003b80:	a6dfd0ef          	jal	800015ec <killed>
    80003b84:	f55d                	bnez	a0,80003b32 <pipewrite+0x46>
    if (pi->nwrite == pi->nread + PIPESIZE) { //DOC: pipewrite-full
    80003b86:	2184a783          	lw	a5,536(s1)
    80003b8a:	21c4a703          	lw	a4,540(s1)
    80003b8e:	2007879b          	addiw	a5,a5,512
    80003b92:	fcf703e3          	beq	a4,a5,80003b58 <pipewrite+0x6c>
      if (copyin(pr->pagetable, pr->sz, &ch, addr + i, 1) == -1) {
    80003b96:	875e                	mv	a4,s7
    80003b98:	015906b3          	add	a3,s2,s5
    80003b9c:	8662                	mv	a2,s8
    80003b9e:	0489b583          	ld	a1,72(s3)
    80003ba2:	0509b503          	ld	a0,80(s3)
    80003ba6:	ef1fc0ef          	jal	80000a96 <copyin>
    80003baa:	03650163          	beq	a0,s6,80003bcc <pipewrite+0xe0>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80003bae:	21c4a783          	lw	a5,540(s1)
    80003bb2:	0017871b          	addiw	a4,a5,1
    80003bb6:	20e4ae23          	sw	a4,540(s1)
    80003bba:	1ff7f793          	andi	a5,a5,511
    80003bbe:	97a6                	add	a5,a5,s1
    80003bc0:	f9f44703          	lbu	a4,-97(s0)
    80003bc4:	00e78c23          	sb	a4,24(a5)
      i++;
    80003bc8:	2905                	addiw	s2,s2,1
    80003bca:	b76d                	j	80003b74 <pipewrite+0x88>
        if (i == 0)
    80003bcc:	00090863          	beqz	s2,80003bdc <pipewrite+0xf0>
    80003bd0:	7b42                	ld	s6,48(sp)
    80003bd2:	7ba2                	ld	s7,40(sp)
    80003bd4:	7c02                	ld	s8,32(sp)
    80003bd6:	6ce2                	ld	s9,24(sp)
    80003bd8:	6d42                	ld	s10,16(sp)
    80003bda:	a829                	j	80003bf4 <pipewrite+0x108>
          i = -1;
    80003bdc:	892a                	mv	s2,a0
        break;
    80003bde:	7b42                	ld	s6,48(sp)
    80003be0:	7ba2                	ld	s7,40(sp)
    80003be2:	7c02                	ld	s8,32(sp)
    80003be4:	6ce2                	ld	s9,24(sp)
    80003be6:	6d42                	ld	s10,16(sp)
    80003be8:	a031                	j	80003bf4 <pipewrite+0x108>
    80003bea:	7b42                	ld	s6,48(sp)
    80003bec:	7ba2                	ld	s7,40(sp)
    80003bee:	7c02                	ld	s8,32(sp)
    80003bf0:	6ce2                	ld	s9,24(sp)
    80003bf2:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    80003bf4:	21848513          	addi	a0,s1,536
    80003bf8:	809fd0ef          	jal	80001400 <wakeup>
  release(&pi->lock);
    80003bfc:	8526                	mv	a0,s1
    80003bfe:	79b010ef          	jal	80005b98 <release>
  return i;
    80003c02:	b789                	j	80003b44 <pipewrite+0x58>
  int i = 0;
    80003c04:	4901                	li	s2,0
    80003c06:	b7fd                	j	80003bf4 <pipewrite+0x108>

0000000080003c08 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80003c08:	711d                	addi	sp,sp,-96
    80003c0a:	ec86                	sd	ra,88(sp)
    80003c0c:	e8a2                	sd	s0,80(sp)
    80003c0e:	e4a6                	sd	s1,72(sp)
    80003c10:	e0ca                	sd	s2,64(sp)
    80003c12:	fc4e                	sd	s3,56(sp)
    80003c14:	f852                	sd	s4,48(sp)
    80003c16:	f456                	sd	s5,40(sp)
    80003c18:	1080                	addi	s0,sp,96
    80003c1a:	84aa                	mv	s1,a0
    80003c1c:	89ae                	mv	s3,a1
    80003c1e:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80003c20:	96cfd0ef          	jal	80000d8c <myproc>
    80003c24:	892a                	mv	s2,a0
  char ch;

  acquire(&pi->lock);
    80003c26:	8526                	mv	a0,s1
    80003c28:	6ed010ef          	jal	80005b14 <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003c2c:	2184a703          	lw	a4,536(s1)
    80003c30:	21c4a783          	lw	a5,540(s1)
    if (killed(pr)) {
      release(&pi->lock);
      return -1;
    }
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80003c34:	21848a13          	addi	s4,s1,536
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003c38:	02f71a63          	bne	a4,a5,80003c6c <piperead+0x64>
    80003c3c:	2244a783          	lw	a5,548(s1)
    80003c40:	c795                	beqz	a5,80003c6c <piperead+0x64>
    if (killed(pr)) {
    80003c42:	854a                	mv	a0,s2
    80003c44:	9a9fd0ef          	jal	800015ec <killed>
    80003c48:	e149                	bnez	a0,80003cca <piperead+0xc2>
    sleep_prepare(&pi->nread); //DOC: piperead-sleep
    80003c4a:	8552                	mv	a0,s4
    80003c4c:	f48fd0ef          	jal	80001394 <sleep_prepare>
    release(&pi->lock);
    80003c50:	8526                	mv	a0,s1
    80003c52:	747010ef          	jal	80005b98 <release>
    sleep();
    80003c56:	f7afd0ef          	jal	800013d0 <sleep>
    acquire(&pi->lock);
    80003c5a:	8526                	mv	a0,s1
    80003c5c:	6b9010ef          	jal	80005b14 <acquire>
  while (pi->nread == pi->nwrite && pi->writeopen) { //DOC: pipe-empty
    80003c60:	2184a703          	lw	a4,536(s1)
    80003c64:	21c4a783          	lw	a5,540(s1)
    80003c68:	fcf70ae3          	beq	a4,a5,80003c3c <piperead+0x34>
  }
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003c6c:	07505a63          	blez	s5,80003ce0 <piperead+0xd8>
    80003c70:	f05a                	sd	s6,32(sp)
    80003c72:	ec5e                	sd	s7,24(sp)
    80003c74:	e862                	sd	s8,16(sp)
    80003c76:	4a01                	li	s4,0
    if (pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80003c78:	faf40c13          	addi	s8,s0,-81
    80003c7c:	4b85                	li	s7,1
    80003c7e:	5b7d                	li	s6,-1
    if (pi->nread == pi->nwrite)
    80003c80:	2184a783          	lw	a5,536(s1)
    80003c84:	21c4a703          	lw	a4,540(s1)
    80003c88:	06f70363          	beq	a4,a5,80003cee <piperead+0xe6>
    ch = pi->data[pi->nread % PIPESIZE];
    80003c8c:	1ff7f793          	andi	a5,a5,511
    80003c90:	97a6                	add	a5,a5,s1
    80003c92:	0187c783          	lbu	a5,24(a5)
    80003c96:	faf407a3          	sb	a5,-81(s0)
    if (copyout(pr->pagetable, pr->sz, addr + i, &ch, 1) == -1) {
    80003c9a:	875e                	mv	a4,s7
    80003c9c:	86e2                	mv	a3,s8
    80003c9e:	864e                	mv	a2,s3
    80003ca0:	04893583          	ld	a1,72(s2)
    80003ca4:	05093503          	ld	a0,80(s2)
    80003ca8:	d2ffc0ef          	jal	800009d6 <copyout>
    80003cac:	03650463          	beq	a0,s6,80003cd4 <piperead+0xcc>
      if (i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    80003cb0:	2184a783          	lw	a5,536(s1)
    80003cb4:	2785                	addiw	a5,a5,1
    80003cb6:	20f4ac23          	sw	a5,536(s1)
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003cba:	2a05                	addiw	s4,s4,1
    80003cbc:	0985                	addi	s3,s3,1
    80003cbe:	fd4a91e3          	bne	s5,s4,80003c80 <piperead+0x78>
    80003cc2:	7b02                	ld	s6,32(sp)
    80003cc4:	6be2                	ld	s7,24(sp)
    80003cc6:	6c42                	ld	s8,16(sp)
    80003cc8:	a035                	j	80003cf4 <piperead+0xec>
      release(&pi->lock);
    80003cca:	8526                	mv	a0,s1
    80003ccc:	6cd010ef          	jal	80005b98 <release>
      return -1;
    80003cd0:	5a7d                	li	s4,-1
    80003cd2:	a805                	j	80003d02 <piperead+0xfa>
      if (i == 0)
    80003cd4:	000a0863          	beqz	s4,80003ce4 <piperead+0xdc>
    80003cd8:	7b02                	ld	s6,32(sp)
    80003cda:	6be2                	ld	s7,24(sp)
    80003cdc:	6c42                	ld	s8,16(sp)
    80003cde:	a819                	j	80003cf4 <piperead+0xec>
  for (i = 0; i < n; i++) { //DOC: piperead-copy
    80003ce0:	4a01                	li	s4,0
    80003ce2:	a809                	j	80003cf4 <piperead+0xec>
        i = -1;
    80003ce4:	8a2a                	mv	s4,a0
    80003ce6:	7b02                	ld	s6,32(sp)
    80003ce8:	6be2                	ld	s7,24(sp)
    80003cea:	6c42                	ld	s8,16(sp)
    80003cec:	a021                	j	80003cf4 <piperead+0xec>
    80003cee:	7b02                	ld	s6,32(sp)
    80003cf0:	6be2                	ld	s7,24(sp)
    80003cf2:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nwrite); //DOC: piperead-wakeup
    80003cf4:	21c48513          	addi	a0,s1,540
    80003cf8:	f08fd0ef          	jal	80001400 <wakeup>
  release(&pi->lock);
    80003cfc:	8526                	mv	a0,s1
    80003cfe:	69b010ef          	jal	80005b98 <release>
  return i;
}
    80003d02:	8552                	mv	a0,s4
    80003d04:	60e6                	ld	ra,88(sp)
    80003d06:	6446                	ld	s0,80(sp)
    80003d08:	64a6                	ld	s1,72(sp)
    80003d0a:	6906                	ld	s2,64(sp)
    80003d0c:	79e2                	ld	s3,56(sp)
    80003d0e:	7a42                	ld	s4,48(sp)
    80003d10:	7aa2                	ld	s5,40(sp)
    80003d12:	6125                	addi	sp,sp,96
    80003d14:	8082                	ret

0000000080003d16 <flags2perm>:
static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int
flags2perm(int flags)
{
    80003d16:	1141                	addi	sp,sp,-16
    80003d18:	e406                	sd	ra,8(sp)
    80003d1a:	e022                	sd	s0,0(sp)
    80003d1c:	0800                	addi	s0,sp,16
    80003d1e:	87aa                	mv	a5,a0
  int perm = 0;
  if (flags & 0x1)
    80003d20:	0035151b          	slliw	a0,a0,0x3
    80003d24:	8921                	andi	a0,a0,8
    perm = PTE_X;
  if (flags & 0x2)
    80003d26:	8b89                	andi	a5,a5,2
    80003d28:	c399                	beqz	a5,80003d2e <flags2perm+0x18>
    perm |= PTE_W;
    80003d2a:	00456513          	ori	a0,a0,4
  return perm;
}
    80003d2e:	60a2                	ld	ra,8(sp)
    80003d30:	6402                	ld	s0,0(sp)
    80003d32:	0141                	addi	sp,sp,16
    80003d34:	8082                	ret

0000000080003d36 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80003d36:	df010113          	addi	sp,sp,-528
    80003d3a:	20113423          	sd	ra,520(sp)
    80003d3e:	20813023          	sd	s0,512(sp)
    80003d42:	ffa6                	sd	s1,504(sp)
    80003d44:	fbca                	sd	s2,496(sp)
    80003d46:	0c00                	addi	s0,sp,528
    80003d48:	892a                	mv	s2,a0
    80003d4a:	e0a43023          	sd	a0,-512(s0)
    80003d4e:	deb43c23          	sd	a1,-520(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80003d52:	83afd0ef          	jal	80000d8c <myproc>
    80003d56:	84aa                	mv	s1,a0

  begin_op();
    80003d58:	c9cff0ef          	jal	800031f4 <begin_op>

  // Open the executable file.
  if ((ip = namei(path)) == 0) {
    80003d5c:	854a                	mv	a0,s2
    80003d5e:	ab8ff0ef          	jal	80003016 <namei>
    80003d62:	c931                	beqz	a0,80003db6 <kexec+0x80>
    80003d64:	f3d2                	sd	s4,480(sp)
    80003d66:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80003d68:	a1bfe0ef          	jal	80002782 <ilock>

  // Read the ELF header.
  if (readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80003d6c:	04000713          	li	a4,64
    80003d70:	4681                	li	a3,0
    80003d72:	e5040613          	addi	a2,s0,-432
    80003d76:	4581                	li	a1,0
    80003d78:	8552                	mv	a0,s4
    80003d7a:	de3fe0ef          	jal	80002b5c <readi>
    80003d7e:	04000793          	li	a5,64
    80003d82:	00f51a63          	bne	a0,a5,80003d96 <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if (elf.magic != ELF_MAGIC)
    80003d86:	e5042703          	lw	a4,-432(s0)
    80003d8a:	464c47b7          	lui	a5,0x464c4
    80003d8e:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80003d92:	02f70563          	beq	a4,a5,80003dbc <kexec+0x86>

bad:
  if (pagetable)
    proc_freepagetable(pagetable, sz);
  if (ip) {
    iunlockput(ip);
    80003d96:	8552                	mv	a0,s4
    80003d98:	c3ffe0ef          	jal	800029d6 <iunlockput>
    end_op();
    80003d9c:	ce4ff0ef          	jal	80003280 <end_op>
    80003da0:	7a1e                	ld	s4,480(sp)
    return -1;
    80003da2:	557d                	li	a0,-1
  }
  return -1;
}
    80003da4:	20813083          	ld	ra,520(sp)
    80003da8:	20013403          	ld	s0,512(sp)
    80003dac:	74fe                	ld	s1,504(sp)
    80003dae:	795e                	ld	s2,496(sp)
    80003db0:	21010113          	addi	sp,sp,528
    80003db4:	8082                	ret
    end_op();
    80003db6:	ccaff0ef          	jal	80003280 <end_op>
    return -1;
    80003dba:	b7e5                	j	80003da2 <kexec+0x6c>
    80003dbc:	ebda                	sd	s6,464(sp)
  if ((pagetable = proc_pagetable(p)) == 0)
    80003dbe:	8526                	mv	a0,s1
    80003dc0:	8e2fd0ef          	jal	80000ea2 <proc_pagetable>
    80003dc4:	8b2a                	mv	s6,a0
    80003dc6:	26050263          	beqz	a0,8000402a <kexec+0x2f4>
    80003dca:	f7ce                	sd	s3,488(sp)
    80003dcc:	efd6                	sd	s5,472(sp)
    80003dce:	e7de                	sd	s7,456(sp)
    80003dd0:	e3e2                	sd	s8,448(sp)
    80003dd2:	ff66                	sd	s9,440(sp)
    80003dd4:	fb6a                	sd	s10,432(sp)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003dd6:	e8845783          	lhu	a5,-376(s0)
    80003dda:	12078763          	beqz	a5,80003f08 <kexec+0x1d2>
    80003dde:	f76e                	sd	s11,424(sp)
    80003de0:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003de4:	4901                	li	s2,0
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003de6:	4d01                	li	s10,0
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003de8:	03800d93          	li	s11,56

  for (i = 0; i < sz; i += PGSIZE) {
    pa = walkaddr(pagetable, va + i);
    if (pa == 0)
      panic("loadseg: address should exist");
    if (sz - i < PGSIZE)
    80003dec:	6c85                	lui	s9,0x1
    80003dee:	6a85                	lui	s5,0x1
    80003df0:	a085                	j	80003e50 <kexec+0x11a>
      panic("loadseg: address should exist");
    80003df2:	00003517          	auipc	a0,0x3
    80003df6:	7a650513          	addi	a0,a0,1958 # 80007598 <etext+0x598>
    80003dfa:	2ad010ef          	jal	800058a6 <panic>
    if (sz - i < PGSIZE)
    80003dfe:	2901                	sext.w	s2,s2
      n = sz - i;
    else
      n = PGSIZE;
    if (readi(ip, 0, (uint64)pa, offset + i, n) != n)
    80003e00:	874a                	mv	a4,s2
    80003e02:	009b86bb          	addw	a3,s7,s1
    80003e06:	4581                	li	a1,0
    80003e08:	8552                	mv	a0,s4
    80003e0a:	d53fe0ef          	jal	80002b5c <readi>
    80003e0e:	22a91263          	bne	s2,a0,80004032 <kexec+0x2fc>
  for (i = 0; i < sz; i += PGSIZE) {
    80003e12:	009a84bb          	addw	s1,s5,s1
    80003e16:	0334f263          	bgeu	s1,s3,80003e3a <kexec+0x104>
    pa = walkaddr(pagetable, va + i);
    80003e1a:	02049593          	slli	a1,s1,0x20
    80003e1e:	9181                	srli	a1,a1,0x20
    80003e20:	95e2                	add	a1,a1,s8
    80003e22:	855a                	mv	a0,s6
    80003e24:	e5efc0ef          	jal	80000482 <walkaddr>
    80003e28:	862a                	mv	a2,a0
    if (pa == 0)
    80003e2a:	d561                	beqz	a0,80003df2 <kexec+0xbc>
    if (sz - i < PGSIZE)
    80003e2c:	409987bb          	subw	a5,s3,s1
    80003e30:	893e                	mv	s2,a5
    80003e32:	fcfcf6e3          	bgeu	s9,a5,80003dfe <kexec+0xc8>
    80003e36:	8956                	mv	s2,s5
    80003e38:	b7d9                	j	80003dfe <kexec+0xc8>
    sz = sz1;
    80003e3a:	df043903          	ld	s2,-528(s0)
  for (i = 0, off = elf.phoff; i < elf.phnum; i++, off += sizeof(ph)) {
    80003e3e:	2d05                	addiw	s10,s10,1
    80003e40:	e0843783          	ld	a5,-504(s0)
    80003e44:	0387869b          	addiw	a3,a5,56
    80003e48:	e8845783          	lhu	a5,-376(s0)
    80003e4c:	06fd5863          	bge	s10,a5,80003ebc <kexec+0x186>
    if (readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003e50:	e0d43423          	sd	a3,-504(s0)
    80003e54:	876e                	mv	a4,s11
    80003e56:	e1840613          	addi	a2,s0,-488
    80003e5a:	4581                	li	a1,0
    80003e5c:	8552                	mv	a0,s4
    80003e5e:	cfffe0ef          	jal	80002b5c <readi>
    80003e62:	1db51663          	bne	a0,s11,8000402e <kexec+0x2f8>
    if (ph.type != ELF_PROG_LOAD)
    80003e66:	e1842783          	lw	a5,-488(s0)
    80003e6a:	4705                	li	a4,1
    80003e6c:	fce799e3          	bne	a5,a4,80003e3e <kexec+0x108>
    if (ph.memsz < ph.filesz)
    80003e70:	e4043483          	ld	s1,-448(s0)
    80003e74:	e3843783          	ld	a5,-456(s0)
    80003e78:	1af4eb63          	bltu	s1,a5,8000402e <kexec+0x2f8>
    if (ph.vaddr + ph.memsz < ph.vaddr)
    80003e7c:	e2843783          	ld	a5,-472(s0)
    80003e80:	94be                	add	s1,s1,a5
    80003e82:	1af4e663          	bltu	s1,a5,8000402e <kexec+0x2f8>
    if (ph.vaddr % PGSIZE != 0)
    80003e86:	17d2                	slli	a5,a5,0x34
    80003e88:	1a079363          	bnez	a5,8000402e <kexec+0x2f8>
    if ((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz,
    80003e8c:	e1c42503          	lw	a0,-484(s0)
    80003e90:	e87ff0ef          	jal	80003d16 <flags2perm>
    80003e94:	86aa                	mv	a3,a0
    80003e96:	8626                	mv	a2,s1
    80003e98:	85ca                	mv	a1,s2
    80003e9a:	855a                	mv	a0,s6
    80003e9c:	8b5fc0ef          	jal	80000750 <uvmalloc>
    80003ea0:	dea43823          	sd	a0,-528(s0)
    80003ea4:	18050563          	beqz	a0,8000402e <kexec+0x2f8>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003ea8:	e3842983          	lw	s3,-456(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80003eac:	f80987e3          	beqz	s3,80003e3a <kexec+0x104>
    if (loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003eb0:	e2843c03          	ld	s8,-472(s0)
    80003eb4:	e2042b83          	lw	s7,-480(s0)
  for (i = 0; i < sz; i += PGSIZE) {
    80003eb8:	4481                	li	s1,0
    80003eba:	b785                	j	80003e1a <kexec+0xe4>
    80003ebc:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80003ebe:	8552                	mv	a0,s4
    80003ec0:	b17fe0ef          	jal	800029d6 <iunlockput>
  end_op();
    80003ec4:	bbcff0ef          	jal	80003280 <end_op>
  p = myproc();
    80003ec8:	ec5fc0ef          	jal	80000d8c <myproc>
    80003ecc:	89aa                	mv	s3,a0
  uint64 oldsz = p->sz;
    80003ece:	04853a03          	ld	s4,72(a0)
  sz = PGROUNDUP(sz);
    80003ed2:	6485                	lui	s1,0x1
    80003ed4:	14fd                	addi	s1,s1,-1 # fff <_entry-0x7ffff001>
    80003ed6:	94ca                	add	s1,s1,s2
    80003ed8:	77fd                	lui	a5,0xfffff
    80003eda:	8cfd                	and	s1,s1,a5
  if ((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK + 1) * PGSIZE, PTE_W)) ==
    80003edc:	4691                	li	a3,4
    80003ede:	660d                	lui	a2,0x3
    80003ee0:	9626                	add	a2,a2,s1
    80003ee2:	85a6                	mv	a1,s1
    80003ee4:	855a                	mv	a0,s6
    80003ee6:	86bfc0ef          	jal	80000750 <uvmalloc>
    80003eea:	8aaa                	mv	s5,a0
    80003eec:	e105                	bnez	a0,80003f0c <kexec+0x1d6>
    proc_freepagetable(pagetable, sz);
    80003eee:	85a6                	mv	a1,s1
    80003ef0:	855a                	mv	a0,s6
    80003ef2:	832fd0ef          	jal	80000f24 <proc_freepagetable>
  if (ip) {
    80003ef6:	79be                	ld	s3,488(sp)
    80003ef8:	7a1e                	ld	s4,480(sp)
    80003efa:	6afe                	ld	s5,472(sp)
    80003efc:	6b5e                	ld	s6,464(sp)
    80003efe:	6bbe                	ld	s7,456(sp)
    80003f00:	6c1e                	ld	s8,448(sp)
    80003f02:	7cfa                	ld	s9,440(sp)
    80003f04:	7d5a                	ld	s10,432(sp)
    80003f06:	bd71                	j	80003da2 <kexec+0x6c>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003f08:	4901                	li	s2,0
    80003f0a:	bf55                	j	80003ebe <kexec+0x188>
  uvmclear(pagetable, sz - (USERSTACK + 1) * PGSIZE);
    80003f0c:	75f5                	lui	a1,0xffffd
    80003f0e:	95aa                	add	a1,a1,a0
    80003f10:	855a                	mv	a0,s6
    80003f12:	a07fc0ef          	jal	80000918 <uvmclear>
  stackbase = sp - USERSTACK * PGSIZE;
    80003f16:	7bf9                	lui	s7,0xffffe
    80003f18:	9bd6                	add	s7,s7,s5
  for (argc = 0; argv[argc]; argc++) {
    80003f1a:	df843783          	ld	a5,-520(s0)
    80003f1e:	6388                	ld	a0,0(a5)
    80003f20:	cd3d                	beqz	a0,80003f9e <kexec+0x268>
  sp = sz;
    80003f22:	8c56                	mv	s8,s5
  for (argc = 0; argv[argc]; argc++) {
    80003f24:	4481                	li	s1,0
    ustack[argc] = sp;
    80003f26:	e9040913          	addi	s2,s0,-368
    sp -= strlen(argv[argc]) + 1;
    80003f2a:	bb4fc0ef          	jal	800002de <strlen>
    80003f2e:	0015079b          	addiw	a5,a0,1
    80003f32:	40fc07b3          	sub	a5,s8,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80003f36:	ff07fc13          	andi	s8,a5,-16
    if (sp < stackbase)
    80003f3a:	077c6063          	bltu	s8,s7,80003f9a <kexec+0x264>
    if (copyout(pagetable, sz, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80003f3e:	df843d03          	ld	s10,-520(s0)
    80003f42:	000d3c83          	ld	s9,0(s10)
    80003f46:	8566                	mv	a0,s9
    80003f48:	b96fc0ef          	jal	800002de <strlen>
    80003f4c:	0015071b          	addiw	a4,a0,1
    80003f50:	86e6                	mv	a3,s9
    80003f52:	8662                	mv	a2,s8
    80003f54:	85d6                	mv	a1,s5
    80003f56:	855a                	mv	a0,s6
    80003f58:	a7ffc0ef          	jal	800009d6 <copyout>
    80003f5c:	02054f63          	bltz	a0,80003f9a <kexec+0x264>
    ustack[argc] = sp;
    80003f60:	00349793          	slli	a5,s1,0x3
    80003f64:	97ca                	add	a5,a5,s2
    80003f66:	0187b023          	sd	s8,0(a5) # fffffffffffff000 <end+0xffffffff7ffde150>
  for (argc = 0; argv[argc]; argc++) {
    80003f6a:	0485                	addi	s1,s1,1
    80003f6c:	008d0793          	addi	a5,s10,8
    80003f70:	def43c23          	sd	a5,-520(s0)
    80003f74:	008d3503          	ld	a0,8(s10)
    80003f78:	f94d                	bnez	a0,80003f2a <kexec+0x1f4>
  ustack[argc] = 0;
    80003f7a:	00349793          	slli	a5,s1,0x3
    80003f7e:	f9040713          	addi	a4,s0,-112
    80003f82:	97ba                	add	a5,a5,a4
    80003f84:	f007b023          	sd	zero,-256(a5)
  sp -= (argc + 1) * sizeof(uint64);
    80003f88:	00148713          	addi	a4,s1,1
    80003f8c:	070e                	slli	a4,a4,0x3
    80003f8e:	40ec0933          	sub	s2,s8,a4
  sp -= sp % 16;
    80003f92:	ff097913          	andi	s2,s2,-16
  if (sp < stackbase)
    80003f96:	01797763          	bgeu	s2,s7,80003fa4 <kexec+0x26e>
  sz = sz1;
    80003f9a:	84d6                	mv	s1,s5
    80003f9c:	bf89                	j	80003eee <kexec+0x1b8>
  sp = sz;
    80003f9e:	8c56                	mv	s8,s5
  for (argc = 0; argv[argc]; argc++) {
    80003fa0:	4481                	li	s1,0
    80003fa2:	bfe1                	j	80003f7a <kexec+0x244>
  if (copyout(pagetable, sz, sp, (char *)ustack, (argc + 1) * sizeof(uint64)) <
    80003fa4:	e9040693          	addi	a3,s0,-368
    80003fa8:	864a                	mv	a2,s2
    80003faa:	85d6                	mv	a1,s5
    80003fac:	855a                	mv	a0,s6
    80003fae:	a29fc0ef          	jal	800009d6 <copyout>
    80003fb2:	fe0544e3          	bltz	a0,80003f9a <kexec+0x264>
  p->trapframe->a1 = sp;
    80003fb6:	0609b783          	ld	a5,96(s3)
    80003fba:	0727bc23          	sd	s2,120(a5)
  for (last = s = path; *s; s++)
    80003fbe:	e0043783          	ld	a5,-512(s0)
    80003fc2:	0007c703          	lbu	a4,0(a5)
    80003fc6:	cf11                	beqz	a4,80003fe2 <kexec+0x2ac>
    80003fc8:	0785                	addi	a5,a5,1
    if (*s == '/')
    80003fca:	02f00693          	li	a3,47
    80003fce:	a029                	j	80003fd8 <kexec+0x2a2>
  for (last = s = path; *s; s++)
    80003fd0:	0785                	addi	a5,a5,1
    80003fd2:	fff7c703          	lbu	a4,-1(a5)
    80003fd6:	c711                	beqz	a4,80003fe2 <kexec+0x2ac>
    if (*s == '/')
    80003fd8:	fed71ce3          	bne	a4,a3,80003fd0 <kexec+0x29a>
      last = s + 1;
    80003fdc:	e0f43023          	sd	a5,-512(s0)
    80003fe0:	bfc5                	j	80003fd0 <kexec+0x29a>
  safestrcpy(p->name, last, sizeof(p->name));
    80003fe2:	4641                	li	a2,16
    80003fe4:	e0043583          	ld	a1,-512(s0)
    80003fe8:	16098513          	addi	a0,s3,352
    80003fec:	abcfc0ef          	jal	800002a8 <safestrcpy>
  oldpagetable = p->pagetable;
    80003ff0:	0509b503          	ld	a0,80(s3)
  p->pagetable = pagetable;
    80003ff4:	0569b823          	sd	s6,80(s3)
  p->sz = sz;
    80003ff8:	0559b423          	sd	s5,72(s3)
  p->trapframe->epc = elf.entry; // initial program counter = ulib.c:start()
    80003ffc:	0609b783          	ld	a5,96(s3)
    80004000:	e6843703          	ld	a4,-408(s0)
    80004004:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp;         // initial stack pointer
    80004006:	0609b783          	ld	a5,96(s3)
    8000400a:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    8000400e:	85d2                	mv	a1,s4
    80004010:	f15fc0ef          	jal	80000f24 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004014:	0004851b          	sext.w	a0,s1
    80004018:	79be                	ld	s3,488(sp)
    8000401a:	7a1e                	ld	s4,480(sp)
    8000401c:	6afe                	ld	s5,472(sp)
    8000401e:	6b5e                	ld	s6,464(sp)
    80004020:	6bbe                	ld	s7,456(sp)
    80004022:	6c1e                	ld	s8,448(sp)
    80004024:	7cfa                	ld	s9,440(sp)
    80004026:	7d5a                	ld	s10,432(sp)
    80004028:	bbb5                	j	80003da4 <kexec+0x6e>
    8000402a:	6b5e                	ld	s6,464(sp)
    8000402c:	b3ad                	j	80003d96 <kexec+0x60>
    return -1;
    8000402e:	df243823          	sd	s2,-528(s0)
    proc_freepagetable(pagetable, sz);
    80004032:	df043583          	ld	a1,-528(s0)
    80004036:	855a                	mv	a0,s6
    80004038:	eedfc0ef          	jal	80000f24 <proc_freepagetable>
  if (ip) {
    8000403c:	79be                	ld	s3,488(sp)
    8000403e:	6afe                	ld	s5,472(sp)
    80004040:	6b5e                	ld	s6,464(sp)
    80004042:	6bbe                	ld	s7,456(sp)
    80004044:	6c1e                	ld	s8,448(sp)
    80004046:	7cfa                	ld	s9,440(sp)
    80004048:	7d5a                	ld	s10,432(sp)
    8000404a:	7dba                	ld	s11,424(sp)
    8000404c:	b3a9                	j	80003d96 <kexec+0x60>

000000008000404e <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    8000404e:	7179                	addi	sp,sp,-48
    80004050:	f406                	sd	ra,40(sp)
    80004052:	f022                	sd	s0,32(sp)
    80004054:	ec26                	sd	s1,24(sp)
    80004056:	e84a                	sd	s2,16(sp)
    80004058:	1800                	addi	s0,sp,48
    8000405a:	892e                	mv	s2,a1
    8000405c:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    8000405e:	fdc40593          	addi	a1,s0,-36
    80004062:	c59fd0ef          	jal	80001cba <argint>
  if (fd < 0 || fd >= NOFILE || (f = myproc()->ofile[fd]) == 0)
    80004066:	fdc42703          	lw	a4,-36(s0)
    8000406a:	47bd                	li	a5,15
    8000406c:	02e7e963          	bltu	a5,a4,8000409e <argfd+0x50>
    80004070:	d1dfc0ef          	jal	80000d8c <myproc>
    80004074:	fdc42703          	lw	a4,-36(s0)
    80004078:	01a70793          	addi	a5,a4,26
    8000407c:	078e                	slli	a5,a5,0x3
    8000407e:	953e                	add	a0,a0,a5
    80004080:	651c                	ld	a5,8(a0)
    80004082:	cf91                	beqz	a5,8000409e <argfd+0x50>
    return -1;
  if (pfd)
    80004084:	00090463          	beqz	s2,8000408c <argfd+0x3e>
    *pfd = fd;
    80004088:	00e92023          	sw	a4,0(s2)
  if (pf)
    8000408c:	c091                	beqz	s1,80004090 <argfd+0x42>
    *pf = f;
    8000408e:	e09c                	sd	a5,0(s1)
  return 0;
    80004090:	4501                	li	a0,0
}
    80004092:	70a2                	ld	ra,40(sp)
    80004094:	7402                	ld	s0,32(sp)
    80004096:	64e2                	ld	s1,24(sp)
    80004098:	6942                	ld	s2,16(sp)
    8000409a:	6145                	addi	sp,sp,48
    8000409c:	8082                	ret
    return -1;
    8000409e:	557d                	li	a0,-1
    800040a0:	bfcd                	j	80004092 <argfd+0x44>

00000000800040a2 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    800040a2:	1101                	addi	sp,sp,-32
    800040a4:	ec06                	sd	ra,24(sp)
    800040a6:	e822                	sd	s0,16(sp)
    800040a8:	e426                	sd	s1,8(sp)
    800040aa:	1000                	addi	s0,sp,32
    800040ac:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    800040ae:	cdffc0ef          	jal	80000d8c <myproc>
    800040b2:	862a                	mv	a2,a0

  for (fd = 0; fd < NOFILE; fd++) {
    800040b4:	0d850793          	addi	a5,a0,216
    800040b8:	4501                	li	a0,0
    800040ba:	46c1                	li	a3,16
    if (p->ofile[fd] == 0) {
    800040bc:	6398                	ld	a4,0(a5)
    800040be:	cb19                	beqz	a4,800040d4 <fdalloc+0x32>
  for (fd = 0; fd < NOFILE; fd++) {
    800040c0:	2505                	addiw	a0,a0,1
    800040c2:	07a1                	addi	a5,a5,8
    800040c4:	fed51ce3          	bne	a0,a3,800040bc <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    800040c8:	557d                	li	a0,-1
}
    800040ca:	60e2                	ld	ra,24(sp)
    800040cc:	6442                	ld	s0,16(sp)
    800040ce:	64a2                	ld	s1,8(sp)
    800040d0:	6105                	addi	sp,sp,32
    800040d2:	8082                	ret
      p->ofile[fd] = f;
    800040d4:	01a50793          	addi	a5,a0,26
    800040d8:	078e                	slli	a5,a5,0x3
    800040da:	963e                	add	a2,a2,a5
    800040dc:	e604                	sd	s1,8(a2)
      return fd;
    800040de:	b7f5                	j	800040ca <fdalloc+0x28>

00000000800040e0 <create>:
  return -1;
}

static struct inode *
create(char *path, short type, short major, short minor)
{
    800040e0:	715d                	addi	sp,sp,-80
    800040e2:	e486                	sd	ra,72(sp)
    800040e4:	e0a2                	sd	s0,64(sp)
    800040e6:	fc26                	sd	s1,56(sp)
    800040e8:	f84a                	sd	s2,48(sp)
    800040ea:	f44e                	sd	s3,40(sp)
    800040ec:	ec56                	sd	s5,24(sp)
    800040ee:	e85a                	sd	s6,16(sp)
    800040f0:	0880                	addi	s0,sp,80
    800040f2:	89ae                	mv	s3,a1
    800040f4:	8ab2                	mv	s5,a2
    800040f6:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if ((dp = nameiparent(path, name)) == 0)
    800040f8:	fb040593          	addi	a1,s0,-80
    800040fc:	f35fe0ef          	jal	80003030 <nameiparent>
    80004100:	84aa                	mv	s1,a0
    return 0;
    80004102:	892a                	mv	s2,a0
  if ((dp = nameiparent(path, name)) == 0)
    80004104:	cd31                	beqz	a0,80004160 <create+0x80>

  ilock(dp);
    80004106:	e7cfe0ef          	jal	80002782 <ilock>

  if (dp->nlink == 0) {
    8000410a:	04a49783          	lh	a5,74(s1)
    8000410e:	c3bd                	beqz	a5,80004174 <create+0x94>
    iunlockput(dp);
    return 0;
  }

  // a new directory's ".." would push dp->nlink past its maximum
  if (type == T_DIR && dp->nlink >= NLINK_MAX) {
    80004110:	7761                	lui	a4,0xffff8
    80004112:	0705                	addi	a4,a4,1 # ffffffffffff8001 <end+0xffffffff7ffd7151>
    80004114:	97ba                	add	a5,a5,a4
    80004116:	0017b793          	seqz	a5,a5
    8000411a:	fff98713          	addi	a4,s3,-1
    8000411e:	00173713          	seqz	a4,a4
    80004122:	8ff9                	and	a5,a5,a4
    80004124:	efa1                	bnez	a5,8000417c <create+0x9c>
    iunlockput(dp);
    return 0;
  }

  if ((ip = dirlookup(dp, name, 0)) != 0) {
    80004126:	4601                	li	a2,0
    80004128:	fb040593          	addi	a1,s0,-80
    8000412c:	8526                	mv	a0,s1
    8000412e:	c3ffe0ef          	jal	80002d6c <dirlookup>
    80004132:	892a                	mv	s2,a0
    80004134:	c921                	beqz	a0,80004184 <create+0xa4>
    iunlockput(dp);
    80004136:	8526                	mv	a0,s1
    80004138:	89ffe0ef          	jal	800029d6 <iunlockput>
    ilock(ip);
    8000413c:	854a                	mv	a0,s2
    8000413e:	e44fe0ef          	jal	80002782 <ilock>
    if (type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004142:	4789                	li	a5,2
    80004144:	00f99a63          	bne	s3,a5,80004158 <create+0x78>
    80004148:	04495783          	lhu	a5,68(s2)
    8000414c:	37f9                	addiw	a5,a5,-2
    8000414e:	17c2                	slli	a5,a5,0x30
    80004150:	93c1                	srli	a5,a5,0x30
    80004152:	4705                	li	a4,1
    80004154:	00f77663          	bgeu	a4,a5,80004160 <create+0x80>
      return ip;
    iunlockput(ip);
    80004158:	854a                	mv	a0,s2
    8000415a:	87dfe0ef          	jal	800029d6 <iunlockput>
    return 0;
    8000415e:	4901                	li	s2,0
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004160:	854a                	mv	a0,s2
    80004162:	60a6                	ld	ra,72(sp)
    80004164:	6406                	ld	s0,64(sp)
    80004166:	74e2                	ld	s1,56(sp)
    80004168:	7942                	ld	s2,48(sp)
    8000416a:	79a2                	ld	s3,40(sp)
    8000416c:	6ae2                	ld	s5,24(sp)
    8000416e:	6b42                	ld	s6,16(sp)
    80004170:	6161                	addi	sp,sp,80
    80004172:	8082                	ret
    iunlockput(dp);
    80004174:	8526                	mv	a0,s1
    80004176:	861fe0ef          	jal	800029d6 <iunlockput>
    return 0;
    8000417a:	b7d5                	j	8000415e <create+0x7e>
    iunlockput(dp);
    8000417c:	8526                	mv	a0,s1
    8000417e:	859fe0ef          	jal	800029d6 <iunlockput>
    return 0;
    80004182:	bff1                	j	8000415e <create+0x7e>
    80004184:	f052                	sd	s4,32(sp)
  if ((ip = ialloc(dp->dev, type)) == 0) {
    80004186:	85ce                	mv	a1,s3
    80004188:	4088                	lw	a0,0(s1)
    8000418a:	c88fe0ef          	jal	80002612 <ialloc>
    8000418e:	8a2a                	mv	s4,a0
    80004190:	cd1d                	beqz	a0,800041ce <create+0xee>
  ilock(ip);
    80004192:	df0fe0ef          	jal	80002782 <ilock>
  ip->major = major;
    80004196:	055a1323          	sh	s5,70(s4)
  ip->minor = minor;
    8000419a:	056a1423          	sh	s6,72(s4)
  ip->nlink = 1;
    8000419e:	4705                	li	a4,1
    800041a0:	04ea1523          	sh	a4,74(s4)
  iupdate(ip);
    800041a4:	8552                	mv	a0,s4
    800041a6:	d28fe0ef          	jal	800026ce <iupdate>
  if (type == T_DIR) { // Create . and .. entries.
    800041aa:	4785                	li	a5,1
    800041ac:	02f98563          	beq	s3,a5,800041d6 <create+0xf6>
  if (dirlink(dp, name, ip->inum) < 0)
    800041b0:	004a2603          	lw	a2,4(s4)
    800041b4:	fb040593          	addi	a1,s0,-80
    800041b8:	8526                	mv	a0,s1
    800041ba:	db3fe0ef          	jal	80002f6c <dirlink>
    800041be:	06054363          	bltz	a0,80004224 <create+0x144>
  iunlockput(dp);
    800041c2:	8526                	mv	a0,s1
    800041c4:	813fe0ef          	jal	800029d6 <iunlockput>
    return 0;
    800041c8:	8952                	mv	s2,s4
    800041ca:	7a02                	ld	s4,32(sp)
    800041cc:	bf51                	j	80004160 <create+0x80>
    iunlockput(dp);
    800041ce:	8526                	mv	a0,s1
    800041d0:	807fe0ef          	jal	800029d6 <iunlockput>
    return 0;
    800041d4:	bfd5                	j	800041c8 <create+0xe8>
    if (dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800041d6:	004a2603          	lw	a2,4(s4)
    800041da:	00003597          	auipc	a1,0x3
    800041de:	3de58593          	addi	a1,a1,990 # 800075b8 <etext+0x5b8>
    800041e2:	8552                	mv	a0,s4
    800041e4:	d89fe0ef          	jal	80002f6c <dirlink>
    800041e8:	02054e63          	bltz	a0,80004224 <create+0x144>
    800041ec:	40d0                	lw	a2,4(s1)
    800041ee:	00003597          	auipc	a1,0x3
    800041f2:	3d258593          	addi	a1,a1,978 # 800075c0 <etext+0x5c0>
    800041f6:	8552                	mv	a0,s4
    800041f8:	d75fe0ef          	jal	80002f6c <dirlink>
    800041fc:	02054463          	bltz	a0,80004224 <create+0x144>
  if (dirlink(dp, name, ip->inum) < 0)
    80004200:	004a2603          	lw	a2,4(s4)
    80004204:	fb040593          	addi	a1,s0,-80
    80004208:	8526                	mv	a0,s1
    8000420a:	d63fe0ef          	jal	80002f6c <dirlink>
    8000420e:	00054b63          	bltz	a0,80004224 <create+0x144>
    dp->nlink++; // for ".."
    80004212:	04a4d783          	lhu	a5,74(s1)
    80004216:	2785                	addiw	a5,a5,1
    80004218:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    8000421c:	8526                	mv	a0,s1
    8000421e:	cb0fe0ef          	jal	800026ce <iupdate>
    80004222:	b745                	j	800041c2 <create+0xe2>
  ip->nlink = 0;
    80004224:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    80004228:	8552                	mv	a0,s4
    8000422a:	ca4fe0ef          	jal	800026ce <iupdate>
  iunlockput(ip);
    8000422e:	8552                	mv	a0,s4
    80004230:	fa6fe0ef          	jal	800029d6 <iunlockput>
  iunlockput(dp);
    80004234:	8526                	mv	a0,s1
    80004236:	fa0fe0ef          	jal	800029d6 <iunlockput>
  return 0;
    8000423a:	7a02                	ld	s4,32(sp)
    8000423c:	b715                	j	80004160 <create+0x80>

000000008000423e <sys_dup>:
{
    8000423e:	7179                	addi	sp,sp,-48
    80004240:	f406                	sd	ra,40(sp)
    80004242:	f022                	sd	s0,32(sp)
    80004244:	1800                	addi	s0,sp,48
  if (argfd(0, 0, &f) < 0)
    80004246:	fd840613          	addi	a2,s0,-40
    8000424a:	4581                	li	a1,0
    8000424c:	4501                	li	a0,0
    8000424e:	e01ff0ef          	jal	8000404e <argfd>
    80004252:	02054863          	bltz	a0,80004282 <sys_dup+0x44>
    80004256:	ec26                	sd	s1,24(sp)
    80004258:	e84a                	sd	s2,16(sp)
  if ((fd = fdalloc(f)) < 0)
    8000425a:	fd843483          	ld	s1,-40(s0)
    8000425e:	8526                	mv	a0,s1
    80004260:	e43ff0ef          	jal	800040a2 <fdalloc>
    80004264:	892a                	mv	s2,a0
    80004266:	00054c63          	bltz	a0,8000427e <sys_dup+0x40>
  filedup(f);
    8000426a:	8526                	mv	a0,s1
    8000426c:	bf8ff0ef          	jal	80003664 <filedup>
  return fd;
    80004270:	854a                	mv	a0,s2
    80004272:	64e2                	ld	s1,24(sp)
    80004274:	6942                	ld	s2,16(sp)
}
    80004276:	70a2                	ld	ra,40(sp)
    80004278:	7402                	ld	s0,32(sp)
    8000427a:	6145                	addi	sp,sp,48
    8000427c:	8082                	ret
    8000427e:	64e2                	ld	s1,24(sp)
    80004280:	6942                	ld	s2,16(sp)
    return -1;
    80004282:	557d                	li	a0,-1
    80004284:	bfcd                	j	80004276 <sys_dup+0x38>

0000000080004286 <sys_read>:
{
    80004286:	7179                	addi	sp,sp,-48
    80004288:	f406                	sd	ra,40(sp)
    8000428a:	f022                	sd	s0,32(sp)
    8000428c:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    8000428e:	fd840593          	addi	a1,s0,-40
    80004292:	4505                	li	a0,1
    80004294:	a43fd0ef          	jal	80001cd6 <argaddr>
  argint(2, &n);
    80004298:	fe440593          	addi	a1,s0,-28
    8000429c:	4509                	li	a0,2
    8000429e:	a1dfd0ef          	jal	80001cba <argint>
  if (argfd(0, 0, &f) < 0)
    800042a2:	fe840613          	addi	a2,s0,-24
    800042a6:	4581                	li	a1,0
    800042a8:	4501                	li	a0,0
    800042aa:	da5ff0ef          	jal	8000404e <argfd>
    800042ae:	87aa                	mv	a5,a0
    return -1;
    800042b0:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800042b2:	0007ca63          	bltz	a5,800042c6 <sys_read+0x40>
  return fileread(f, p, n);
    800042b6:	fe442603          	lw	a2,-28(s0)
    800042ba:	fd843583          	ld	a1,-40(s0)
    800042be:	fe843503          	ld	a0,-24(s0)
    800042c2:	d10ff0ef          	jal	800037d2 <fileread>
}
    800042c6:	70a2                	ld	ra,40(sp)
    800042c8:	7402                	ld	s0,32(sp)
    800042ca:	6145                	addi	sp,sp,48
    800042cc:	8082                	ret

00000000800042ce <sys_write>:
{
    800042ce:	7179                	addi	sp,sp,-48
    800042d0:	f406                	sd	ra,40(sp)
    800042d2:	f022                	sd	s0,32(sp)
    800042d4:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800042d6:	fd840593          	addi	a1,s0,-40
    800042da:	4505                	li	a0,1
    800042dc:	9fbfd0ef          	jal	80001cd6 <argaddr>
  argint(2, &n);
    800042e0:	fe440593          	addi	a1,s0,-28
    800042e4:	4509                	li	a0,2
    800042e6:	9d5fd0ef          	jal	80001cba <argint>
  if (argfd(0, 0, &f) < 0)
    800042ea:	fe840613          	addi	a2,s0,-24
    800042ee:	4581                	li	a1,0
    800042f0:	4501                	li	a0,0
    800042f2:	d5dff0ef          	jal	8000404e <argfd>
    800042f6:	87aa                	mv	a5,a0
    return -1;
    800042f8:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    800042fa:	0007ca63          	bltz	a5,8000430e <sys_write+0x40>
  return filewrite(f, p, n);
    800042fe:	fe442603          	lw	a2,-28(s0)
    80004302:	fd843583          	ld	a1,-40(s0)
    80004306:	fe843503          	ld	a0,-24(s0)
    8000430a:	d8cff0ef          	jal	80003896 <filewrite>
}
    8000430e:	70a2                	ld	ra,40(sp)
    80004310:	7402                	ld	s0,32(sp)
    80004312:	6145                	addi	sp,sp,48
    80004314:	8082                	ret

0000000080004316 <sys_close>:
{
    80004316:	1101                	addi	sp,sp,-32
    80004318:	ec06                	sd	ra,24(sp)
    8000431a:	e822                	sd	s0,16(sp)
    8000431c:	1000                	addi	s0,sp,32
  if (argfd(0, &fd, &f) < 0)
    8000431e:	fe040613          	addi	a2,s0,-32
    80004322:	fec40593          	addi	a1,s0,-20
    80004326:	4501                	li	a0,0
    80004328:	d27ff0ef          	jal	8000404e <argfd>
    return -1;
    8000432c:	57fd                	li	a5,-1
  if (argfd(0, &fd, &f) < 0)
    8000432e:	02054063          	bltz	a0,8000434e <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004332:	a5bfc0ef          	jal	80000d8c <myproc>
    80004336:	fec42783          	lw	a5,-20(s0)
    8000433a:	07e9                	addi	a5,a5,26
    8000433c:	078e                	slli	a5,a5,0x3
    8000433e:	953e                	add	a0,a0,a5
    80004340:	00053423          	sd	zero,8(a0)
  fileclose(f);
    80004344:	fe043503          	ld	a0,-32(s0)
    80004348:	b62ff0ef          	jal	800036aa <fileclose>
  return 0;
    8000434c:	4781                	li	a5,0
}
    8000434e:	853e                	mv	a0,a5
    80004350:	60e2                	ld	ra,24(sp)
    80004352:	6442                	ld	s0,16(sp)
    80004354:	6105                	addi	sp,sp,32
    80004356:	8082                	ret

0000000080004358 <sys_fstat>:
{
    80004358:	1101                	addi	sp,sp,-32
    8000435a:	ec06                	sd	ra,24(sp)
    8000435c:	e822                	sd	s0,16(sp)
    8000435e:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004360:	fe040593          	addi	a1,s0,-32
    80004364:	4505                	li	a0,1
    80004366:	971fd0ef          	jal	80001cd6 <argaddr>
  if (argfd(0, 0, &f) < 0)
    8000436a:	fe840613          	addi	a2,s0,-24
    8000436e:	4581                	li	a1,0
    80004370:	4501                	li	a0,0
    80004372:	cddff0ef          	jal	8000404e <argfd>
    80004376:	87aa                	mv	a5,a0
    return -1;
    80004378:	557d                	li	a0,-1
  if (argfd(0, 0, &f) < 0)
    8000437a:	0007c863          	bltz	a5,8000438a <sys_fstat+0x32>
  return filestat(f, st);
    8000437e:	fe043583          	ld	a1,-32(s0)
    80004382:	fe843503          	ld	a0,-24(s0)
    80004386:	be6ff0ef          	jal	8000376c <filestat>
}
    8000438a:	60e2                	ld	ra,24(sp)
    8000438c:	6442                	ld	s0,16(sp)
    8000438e:	6105                	addi	sp,sp,32
    80004390:	8082                	ret

0000000080004392 <sys_link>:
{
    80004392:	7169                	addi	sp,sp,-304
    80004394:	f606                	sd	ra,296(sp)
    80004396:	f222                	sd	s0,288(sp)
    80004398:	1a00                	addi	s0,sp,304
  if (argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000439a:	08000613          	li	a2,128
    8000439e:	ed040593          	addi	a1,s0,-304
    800043a2:	4501                	li	a0,0
    800043a4:	94ffd0ef          	jal	80001cf2 <argstr>
    800043a8:	0e054c63          	bltz	a0,800044a0 <sys_link+0x10e>
    800043ac:	08000613          	li	a2,128
    800043b0:	f5040593          	addi	a1,s0,-176
    800043b4:	4505                	li	a0,1
    800043b6:	93dfd0ef          	jal	80001cf2 <argstr>
    800043ba:	0e054363          	bltz	a0,800044a0 <sys_link+0x10e>
    800043be:	ee26                	sd	s1,280(sp)
  begin_op();
    800043c0:	e35fe0ef          	jal	800031f4 <begin_op>
  if ((ip = namei(old)) == 0) {
    800043c4:	ed040513          	addi	a0,s0,-304
    800043c8:	c4ffe0ef          	jal	80003016 <namei>
    800043cc:	84aa                	mv	s1,a0
    800043ce:	cd35                	beqz	a0,8000444a <sys_link+0xb8>
  ilock(ip);
    800043d0:	bb2fe0ef          	jal	80002782 <ilock>
  if (ip->type == T_DIR) {
    800043d4:	04449703          	lh	a4,68(s1)
    800043d8:	4785                	li	a5,1
    800043da:	06f70c63          	beq	a4,a5,80004452 <sys_link+0xc0>
  if (ip->nlink >= NLINK_MAX) {
    800043de:	04a49783          	lh	a5,74(s1)
    800043e2:	6721                	lui	a4,0x8
    800043e4:	177d                	addi	a4,a4,-1 # 7fff <_entry-0x7fff8001>
    800043e6:	06e78d63          	beq	a5,a4,80004460 <sys_link+0xce>
    800043ea:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800043ec:	2785                	addiw	a5,a5,1
    800043ee:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800043f2:	8526                	mv	a0,s1
    800043f4:	adafe0ef          	jal	800026ce <iupdate>
  iunlock(ip);
    800043f8:	8526                	mv	a0,s1
    800043fa:	c36fe0ef          	jal	80002830 <iunlock>
  if ((dp = nameiparent(new, name)) == 0)
    800043fe:	fd040593          	addi	a1,s0,-48
    80004402:	f5040513          	addi	a0,s0,-176
    80004406:	c2bfe0ef          	jal	80003030 <nameiparent>
    8000440a:	892a                	mv	s2,a0
    8000440c:	c925                	beqz	a0,8000447c <sys_link+0xea>
  ilock(dp);
    8000440e:	b74fe0ef          	jal	80002782 <ilock>
  if (dp->nlink == 0) {
    80004412:	04a91783          	lh	a5,74(s2)
    80004416:	cfa1                	beqz	a5,8000446e <sys_link+0xdc>
  if (dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0) {
    80004418:	854a                	mv	a0,s2
    8000441a:	00092703          	lw	a4,0(s2)
    8000441e:	409c                	lw	a5,0(s1)
    80004420:	04f71b63          	bne	a4,a5,80004476 <sys_link+0xe4>
    80004424:	40d0                	lw	a2,4(s1)
    80004426:	fd040593          	addi	a1,s0,-48
    8000442a:	b43fe0ef          	jal	80002f6c <dirlink>
    8000442e:	04054463          	bltz	a0,80004476 <sys_link+0xe4>
  iunlockput(dp);
    80004432:	854a                	mv	a0,s2
    80004434:	da2fe0ef          	jal	800029d6 <iunlockput>
  iput(ip);
    80004438:	8526                	mv	a0,s1
    8000443a:	ccafe0ef          	jal	80002904 <iput>
  end_op();
    8000443e:	e43fe0ef          	jal	80003280 <end_op>
  return 0;
    80004442:	4501                	li	a0,0
    80004444:	64f2                	ld	s1,280(sp)
    80004446:	6952                	ld	s2,272(sp)
    80004448:	a8a9                	j	800044a2 <sys_link+0x110>
    end_op();
    8000444a:	e37fe0ef          	jal	80003280 <end_op>
    return -1;
    8000444e:	64f2                	ld	s1,280(sp)
    80004450:	a881                	j	800044a0 <sys_link+0x10e>
    iunlockput(ip);
    80004452:	8526                	mv	a0,s1
    80004454:	d82fe0ef          	jal	800029d6 <iunlockput>
    end_op();
    80004458:	e29fe0ef          	jal	80003280 <end_op>
    return -1;
    8000445c:	64f2                	ld	s1,280(sp)
    8000445e:	a089                	j	800044a0 <sys_link+0x10e>
    iunlockput(ip);
    80004460:	8526                	mv	a0,s1
    80004462:	d74fe0ef          	jal	800029d6 <iunlockput>
    end_op();
    80004466:	e1bfe0ef          	jal	80003280 <end_op>
    return -1;
    8000446a:	64f2                	ld	s1,280(sp)
    8000446c:	a815                	j	800044a0 <sys_link+0x10e>
    iunlockput(dp);
    8000446e:	854a                	mv	a0,s2
    80004470:	d66fe0ef          	jal	800029d6 <iunlockput>
    goto bad;
    80004474:	a021                	j	8000447c <sys_link+0xea>
    iunlockput(dp);
    80004476:	854a                	mv	a0,s2
    80004478:	d5efe0ef          	jal	800029d6 <iunlockput>
  ilock(ip);
    8000447c:	8526                	mv	a0,s1
    8000447e:	b04fe0ef          	jal	80002782 <ilock>
  ip->nlink--;
    80004482:	04a4d783          	lhu	a5,74(s1)
    80004486:	37fd                	addiw	a5,a5,-1
    80004488:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    8000448c:	8526                	mv	a0,s1
    8000448e:	a40fe0ef          	jal	800026ce <iupdate>
  iunlockput(ip);
    80004492:	8526                	mv	a0,s1
    80004494:	d42fe0ef          	jal	800029d6 <iunlockput>
  end_op();
    80004498:	de9fe0ef          	jal	80003280 <end_op>
  return -1;
    8000449c:	64f2                	ld	s1,280(sp)
    8000449e:	6952                	ld	s2,272(sp)
    return -1;
    800044a0:	557d                	li	a0,-1
}
    800044a2:	70b2                	ld	ra,296(sp)
    800044a4:	7412                	ld	s0,288(sp)
    800044a6:	6155                	addi	sp,sp,304
    800044a8:	8082                	ret

00000000800044aa <sys_unlink>:
{
    800044aa:	7151                	addi	sp,sp,-240
    800044ac:	f586                	sd	ra,232(sp)
    800044ae:	f1a2                	sd	s0,224(sp)
    800044b0:	1980                	addi	s0,sp,240
  if (argstr(0, path, MAXPATH) < 0)
    800044b2:	08000613          	li	a2,128
    800044b6:	f3040593          	addi	a1,s0,-208
    800044ba:	4501                	li	a0,0
    800044bc:	837fd0ef          	jal	80001cf2 <argstr>
    800044c0:	14054763          	bltz	a0,8000460e <sys_unlink+0x164>
    800044c4:	eda6                	sd	s1,216(sp)
  begin_op();
    800044c6:	d2ffe0ef          	jal	800031f4 <begin_op>
  if ((dp = nameiparent(path, name)) == 0) {
    800044ca:	fb040593          	addi	a1,s0,-80
    800044ce:	f3040513          	addi	a0,s0,-208
    800044d2:	b5ffe0ef          	jal	80003030 <nameiparent>
    800044d6:	84aa                	mv	s1,a0
    800044d8:	c955                	beqz	a0,8000458c <sys_unlink+0xe2>
  ilock(dp);
    800044da:	aa8fe0ef          	jal	80002782 <ilock>
  if (namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800044de:	00003597          	auipc	a1,0x3
    800044e2:	0da58593          	addi	a1,a1,218 # 800075b8 <etext+0x5b8>
    800044e6:	fb040513          	addi	a0,s0,-80
    800044ea:	86dfe0ef          	jal	80002d56 <namecmp>
    800044ee:	10050a63          	beqz	a0,80004602 <sys_unlink+0x158>
    800044f2:	00003597          	auipc	a1,0x3
    800044f6:	0ce58593          	addi	a1,a1,206 # 800075c0 <etext+0x5c0>
    800044fa:	fb040513          	addi	a0,s0,-80
    800044fe:	859fe0ef          	jal	80002d56 <namecmp>
    80004502:	10050063          	beqz	a0,80004602 <sys_unlink+0x158>
    80004506:	e9ca                	sd	s2,208(sp)
  if ((ip = dirlookup(dp, name, &off)) == 0)
    80004508:	f2c40613          	addi	a2,s0,-212
    8000450c:	fb040593          	addi	a1,s0,-80
    80004510:	8526                	mv	a0,s1
    80004512:	85bfe0ef          	jal	80002d6c <dirlookup>
    80004516:	892a                	mv	s2,a0
    80004518:	0e050463          	beqz	a0,80004600 <sys_unlink+0x156>
    8000451c:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    8000451e:	a64fe0ef          	jal	80002782 <ilock>
  if (ip->nlink < 1)
    80004522:	04a91783          	lh	a5,74(s2)
    80004526:	06f05763          	blez	a5,80004594 <sys_unlink+0xea>
  if (ip->type == T_DIR && !isdirempty(ip)) {
    8000452a:	04491703          	lh	a4,68(s2)
    8000452e:	4785                	li	a5,1
    80004530:	06f70863          	beq	a4,a5,800045a0 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    80004534:	fc040993          	addi	s3,s0,-64
    80004538:	4641                	li	a2,16
    8000453a:	4581                	li	a1,0
    8000453c:	854e                	mv	a0,s3
    8000453e:	c21fb0ef          	jal	8000015e <memset>
  if (writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004542:	4741                	li	a4,16
    80004544:	f2c42683          	lw	a3,-212(s0)
    80004548:	864e                	mv	a2,s3
    8000454a:	4581                	li	a1,0
    8000454c:	8526                	mv	a0,s1
    8000454e:	f00fe0ef          	jal	80002c4e <writei>
    80004552:	47c1                	li	a5,16
    80004554:	08f51763          	bne	a0,a5,800045e2 <sys_unlink+0x138>
  if (ip->type == T_DIR) {
    80004558:	04491703          	lh	a4,68(s2)
    8000455c:	4785                	li	a5,1
    8000455e:	08f70863          	beq	a4,a5,800045ee <sys_unlink+0x144>
  iunlockput(dp);
    80004562:	8526                	mv	a0,s1
    80004564:	c72fe0ef          	jal	800029d6 <iunlockput>
  ip->nlink--;
    80004568:	04a95783          	lhu	a5,74(s2)
    8000456c:	37fd                	addiw	a5,a5,-1
    8000456e:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004572:	854a                	mv	a0,s2
    80004574:	95afe0ef          	jal	800026ce <iupdate>
  iunlockput(ip);
    80004578:	854a                	mv	a0,s2
    8000457a:	c5cfe0ef          	jal	800029d6 <iunlockput>
  end_op();
    8000457e:	d03fe0ef          	jal	80003280 <end_op>
  return 0;
    80004582:	4501                	li	a0,0
    80004584:	64ee                	ld	s1,216(sp)
    80004586:	694e                	ld	s2,208(sp)
    80004588:	69ae                	ld	s3,200(sp)
    8000458a:	a059                	j	80004610 <sys_unlink+0x166>
    end_op();
    8000458c:	cf5fe0ef          	jal	80003280 <end_op>
    return -1;
    80004590:	64ee                	ld	s1,216(sp)
    80004592:	a8b5                	j	8000460e <sys_unlink+0x164>
    panic("unlink: nlink < 1");
    80004594:	00003517          	auipc	a0,0x3
    80004598:	03450513          	addi	a0,a0,52 # 800075c8 <etext+0x5c8>
    8000459c:	30a010ef          	jal	800058a6 <panic>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800045a0:	04c92703          	lw	a4,76(s2)
    800045a4:	02000793          	li	a5,32
    800045a8:	f8e7f6e3          	bgeu	a5,a4,80004534 <sys_unlink+0x8a>
    800045ac:	89be                	mv	s3,a5
    if (readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800045ae:	4741                	li	a4,16
    800045b0:	86ce                	mv	a3,s3
    800045b2:	f1840613          	addi	a2,s0,-232
    800045b6:	4581                	li	a1,0
    800045b8:	854a                	mv	a0,s2
    800045ba:	da2fe0ef          	jal	80002b5c <readi>
    800045be:	47c1                	li	a5,16
    800045c0:	00f51b63          	bne	a0,a5,800045d6 <sys_unlink+0x12c>
    if (de.inum != 0)
    800045c4:	f1845783          	lhu	a5,-232(s0)
    800045c8:	eba1                	bnez	a5,80004618 <sys_unlink+0x16e>
  for (off = 2 * sizeof(de); off < dp->size; off += sizeof(de)) {
    800045ca:	29c1                	addiw	s3,s3,16
    800045cc:	04c92783          	lw	a5,76(s2)
    800045d0:	fcf9efe3          	bltu	s3,a5,800045ae <sys_unlink+0x104>
    800045d4:	b785                	j	80004534 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    800045d6:	00003517          	auipc	a0,0x3
    800045da:	00a50513          	addi	a0,a0,10 # 800075e0 <etext+0x5e0>
    800045de:	2c8010ef          	jal	800058a6 <panic>
    panic("unlink: writei");
    800045e2:	00003517          	auipc	a0,0x3
    800045e6:	01650513          	addi	a0,a0,22 # 800075f8 <etext+0x5f8>
    800045ea:	2bc010ef          	jal	800058a6 <panic>
    dp->nlink--;
    800045ee:	04a4d783          	lhu	a5,74(s1)
    800045f2:	37fd                	addiw	a5,a5,-1
    800045f4:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800045f8:	8526                	mv	a0,s1
    800045fa:	8d4fe0ef          	jal	800026ce <iupdate>
    800045fe:	b795                	j	80004562 <sys_unlink+0xb8>
    80004600:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    80004602:	8526                	mv	a0,s1
    80004604:	bd2fe0ef          	jal	800029d6 <iunlockput>
  end_op();
    80004608:	c79fe0ef          	jal	80003280 <end_op>
  return -1;
    8000460c:	64ee                	ld	s1,216(sp)
    return -1;
    8000460e:	557d                	li	a0,-1
}
    80004610:	70ae                	ld	ra,232(sp)
    80004612:	740e                	ld	s0,224(sp)
    80004614:	616d                	addi	sp,sp,240
    80004616:	8082                	ret
    iunlockput(ip);
    80004618:	854a                	mv	a0,s2
    8000461a:	bbcfe0ef          	jal	800029d6 <iunlockput>
    goto bad;
    8000461e:	694e                	ld	s2,208(sp)
    80004620:	69ae                	ld	s3,200(sp)
    80004622:	b7c5                	j	80004602 <sys_unlink+0x158>

0000000080004624 <sys_open>:

uint64
sys_open(void)
{
    80004624:	7131                	addi	sp,sp,-192
    80004626:	fd06                	sd	ra,184(sp)
    80004628:	f922                	sd	s0,176(sp)
    8000462a:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    8000462c:	f4c40593          	addi	a1,s0,-180
    80004630:	4505                	li	a0,1
    80004632:	e88fd0ef          	jal	80001cba <argint>
  if ((n = argstr(0, path, MAXPATH)) < 0)
    80004636:	08000613          	li	a2,128
    8000463a:	f5040593          	addi	a1,s0,-176
    8000463e:	4501                	li	a0,0
    80004640:	eb2fd0ef          	jal	80001cf2 <argstr>
    80004644:	10054563          	bltz	a0,8000474e <sys_open+0x12a>
    80004648:	f526                	sd	s1,168(sp)
    return -1;

  begin_op();
    8000464a:	babfe0ef          	jal	800031f4 <begin_op>

  if (omode & O_CREATE) {
    8000464e:	f4c42783          	lw	a5,-180(s0)
    80004652:	2007f793          	andi	a5,a5,512
    80004656:	cfd9                	beqz	a5,800046f4 <sys_open+0xd0>
    ip = create(path, T_FILE, 0, 0);
    80004658:	4681                	li	a3,0
    8000465a:	4601                	li	a2,0
    8000465c:	4589                	li	a1,2
    8000465e:	f5040513          	addi	a0,s0,-176
    80004662:	a7fff0ef          	jal	800040e0 <create>
    80004666:	84aa                	mv	s1,a0
    if (ip == 0) {
    80004668:	c151                	beqz	a0,800046ec <sys_open+0xc8>
      end_op();
      return -1;
    }
  }

  if (ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)) {
    8000466a:	04449703          	lh	a4,68(s1)
    8000466e:	478d                	li	a5,3
    80004670:	00f71763          	bne	a4,a5,8000467e <sys_open+0x5a>
    80004674:	0464d703          	lhu	a4,70(s1)
    80004678:	47a5                	li	a5,9
    8000467a:	0ae7e863          	bltu	a5,a4,8000472a <sys_open+0x106>
    8000467e:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if ((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0) {
    80004680:	f87fe0ef          	jal	80003606 <filealloc>
    80004684:	892a                	mv	s2,a0
    80004686:	cd4d                	beqz	a0,80004740 <sys_open+0x11c>
    80004688:	ed4e                	sd	s3,152(sp)
    8000468a:	a19ff0ef          	jal	800040a2 <fdalloc>
    8000468e:	89aa                	mv	s3,a0
    80004690:	0a054463          	bltz	a0,80004738 <sys_open+0x114>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if (ip->type == T_DEVICE) {
    80004694:	04449703          	lh	a4,68(s1)
    80004698:	478d                	li	a5,3
    8000469a:	0af70f63          	beq	a4,a5,80004758 <sys_open+0x134>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000469e:	4789                	li	a5,2
    800046a0:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    800046a4:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800046a8:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800046ac:	f4c42783          	lw	a5,-180(s0)
    800046b0:	0017f713          	andi	a4,a5,1
    800046b4:	00174713          	xori	a4,a4,1
    800046b8:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800046bc:	0037f713          	andi	a4,a5,3
    800046c0:	00e03733          	snez	a4,a4
    800046c4:	00e904a3          	sb	a4,9(s2)

  if ((omode & O_TRUNC) && ip->type == T_FILE) {
    800046c8:	4007f793          	andi	a5,a5,1024
    800046cc:	c791                	beqz	a5,800046d8 <sys_open+0xb4>
    800046ce:	04449703          	lh	a4,68(s1)
    800046d2:	4789                	li	a5,2
    800046d4:	08f70963          	beq	a4,a5,80004766 <sys_open+0x142>
    itrunc(ip);
  }

  iunlock(ip);
    800046d8:	8526                	mv	a0,s1
    800046da:	956fe0ef          	jal	80002830 <iunlock>
  end_op();
    800046de:	ba3fe0ef          	jal	80003280 <end_op>

  return fd;
    800046e2:	854e                	mv	a0,s3
    800046e4:	74aa                	ld	s1,168(sp)
    800046e6:	790a                	ld	s2,160(sp)
    800046e8:	69ea                	ld	s3,152(sp)
    800046ea:	a09d                	j	80004750 <sys_open+0x12c>
      end_op();
    800046ec:	b95fe0ef          	jal	80003280 <end_op>
      return -1;
    800046f0:	74aa                	ld	s1,168(sp)
    800046f2:	a8b1                	j	8000474e <sys_open+0x12a>
    if ((ip = namei(path)) == 0) {
    800046f4:	f5040513          	addi	a0,s0,-176
    800046f8:	91ffe0ef          	jal	80003016 <namei>
    800046fc:	84aa                	mv	s1,a0
    800046fe:	c115                	beqz	a0,80004722 <sys_open+0xfe>
    ilock(ip);
    80004700:	882fe0ef          	jal	80002782 <ilock>
    if (ip->type == T_DIR && omode != O_RDONLY) {
    80004704:	04449703          	lh	a4,68(s1)
    80004708:	4785                	li	a5,1
    8000470a:	f6f710e3          	bne	a4,a5,8000466a <sys_open+0x46>
    8000470e:	f4c42783          	lw	a5,-180(s0)
    80004712:	d7b5                	beqz	a5,8000467e <sys_open+0x5a>
      iunlockput(ip);
    80004714:	8526                	mv	a0,s1
    80004716:	ac0fe0ef          	jal	800029d6 <iunlockput>
      end_op();
    8000471a:	b67fe0ef          	jal	80003280 <end_op>
      return -1;
    8000471e:	74aa                	ld	s1,168(sp)
    80004720:	a03d                	j	8000474e <sys_open+0x12a>
      end_op();
    80004722:	b5ffe0ef          	jal	80003280 <end_op>
      return -1;
    80004726:	74aa                	ld	s1,168(sp)
    80004728:	a01d                	j	8000474e <sys_open+0x12a>
    iunlockput(ip);
    8000472a:	8526                	mv	a0,s1
    8000472c:	aaafe0ef          	jal	800029d6 <iunlockput>
    end_op();
    80004730:	b51fe0ef          	jal	80003280 <end_op>
    return -1;
    80004734:	74aa                	ld	s1,168(sp)
    80004736:	a821                	j	8000474e <sys_open+0x12a>
      fileclose(f);
    80004738:	854a                	mv	a0,s2
    8000473a:	f71fe0ef          	jal	800036aa <fileclose>
    8000473e:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80004740:	8526                	mv	a0,s1
    80004742:	a94fe0ef          	jal	800029d6 <iunlockput>
    end_op();
    80004746:	b3bfe0ef          	jal	80003280 <end_op>
    return -1;
    8000474a:	74aa                	ld	s1,168(sp)
    8000474c:	790a                	ld	s2,160(sp)
    return -1;
    8000474e:	557d                	li	a0,-1
}
    80004750:	70ea                	ld	ra,184(sp)
    80004752:	744a                	ld	s0,176(sp)
    80004754:	6129                	addi	sp,sp,192
    80004756:	8082                	ret
    f->type = FD_DEVICE;
    80004758:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    8000475c:	04649783          	lh	a5,70(s1)
    80004760:	02f91223          	sh	a5,36(s2)
    80004764:	b791                	j	800046a8 <sys_open+0x84>
    itrunc(ip);
    80004766:	8526                	mv	a0,s1
    80004768:	908fe0ef          	jal	80002870 <itrunc>
    8000476c:	b7b5                	j	800046d8 <sys_open+0xb4>

000000008000476e <sys_mkdir>:

uint64
sys_mkdir(void)
{
    8000476e:	7175                	addi	sp,sp,-144
    80004770:	e506                	sd	ra,136(sp)
    80004772:	e122                	sd	s0,128(sp)
    80004774:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004776:	a7ffe0ef          	jal	800031f4 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0) {
    8000477a:	08000613          	li	a2,128
    8000477e:	f7040593          	addi	a1,s0,-144
    80004782:	4501                	li	a0,0
    80004784:	d6efd0ef          	jal	80001cf2 <argstr>
    80004788:	02054363          	bltz	a0,800047ae <sys_mkdir+0x40>
    8000478c:	4681                	li	a3,0
    8000478e:	4601                	li	a2,0
    80004790:	4585                	li	a1,1
    80004792:	f7040513          	addi	a0,s0,-144
    80004796:	94bff0ef          	jal	800040e0 <create>
    8000479a:	c911                	beqz	a0,800047ae <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    8000479c:	a3afe0ef          	jal	800029d6 <iunlockput>
  end_op();
    800047a0:	ae1fe0ef          	jal	80003280 <end_op>
  return 0;
    800047a4:	4501                	li	a0,0
}
    800047a6:	60aa                	ld	ra,136(sp)
    800047a8:	640a                	ld	s0,128(sp)
    800047aa:	6149                	addi	sp,sp,144
    800047ac:	8082                	ret
    end_op();
    800047ae:	ad3fe0ef          	jal	80003280 <end_op>
    return -1;
    800047b2:	557d                	li	a0,-1
    800047b4:	bfcd                	j	800047a6 <sys_mkdir+0x38>

00000000800047b6 <sys_mknod>:

uint64
sys_mknod(void)
{
    800047b6:	7135                	addi	sp,sp,-160
    800047b8:	ed06                	sd	ra,152(sp)
    800047ba:	e922                	sd	s0,144(sp)
    800047bc:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    800047be:	a37fe0ef          	jal	800031f4 <begin_op>
  argint(1, &major);
    800047c2:	f6c40593          	addi	a1,s0,-148
    800047c6:	4505                	li	a0,1
    800047c8:	cf2fd0ef          	jal	80001cba <argint>
  argint(2, &minor);
    800047cc:	f6840593          	addi	a1,s0,-152
    800047d0:	4509                	li	a0,2
    800047d2:	ce8fd0ef          	jal	80001cba <argint>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800047d6:	08000613          	li	a2,128
    800047da:	f7040593          	addi	a1,s0,-144
    800047de:	4501                	li	a0,0
    800047e0:	d12fd0ef          	jal	80001cf2 <argstr>
    800047e4:	02054563          	bltz	a0,8000480e <sys_mknod+0x58>
      (ip = create(path, T_DEVICE, major, minor)) == 0) {
    800047e8:	f6841683          	lh	a3,-152(s0)
    800047ec:	f6c41603          	lh	a2,-148(s0)
    800047f0:	458d                	li	a1,3
    800047f2:	f7040513          	addi	a0,s0,-144
    800047f6:	8ebff0ef          	jal	800040e0 <create>
  if ((argstr(0, path, MAXPATH)) < 0 ||
    800047fa:	c911                	beqz	a0,8000480e <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800047fc:	9dafe0ef          	jal	800029d6 <iunlockput>
  end_op();
    80004800:	a81fe0ef          	jal	80003280 <end_op>
  return 0;
    80004804:	4501                	li	a0,0
}
    80004806:	60ea                	ld	ra,152(sp)
    80004808:	644a                	ld	s0,144(sp)
    8000480a:	610d                	addi	sp,sp,160
    8000480c:	8082                	ret
    end_op();
    8000480e:	a73fe0ef          	jal	80003280 <end_op>
    return -1;
    80004812:	557d                	li	a0,-1
    80004814:	bfcd                	j	80004806 <sys_mknod+0x50>

0000000080004816 <sys_chdir>:

uint64
sys_chdir(void)
{
    80004816:	7135                	addi	sp,sp,-160
    80004818:	ed06                	sd	ra,152(sp)
    8000481a:	e922                	sd	s0,144(sp)
    8000481c:	e14a                	sd	s2,128(sp)
    8000481e:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004820:	d6cfc0ef          	jal	80000d8c <myproc>
    80004824:	892a                	mv	s2,a0

  begin_op();
    80004826:	9cffe0ef          	jal	800031f4 <begin_op>
  if (argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0) {
    8000482a:	08000613          	li	a2,128
    8000482e:	f6040593          	addi	a1,s0,-160
    80004832:	4501                	li	a0,0
    80004834:	cbefd0ef          	jal	80001cf2 <argstr>
    80004838:	02054f63          	bltz	a0,80004876 <sys_chdir+0x60>
    8000483c:	e526                	sd	s1,136(sp)
    8000483e:	f6040513          	addi	a0,s0,-160
    80004842:	fd4fe0ef          	jal	80003016 <namei>
    80004846:	84aa                	mv	s1,a0
    80004848:	c515                	beqz	a0,80004874 <sys_chdir+0x5e>
    end_op();
    return -1;
  }
  ilock(ip);
    8000484a:	f39fd0ef          	jal	80002782 <ilock>
  if (ip->type != T_DIR) {
    8000484e:	04449703          	lh	a4,68(s1)
    80004852:	4785                	li	a5,1
    80004854:	02f71963          	bne	a4,a5,80004886 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004858:	8526                	mv	a0,s1
    8000485a:	fd7fd0ef          	jal	80002830 <iunlock>
  iput(p->cwd);
    8000485e:	15893503          	ld	a0,344(s2)
    80004862:	8a2fe0ef          	jal	80002904 <iput>
  end_op();
    80004866:	a1bfe0ef          	jal	80003280 <end_op>
  p->cwd = ip;
    8000486a:	14993c23          	sd	s1,344(s2)
  return 0;
    8000486e:	4501                	li	a0,0
    80004870:	64aa                	ld	s1,136(sp)
    80004872:	a029                	j	8000487c <sys_chdir+0x66>
    80004874:	64aa                	ld	s1,136(sp)
    end_op();
    80004876:	a0bfe0ef          	jal	80003280 <end_op>
    return -1;
    8000487a:	557d                	li	a0,-1
}
    8000487c:	60ea                	ld	ra,152(sp)
    8000487e:	644a                	ld	s0,144(sp)
    80004880:	690a                	ld	s2,128(sp)
    80004882:	610d                	addi	sp,sp,160
    80004884:	8082                	ret
    iunlockput(ip);
    80004886:	8526                	mv	a0,s1
    80004888:	94efe0ef          	jal	800029d6 <iunlockput>
    end_op();
    8000488c:	9f5fe0ef          	jal	80003280 <end_op>
    return -1;
    80004890:	64aa                	ld	s1,136(sp)
    80004892:	b7e5                	j	8000487a <sys_chdir+0x64>

0000000080004894 <sys_exec>:

uint64
sys_exec(void)
{
    80004894:	7105                	addi	sp,sp,-480
    80004896:	ef86                	sd	ra,472(sp)
    80004898:	eba2                	sd	s0,464(sp)
    8000489a:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    8000489c:	e2840593          	addi	a1,s0,-472
    800048a0:	4505                	li	a0,1
    800048a2:	c34fd0ef          	jal	80001cd6 <argaddr>
  if (argstr(0, path, MAXPATH) < 0) {
    800048a6:	08000613          	li	a2,128
    800048aa:	f3040593          	addi	a1,s0,-208
    800048ae:	4501                	li	a0,0
    800048b0:	c42fd0ef          	jal	80001cf2 <argstr>
    800048b4:	0c054e63          	bltz	a0,80004990 <sys_exec+0xfc>
    800048b8:	e7a6                	sd	s1,456(sp)
    800048ba:	e3ca                	sd	s2,448(sp)
    800048bc:	ff4e                	sd	s3,440(sp)
    800048be:	fb52                	sd	s4,432(sp)
    800048c0:	f756                	sd	s5,424(sp)
    800048c2:	f35a                	sd	s6,416(sp)
    800048c4:	ef5e                	sd	s7,408(sp)
    return -1;
  }
  memset(argv, 0, sizeof(argv));
    800048c6:	e3040a13          	addi	s4,s0,-464
    800048ca:	10000613          	li	a2,256
    800048ce:	4581                	li	a1,0
    800048d0:	8552                	mv	a0,s4
    800048d2:	88dfb0ef          	jal	8000015e <memset>
  for (i = 0;; i++) {
    if (i >= NELEM(argv)) {
    800048d6:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    800048d8:	89d2                	mv	s3,s4
    800048da:	4901                	li	s2,0
      goto bad;
    }
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800048dc:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if (argv[i] == 0)
      goto bad;
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    800048e0:	6b05                	lui	s6,0x1
    if (i >= NELEM(argv)) {
    800048e2:	02000b93          	li	s7,32
    if (fetchaddr(uargv + sizeof(uint64) * i, (uint64 *)&uarg) < 0) {
    800048e6:	00391513          	slli	a0,s2,0x3
    800048ea:	85d6                	mv	a1,s5
    800048ec:	e2843783          	ld	a5,-472(s0)
    800048f0:	953e                	add	a0,a0,a5
    800048f2:	b40fd0ef          	jal	80001c32 <fetchaddr>
    800048f6:	02054663          	bltz	a0,80004922 <sys_exec+0x8e>
    if (uarg == 0) {
    800048fa:	e2043783          	ld	a5,-480(s0)
    800048fe:	c3b9                	beqz	a5,80004944 <sys_exec+0xb0>
    argv[i] = kalloc();
    80004900:	805fb0ef          	jal	80000104 <kalloc>
    80004904:	85aa                	mv	a1,a0
    80004906:	00a9b023          	sd	a0,0(s3)
    if (argv[i] == 0)
    8000490a:	cd01                	beqz	a0,80004922 <sys_exec+0x8e>
    if (fetchstr(uarg, argv[i], PGSIZE) < 0)
    8000490c:	865a                	mv	a2,s6
    8000490e:	e2043503          	ld	a0,-480(s0)
    80004912:	b66fd0ef          	jal	80001c78 <fetchstr>
    80004916:	00054663          	bltz	a0,80004922 <sys_exec+0x8e>
    if (i >= NELEM(argv)) {
    8000491a:	0905                	addi	s2,s2,1
    8000491c:	09a1                	addi	s3,s3,8
    8000491e:	fd7914e3          	bne	s2,s7,800048e6 <sys_exec+0x52>
    kfree(argv[i]);

  return ret;

bad:
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004922:	100a0a13          	addi	s4,s4,256
    80004926:	6088                	ld	a0,0(s1)
    80004928:	cd29                	beqz	a0,80004982 <sys_exec+0xee>
    kfree(argv[i]);
    8000492a:	ef2fb0ef          	jal	8000001c <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000492e:	04a1                	addi	s1,s1,8
    80004930:	ff449be3          	bne	s1,s4,80004926 <sys_exec+0x92>
    80004934:	64be                	ld	s1,456(sp)
    80004936:	691e                	ld	s2,448(sp)
    80004938:	79fa                	ld	s3,440(sp)
    8000493a:	7a5a                	ld	s4,432(sp)
    8000493c:	7aba                	ld	s5,424(sp)
    8000493e:	7b1a                	ld	s6,416(sp)
    80004940:	6bfa                	ld	s7,408(sp)
    80004942:	a0b9                	j	80004990 <sys_exec+0xfc>
      argv[i] = 0;
    80004944:	0009079b          	sext.w	a5,s2
    80004948:	e3040593          	addi	a1,s0,-464
    8000494c:	078e                	slli	a5,a5,0x3
    8000494e:	97ae                	add	a5,a5,a1
    80004950:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80004954:	f3040513          	addi	a0,s0,-208
    80004958:	bdeff0ef          	jal	80003d36 <kexec>
    8000495c:	892a                	mv	s2,a0
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000495e:	100a0a13          	addi	s4,s4,256
    80004962:	6088                	ld	a0,0(s1)
    80004964:	c511                	beqz	a0,80004970 <sys_exec+0xdc>
    kfree(argv[i]);
    80004966:	eb6fb0ef          	jal	8000001c <kfree>
  for (i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000496a:	04a1                	addi	s1,s1,8
    8000496c:	ff449be3          	bne	s1,s4,80004962 <sys_exec+0xce>
  return ret;
    80004970:	854a                	mv	a0,s2
    80004972:	64be                	ld	s1,456(sp)
    80004974:	691e                	ld	s2,448(sp)
    80004976:	79fa                	ld	s3,440(sp)
    80004978:	7a5a                	ld	s4,432(sp)
    8000497a:	7aba                	ld	s5,424(sp)
    8000497c:	7b1a                	ld	s6,416(sp)
    8000497e:	6bfa                	ld	s7,408(sp)
    80004980:	a809                	j	80004992 <sys_exec+0xfe>
    80004982:	64be                	ld	s1,456(sp)
    80004984:	691e                	ld	s2,448(sp)
    80004986:	79fa                	ld	s3,440(sp)
    80004988:	7a5a                	ld	s4,432(sp)
    8000498a:	7aba                	ld	s5,424(sp)
    8000498c:	7b1a                	ld	s6,416(sp)
    8000498e:	6bfa                	ld	s7,408(sp)
    return -1;
    80004990:	557d                	li	a0,-1
  return -1;
}
    80004992:	60fe                	ld	ra,472(sp)
    80004994:	645e                	ld	s0,464(sp)
    80004996:	613d                	addi	sp,sp,480
    80004998:	8082                	ret

000000008000499a <sys_pipe>:

uint64
sys_pipe(void)
{
    8000499a:	7139                	addi	sp,sp,-64
    8000499c:	fc06                	sd	ra,56(sp)
    8000499e:	f822                	sd	s0,48(sp)
    800049a0:	f426                	sd	s1,40(sp)
    800049a2:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    800049a4:	be8fc0ef          	jal	80000d8c <myproc>
    800049a8:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    800049aa:	fd840593          	addi	a1,s0,-40
    800049ae:	4501                	li	a0,0
    800049b0:	b26fd0ef          	jal	80001cd6 <argaddr>
  if (pipealloc(&rf, &wf) < 0)
    800049b4:	fc840593          	addi	a1,s0,-56
    800049b8:	fd040513          	addi	a0,s0,-48
    800049bc:	812ff0ef          	jal	800039ce <pipealloc>
    800049c0:	0a054663          	bltz	a0,80004a6c <sys_pipe+0xd2>
    return -1;
  fd0 = -1;
    800049c4:	57fd                	li	a5,-1
    800049c6:	fcf42223          	sw	a5,-60(s0)
  if ((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0) {
    800049ca:	fd043503          	ld	a0,-48(s0)
    800049ce:	ed4ff0ef          	jal	800040a2 <fdalloc>
    800049d2:	fca42223          	sw	a0,-60(s0)
    800049d6:	08054363          	bltz	a0,80004a5c <sys_pipe+0xc2>
    800049da:	fc843503          	ld	a0,-56(s0)
    800049de:	ec4ff0ef          	jal	800040a2 <fdalloc>
    800049e2:	fca42023          	sw	a0,-64(s0)
    800049e6:	06054263          	bltz	a0,80004a4a <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    800049ea:	4711                	li	a4,4
    800049ec:	fc440693          	addi	a3,s0,-60
    800049f0:	fd843603          	ld	a2,-40(s0)
    800049f4:	64ac                	ld	a1,72(s1)
    800049f6:	68a8                	ld	a0,80(s1)
    800049f8:	fdffb0ef          	jal	800009d6 <copyout>
    800049fc:	02054063          	bltz	a0,80004a1c <sys_pipe+0x82>
      copyout(p->pagetable, p->sz, fdarray + sizeof(fd0), (char *)&fd1,
    80004a00:	4711                	li	a4,4
    80004a02:	fc040693          	addi	a3,s0,-64
    80004a06:	fd843603          	ld	a2,-40(s0)
    80004a0a:	963a                	add	a2,a2,a4
    80004a0c:	64ac                	ld	a1,72(s1)
    80004a0e:	68a8                	ld	a0,80(s1)
    80004a10:	fc7fb0ef          	jal	800009d6 <copyout>
    80004a14:	87aa                	mv	a5,a0
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80004a16:	4501                	li	a0,0
  if (copyout(p->pagetable, p->sz, fdarray, (char *)&fd0, sizeof(fd0)) < 0 ||
    80004a18:	0407db63          	bgez	a5,80004a6e <sys_pipe+0xd4>
    p->ofile[fd0] = 0;
    80004a1c:	fc442783          	lw	a5,-60(s0)
    80004a20:	07e9                	addi	a5,a5,26
    80004a22:	078e                	slli	a5,a5,0x3
    80004a24:	97a6                	add	a5,a5,s1
    80004a26:	0007b423          	sd	zero,8(a5)
    p->ofile[fd1] = 0;
    80004a2a:	fc042783          	lw	a5,-64(s0)
    80004a2e:	07e9                	addi	a5,a5,26
    80004a30:	078e                	slli	a5,a5,0x3
    80004a32:	94be                	add	s1,s1,a5
    80004a34:	0004b423          	sd	zero,8(s1)
    fileclose(rf);
    80004a38:	fd043503          	ld	a0,-48(s0)
    80004a3c:	c6ffe0ef          	jal	800036aa <fileclose>
    fileclose(wf);
    80004a40:	fc843503          	ld	a0,-56(s0)
    80004a44:	c67fe0ef          	jal	800036aa <fileclose>
    return -1;
    80004a48:	a015                	j	80004a6c <sys_pipe+0xd2>
    if (fd0 >= 0)
    80004a4a:	fc442783          	lw	a5,-60(s0)
    80004a4e:	0007c763          	bltz	a5,80004a5c <sys_pipe+0xc2>
      p->ofile[fd0] = 0;
    80004a52:	07e9                	addi	a5,a5,26
    80004a54:	078e                	slli	a5,a5,0x3
    80004a56:	97a6                	add	a5,a5,s1
    80004a58:	0007b423          	sd	zero,8(a5)
    fileclose(rf);
    80004a5c:	fd043503          	ld	a0,-48(s0)
    80004a60:	c4bfe0ef          	jal	800036aa <fileclose>
    fileclose(wf);
    80004a64:	fc843503          	ld	a0,-56(s0)
    80004a68:	c43fe0ef          	jal	800036aa <fileclose>
    return -1;
    80004a6c:	557d                	li	a0,-1
}
    80004a6e:	70e2                	ld	ra,56(sp)
    80004a70:	7442                	ld	s0,48(sp)
    80004a72:	74a2                	ld	s1,40(sp)
    80004a74:	6121                	addi	sp,sp,64
    80004a76:	8082                	ret
	...

0000000080004a80 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80004a80:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80004a82:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80004a84:	e80e                	sd	gp,16(sp)
        # sd tp, 24(sp)
        sd t0, 32(sp)
    80004a86:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80004a88:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80004a8a:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80004a8c:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80004a8e:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80004a90:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80004a92:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80004a94:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80004a96:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80004a98:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80004a9a:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80004a9c:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80004a9e:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80004aa0:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80004aa2:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80004aa4:	89cfd0ef          	jal	80001b40 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80004aa8:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80004aaa:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80004aac:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80004aae:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80004ab0:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80004ab2:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80004ab4:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80004ab6:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80004ab8:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80004aba:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80004abc:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80004abe:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80004ac0:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80004ac2:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80004ac4:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80004ac6:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80004ac8:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80004aca:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80004acc:	10200073          	sret
    80004ad0:	0001                	nop
    80004ad2:	00000013          	nop
    80004ad6:	00000013          	nop
    80004ada:	00000013          	nop

0000000080004ade <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80004ade:	1141                	addi	sp,sp,-16
    80004ae0:	e406                	sd	ra,8(sp)
    80004ae2:	e022                	sd	s0,0(sp)
    80004ae4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32 *)(PLIC + UART0_IRQ * 4) = 1;
    80004ae6:	0c000737          	lui	a4,0xc000
    80004aea:	4785                	li	a5,1
    80004aec:	d71c                	sw	a5,40(a4)
  *(uint32 *)(PLIC + VIRTIO0_IRQ * 4) = 1;
    80004aee:	c35c                	sw	a5,4(a4)
}
    80004af0:	60a2                	ld	ra,8(sp)
    80004af2:	6402                	ld	s0,0(sp)
    80004af4:	0141                	addi	sp,sp,16
    80004af6:	8082                	ret

0000000080004af8 <plicinithart>:

void
plicinithart(void)
{
    80004af8:	1141                	addi	sp,sp,-16
    80004afa:	e406                	sd	ra,8(sp)
    80004afc:	e022                	sd	s0,0(sp)
    80004afe:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004b00:	a58fc0ef          	jal	80000d58 <cpuid>

  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32 *)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80004b04:	0085171b          	slliw	a4,a0,0x8
    80004b08:	0c0027b7          	lui	a5,0xc002
    80004b0c:	97ba                	add	a5,a5,a4
    80004b0e:	40200713          	li	a4,1026
    80004b12:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32 *)PLIC_SPRIORITY(hart) = 0;
    80004b16:	00d5151b          	slliw	a0,a0,0xd
    80004b1a:	0c2017b7          	lui	a5,0xc201
    80004b1e:	97aa                	add	a5,a5,a0
    80004b20:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80004b24:	60a2                	ld	ra,8(sp)
    80004b26:	6402                	ld	s0,0(sp)
    80004b28:	0141                	addi	sp,sp,16
    80004b2a:	8082                	ret

0000000080004b2c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80004b2c:	1141                	addi	sp,sp,-16
    80004b2e:	e406                	sd	ra,8(sp)
    80004b30:	e022                	sd	s0,0(sp)
    80004b32:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004b34:	a24fc0ef          	jal	80000d58 <cpuid>
  int irq = *(uint32 *)PLIC_SCLAIM(hart);
    80004b38:	00d5151b          	slliw	a0,a0,0xd
    80004b3c:	0c2017b7          	lui	a5,0xc201
    80004b40:	97aa                	add	a5,a5,a0
  return irq;
}
    80004b42:	43c8                	lw	a0,4(a5)
    80004b44:	60a2                	ld	ra,8(sp)
    80004b46:	6402                	ld	s0,0(sp)
    80004b48:	0141                	addi	sp,sp,16
    80004b4a:	8082                	ret

0000000080004b4c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80004b4c:	1101                	addi	sp,sp,-32
    80004b4e:	ec06                	sd	ra,24(sp)
    80004b50:	e822                	sd	s0,16(sp)
    80004b52:	e426                	sd	s1,8(sp)
    80004b54:	1000                	addi	s0,sp,32
    80004b56:	84aa                	mv	s1,a0
  int hart = cpuid();
    80004b58:	a00fc0ef          	jal	80000d58 <cpuid>
  *(uint32 *)PLIC_SCLAIM(hart) = irq;
    80004b5c:	00d5179b          	slliw	a5,a0,0xd
    80004b60:	0c201737          	lui	a4,0xc201
    80004b64:	97ba                	add	a5,a5,a4
    80004b66:	c3c4                	sw	s1,4(a5)
}
    80004b68:	60e2                	ld	ra,24(sp)
    80004b6a:	6442                	ld	s0,16(sp)
    80004b6c:	64a2                	ld	s1,8(sp)
    80004b6e:	6105                	addi	sp,sp,32
    80004b70:	8082                	ret

0000000080004b72 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80004b72:	1141                	addi	sp,sp,-16
    80004b74:	e406                	sd	ra,8(sp)
    80004b76:	e022                	sd	s0,0(sp)
    80004b78:	0800                	addi	s0,sp,16
  if (i >= NUM)
    80004b7a:	479d                	li	a5,7
    80004b7c:	04a7ca63          	blt	a5,a0,80004bd0 <free_desc+0x5e>
    panic("free_desc 1");
  if (disk.free[i])
    80004b80:	00014797          	auipc	a5,0x14
    80004b84:	10078793          	addi	a5,a5,256 # 80018c80 <disk>
    80004b88:	97aa                	add	a5,a5,a0
    80004b8a:	0187c783          	lbu	a5,24(a5)
    80004b8e:	e7b9                	bnez	a5,80004bdc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80004b90:	00451693          	slli	a3,a0,0x4
    80004b94:	00014797          	auipc	a5,0x14
    80004b98:	0ec78793          	addi	a5,a5,236 # 80018c80 <disk>
    80004b9c:	6398                	ld	a4,0(a5)
    80004b9e:	9736                	add	a4,a4,a3
    80004ba0:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80004ba4:	6398                	ld	a4,0(a5)
    80004ba6:	9736                	add	a4,a4,a3
    80004ba8:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80004bac:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80004bb0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80004bb4:	97aa                	add	a5,a5,a0
    80004bb6:	4705                	li	a4,1
    80004bb8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80004bbc:	00014517          	auipc	a0,0x14
    80004bc0:	0dc50513          	addi	a0,a0,220 # 80018c98 <disk+0x18>
    80004bc4:	83dfc0ef          	jal	80001400 <wakeup>
}
    80004bc8:	60a2                	ld	ra,8(sp)
    80004bca:	6402                	ld	s0,0(sp)
    80004bcc:	0141                	addi	sp,sp,16
    80004bce:	8082                	ret
    panic("free_desc 1");
    80004bd0:	00003517          	auipc	a0,0x3
    80004bd4:	a3850513          	addi	a0,a0,-1480 # 80007608 <etext+0x608>
    80004bd8:	4cf000ef          	jal	800058a6 <panic>
    panic("free_desc 2");
    80004bdc:	00003517          	auipc	a0,0x3
    80004be0:	a3c50513          	addi	a0,a0,-1476 # 80007618 <etext+0x618>
    80004be4:	4c3000ef          	jal	800058a6 <panic>

0000000080004be8 <virtio_disk_init>:
{
    80004be8:	1101                	addi	sp,sp,-32
    80004bea:	ec06                	sd	ra,24(sp)
    80004bec:	e822                	sd	s0,16(sp)
    80004bee:	e426                	sd	s1,8(sp)
    80004bf0:	e04a                	sd	s2,0(sp)
    80004bf2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80004bf4:	00003597          	auipc	a1,0x3
    80004bf8:	a3458593          	addi	a1,a1,-1484 # 80007628 <etext+0x628>
    80004bfc:	00014517          	auipc	a0,0x14
    80004c00:	1ac50513          	addi	a0,a0,428 # 80018da8 <disk+0x128>
    80004c04:	691000ef          	jal	80005a94 <initlock>
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004c08:	100017b7          	lui	a5,0x10001
    80004c0c:	4398                	lw	a4,0(a5)
    80004c0e:	747277b7          	lui	a5,0x74727
    80004c12:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80004c16:	14f71263          	bne	a4,a5,80004d5a <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c1a:	100017b7          	lui	a5,0x10001
    80004c1e:	43d8                	lw	a4,4(a5)
  if (*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004c20:	4789                	li	a5,2
    80004c22:	12f71c63          	bne	a4,a5,80004d5a <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c26:	100017b7          	lui	a5,0x10001
    80004c2a:	4798                	lw	a4,8(a5)
    80004c2c:	4789                	li	a5,2
    80004c2e:	12f71663          	bne	a4,a5,80004d5a <virtio_disk_init+0x172>
      *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551) {
    80004c32:	100017b7          	lui	a5,0x10001
    80004c36:	47d8                	lw	a4,12(a5)
      *R(VIRTIO_MMIO_VERSION) != 2 || *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004c38:	554d47b7          	lui	a5,0x554d4
    80004c3c:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80004c40:	10f71d63          	bne	a4,a5,80004d5a <virtio_disk_init+0x172>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c44:	100017b7          	lui	a5,0x10001
    80004c48:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c4c:	4705                	li	a4,1
    80004c4e:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c50:	470d                	li	a4,3
    80004c52:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80004c54:	10001737          	lui	a4,0x10001
    80004c58:	4b18                	lw	a4,16(a4)
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80004c5a:	c7ffe6b7          	lui	a3,0xc7ffe
    80004c5e:	55f68693          	addi	a3,a3,1375 # ffffffffc7ffe55f <end+0xffffffff47fdd6af>
    80004c62:	8f75                	and	a4,a4,a3
    80004c64:	100016b7          	lui	a3,0x10001
    80004c68:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004c6a:	472d                	li	a4,11
    80004c6c:	dbb8                	sw	a4,112(a5)
  status = *R(VIRTIO_MMIO_STATUS);
    80004c6e:	0707a903          	lw	s2,112(a5)
  if (!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80004c72:	00897793          	andi	a5,s2,8
    80004c76:	0e078863          	beqz	a5,80004d66 <virtio_disk_init+0x17e>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80004c7a:	100017b7          	lui	a5,0x10001
    80004c7e:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if (*R(VIRTIO_MMIO_QUEUE_READY))
    80004c82:	43fc                	lw	a5,68(a5)
    80004c84:	0e079763          	bnez	a5,80004d72 <virtio_disk_init+0x18a>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80004c88:	100017b7          	lui	a5,0x10001
    80004c8c:	5bdc                	lw	a5,52(a5)
  if (max == 0)
    80004c8e:	0e078863          	beqz	a5,80004d7e <virtio_disk_init+0x196>
  if (max < NUM)
    80004c92:	471d                	li	a4,7
    80004c94:	0ef77b63          	bgeu	a4,a5,80004d8a <virtio_disk_init+0x1a2>
  disk.desc = kalloc();
    80004c98:	c6cfb0ef          	jal	80000104 <kalloc>
    80004c9c:	00014497          	auipc	s1,0x14
    80004ca0:	fe448493          	addi	s1,s1,-28 # 80018c80 <disk>
    80004ca4:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80004ca6:	c5efb0ef          	jal	80000104 <kalloc>
    80004caa:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80004cac:	c58fb0ef          	jal	80000104 <kalloc>
    80004cb0:	87aa                	mv	a5,a0
    80004cb2:	e888                	sd	a0,16(s1)
  if (!disk.desc || !disk.avail || !disk.used)
    80004cb4:	6088                	ld	a0,0(s1)
    80004cb6:	0e050063          	beqz	a0,80004d96 <virtio_disk_init+0x1ae>
    80004cba:	00014717          	auipc	a4,0x14
    80004cbe:	fce73703          	ld	a4,-50(a4) # 80018c88 <disk+0x8>
    80004cc2:	00173713          	seqz	a4,a4
    80004cc6:	0017b793          	seqz	a5,a5
    80004cca:	8fd9                	or	a5,a5,a4
    80004ccc:	e7e9                	bnez	a5,80004d96 <virtio_disk_init+0x1ae>
  memset(disk.desc, 0, PGSIZE);
    80004cce:	6605                	lui	a2,0x1
    80004cd0:	4581                	li	a1,0
    80004cd2:	c8cfb0ef          	jal	8000015e <memset>
  memset(disk.avail, 0, PGSIZE);
    80004cd6:	00014497          	auipc	s1,0x14
    80004cda:	faa48493          	addi	s1,s1,-86 # 80018c80 <disk>
    80004cde:	6605                	lui	a2,0x1
    80004ce0:	4581                	li	a1,0
    80004ce2:	6488                	ld	a0,8(s1)
    80004ce4:	c7afb0ef          	jal	8000015e <memset>
  memset(disk.used, 0, PGSIZE);
    80004ce8:	6605                	lui	a2,0x1
    80004cea:	4581                	li	a1,0
    80004cec:	6888                	ld	a0,16(s1)
    80004cee:	c70fb0ef          	jal	8000015e <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80004cf2:	100017b7          	lui	a5,0x10001
    80004cf6:	4721                	li	a4,8
    80004cf8:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80004cfa:	4098                	lw	a4,0(s1)
    80004cfc:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    80004d00:	40d8                	lw	a4,4(s1)
    80004d02:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80004d06:	649c                	ld	a5,8(s1)
    80004d08:	10001737          	lui	a4,0x10001
    80004d0c:	08f72823          	sw	a5,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80004d10:	9781                	srai	a5,a5,0x20
    80004d12:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80004d16:	689c                	ld	a5,16(s1)
    80004d18:	0af72023          	sw	a5,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    80004d1c:	9781                	srai	a5,a5,0x20
    80004d1e:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80004d22:	4785                	li	a5,1
    80004d24:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80004d26:	00f48c23          	sb	a5,24(s1)
    80004d2a:	00f48ca3          	sb	a5,25(s1)
    80004d2e:	00f48d23          	sb	a5,26(s1)
    80004d32:	00f48da3          	sb	a5,27(s1)
    80004d36:	00f48e23          	sb	a5,28(s1)
    80004d3a:	00f48ea3          	sb	a5,29(s1)
    80004d3e:	00f48f23          	sb	a5,30(s1)
    80004d42:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80004d46:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80004d4a:	07272823          	sw	s2,112(a4)
}
    80004d4e:	60e2                	ld	ra,24(sp)
    80004d50:	6442                	ld	s0,16(sp)
    80004d52:	64a2                	ld	s1,8(sp)
    80004d54:	6902                	ld	s2,0(sp)
    80004d56:	6105                	addi	sp,sp,32
    80004d58:	8082                	ret
    panic("could not find virtio disk");
    80004d5a:	00003517          	auipc	a0,0x3
    80004d5e:	8de50513          	addi	a0,a0,-1826 # 80007638 <etext+0x638>
    80004d62:	345000ef          	jal	800058a6 <panic>
    panic("virtio disk FEATURES_OK unset");
    80004d66:	00003517          	auipc	a0,0x3
    80004d6a:	8f250513          	addi	a0,a0,-1806 # 80007658 <etext+0x658>
    80004d6e:	339000ef          	jal	800058a6 <panic>
    panic("virtio disk should not be ready");
    80004d72:	00003517          	auipc	a0,0x3
    80004d76:	90650513          	addi	a0,a0,-1786 # 80007678 <etext+0x678>
    80004d7a:	32d000ef          	jal	800058a6 <panic>
    panic("virtio disk has no queue 0");
    80004d7e:	00003517          	auipc	a0,0x3
    80004d82:	91a50513          	addi	a0,a0,-1766 # 80007698 <etext+0x698>
    80004d86:	321000ef          	jal	800058a6 <panic>
    panic("virtio disk max queue too short");
    80004d8a:	00003517          	auipc	a0,0x3
    80004d8e:	92e50513          	addi	a0,a0,-1746 # 800076b8 <etext+0x6b8>
    80004d92:	315000ef          	jal	800058a6 <panic>
    panic("virtio disk kalloc");
    80004d96:	00003517          	auipc	a0,0x3
    80004d9a:	94250513          	addi	a0,a0,-1726 # 800076d8 <etext+0x6d8>
    80004d9e:	309000ef          	jal	800058a6 <panic>

0000000080004da2 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80004da2:	711d                	addi	sp,sp,-96
    80004da4:	ec86                	sd	ra,88(sp)
    80004da6:	e8a2                	sd	s0,80(sp)
    80004da8:	e4a6                	sd	s1,72(sp)
    80004daa:	e0ca                	sd	s2,64(sp)
    80004dac:	fc4e                	sd	s3,56(sp)
    80004dae:	f852                	sd	s4,48(sp)
    80004db0:	f456                	sd	s5,40(sp)
    80004db2:	f05a                	sd	s6,32(sp)
    80004db4:	ec5e                	sd	s7,24(sp)
    80004db6:	e862                	sd	s8,16(sp)
    80004db8:	1080                	addi	s0,sp,96
    80004dba:	89aa                	mv	s3,a0
    80004dbc:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    80004dbe:	00c52b83          	lw	s7,12(a0)
    80004dc2:	001b9b9b          	slliw	s7,s7,0x1
    80004dc6:	1b82                	slli	s7,s7,0x20
    80004dc8:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    80004dcc:	00014517          	auipc	a0,0x14
    80004dd0:	fdc50513          	addi	a0,a0,-36 # 80018da8 <disk+0x128>
    80004dd4:	541000ef          	jal	80005b14 <acquire>
  for (int i = 0; i < NUM; i++) {
    80004dd8:	44a1                	li	s1,8
      disk.free[i] = 0;
    80004dda:	00014a97          	auipc	s5,0x14
    80004dde:	ea6a8a93          	addi	s5,s5,-346 # 80018c80 <disk>
  for (int i = 0; i < 3; i++) {
    80004de2:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    80004de4:	5c7d                	li	s8,-1
    80004de6:	a8a5                	j	80004e5e <virtio_disk_rw+0xbc>
      disk.free[i] = 0;
    80004de8:	00fa8733          	add	a4,s5,a5
    80004dec:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    80004df0:	c19c                	sw	a5,0(a1)
    if (idx[i] < 0) {
    80004df2:	0207c563          	bltz	a5,80004e1c <virtio_disk_rw+0x7a>
  for (int i = 0; i < 3; i++) {
    80004df6:	2905                	addiw	s2,s2,1
    80004df8:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80004dfa:	07490663          	beq	s2,s4,80004e66 <virtio_disk_rw+0xc4>
    idx[i] = alloc_desc();
    80004dfe:	85b2                	mv	a1,a2
  for (int i = 0; i < NUM; i++) {
    80004e00:	00014717          	auipc	a4,0x14
    80004e04:	e8070713          	addi	a4,a4,-384 # 80018c80 <disk>
    80004e08:	4781                	li	a5,0
    if (disk.free[i]) {
    80004e0a:	01874683          	lbu	a3,24(a4)
    80004e0e:	fee9                	bnez	a3,80004de8 <virtio_disk_rw+0x46>
  for (int i = 0; i < NUM; i++) {
    80004e10:	2785                	addiw	a5,a5,1
    80004e12:	0705                	addi	a4,a4,1
    80004e14:	fe979be3          	bne	a5,s1,80004e0a <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80004e18:	0185a023          	sw	s8,0(a1)
      for (int j = 0; j < i; j++)
    80004e1c:	01205d63          	blez	s2,80004e36 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004e20:	fa042503          	lw	a0,-96(s0)
    80004e24:	d4fff0ef          	jal	80004b72 <free_desc>
      for (int j = 0; j < i; j++)
    80004e28:	4785                	li	a5,1
    80004e2a:	0127d663          	bge	a5,s2,80004e36 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    80004e2e:	fa442503          	lw	a0,-92(s0)
    80004e32:	d41ff0ef          	jal	80004b72 <free_desc>
  int idx[3];
  while (1) {
    if (alloc3_desc(idx) == 0) {
      break;
    }
    sleep_prepare(&disk.free[0]);
    80004e36:	00014517          	auipc	a0,0x14
    80004e3a:	e6250513          	addi	a0,a0,-414 # 80018c98 <disk+0x18>
    80004e3e:	d56fc0ef          	jal	80001394 <sleep_prepare>
    release(&disk.vdisk_lock);
    80004e42:	00014517          	auipc	a0,0x14
    80004e46:	f6650513          	addi	a0,a0,-154 # 80018da8 <disk+0x128>
    80004e4a:	54f000ef          	jal	80005b98 <release>
    sleep();
    80004e4e:	d82fc0ef          	jal	800013d0 <sleep>
    acquire(&disk.vdisk_lock);
    80004e52:	00014517          	auipc	a0,0x14
    80004e56:	f5650513          	addi	a0,a0,-170 # 80018da8 <disk+0x128>
    80004e5a:	4bb000ef          	jal	80005b14 <acquire>
  for (int i = 0; i < 3; i++) {
    80004e5e:	fa040613          	addi	a2,s0,-96
    80004e62:	4901                	li	s2,0
    80004e64:	bf69                	j	80004dfe <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004e66:	fa042503          	lw	a0,-96(s0)
    80004e6a:	00451693          	slli	a3,a0,0x4

  if (write)
    80004e6e:	00014797          	auipc	a5,0x14
    80004e72:	e1278793          	addi	a5,a5,-494 # 80018c80 <disk>
    80004e76:	00451713          	slli	a4,a0,0x4
    80004e7a:	0a070713          	addi	a4,a4,160
    80004e7e:	973e                	add	a4,a4,a5
    80004e80:	01603633          	snez	a2,s6
    80004e84:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80004e86:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80004e8a:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64)buf0;
    80004e8e:	6398                	ld	a4,0(a5)
    80004e90:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80004e92:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80004e96:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64)buf0;
    80004e98:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80004e9a:	6390                	ld	a2,0(a5)
    80004e9c:	00d605b3          	add	a1,a2,a3
    80004ea0:	4741                	li	a4,16
    80004ea2:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80004ea4:	4805                	li	a6,1
    80004ea6:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    80004eaa:	fa442703          	lw	a4,-92(s0)
    80004eae:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64)b->data;
    80004eb2:	0712                	slli	a4,a4,0x4
    80004eb4:	963a                	add	a2,a2,a4
    80004eb6:	05898593          	addi	a1,s3,88
    80004eba:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    80004ebc:	0007b883          	ld	a7,0(a5)
    80004ec0:	9746                	add	a4,a4,a7
    80004ec2:	40000613          	li	a2,1024
    80004ec6:	c710                	sw	a2,8(a4)
  if (write)
    80004ec8:	001b3613          	seqz	a2,s6
    80004ecc:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    80004ed0:	01066633          	or	a2,a2,a6
    80004ed4:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    80004ed8:	fa842583          	lw	a1,-88(s0)
    80004edc:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    80004ee0:	00250613          	addi	a2,a0,2
    80004ee4:	0612                	slli	a2,a2,0x4
    80004ee6:	963e                	add	a2,a2,a5
    80004ee8:	577d                	li	a4,-1
    80004eea:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64)&disk.info[idx[0]].status;
    80004eee:	0592                	slli	a1,a1,0x4
    80004ef0:	98ae                	add	a7,a7,a1
    80004ef2:	03068713          	addi	a4,a3,48
    80004ef6:	973e                	add	a4,a4,a5
    80004ef8:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80004efc:	6398                	ld	a4,0(a5)
    80004efe:	972e                	add	a4,a4,a1
    80004f00:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80004f04:	4689                	li	a3,2
    80004f06:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80004f0a:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    80004f0e:	0109a223          	sw	a6,4(s3)
  disk.info[idx[0]].b = b;
    80004f12:	01363423          	sd	s3,8(a2)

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
    80004f46:	03079663          	bne	a5,a6,80004f72 <virtio_disk_rw+0x1d0>
    sleep_prepare(b);
    release(&disk.vdisk_lock);
    80004f4a:	00014497          	auipc	s1,0x14
    80004f4e:	e5e48493          	addi	s1,s1,-418 # 80018da8 <disk+0x128>
  while (b->disk == 1) {
    80004f52:	893e                	mv	s2,a5
    sleep_prepare(b);
    80004f54:	854e                	mv	a0,s3
    80004f56:	c3efc0ef          	jal	80001394 <sleep_prepare>
    release(&disk.vdisk_lock);
    80004f5a:	8526                	mv	a0,s1
    80004f5c:	43d000ef          	jal	80005b98 <release>
    sleep();
    80004f60:	c70fc0ef          	jal	800013d0 <sleep>
    acquire(&disk.vdisk_lock);
    80004f64:	8526                	mv	a0,s1
    80004f66:	3af000ef          	jal	80005b14 <acquire>
  while (b->disk == 1) {
    80004f6a:	0049a783          	lw	a5,4(s3)
    80004f6e:	ff2783e3          	beq	a5,s2,80004f54 <virtio_disk_rw+0x1b2>
  }

  disk.info[idx[0]].b = 0;
    80004f72:	fa042903          	lw	s2,-96(s0)
    80004f76:	00290713          	addi	a4,s2,2
    80004f7a:	0712                	slli	a4,a4,0x4
    80004f7c:	00014797          	auipc	a5,0x14
    80004f80:	d0478793          	addi	a5,a5,-764 # 80018c80 <disk>
    80004f84:	97ba                	add	a5,a5,a4
    80004f86:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80004f8a:	00014997          	auipc	s3,0x14
    80004f8e:	cf698993          	addi	s3,s3,-778 # 80018c80 <disk>
    80004f92:	00491713          	slli	a4,s2,0x4
    80004f96:	0009b783          	ld	a5,0(s3)
    80004f9a:	97ba                	add	a5,a5,a4
    80004f9c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80004fa0:	854a                	mv	a0,s2
    80004fa2:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80004fa6:	bcdff0ef          	jal	80004b72 <free_desc>
    if (flag & VRING_DESC_F_NEXT)
    80004faa:	8885                	andi	s1,s1,1
    80004fac:	f0fd                	bnez	s1,80004f92 <virtio_disk_rw+0x1f0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80004fae:	00014517          	auipc	a0,0x14
    80004fb2:	dfa50513          	addi	a0,a0,-518 # 80018da8 <disk+0x128>
    80004fb6:	3e3000ef          	jal	80005b98 <release>
}
    80004fba:	60e6                	ld	ra,88(sp)
    80004fbc:	6446                	ld	s0,80(sp)
    80004fbe:	64a6                	ld	s1,72(sp)
    80004fc0:	6906                	ld	s2,64(sp)
    80004fc2:	79e2                	ld	s3,56(sp)
    80004fc4:	7a42                	ld	s4,48(sp)
    80004fc6:	7aa2                	ld	s5,40(sp)
    80004fc8:	7b02                	ld	s6,32(sp)
    80004fca:	6be2                	ld	s7,24(sp)
    80004fcc:	6c42                	ld	s8,16(sp)
    80004fce:	6125                	addi	sp,sp,96
    80004fd0:	8082                	ret

0000000080004fd2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80004fd2:	1101                	addi	sp,sp,-32
    80004fd4:	ec06                	sd	ra,24(sp)
    80004fd6:	e822                	sd	s0,16(sp)
    80004fd8:	e426                	sd	s1,8(sp)
    80004fda:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80004fdc:	00014497          	auipc	s1,0x14
    80004fe0:	ca448493          	addi	s1,s1,-860 # 80018c80 <disk>
    80004fe4:	00014517          	auipc	a0,0x14
    80004fe8:	dc450513          	addi	a0,a0,-572 # 80018da8 <disk+0x128>
    80004fec:	329000ef          	jal	80005b14 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80004ff0:	100017b7          	lui	a5,0x10001
    80004ff4:	53bc                	lw	a5,96(a5)
    80004ff6:	8b8d                	andi	a5,a5,3
    80004ff8:	10001737          	lui	a4,0x10001
    80004ffc:	d37c                	sw	a5,100(a4)
    80004ffe:	0ff0000f          	fence
  io_fence();

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while (disk.used_idx != disk.used->idx) {
    80005002:	689c                	ld	a5,16(s1)
    80005004:	0204d703          	lhu	a4,32(s1)
    80005008:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000500c:	04f70663          	beq	a4,a5,80005058 <virtio_disk_intr+0x86>
    80005010:	0ff0000f          	fence
    io_fence();
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005014:	6898                	ld	a4,16(s1)
    80005016:	0204d783          	lhu	a5,32(s1)
    8000501a:	8b9d                	andi	a5,a5,7
    8000501c:	078e                	slli	a5,a5,0x3
    8000501e:	97ba                	add	a5,a5,a4
    80005020:	43dc                	lw	a5,4(a5)

    if (disk.info[id].status != 0)
    80005022:	00278713          	addi	a4,a5,2
    80005026:	0712                	slli	a4,a4,0x4
    80005028:	9726                	add	a4,a4,s1
    8000502a:	01074703          	lbu	a4,16(a4) # 10001010 <_entry-0x6fffeff0>
    8000502e:	e321                	bnez	a4,8000506e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005030:	0789                	addi	a5,a5,2
    80005032:	0792                	slli	a5,a5,0x4
    80005034:	97a6                	add	a5,a5,s1
    80005036:	6788                	ld	a0,8(a5)
    b->disk = 0; // disk is done with buf
    80005038:	00052223          	sw	zero,4(a0)
    wakeup(b);
    8000503c:	bc4fc0ef          	jal	80001400 <wakeup>

    disk.used_idx += 1;
    80005040:	0204d783          	lhu	a5,32(s1)
    80005044:	2785                	addiw	a5,a5,1
    80005046:	17c2                	slli	a5,a5,0x30
    80005048:	93c1                	srli	a5,a5,0x30
    8000504a:	02f49023          	sh	a5,32(s1)
  while (disk.used_idx != disk.used->idx) {
    8000504e:	6898                	ld	a4,16(s1)
    80005050:	00275703          	lhu	a4,2(a4)
    80005054:	faf71ee3          	bne	a4,a5,80005010 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005058:	00014517          	auipc	a0,0x14
    8000505c:	d5050513          	addi	a0,a0,-688 # 80018da8 <disk+0x128>
    80005060:	339000ef          	jal	80005b98 <release>
}
    80005064:	60e2                	ld	ra,24(sp)
    80005066:	6442                	ld	s0,16(sp)
    80005068:	64a2                	ld	s1,8(sp)
    8000506a:	6105                	addi	sp,sp,32
    8000506c:	8082                	ret
      panic("virtio_disk_intr status");
    8000506e:	00002517          	auipc	a0,0x2
    80005072:	68250513          	addi	a0,a0,1666 # 800076f0 <etext+0x6f0>
    80005076:	031000ef          	jal	800058a6 <panic>

000000008000507a <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000507a:	1141                	addi	sp,sp,-16
    8000507c:	e406                	sd	ra,8(sp)
    8000507e:	e022                	sd	s0,0(sp)
    80005080:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    80005082:	30a027f3          	csrr	a5,0x30a
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | MENVCFG_STCE);
    80005086:	577d                	li	a4,-1
    80005088:	177e                	slli	a4,a4,0x3f
    8000508a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    8000508c:	30a79073          	csrw	0x30a,a5
  asm volatile("csrr %0, mcounteren" : "=r"(x));
    80005090:	306027f3          	csrr	a5,mcounteren

  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80005094:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r"(x));
    80005098:	30679073          	csrw	mcounteren,a5
  asm volatile("csrr %0, time" : "=r"(x));
    8000509c:	c01027f3          	rdtime	a5

  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    800050a0:	000f4737          	lui	a4,0xf4
    800050a4:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800050a8:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r"(x));
    800050aa:	14d79073          	csrw	stimecmp,a5
}
    800050ae:	60a2                	ld	ra,8(sp)
    800050b0:	6402                	ld	s0,0(sp)
    800050b2:	0141                	addi	sp,sp,16
    800050b4:	8082                	ret

00000000800050b6 <start>:
{
    800050b6:	1141                	addi	sp,sp,-16
    800050b8:	e406                	sd	ra,8(sp)
    800050ba:	e022                	sd	s0,0(sp)
    800050bc:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r"(x));
    800050be:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    800050c2:	7779                	lui	a4,0xffffe
    800050c4:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffdd94f>
    800050c8:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800050ca:	6705                	lui	a4,0x1
    800050cc:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800050d0:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r"(x));
    800050d2:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r"(x));
    800050d6:	ffffb797          	auipc	a5,0xffffb
    800050da:	23478793          	addi	a5,a5,564 # 8000030a <main>
    800050de:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r"(x));
    800050e2:	4781                	li	a5,0
    800050e4:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r"(x));
    800050e8:	67c1                	lui	a5,0x10
    800050ea:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    800050ec:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r"(x));
    800050f0:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r"(x));
    800050f4:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800050f8:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r"(x));
    800050fc:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r"(x));
    80005100:	57fd                	li	a5,-1
    80005102:	83a9                	srli	a5,a5,0xa
    80005104:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r"(x));
    80005108:	47bd                	li	a5,15
    8000510a:	3a079073          	csrw	pmpcfg0,a5
  asm volatile("csrr %0, 0x30a" : "=r"(x));
    8000510e:	30a027f3          	csrr	a5,0x30a
  w_menvcfg(r_menvcfg() | MENVCFG_ADUE);
    80005112:	4705                	li	a4,1
    80005114:	1776                	slli	a4,a4,0x3d
    80005116:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r"(x));
    80005118:	30a79073          	csrw	0x30a,a5
  timerinit();
    8000511c:	f5fff0ef          	jal	8000507a <timerinit>
  asm volatile("csrr %0, mhartid" : "=r"(x));
    80005120:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    80005124:	2781                	sext.w	a5,a5
  asm volatile("mv tp, %0" : : "r"(x));
    80005126:	823e                	mv	tp,a5
  asm volatile("mret");
    80005128:	30200073          	mret
}
    8000512c:	60a2                	ld	ra,8(sp)
    8000512e:	6402                	ld	s0,0(sp)
    80005130:	0141                	addi	sp,sp,16
    80005132:	8082                	ret

0000000080005134 <consolewrite>:
// user write() system calls to the console go here.
// uses sleep() and UART interrupts.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    80005134:	7119                	addi	sp,sp,-128
    80005136:	fc86                	sd	ra,120(sp)
    80005138:	f8a2                	sd	s0,112(sp)
    8000513a:	f4a6                	sd	s1,104(sp)
    8000513c:	0100                	addi	s0,sp,128
  char buf[32]; // move batches from user space to uart.
  int i = 0;

  while (i < n) {
    8000513e:	06c05b63          	blez	a2,800051b4 <consolewrite+0x80>
    80005142:	f0ca                	sd	s2,96(sp)
    80005144:	ecce                	sd	s3,88(sp)
    80005146:	e8d2                	sd	s4,80(sp)
    80005148:	e4d6                	sd	s5,72(sp)
    8000514a:	e0da                	sd	s6,64(sp)
    8000514c:	fc5e                	sd	s7,56(sp)
    8000514e:	f862                	sd	s8,48(sp)
    80005150:	f466                	sd	s9,40(sp)
    80005152:	f06a                	sd	s10,32(sp)
    80005154:	8b2a                	mv	s6,a0
    80005156:	8bae                	mv	s7,a1
    80005158:	8a32                	mv	s4,a2
  int i = 0;
    8000515a:	4481                	li	s1,0
    int nn = sizeof(buf);
    if (nn > n - i)
    8000515c:	02000c93          	li	s9,32
    80005160:	02000d13          	li	s10,32
      nn = n - i;
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80005164:	f8040a93          	addi	s5,s0,-128
    80005168:	5c7d                	li	s8,-1
    8000516a:	a025                	j	80005192 <consolewrite+0x5e>
    if (nn > n - i)
    8000516c:	0009099b          	sext.w	s3,s2
    if (either_copyin(buf, user_src, src + i, nn) == -1)
    80005170:	86ce                	mv	a3,s3
    80005172:	01748633          	add	a2,s1,s7
    80005176:	85da                	mv	a1,s6
    80005178:	8556                	mv	a0,s5
    8000517a:	df0fc0ef          	jal	8000176a <either_copyin>
    8000517e:	03850d63          	beq	a0,s8,800051b8 <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80005182:	85ce                	mv	a1,s3
    80005184:	8556                	mv	a0,s5
    80005186:	7d6000ef          	jal	8000595c <uartwrite>
    i += nn;
    8000518a:	009904bb          	addw	s1,s2,s1
  while (i < n) {
    8000518e:	0144d963          	bge	s1,s4,800051a0 <consolewrite+0x6c>
    if (nn > n - i)
    80005192:	409a07bb          	subw	a5,s4,s1
    80005196:	893e                	mv	s2,a5
    80005198:	fcfcdae3          	bge	s9,a5,8000516c <consolewrite+0x38>
    8000519c:	896a                	mv	s2,s10
    8000519e:	b7f9                	j	8000516c <consolewrite+0x38>
    800051a0:	7906                	ld	s2,96(sp)
    800051a2:	69e6                	ld	s3,88(sp)
    800051a4:	6a46                	ld	s4,80(sp)
    800051a6:	6aa6                	ld	s5,72(sp)
    800051a8:	6b06                	ld	s6,64(sp)
    800051aa:	7be2                	ld	s7,56(sp)
    800051ac:	7c42                	ld	s8,48(sp)
    800051ae:	7ca2                	ld	s9,40(sp)
    800051b0:	7d02                	ld	s10,32(sp)
    800051b2:	a821                	j	800051ca <consolewrite+0x96>
  int i = 0;
    800051b4:	4481                	li	s1,0
    800051b6:	a811                	j	800051ca <consolewrite+0x96>
    800051b8:	7906                	ld	s2,96(sp)
    800051ba:	69e6                	ld	s3,88(sp)
    800051bc:	6a46                	ld	s4,80(sp)
    800051be:	6aa6                	ld	s5,72(sp)
    800051c0:	6b06                	ld	s6,64(sp)
    800051c2:	7be2                	ld	s7,56(sp)
    800051c4:	7c42                	ld	s8,48(sp)
    800051c6:	7ca2                	ld	s9,40(sp)
    800051c8:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    800051ca:	8526                	mv	a0,s1
    800051cc:	70e6                	ld	ra,120(sp)
    800051ce:	7446                	ld	s0,112(sp)
    800051d0:	74a6                	ld	s1,104(sp)
    800051d2:	6109                	addi	sp,sp,128
    800051d4:	8082                	ret

00000000800051d6 <consoleread>:
// user_dst indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    800051d6:	711d                	addi	sp,sp,-96
    800051d8:	ec86                	sd	ra,88(sp)
    800051da:	e8a2                	sd	s0,80(sp)
    800051dc:	e4a6                	sd	s1,72(sp)
    800051de:	e0ca                	sd	s2,64(sp)
    800051e0:	fc4e                	sd	s3,56(sp)
    800051e2:	f852                	sd	s4,48(sp)
    800051e4:	f05a                	sd	s6,32(sp)
    800051e6:	ec5e                	sd	s7,24(sp)
    800051e8:	1080                	addi	s0,sp,96
    800051ea:	8b2a                	mv	s6,a0
    800051ec:	8a2e                	mv	s4,a1
    800051ee:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    800051f0:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    800051f2:	0001c517          	auipc	a0,0x1c
    800051f6:	bce50513          	addi	a0,a0,-1074 # 80020dc0 <cons>
    800051fa:	11b000ef          	jal	80005b14 <acquire>
  while (n > 0) {
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while (cons.r == cons.w) {
    800051fe:	0001c497          	auipc	s1,0x1c
    80005202:	bc248493          	addi	s1,s1,-1086 # 80020dc0 <cons>
      if (killed(myproc())) {
        release(&cons.lock);
        return -1;
      }
      sleep_prepare(&cons.r);
    80005206:	0001c917          	auipc	s2,0x1c
    8000520a:	c5290913          	addi	s2,s2,-942 # 80020e58 <cons+0x98>
  while (n > 0) {
    8000520e:	0d305263          	blez	s3,800052d2 <consoleread+0xfc>
    while (cons.r == cons.w) {
    80005212:	0984a783          	lw	a5,152(s1)
    80005216:	09c4a703          	lw	a4,156(s1)
    8000521a:	0af71763          	bne	a4,a5,800052c8 <consoleread+0xf2>
      if (killed(myproc())) {
    8000521e:	b6ffb0ef          	jal	80000d8c <myproc>
    80005222:	bcafc0ef          	jal	800015ec <killed>
    80005226:	e925                	bnez	a0,80005296 <consoleread+0xc0>
      sleep_prepare(&cons.r);
    80005228:	854a                	mv	a0,s2
    8000522a:	96afc0ef          	jal	80001394 <sleep_prepare>
      release(&cons.lock);
    8000522e:	8526                	mv	a0,s1
    80005230:	169000ef          	jal	80005b98 <release>
      sleep();
    80005234:	99cfc0ef          	jal	800013d0 <sleep>
      acquire(&cons.lock);
    80005238:	8526                	mv	a0,s1
    8000523a:	0db000ef          	jal	80005b14 <acquire>
    while (cons.r == cons.w) {
    8000523e:	0984a783          	lw	a5,152(s1)
    80005242:	09c4a703          	lw	a4,156(s1)
    80005246:	fcf70ce3          	beq	a4,a5,8000521e <consoleread+0x48>
    8000524a:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    8000524c:	0001c717          	auipc	a4,0x1c
    80005250:	b7470713          	addi	a4,a4,-1164 # 80020dc0 <cons>
    80005254:	0017869b          	addiw	a3,a5,1
    80005258:	08d72c23          	sw	a3,152(a4)
    8000525c:	07f7f693          	andi	a3,a5,127
    80005260:	9736                	add	a4,a4,a3
    80005262:	01874703          	lbu	a4,24(a4)
    80005266:	00070a9b          	sext.w	s5,a4

    if (c == C('D')) { // end-of-file
    8000526a:	4691                	li	a3,4
    8000526c:	04da8663          	beq	s5,a3,800052b8 <consoleread+0xe2>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80005270:	fae407a3          	sb	a4,-81(s0)
    if (either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80005274:	4685                	li	a3,1
    80005276:	faf40613          	addi	a2,s0,-81
    8000527a:	85d2                	mv	a1,s4
    8000527c:	855a                	mv	a0,s6
    8000527e:	ca0fc0ef          	jal	8000171e <either_copyout>
    80005282:	57fd                	li	a5,-1
    80005284:	04f50663          	beq	a0,a5,800052d0 <consoleread+0xfa>
      break;

    dst++;
    80005288:	0a05                	addi	s4,s4,1
    --n;
    8000528a:	39fd                	addiw	s3,s3,-1

    if (c == '\n') {
    8000528c:	47a9                	li	a5,10
    8000528e:	04fa8b63          	beq	s5,a5,800052e4 <consoleread+0x10e>
    80005292:	7aa2                	ld	s5,40(sp)
    80005294:	bfad                	j	8000520e <consoleread+0x38>
        release(&cons.lock);
    80005296:	0001c517          	auipc	a0,0x1c
    8000529a:	b2a50513          	addi	a0,a0,-1238 # 80020dc0 <cons>
    8000529e:	0fb000ef          	jal	80005b98 <release>
        return -1;
    800052a2:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    800052a4:	60e6                	ld	ra,88(sp)
    800052a6:	6446                	ld	s0,80(sp)
    800052a8:	64a6                	ld	s1,72(sp)
    800052aa:	6906                	ld	s2,64(sp)
    800052ac:	79e2                	ld	s3,56(sp)
    800052ae:	7a42                	ld	s4,48(sp)
    800052b0:	7b02                	ld	s6,32(sp)
    800052b2:	6be2                	ld	s7,24(sp)
    800052b4:	6125                	addi	sp,sp,96
    800052b6:	8082                	ret
      if (n < target) {
    800052b8:	0179fa63          	bgeu	s3,s7,800052cc <consoleread+0xf6>
        cons.r--;
    800052bc:	0001c717          	auipc	a4,0x1c
    800052c0:	b8f72e23          	sw	a5,-1124(a4) # 80020e58 <cons+0x98>
    800052c4:	7aa2                	ld	s5,40(sp)
    800052c6:	a031                	j	800052d2 <consoleread+0xfc>
    800052c8:	f456                	sd	s5,40(sp)
    800052ca:	b749                	j	8000524c <consoleread+0x76>
    800052cc:	7aa2                	ld	s5,40(sp)
    800052ce:	a011                	j	800052d2 <consoleread+0xfc>
    800052d0:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    800052d2:	0001c517          	auipc	a0,0x1c
    800052d6:	aee50513          	addi	a0,a0,-1298 # 80020dc0 <cons>
    800052da:	0bf000ef          	jal	80005b98 <release>
  return target - n;
    800052de:	413b853b          	subw	a0,s7,s3
    800052e2:	b7c9                	j	800052a4 <consoleread+0xce>
    800052e4:	7aa2                	ld	s5,40(sp)
    800052e6:	b7f5                	j	800052d2 <consoleread+0xfc>

00000000800052e8 <consputc>:
{
    800052e8:	1141                	addi	sp,sp,-16
    800052ea:	e406                	sd	ra,8(sp)
    800052ec:	e022                	sd	s0,0(sp)
    800052ee:	0800                	addi	s0,sp,16
  if (c == BACKSPACE) {
    800052f0:	10000793          	li	a5,256
    800052f4:	00f50863          	beq	a0,a5,80005304 <consputc+0x1c>
    uartputc_sync(c);
    800052f8:	6ea000ef          	jal	800059e2 <uartputc_sync>
}
    800052fc:	60a2                	ld	ra,8(sp)
    800052fe:	6402                	ld	s0,0(sp)
    80005300:	0141                	addi	sp,sp,16
    80005302:	8082                	ret
    uartputc_sync('\b');
    80005304:	4521                	li	a0,8
    80005306:	6dc000ef          	jal	800059e2 <uartputc_sync>
    uartputc_sync(' ');
    8000530a:	02000513          	li	a0,32
    8000530e:	6d4000ef          	jal	800059e2 <uartputc_sync>
    uartputc_sync('\b');
    80005312:	4521                	li	a0,8
    80005314:	6ce000ef          	jal	800059e2 <uartputc_sync>
    80005318:	b7d5                	j	800052fc <consputc+0x14>

000000008000531a <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    8000531a:	1101                	addi	sp,sp,-32
    8000531c:	ec06                	sd	ra,24(sp)
    8000531e:	e822                	sd	s0,16(sp)
    80005320:	e426                	sd	s1,8(sp)
    80005322:	1000                	addi	s0,sp,32
    80005324:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    80005326:	0001c517          	auipc	a0,0x1c
    8000532a:	a9a50513          	addi	a0,a0,-1382 # 80020dc0 <cons>
    8000532e:	7e6000ef          	jal	80005b14 <acquire>

  switch (c) {
    80005332:	47d5                	li	a5,21
    80005334:	0af48163          	beq	s1,a5,800053d6 <consoleintr+0xbc>
    80005338:	0297c563          	blt	a5,s1,80005362 <consoleintr+0x48>
    8000533c:	47a1                	li	a5,8
    8000533e:	0ef48663          	beq	s1,a5,8000542a <consoleintr+0x110>
    80005342:	47c1                	li	a5,16
    80005344:	10f49763          	bne	s1,a5,80005452 <consoleintr+0x138>
  case C('P'): // Print process list.
    procdump();
    80005348:	c6efc0ef          	jal	800017b6 <procdump>
      }
    }
    break;
  }

  release(&cons.lock);
    8000534c:	0001c517          	auipc	a0,0x1c
    80005350:	a7450513          	addi	a0,a0,-1420 # 80020dc0 <cons>
    80005354:	045000ef          	jal	80005b98 <release>
}
    80005358:	60e2                	ld	ra,24(sp)
    8000535a:	6442                	ld	s0,16(sp)
    8000535c:	64a2                	ld	s1,8(sp)
    8000535e:	6105                	addi	sp,sp,32
    80005360:	8082                	ret
  switch (c) {
    80005362:	07f00793          	li	a5,127
    80005366:	0cf48263          	beq	s1,a5,8000542a <consoleintr+0x110>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    8000536a:	0001c717          	auipc	a4,0x1c
    8000536e:	a5670713          	addi	a4,a4,-1450 # 80020dc0 <cons>
    80005372:	0a072783          	lw	a5,160(a4)
    80005376:	09872703          	lw	a4,152(a4)
    8000537a:	9f99                	subw	a5,a5,a4
    8000537c:	07f00713          	li	a4,127
    80005380:	fcf766e3          	bltu	a4,a5,8000534c <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80005384:	47b5                	li	a5,13
    80005386:	0cf48963          	beq	s1,a5,80005458 <consoleintr+0x13e>
      consputc(c);
    8000538a:	8526                	mv	a0,s1
    8000538c:	f5dff0ef          	jal	800052e8 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80005390:	0001c717          	auipc	a4,0x1c
    80005394:	a3070713          	addi	a4,a4,-1488 # 80020dc0 <cons>
    80005398:	0a072683          	lw	a3,160(a4)
    8000539c:	0016879b          	addiw	a5,a3,1
    800053a0:	863e                	mv	a2,a5
    800053a2:	0af72023          	sw	a5,160(a4)
    800053a6:	07f6f693          	andi	a3,a3,127
    800053aa:	9736                	add	a4,a4,a3
    800053ac:	00970c23          	sb	s1,24(a4)
      if (c == '\n' || c == C('D') || cons.e - cons.r == INPUT_BUF_SIZE) {
    800053b0:	ff648713          	addi	a4,s1,-10
    800053b4:	00173713          	seqz	a4,a4
    800053b8:	14f1                	addi	s1,s1,-4
    800053ba:	0014b493          	seqz	s1,s1
    800053be:	8f45                	or	a4,a4,s1
    800053c0:	e361                	bnez	a4,80005480 <consoleintr+0x166>
    800053c2:	0001c717          	auipc	a4,0x1c
    800053c6:	a9672703          	lw	a4,-1386(a4) # 80020e58 <cons+0x98>
    800053ca:	9f99                	subw	a5,a5,a4
    800053cc:	08000713          	li	a4,128
    800053d0:	f6e79ee3          	bne	a5,a4,8000534c <consoleintr+0x32>
    800053d4:	a075                	j	80005480 <consoleintr+0x166>
    800053d6:	e04a                	sd	s2,0(sp)
    while (cons.e != cons.w &&
    800053d8:	0001c717          	auipc	a4,0x1c
    800053dc:	9e870713          	addi	a4,a4,-1560 # 80020dc0 <cons>
    800053e0:	0a072783          	lw	a5,160(a4)
    800053e4:	09c72703          	lw	a4,156(a4)
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    800053e8:	0001c497          	auipc	s1,0x1c
    800053ec:	9d848493          	addi	s1,s1,-1576 # 80020dc0 <cons>
    while (cons.e != cons.w &&
    800053f0:	4929                	li	s2,10
    800053f2:	02f70863          	beq	a4,a5,80005422 <consoleintr+0x108>
           cons.buf[(cons.e - 1) % INPUT_BUF_SIZE] != '\n') {
    800053f6:	37fd                	addiw	a5,a5,-1
    800053f8:	07f7f713          	andi	a4,a5,127
    800053fc:	9726                	add	a4,a4,s1
    while (cons.e != cons.w &&
    800053fe:	01874703          	lbu	a4,24(a4)
    80005402:	03270263          	beq	a4,s2,80005426 <consoleintr+0x10c>
      cons.e--;
    80005406:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    8000540a:	10000513          	li	a0,256
    8000540e:	edbff0ef          	jal	800052e8 <consputc>
    while (cons.e != cons.w &&
    80005412:	0a04a783          	lw	a5,160(s1)
    80005416:	09c4a703          	lw	a4,156(s1)
    8000541a:	fcf71ee3          	bne	a4,a5,800053f6 <consoleintr+0xdc>
    8000541e:	6902                	ld	s2,0(sp)
    80005420:	b735                	j	8000534c <consoleintr+0x32>
    80005422:	6902                	ld	s2,0(sp)
    80005424:	b725                	j	8000534c <consoleintr+0x32>
    80005426:	6902                	ld	s2,0(sp)
    80005428:	b715                	j	8000534c <consoleintr+0x32>
    if (cons.e != cons.w) {
    8000542a:	0001c717          	auipc	a4,0x1c
    8000542e:	99670713          	addi	a4,a4,-1642 # 80020dc0 <cons>
    80005432:	0a072783          	lw	a5,160(a4)
    80005436:	09c72703          	lw	a4,156(a4)
    8000543a:	f0f709e3          	beq	a4,a5,8000534c <consoleintr+0x32>
      cons.e--;
    8000543e:	37fd                	addiw	a5,a5,-1
    80005440:	0001c717          	auipc	a4,0x1c
    80005444:	a2f72023          	sw	a5,-1504(a4) # 80020e60 <cons+0xa0>
      consputc(BACKSPACE);
    80005448:	10000513          	li	a0,256
    8000544c:	e9dff0ef          	jal	800052e8 <consputc>
    80005450:	bdf5                	j	8000534c <consoleintr+0x32>
    if (c != 0 && cons.e - cons.r < INPUT_BUF_SIZE) {
    80005452:	ee048de3          	beqz	s1,8000534c <consoleintr+0x32>
    80005456:	bf11                	j	8000536a <consoleintr+0x50>
      consputc(c);
    80005458:	4529                	li	a0,10
    8000545a:	e8fff0ef          	jal	800052e8 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000545e:	0001c797          	auipc	a5,0x1c
    80005462:	96278793          	addi	a5,a5,-1694 # 80020dc0 <cons>
    80005466:	0a07a703          	lw	a4,160(a5)
    8000546a:	0017069b          	addiw	a3,a4,1
    8000546e:	8636                	mv	a2,a3
    80005470:	0ad7a023          	sw	a3,160(a5)
    80005474:	07f77713          	andi	a4,a4,127
    80005478:	97ba                	add	a5,a5,a4
    8000547a:	4729                	li	a4,10
    8000547c:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    80005480:	0001c797          	auipc	a5,0x1c
    80005484:	9cc7ae23          	sw	a2,-1572(a5) # 80020e5c <cons+0x9c>
        wakeup(&cons.r);
    80005488:	0001c517          	auipc	a0,0x1c
    8000548c:	9d050513          	addi	a0,a0,-1584 # 80020e58 <cons+0x98>
    80005490:	f71fb0ef          	jal	80001400 <wakeup>
    80005494:	bd65                	j	8000534c <consoleintr+0x32>

0000000080005496 <consoleinit>:

void
consoleinit(void)
{
    80005496:	1141                	addi	sp,sp,-16
    80005498:	e406                	sd	ra,8(sp)
    8000549a:	e022                	sd	s0,0(sp)
    8000549c:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000549e:	00002597          	auipc	a1,0x2
    800054a2:	26a58593          	addi	a1,a1,618 # 80007708 <etext+0x708>
    800054a6:	0001c517          	auipc	a0,0x1c
    800054aa:	91a50513          	addi	a0,a0,-1766 # 80020dc0 <cons>
    800054ae:	5e6000ef          	jal	80005a94 <initlock>

  uartinit();
    800054b2:	454000ef          	jal	80005906 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800054b6:	00012797          	auipc	a5,0x12
    800054ba:	77278793          	addi	a5,a5,1906 # 80017c28 <devsw>
    800054be:	00000717          	auipc	a4,0x0
    800054c2:	d1870713          	addi	a4,a4,-744 # 800051d6 <consoleread>
    800054c6:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800054c8:	00000717          	auipc	a4,0x0
    800054cc:	c6c70713          	addi	a4,a4,-916 # 80005134 <consolewrite>
    800054d0:	ef98                	sd	a4,24(a5)
}
    800054d2:	60a2                	ld	ra,8(sp)
    800054d4:	6402                	ld	s0,0(sp)
    800054d6:	0141                	addi	sp,sp,16
    800054d8:	8082                	ret

00000000800054da <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    800054da:	7139                	addi	sp,sp,-64
    800054dc:	fc06                	sd	ra,56(sp)
    800054de:	f822                	sd	s0,48(sp)
    800054e0:	f04a                	sd	s2,32(sp)
    800054e2:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if (sign && (sign = (xx < 0)))
    800054e4:	c219                	beqz	a2,800054ea <printint+0x10>
    800054e6:	08054063          	bltz	a0,80005566 <printint+0x8c>
    x = -xx;
  else
    x = xx;
    800054ea:	4301                	li	t1,0

  i = 0;
    800054ec:	fc840913          	addi	s2,s0,-56
    x = xx;
    800054f0:	86ca                	mv	a3,s2
  i = 0;
    800054f2:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    800054f4:	00002817          	auipc	a6,0x2
    800054f8:	38480813          	addi	a6,a6,900 # 80007878 <digits>
    800054fc:	88ba                	mv	a7,a4
    800054fe:	0017061b          	addiw	a2,a4,1
    80005502:	8732                	mv	a4,a2
    80005504:	02b577b3          	remu	a5,a0,a1
    80005508:	97c2                	add	a5,a5,a6
    8000550a:	0007c783          	lbu	a5,0(a5)
    8000550e:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
    80005512:	87aa                	mv	a5,a0
    80005514:	02b55533          	divu	a0,a0,a1
    80005518:	0685                	addi	a3,a3,1
    8000551a:	feb7f1e3          	bgeu	a5,a1,800054fc <printint+0x22>

  if (sign)
    8000551e:	00030b63          	beqz	t1,80005534 <printint+0x5a>
    buf[i++] = '-';
    80005522:	fe040793          	addi	a5,s0,-32
    80005526:	963e                	add	a2,a2,a5
    80005528:	02d00793          	li	a5,45
    8000552c:	fef60423          	sb	a5,-24(a2)
    80005530:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
    80005534:	02e05463          	blez	a4,8000555c <printint+0x82>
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
    80005550:	d99ff0ef          	jal	800052e8 <consputc>
  while (--i >= 0)
    80005554:	14fd                	addi	s1,s1,-1
    80005556:	ff249be3          	bne	s1,s2,8000554c <printint+0x72>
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
    8000556c:	b741                	j	800054ec <printint+0x12>

000000008000556e <printk>:
}

// Print to the console.
int
printk(char *fmt, ...)
{
    8000556e:	7131                	addi	sp,sp,-192
    80005570:	fc86                	sd	ra,120(sp)
    80005572:	f8a2                	sd	s0,112(sp)
    80005574:	f4a6                	sd	s1,104(sp)
    80005576:	0100                	addi	s0,sp,128
    80005578:	84aa                	mv	s1,a0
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
    8000558c:	00002797          	auipc	a5,0x2
    80005590:	3f47a783          	lw	a5,1012(a5) # 80007980 <panicking>
    80005594:	cf9d                	beqz	a5,800055d2 <printk+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80005596:	00840793          	addi	a5,s0,8
    8000559a:	f8f43423          	sd	a5,-120(s0)
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    8000559e:	0004c503          	lbu	a0,0(s1)
    800055a2:	22050363          	beqz	a0,800057c8 <printk+0x25a>
    800055a6:	f0ca                	sd	s2,96(sp)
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
    800055d2:	0001c517          	auipc	a0,0x1c
    800055d6:	89650513          	addi	a0,a0,-1898 # 80020e68 <pr>
    800055da:	53a000ef          	jal	80005b14 <acquire>
    800055de:	bf65                	j	80005596 <printk+0x28>
      consputc(cx);
    800055e0:	d09ff0ef          	jal	800052e8 <consputc>
  for (i = 0; (cx = fmt[i] & 0xff) != 0; i++) {
    800055e4:	001a079b          	addiw	a5,s4,1
    800055e8:	8a3e                	mv	s4,a5
    800055ea:	97a6                	add	a5,a5,s1
    800055ec:	0007c503          	lbu	a0,0(a5)
    800055f0:	1c050363          	beqz	a0,800057b6 <printk+0x248>
    if (cx != '%') {
    800055f4:	ff3516e3          	bne	a0,s3,800055e0 <printk+0x72>
    i++;
    800055f8:	001a091b          	addiw	s2,s4,1
    c0 = fmt[i + 0] & 0xff;
    800055fc:	012487b3          	add	a5,s1,s2
    80005600:	0007ca83          	lbu	s5,0(a5)
    if (c0)
    80005604:	200a8763          	beqz	s5,80005812 <printk+0x2a4>
      c1 = fmt[i + 1] & 0xff;
    80005608:	0017c703          	lbu	a4,1(a5)
    if (c1)
    8000560c:	1e070a63          	beqz	a4,80005800 <printk+0x292>
    if (c0 == 'd') {
    80005610:	037a8963          	beq	s5,s7,80005642 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    80005614:	f94a8793          	addi	a5,s5,-108
    80005618:	0017b793          	seqz	a5,a5
    8000561c:	f9c70693          	addi	a3,a4,-100
    80005620:	0016b693          	seqz	a3,a3
    80005624:	8efd                	and	a3,a3,a5
    80005626:	ca9d                	beqz	a3,8000565c <printk+0xee>
      printint(va_arg(ap, uint64), 10, 1);
    80005628:	f8843783          	ld	a5,-120(s0)
    8000562c:	00878713          	addi	a4,a5,8
    80005630:	f8e43423          	sd	a4,-120(s0)
    80005634:	4605                	li	a2,1
    80005636:	85da                	mv	a1,s6
    80005638:	6388                	ld	a0,0(a5)
    8000563a:	ea1ff0ef          	jal	800054da <printint>
      i += 1;
    8000563e:	2a09                	addiw	s4,s4,2
    80005640:	b755                	j	800055e4 <printk+0x76>
      printint(va_arg(ap, int), 10, 1);
    80005642:	f8843783          	ld	a5,-120(s0)
    80005646:	00878713          	addi	a4,a5,8
    8000564a:	f8e43423          	sd	a4,-120(s0)
    8000564e:	4605                	li	a2,1
    80005650:	85da                	mv	a1,s6
    80005652:	4388                	lw	a0,0(a5)
    80005654:	e87ff0ef          	jal	800054da <printint>
    i++;
    80005658:	8a4a                	mv	s4,s2
    8000565a:	b769                	j	800055e4 <printk+0x76>
      c2 = fmt[i + 2] & 0xff;
    8000565c:	012486b3          	add	a3,s1,s2
    80005660:	863a                	mv	a2,a4
    80005662:	0026c703          	lbu	a4,2(a3)
    80005666:	aa65                	j	8000581e <printk+0x2b0>
      printint(va_arg(ap, uint64), 10, 1);
    80005668:	f8843783          	ld	a5,-120(s0)
    8000566c:	00878713          	addi	a4,a5,8
    80005670:	f8e43423          	sd	a4,-120(s0)
    80005674:	4605                	li	a2,1
    80005676:	45a9                	li	a1,10
    80005678:	6388                	ld	a0,0(a5)
    8000567a:	e61ff0ef          	jal	800054da <printint>
      i += 2;
    8000567e:	2a0d                	addiw	s4,s4,3
    80005680:	b795                	j	800055e4 <printk+0x76>
      printint(va_arg(ap, uint32), 10, 0);
    80005682:	f8843783          	ld	a5,-120(s0)
    80005686:	00878713          	addi	a4,a5,8
    8000568a:	f8e43423          	sd	a4,-120(s0)
    8000568e:	4601                	li	a2,0
    80005690:	85da                	mv	a1,s6
    80005692:	0007e503          	lwu	a0,0(a5)
    80005696:	e45ff0ef          	jal	800054da <printint>
    8000569a:	bf7d                	j	80005658 <printk+0xea>
      printint(va_arg(ap, uint64), 10, 0);
    8000569c:	f8843783          	ld	a5,-120(s0)
    800056a0:	00878713          	addi	a4,a5,8
    800056a4:	f8e43423          	sd	a4,-120(s0)
    800056a8:	4601                	li	a2,0
    800056aa:	85da                	mv	a1,s6
    800056ac:	6388                	ld	a0,0(a5)
    800056ae:	e2dff0ef          	jal	800054da <printint>
      i += 1;
    800056b2:	2a09                	addiw	s4,s4,2
    800056b4:	bf05                	j	800055e4 <printk+0x76>
      printint(va_arg(ap, uint64), 10, 0);
    800056b6:	f8843783          	ld	a5,-120(s0)
    800056ba:	00878713          	addi	a4,a5,8
    800056be:	f8e43423          	sd	a4,-120(s0)
    800056c2:	4601                	li	a2,0
    800056c4:	45a9                	li	a1,10
    800056c6:	6388                	ld	a0,0(a5)
    800056c8:	e13ff0ef          	jal	800054da <printint>
      i += 2;
    800056cc:	2a0d                	addiw	s4,s4,3
    800056ce:	bf19                	j	800055e4 <printk+0x76>
      printint(va_arg(ap, uint32), 16, 0);
    800056d0:	f8843783          	ld	a5,-120(s0)
    800056d4:	00878713          	addi	a4,a5,8
    800056d8:	f8e43423          	sd	a4,-120(s0)
    800056dc:	4601                	li	a2,0
    800056de:	45c1                	li	a1,16
    800056e0:	0007e503          	lwu	a0,0(a5)
    800056e4:	df7ff0ef          	jal	800054da <printint>
    800056e8:	bf85                	j	80005658 <printk+0xea>
      printint(va_arg(ap, uint64), 16, 0);
    800056ea:	f8843783          	ld	a5,-120(s0)
    800056ee:	00878713          	addi	a4,a5,8
    800056f2:	f8e43423          	sd	a4,-120(s0)
    800056f6:	4601                	li	a2,0
    800056f8:	45c1                	li	a1,16
    800056fa:	6388                	ld	a0,0(a5)
    800056fc:	ddfff0ef          	jal	800054da <printint>
      i += 1;
    80005700:	2a09                	addiw	s4,s4,2
    80005702:	b5cd                	j	800055e4 <printk+0x76>
      printint(va_arg(ap, uint64), 16, 0);
    80005704:	f8843783          	ld	a5,-120(s0)
    80005708:	00878713          	addi	a4,a5,8
    8000570c:	f8e43423          	sd	a4,-120(s0)
    80005710:	45c1                	li	a1,16
    80005712:	6388                	ld	a0,0(a5)
    80005714:	dc7ff0ef          	jal	800054da <printint>
      i += 2;
    80005718:	2a0d                	addiw	s4,s4,3
    8000571a:	b5e9                	j	800055e4 <printk+0x76>
    8000571c:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    8000571e:	f8843783          	ld	a5,-120(s0)
    80005722:	00878713          	addi	a4,a5,8
    80005726:	f8e43423          	sd	a4,-120(s0)
    8000572a:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    8000572e:	03000513          	li	a0,48
    80005732:	bb7ff0ef          	jal	800052e8 <consputc>
  consputc('x');
    80005736:	07800513          	li	a0,120
    8000573a:	bafff0ef          	jal	800052e8 <consputc>
    8000573e:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80005740:	00002c97          	auipc	s9,0x2
    80005744:	138c8c93          	addi	s9,s9,312 # 80007878 <digits>
    80005748:	03cad793          	srli	a5,s5,0x3c
    8000574c:	97e6                	add	a5,a5,s9
    8000574e:	0007c503          	lbu	a0,0(a5)
    80005752:	b97ff0ef          	jal	800052e8 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    80005756:	0a92                	slli	s5,s5,0x4
    80005758:	3a7d                	addiw	s4,s4,-1
    8000575a:	fe0a17e3          	bnez	s4,80005748 <printk+0x1da>
    8000575e:	7ca2                	ld	s9,40(sp)
    80005760:	bde5                	j	80005658 <printk+0xea>
    } else if (c0 == 'c') {
      consputc(va_arg(ap, uint));
    80005762:	f8843783          	ld	a5,-120(s0)
    80005766:	00878713          	addi	a4,a5,8
    8000576a:	f8e43423          	sd	a4,-120(s0)
    8000576e:	4388                	lw	a0,0(a5)
    80005770:	b79ff0ef          	jal	800052e8 <consputc>
    80005774:	b5d5                	j	80005658 <printk+0xea>
    } else if (c0 == 's') {
      if ((s = va_arg(ap, char *)) == 0)
    80005776:	f8843783          	ld	a5,-120(s0)
    8000577a:	00878713          	addi	a4,a5,8
    8000577e:	f8e43423          	sd	a4,-120(s0)
    80005782:	0007ba03          	ld	s4,0(a5)
    80005786:	000a0d63          	beqz	s4,800057a0 <printk+0x232>
        s = "(null)";
      for (; *s; s++)
    8000578a:	000a4503          	lbu	a0,0(s4)
    8000578e:	ec0505e3          	beqz	a0,80005658 <printk+0xea>
        consputc(*s);
    80005792:	b57ff0ef          	jal	800052e8 <consputc>
      for (; *s; s++)
    80005796:	0a05                	addi	s4,s4,1
    80005798:	000a4503          	lbu	a0,0(s4)
    8000579c:	f97d                	bnez	a0,80005792 <printk+0x224>
    8000579e:	bd6d                	j	80005658 <printk+0xea>
        s = "(null)";
    800057a0:	00002a17          	auipc	s4,0x2
    800057a4:	f70a0a13          	addi	s4,s4,-144 # 80007710 <etext+0x710>
      for (; *s; s++)
    800057a8:	02800513          	li	a0,40
    800057ac:	b7dd                	j	80005792 <printk+0x224>
    } else if (c0 == '%') {
      consputc('%');
    800057ae:	8556                	mv	a0,s5
    800057b0:	b39ff0ef          	jal	800052e8 <consputc>
    800057b4:	b555                	j	80005658 <printk+0xea>
    800057b6:	7906                	ld	s2,96(sp)
    800057b8:	69e6                	ld	s3,88(sp)
    800057ba:	6a46                	ld	s4,80(sp)
    800057bc:	6aa6                	ld	s5,72(sp)
    800057be:	6b06                	ld	s6,64(sp)
    800057c0:	7be2                	ld	s7,56(sp)
    800057c2:	7c42                	ld	s8,48(sp)
    800057c4:	7d02                	ld	s10,32(sp)
    800057c6:	6de2                	ld	s11,24(sp)
      consputc(c0);
    }
  }
  va_end(ap);

  if (panicking == 0)
    800057c8:	00002797          	auipc	a5,0x2
    800057cc:	1b87a783          	lw	a5,440(a5) # 80007980 <panicking>
    800057d0:	c38d                	beqz	a5,800057f2 <printk+0x284>
    release(&pr.lock);

  return 0;
}
    800057d2:	4501                	li	a0,0
    800057d4:	70e6                	ld	ra,120(sp)
    800057d6:	7446                	ld	s0,112(sp)
    800057d8:	74a6                	ld	s1,104(sp)
    800057da:	6129                	addi	sp,sp,192
    800057dc:	8082                	ret
    800057de:	7906                	ld	s2,96(sp)
    800057e0:	69e6                	ld	s3,88(sp)
    800057e2:	6a46                	ld	s4,80(sp)
    800057e4:	6aa6                	ld	s5,72(sp)
    800057e6:	6b06                	ld	s6,64(sp)
    800057e8:	7be2                	ld	s7,56(sp)
    800057ea:	7c42                	ld	s8,48(sp)
    800057ec:	7d02                	ld	s10,32(sp)
    800057ee:	6de2                	ld	s11,24(sp)
    800057f0:	bfe1                	j	800057c8 <printk+0x25a>
    release(&pr.lock);
    800057f2:	0001b517          	auipc	a0,0x1b
    800057f6:	67650513          	addi	a0,a0,1654 # 80020e68 <pr>
    800057fa:	39e000ef          	jal	80005b98 <release>
  return 0;
    800057fe:	bfd1                	j	800057d2 <printk+0x264>
    if (c0 == 'd') {
    80005800:	e57a81e3          	beq	s5,s7,80005642 <printk+0xd4>
    } else if (c0 == 'l' && c1 == 'd') {
    80005804:	f94a8793          	addi	a5,s5,-108
    80005808:	0017b793          	seqz	a5,a5
    8000580c:	863a                	mv	a2,a4
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    8000580e:	4681                	li	a3,0
    80005810:	a01d                	j	80005836 <printk+0x2c8>
    } else if (c0 == 'l' && c1 == 'd') {
    80005812:	f94a8793          	addi	a5,s5,-108
    80005816:	0017b793          	seqz	a5,a5
    c1 = c2 = 0;
    8000581a:	8656                	mv	a2,s5
    8000581c:	8756                	mv	a4,s5
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    8000581e:	f9460693          	addi	a3,a2,-108
    80005822:	0016b693          	seqz	a3,a3
    80005826:	8efd                	and	a3,a3,a5
    80005828:	f9c70593          	addi	a1,a4,-100
    8000582c:	0015b593          	seqz	a1,a1
    80005830:	8df5                	and	a1,a1,a3
    80005832:	e2059be3          	bnez	a1,80005668 <printk+0xfa>
    } else if (c0 == 'u') {
    80005836:	e58a86e3          	beq	s5,s8,80005682 <printk+0x114>
    } else if (c0 == 'l' && c1 == 'u') {
    8000583a:	f8b60593          	addi	a1,a2,-117
    8000583e:	0015b593          	seqz	a1,a1
    80005842:	8dfd                	and	a1,a1,a5
    80005844:	e4059ce3          	bnez	a1,8000569c <printk+0x12e>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    80005848:	f8b70593          	addi	a1,a4,-117
    8000584c:	0015b593          	seqz	a1,a1
    80005850:	8df5                	and	a1,a1,a3
    80005852:	e60592e3          	bnez	a1,800056b6 <printk+0x148>
    } else if (c0 == 'x') {
    80005856:	e7aa8de3          	beq	s5,s10,800056d0 <printk+0x162>
    } else if (c0 == 'l' && c1 == 'x') {
    8000585a:	f8860613          	addi	a2,a2,-120
    8000585e:	00163613          	seqz	a2,a2
    80005862:	8e7d                	and	a2,a2,a5
    80005864:	e80613e3          	bnez	a2,800056ea <printk+0x17c>
    } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    80005868:	f8870713          	addi	a4,a4,-120
    8000586c:	00173713          	seqz	a4,a4
    80005870:	8f75                	and	a4,a4,a3
    80005872:	e80719e3          	bnez	a4,80005704 <printk+0x196>
    } else if (c0 == 'p') {
    80005876:	ebba83e3          	beq	s5,s11,8000571c <printk+0x1ae>
    } else if (c0 == 'c') {
    8000587a:	06300793          	li	a5,99
    8000587e:	eefa82e3          	beq	s5,a5,80005762 <printk+0x1f4>
    } else if (c0 == 's') {
    80005882:	07300793          	li	a5,115
    80005886:	eefa88e3          	beq	s5,a5,80005776 <printk+0x208>
    } else if (c0 == '%') {
    8000588a:	02500793          	li	a5,37
    8000588e:	f2fa80e3          	beq	s5,a5,800057ae <printk+0x240>
    } else if (c0 == 0) {
    80005892:	f40a86e3          	beqz	s5,800057de <printk+0x270>
      consputc('%');
    80005896:	02500513          	li	a0,37
    8000589a:	a4fff0ef          	jal	800052e8 <consputc>
      consputc(c0);
    8000589e:	8556                	mv	a0,s5
    800058a0:	a49ff0ef          	jal	800052e8 <consputc>
    800058a4:	bb55                	j	80005658 <printk+0xea>

00000000800058a6 <panic>:

void
panic(char *s)
{
    800058a6:	1101                	addi	sp,sp,-32
    800058a8:	ec06                	sd	ra,24(sp)
    800058aa:	e822                	sd	s0,16(sp)
    800058ac:	e426                	sd	s1,8(sp)
    800058ae:	e04a                	sd	s2,0(sp)
    800058b0:	1000                	addi	s0,sp,32
    800058b2:	892a                	mv	s2,a0
  panicking = 1;
    800058b4:	4485                	li	s1,1
    800058b6:	00002797          	auipc	a5,0x2
    800058ba:	0c97a523          	sw	s1,202(a5) # 80007980 <panicking>
  printk("panic: ");
    800058be:	00002517          	auipc	a0,0x2
    800058c2:	e5a50513          	addi	a0,a0,-422 # 80007718 <etext+0x718>
    800058c6:	ca9ff0ef          	jal	8000556e <printk>
  printk("%s\n", s);
    800058ca:	85ca                	mv	a1,s2
    800058cc:	00002517          	auipc	a0,0x2
    800058d0:	ab450513          	addi	a0,a0,-1356 # 80007380 <etext+0x380>
    800058d4:	c9bff0ef          	jal	8000556e <printk>
  panicked = 1; // freeze uart output from other CPUs
    800058d8:	00002797          	auipc	a5,0x2
    800058dc:	0a97a223          	sw	s1,164(a5) # 8000797c <panicked>
  for (;;)
    800058e0:	a001                	j	800058e0 <panic+0x3a>

00000000800058e2 <printkinit>:
    ;
}

void
printkinit(void)
{
    800058e2:	1141                	addi	sp,sp,-16
    800058e4:	e406                	sd	ra,8(sp)
    800058e6:	e022                	sd	s0,0(sp)
    800058e8:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    800058ea:	00002597          	auipc	a1,0x2
    800058ee:	e3658593          	addi	a1,a1,-458 # 80007720 <etext+0x720>
    800058f2:	0001b517          	auipc	a0,0x1b
    800058f6:	57650513          	addi	a0,a0,1398 # 80020e68 <pr>
    800058fa:	19a000ef          	jal	80005a94 <initlock>
}
    800058fe:	60a2                	ld	ra,8(sp)
    80005900:	6402                	ld	s0,0(sp)
    80005902:	0141                	addi	sp,sp,16
    80005904:	8082                	ret

0000000080005906 <uartinit>:
extern volatile int panicking; // from printk.c
extern volatile int panicked;  // from printk.c

void
uartinit(void)
{
    80005906:	1141                	addi	sp,sp,-16
    80005908:	e406                	sd	ra,8(sp)
    8000590a:	e022                	sd	s0,0(sp)
    8000590c:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000590e:	100007b7          	lui	a5,0x10000
    80005912:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80005916:	10000737          	lui	a4,0x10000
    8000591a:	f8000693          	li	a3,-128
    8000591e:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80005922:	468d                	li	a3,3
    80005924:	10000637          	lui	a2,0x10000
    80005928:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    8000592c:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    80005930:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80005934:	8732                	mv	a4,a2
    80005936:	461d                	li	a2,7
    80005938:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    8000593c:	00d780a3          	sb	a3,1(a5)

  initsleeplock(&tx_lock, "uart");
    80005940:	00002597          	auipc	a1,0x2
    80005944:	de858593          	addi	a1,a1,-536 # 80007728 <etext+0x728>
    80005948:	0001b517          	auipc	a0,0x1b
    8000594c:	53850513          	addi	a0,a0,1336 # 80020e80 <tx_lock>
    80005950:	b87fd0ef          	jal	800034d6 <initsleeplock>
}
    80005954:	60a2                	ld	ra,8(sp)
    80005956:	6402                	ld	s0,0(sp)
    80005958:	0141                	addi	sp,sp,16
    8000595a:	8082                	ret

000000008000595c <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    8000595c:	7139                	addi	sp,sp,-64
    8000595e:	fc06                	sd	ra,56(sp)
    80005960:	f822                	sd	s0,48(sp)
    80005962:	f04a                	sd	s2,32(sp)
    80005964:	e456                	sd	s5,8(sp)
    80005966:	0080                	addi	s0,sp,64
    80005968:	8aaa                	mv	s5,a0
    8000596a:	892e                	mv	s2,a1
  acquiresleep(&tx_lock);
    8000596c:	0001b517          	auipc	a0,0x1b
    80005970:	51450513          	addi	a0,a0,1300 # 80020e80 <tx_lock>
    80005974:	b99fd0ef          	jal	8000350c <acquiresleep>

  int i = 0;
  while (i < n) {
    80005978:	05205963          	blez	s2,800059ca <uartwrite+0x6e>
    8000597c:	f426                	sd	s1,40(sp)
    8000597e:	ec4e                	sd	s3,24(sp)
    80005980:	e852                	sd	s4,16(sp)
    80005982:	e05a                	sd	s6,0(sp)
  int i = 0;
    80005984:	4481                	li	s1,0
    sleep_prepare(&tx_chan);
    80005986:	00002a17          	auipc	s4,0x2
    8000598a:	ffea0a13          	addi	s4,s4,-2 # 80007984 <tx_chan>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    8000598e:	100009b7          	lui	s3,0x10000
    80005992:	0995                	addi	s3,s3,5 # 10000005 <_entry-0x6ffffffb>
      WriteReg(THR, buf[i]);
    80005994:	10000b37          	lui	s6,0x10000
    80005998:	a029                	j	800059a2 <uartwrite+0x46>
      i += 1;
    } else {
      sleep();
    8000599a:	a37fb0ef          	jal	800013d0 <sleep>
  while (i < n) {
    8000599e:	0324d263          	bge	s1,s2,800059c2 <uartwrite+0x66>
    sleep_prepare(&tx_chan);
    800059a2:	8552                	mv	a0,s4
    800059a4:	9f1fb0ef          	jal	80001394 <sleep_prepare>
    if (ReadReg(LSR) & LSR_TX_IDLE) {
    800059a8:	0009c783          	lbu	a5,0(s3)
    800059ac:	0207f793          	andi	a5,a5,32
    800059b0:	d7ed                	beqz	a5,8000599a <uartwrite+0x3e>
      WriteReg(THR, buf[i]);
    800059b2:	009a87b3          	add	a5,s5,s1
    800059b6:	0007c783          	lbu	a5,0(a5)
    800059ba:	00fb0023          	sb	a5,0(s6) # 10000000 <_entry-0x70000000>
      i += 1;
    800059be:	2485                	addiw	s1,s1,1
    800059c0:	bff9                	j	8000599e <uartwrite+0x42>
    800059c2:	74a2                	ld	s1,40(sp)
    800059c4:	69e2                	ld	s3,24(sp)
    800059c6:	6a42                	ld	s4,16(sp)
    800059c8:	6b02                	ld	s6,0(sp)
    }
  }

  releasesleep(&tx_lock);
    800059ca:	0001b517          	auipc	a0,0x1b
    800059ce:	4b650513          	addi	a0,a0,1206 # 80020e80 <tx_lock>
    800059d2:	b8ffd0ef          	jal	80003560 <releasesleep>
}
    800059d6:	70e2                	ld	ra,56(sp)
    800059d8:	7442                	ld	s0,48(sp)
    800059da:	7902                	ld	s2,32(sp)
    800059dc:	6aa2                	ld	s5,8(sp)
    800059de:	6121                	addi	sp,sp,64
    800059e0:	8082                	ret

00000000800059e2 <uartputc_sync>:
// interrupts, for use by kernel printk() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    800059e2:	1101                	addi	sp,sp,-32
    800059e4:	ec06                	sd	ra,24(sp)
    800059e6:	e822                	sd	s0,16(sp)
    800059e8:	e426                	sd	s1,8(sp)
    800059ea:	1000                	addi	s0,sp,32
    800059ec:	84aa                	mv	s1,a0
  if (panicking == 0)
    800059ee:	00002797          	auipc	a5,0x2
    800059f2:	f927a783          	lw	a5,-110(a5) # 80007980 <panicking>
    800059f6:	cb91                	beqz	a5,80005a0a <uartputc_sync+0x28>
    push_off();

  if (panicked) {
    800059f8:	00002797          	auipc	a5,0x2
    800059fc:	f847a783          	lw	a5,-124(a5) # 8000797c <panicked>
    for (;;)
      ;
  }

  // wait for UART to set Transmit Holding Empty in LSR.
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005a00:	10000737          	lui	a4,0x10000
    80005a04:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
  if (panicked) {
    80005a06:	c789                	beqz	a5,80005a10 <uartputc_sync+0x2e>
    for (;;)
    80005a08:	a001                	j	80005a08 <uartputc_sync+0x26>
    push_off();
    80005a0a:	0d0000ef          	jal	80005ada <push_off>
    80005a0e:	b7ed                	j	800059f8 <uartputc_sync+0x16>
  while ((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005a10:	00074783          	lbu	a5,0(a4)
    80005a14:	0207f793          	andi	a5,a5,32
    80005a18:	dfe5                	beqz	a5,80005a10 <uartputc_sync+0x2e>
    ;
  WriteReg(THR, c);
    80005a1a:	100007b7          	lui	a5,0x10000
    80005a1e:	00978023          	sb	s1,0(a5) # 10000000 <_entry-0x70000000>

  if (panicking == 0)
    80005a22:	00002797          	auipc	a5,0x2
    80005a26:	f5e7a783          	lw	a5,-162(a5) # 80007980 <panicking>
    80005a2a:	c791                	beqz	a5,80005a36 <uartputc_sync+0x54>
    pop_off();
}
    80005a2c:	60e2                	ld	ra,24(sp)
    80005a2e:	6442                	ld	s0,16(sp)
    80005a30:	64a2                	ld	s1,8(sp)
    80005a32:	6105                	addi	sp,sp,32
    80005a34:	8082                	ret
    pop_off();
    80005a36:	11a000ef          	jal	80005b50 <pop_off>
}
    80005a3a:	bfcd                	j	80005a2c <uartputc_sync+0x4a>

0000000080005a3c <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    80005a3c:	1101                	addi	sp,sp,-32
    80005a3e:	ec06                	sd	ra,24(sp)
    80005a40:	e822                	sd	s0,16(sp)
    80005a42:	e426                	sd	s1,8(sp)
    80005a44:	e04a                	sd	s2,0(sp)
    80005a46:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80005a48:	100007b7          	lui	a5,0x10000
    80005a4c:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  if (ReadReg(LSR) & LSR_TX_IDLE) {
    80005a50:	100007b7          	lui	a5,0x10000
    80005a54:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80005a58:	0207f793          	andi	a5,a5,32
    80005a5c:	ef99                	bnez	a5,80005a7a <uartintr+0x3e>
  if (ReadReg(LSR) & LSR_RX_READY) {
    80005a5e:	100004b7          	lui	s1,0x10000
    80005a62:	0495                	addi	s1,s1,5 # 10000005 <_entry-0x6ffffffb>
    return ReadReg(RHR);
    80005a64:	10000937          	lui	s2,0x10000
  if (ReadReg(LSR) & LSR_RX_READY) {
    80005a68:	0004c783          	lbu	a5,0(s1)
    80005a6c:	8b85                	andi	a5,a5,1
    80005a6e:	cf89                	beqz	a5,80005a88 <uartintr+0x4c>
  // read and process incoming characters, if any.
  while (1) {
    int c = uartgetc();
    if (c == -1)
      break;
    consoleintr(c);
    80005a70:	00094503          	lbu	a0,0(s2) # 10000000 <_entry-0x70000000>
    80005a74:	8a7ff0ef          	jal	8000531a <consoleintr>
  while (1) {
    80005a78:	bfc5                	j	80005a68 <uartintr+0x2c>
    wakeup(&tx_chan);
    80005a7a:	00002517          	auipc	a0,0x2
    80005a7e:	f0a50513          	addi	a0,a0,-246 # 80007984 <tx_chan>
    80005a82:	97ffb0ef          	jal	80001400 <wakeup>
    80005a86:	bfe1                	j	80005a5e <uartintr+0x22>
  }
}
    80005a88:	60e2                	ld	ra,24(sp)
    80005a8a:	6442                	ld	s0,16(sp)
    80005a8c:	64a2                	ld	s1,8(sp)
    80005a8e:	6902                	ld	s2,0(sp)
    80005a90:	6105                	addi	sp,sp,32
    80005a92:	8082                	ret

0000000080005a94 <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80005a94:	1141                	addi	sp,sp,-16
    80005a96:	e406                	sd	ra,8(sp)
    80005a98:	e022                	sd	s0,0(sp)
    80005a9a:	0800                	addi	s0,sp,16
  lk->name = name;
    80005a9c:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80005a9e:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80005aa2:	00053823          	sd	zero,16(a0)
}
    80005aa6:	60a2                	ld	ra,8(sp)
    80005aa8:	6402                	ld	s0,0(sp)
    80005aaa:	0141                	addi	sp,sp,16
    80005aac:	8082                	ret

0000000080005aae <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80005aae:	411c                	lw	a5,0(a0)
    80005ab0:	e399                	bnez	a5,80005ab6 <holding+0x8>
    80005ab2:	4501                	li	a0,0
  return r;
}
    80005ab4:	8082                	ret
{
    80005ab6:	1101                	addi	sp,sp,-32
    80005ab8:	ec06                	sd	ra,24(sp)
    80005aba:	e822                	sd	s0,16(sp)
    80005abc:	e426                	sd	s1,8(sp)
    80005abe:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80005ac0:	691c                	ld	a5,16(a0)
    80005ac2:	84be                	mv	s1,a5
    80005ac4:	aa8fb0ef          	jal	80000d6c <mycpu>
    80005ac8:	40a48533          	sub	a0,s1,a0
    80005acc:	00153513          	seqz	a0,a0
}
    80005ad0:	60e2                	ld	ra,24(sp)
    80005ad2:	6442                	ld	s0,16(sp)
    80005ad4:	64a2                	ld	s1,8(sp)
    80005ad6:	6105                	addi	sp,sp,32
    80005ad8:	8082                	ret

0000000080005ada <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80005ada:	1101                	addi	sp,sp,-32
    80005adc:	ec06                	sd	ra,24(sp)
    80005ade:	e822                	sd	s0,16(sp)
    80005ae0:	e426                	sd	s1,8(sp)
    80005ae2:	1000                	addi	s0,sp,32
  __asm__ __volatile__("csrrc %0, sstatus, %1" : "=r"(x) : "rK"(x) : "memory");
    80005ae4:	100177f3          	csrrci	a5,sstatus,2
    80005ae8:	84be                	mv	s1,a5
  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  uint64 flags = rc_sstatus(SSTATUS_SIE);
  int old = !!(flags & SSTATUS_SIE);

  if (mycpu()->noff == 0)
    80005aea:	a82fb0ef          	jal	80000d6c <mycpu>
    80005aee:	5d3c                	lw	a5,120(a0)
    80005af0:	cb99                	beqz	a5,80005b06 <push_off+0x2c>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80005af2:	a7afb0ef          	jal	80000d6c <mycpu>
    80005af6:	5d3c                	lw	a5,120(a0)
    80005af8:	2785                	addiw	a5,a5,1
    80005afa:	dd3c                	sw	a5,120(a0)
}
    80005afc:	60e2                	ld	ra,24(sp)
    80005afe:	6442                	ld	s0,16(sp)
    80005b00:	64a2                	ld	s1,8(sp)
    80005b02:	6105                	addi	sp,sp,32
    80005b04:	8082                	ret
    mycpu()->intena = old;
    80005b06:	a66fb0ef          	jal	80000d6c <mycpu>
  int old = !!(flags & SSTATUS_SIE);
    80005b0a:	0014d793          	srli	a5,s1,0x1
    80005b0e:	8b85                	andi	a5,a5,1
    mycpu()->intena = old;
    80005b10:	dd7c                	sw	a5,124(a0)
    80005b12:	b7c5                	j	80005af2 <push_off+0x18>

0000000080005b14 <acquire>:
{
    80005b14:	1101                	addi	sp,sp,-32
    80005b16:	ec06                	sd	ra,24(sp)
    80005b18:	e822                	sd	s0,16(sp)
    80005b1a:	e426                	sd	s1,8(sp)
    80005b1c:	1000                	addi	s0,sp,32
    80005b1e:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80005b20:	fbbff0ef          	jal	80005ada <push_off>
  if (holding(lk))
    80005b24:	8526                	mv	a0,s1
    80005b26:	f89ff0ef          	jal	80005aae <holding>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80005b2a:	4705                	li	a4,1
  if (holding(lk))
    80005b2c:	ed01                	bnez	a0,80005b44 <acquire+0x30>
  while (__atomic_exchange_n(&lk->locked, 1, __ATOMIC_ACQUIRE) != 0)
    80005b2e:	0ce4a7af          	amoswap.w.aq	a5,a4,(s1)
    80005b32:	fff5                	bnez	a5,80005b2e <acquire+0x1a>
  lk->cpu = mycpu();
    80005b34:	a38fb0ef          	jal	80000d6c <mycpu>
    80005b38:	e888                	sd	a0,16(s1)
}
    80005b3a:	60e2                	ld	ra,24(sp)
    80005b3c:	6442                	ld	s0,16(sp)
    80005b3e:	64a2                	ld	s1,8(sp)
    80005b40:	6105                	addi	sp,sp,32
    80005b42:	8082                	ret
    panic("acquire");
    80005b44:	00002517          	auipc	a0,0x2
    80005b48:	bec50513          	addi	a0,a0,-1044 # 80007730 <etext+0x730>
    80005b4c:	d5bff0ef          	jal	800058a6 <panic>

0000000080005b50 <pop_off>:

void
pop_off(void)
{
    80005b50:	1141                	addi	sp,sp,-16
    80005b52:	e406                	sd	ra,8(sp)
    80005b54:	e022                	sd	s0,0(sp)
    80005b56:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80005b58:	a14fb0ef          	jal	80000d6c <mycpu>
  asm volatile("csrr %0, sstatus" : "=r"(x));
    80005b5c:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80005b60:	8b89                	andi	a5,a5,2
  if (intr_get())
    80005b62:	ef99                	bnez	a5,80005b80 <pop_off+0x30>
    panic("pop_off - interruptible");
  if (c->noff < 1)
    80005b64:	5d3c                	lw	a5,120(a0)
    80005b66:	02f05363          	blez	a5,80005b8c <pop_off+0x3c>
    panic("pop_off");
  c->noff -= 1;
    80005b6a:	37fd                	addiw	a5,a5,-1
    80005b6c:	dd3c                	sw	a5,120(a0)
  if (c->noff == 0 && c->intena)
    80005b6e:	e789                	bnez	a5,80005b78 <pop_off+0x28>
    80005b70:	5d7c                	lw	a5,124(a0)
    80005b72:	c399                	beqz	a5,80005b78 <pop_off+0x28>
  __asm__ __volatile__("csrs sstatus, %0" ::"rK"(x) : "memory");
    80005b74:	10016073          	csrsi	sstatus,2
    intr_on();
}
    80005b78:	60a2                	ld	ra,8(sp)
    80005b7a:	6402                	ld	s0,0(sp)
    80005b7c:	0141                	addi	sp,sp,16
    80005b7e:	8082                	ret
    panic("pop_off - interruptible");
    80005b80:	00002517          	auipc	a0,0x2
    80005b84:	bb850513          	addi	a0,a0,-1096 # 80007738 <etext+0x738>
    80005b88:	d1fff0ef          	jal	800058a6 <panic>
    panic("pop_off");
    80005b8c:	00002517          	auipc	a0,0x2
    80005b90:	bc450513          	addi	a0,a0,-1084 # 80007750 <etext+0x750>
    80005b94:	d13ff0ef          	jal	800058a6 <panic>

0000000080005b98 <release>:
{
    80005b98:	1101                	addi	sp,sp,-32
    80005b9a:	ec06                	sd	ra,24(sp)
    80005b9c:	e822                	sd	s0,16(sp)
    80005b9e:	e426                	sd	s1,8(sp)
    80005ba0:	1000                	addi	s0,sp,32
    80005ba2:	84aa                	mv	s1,a0
  if (!holding(lk))
    80005ba4:	f0bff0ef          	jal	80005aae <holding>
    80005ba8:	cd11                	beqz	a0,80005bc4 <release+0x2c>
  lk->cpu = 0;
    80005baa:	0004b823          	sd	zero,16(s1)
  __atomic_store_n(&lk->locked, 0, __ATOMIC_RELEASE);
    80005bae:	0310000f          	fence	rw,w
    80005bb2:	0004a023          	sw	zero,0(s1)
  pop_off();
    80005bb6:	f9bff0ef          	jal	80005b50 <pop_off>
}
    80005bba:	60e2                	ld	ra,24(sp)
    80005bbc:	6442                	ld	s0,16(sp)
    80005bbe:	64a2                	ld	s1,8(sp)
    80005bc0:	6105                	addi	sp,sp,32
    80005bc2:	8082                	ret
    panic("release");
    80005bc4:	00002517          	auipc	a0,0x2
    80005bc8:	b9450513          	addi	a0,a0,-1132 # 80007758 <etext+0x758>
    80005bcc:	cdbff0ef          	jal	800058a6 <panic>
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
