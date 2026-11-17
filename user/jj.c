// Shell.

#include "kernel/types.h"
#include "user/user.h"
#include "kernel/fcntl.h"

// Parsed command representation
#define EXEC  1
#define REDIR 2
#define PIPE  3
#define LIST  4
#define BACK  5

#define MAXARGS 10

struct cmd {
  int type;
};

struct execcmd {
  int type;
  char *argv[MAXARGS];
  char *eargv[MAXARGS];
};

struct redircmd {
  int type;
  struct cmd *cmd;
  char *file;
  char *efile;
  int mode;
  int fd;
};

struct pipecmd {
  int type;
  struct cmd *left;
  struct cmd *right;
};

struct listcmd {
  int type;
  struct cmd *left;
  struct cmd *right;
};

// Maximum number of aliases the shell can store.
#define MAXALIASES 10

// Store alias names and their corresponding commands.
char alias_names[MAXALIASES][50];
char alias_commands[MAXALIASES][100];

int alias_count = 0;

void
add_alias(char *name, char *command)
{
  int i;

  // Check whether this alias already exists.
  for (i = 0; i < alias_count; i++) {
    if (strcmp(alias_names[i], name) == 0) {
      strcpy(alias_commands[i], command);
      return;
    }
  }

  // Check whether the alias list is full.
  if (alias_count >= MAXALIASES) {
    printf("alias: maximum number of aliases reached\n");
    return;
  }

  // Save the new alias.
  strcpy(alias_names[alias_count], name);
  strcpy(alias_commands[alias_count], command);
  alias_count++;
}


void
print_aliases(void)
{
  int i;

  // Display all saved aliases.
  for (i = 0; i < alias_count; i++) {
    printf("%s = %s\n", alias_names[i], alias_commands[i]);
  }
}

struct backcmd {
  int type;
  struct cmd *cmd;
};

int fork1(void); // Fork but panics on failure.
void panic(char *);
struct cmd *parsecmd(char *);
void runcmd(struct cmd *) __attribute__((noreturn));

// Execute cmd.  Never returns.
void
runcmd(struct cmd *cmd)
{
  int p[2];
  struct backcmd *bcmd;
  struct execcmd *ecmd;
  struct listcmd *lcmd;
  struct pipecmd *pcmd;
  struct redircmd *rcmd;

  if (cmd == 0)
    exit(1);

  switch (cmd->type) {
  default:
    panic("runcmd");

  case EXEC:
    ecmd = (struct execcmd *)cmd;
    if (ecmd->argv[0] == 0)
      exit(1);
    exec(ecmd->argv[0], ecmd->argv);
    fprintf(2, "exec %s failed\n", ecmd->argv[0]);
    break;

  case REDIR:
    rcmd = (struct redircmd *)cmd;
    close(rcmd->fd);
    if (open(rcmd->file, rcmd->mode) < 0) {
      fprintf(2, "open %s failed\n", rcmd->file);
      exit(1);
    }
    runcmd(rcmd->cmd);
    break;

  case LIST:
    lcmd = (struct listcmd *)cmd;
    if (fork1() == 0)
      runcmd(lcmd->left);
    wait(0);
    runcmd(lcmd->right);
    break;

  case PIPE:
    pcmd = (struct pipecmd *)cmd;
    if (pipe(p) < 0)
      panic("pipe");
    if (fork1() == 0) {
      close(1);
      dup(p[1]);
      close(p[0]);
      close(p[1]);
      runcmd(pcmd->left);
    }
    if (fork1() == 0) {
      close(0);
      dup(p[0]);
      close(p[0]);
      close(p[1]);
      runcmd(pcmd->right);
    }
    close(p[0]);
    close(p[1]);
    wait(0);
    wait(0);
    break;

  case BACK:
    bcmd = (struct backcmd *)cmd;
    if (fork1() == 0)
      runcmd(bcmd->cmd);
    break;
  }
  exit(0);
}

int
getcmd(char *buf, int nbuf)
{
  write(2, "$ ", 2);
  memset(buf, 0, nbuf);
  gets(buf, nbuf);
  if (buf[0] == 0) // EOF
    return -1;
  return 0;
}
#define HISTORY_SIZE 10

char history[HISTORY_SIZE][100];
int history_count = 0;

// Save a command in the history.
void
add_history(char *cmd)
{
  int i = 0;

  // If history is full, remove the oldest command.
  if (history_count == HISTORY_SIZE) {
    for (i = 1; i < HISTORY_SIZE; i++) {
      int j = 0;
      while ((history[i - 1][j] = history[i][j]) != 0)
        j++;
    }
    history_count--;
  }

  i = 0;
  while (i < 99 && cmd[i] != 0 && cmd[i] != '\n') {
    history[history_count][i] = cmd[i];
    i++;
  }

  history[history_count][i] = 0;
  history_count++;
}

// Display previously entered commands.
void
print_history(void)
{
  int i;

  for (i = 0; i < history_count; i++) {
    printf("%d %s\n", i + 1, history[i]);
  }
}

char *
get_history(int number)
{
  if (number < 1 || number > history_count)
    return 0;

  return history[number - 1];
}


int
main(void)
{
  static char buf[100];
  int fd;

  // Ensure that three file descriptors are open.
  while ((fd = open("console", O_RDWR)) >= 0) {
    if (fd >= 3) {
      close(fd);
      break;
    }
  }

  while (getcmd(buf, sizeof(buf)) >= 0) {
    char *cmd = buf;
    char recall[100];
    char expanded[100];
    char *oldcmd;
    int number = 0;
    int i = 1;

    // Skip leading spaces and tabs.
    while (*cmd == ' ' || *cmd == '\t')
      cmd++;

    // Ignore blank commands.
    if (*cmd == '\n')
      continue;

    // Recall a command using !number.
    if (cmd[0] == '!') {
      while (cmd[i] >= '0' && cmd[i] <= '9') {
        number = number * 10 + (cmd[i] - '0');
        i++;
      }

      // Reject invalid input.
      if (i == 1 || (cmd[i] != '\n' && cmd[i] != 0)) {
        printf("history: invalid command number\n");
        continue;
      }

      oldcmd = get_history(number);

      if (oldcmd == 0) {
        printf("history: no such command\n");
        continue;
      }

      // Copy the recalled command.
      strcpy(recall, oldcmd);
      cmd = recall;

      printf("%s\n", cmd);
    }

    // Display command history.
    if (strcmp(cmd, "history\n") == 0) {
      print_history();
      continue;
    }
        // Handle the alias built-in command.
    if (cmd[0] == 'a' &&
    cmd[1] == 'l' &&
    cmd[2] == 'i' &&
    cmd[3] == 'a' &&
    cmd[4] == 's' &&
    (cmd[5] == ' ' || cmd[5] == '\n' || cmd[5] == 0)){

      char name[50];
      char command[100];
      int j = 0;
      int k = 0;
      int pos = 5;

      // Skip spaces after alias.
      while (cmd[pos] == ' ')
        pos++;

      // If no alias name was provided, display all aliases.
      if (cmd[pos] == '\n' || cmd[pos] == 0) {
        print_aliases();
        continue;
      }

      // Read the alias name.
      while (cmd[pos] != ' ' && cmd[pos] != '\n' &&
             cmd[pos] != 0 && j < 49) {
        name[j++] = cmd[pos++];
      }
      name[j] = 0;

      // Skip spaces before the command.
      while (cmd[pos] == ' ')
        pos++;

      // Read the command.
      while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 99) {
        command[k++] = cmd[pos++];
      }
      command[k] = 0;

      if (name[0] == 0 || command[0] == 0) {
        printf("usage: alias name command\n");
        continue;
      }

      add_alias(name, command);
      continue;
    }
    //save the command 
    add_history(cmd);
    // Expand an alias if the first word matches a saved alias.
    {
      char first[50];
      int pos = 0;
      int j = 0;
      int k = 0;
      int found = -1;

      // Extract the first word of the command.
      while (cmd[pos] != ' ' && cmd[pos] != '\t' &&
             cmd[pos] != '\n' && cmd[pos] != 0 && j < 49) {
        first[j++] = cmd[pos++];
      }
      first[j] = 0;

      // Look for a matching alias.
      for (i = 0; i < alias_count; i++) {
        if (strcmp(first, alias_names[i]) == 0) {
          found = i;
          break;
        }
      }

      // Replace the alias with its actual command.
      if (found >= 0) {
        j = 0;

        // Copy the saved command into the expanded buffer.
        while (alias_commands[found][j] != 0 && k < 98) {
          expanded[k++] = alias_commands[found][j++];
        }

        // Skip spaces between the alias and its arguments.
        while (cmd[pos] == ' ' || cmd[pos] == '\t')
          pos++;

        // Preserve any additional arguments.
        if (cmd[pos] != '\n' && cmd[pos] != 0 && k < 98)
          expanded[k++] = ' ';

        while (cmd[pos] != '\n' && cmd[pos] != 0 && k < 98) {
          expanded[k++] = cmd[pos++];
        }

        expanded[k++] = '\n';
        expanded[k] = 0;

        cmd = expanded;
      }
    }
   

    // Handle cd directly in the shell.
    if (cmd[0] == 'c' && cmd[1] == 'd' && cmd[2] == ' ') {
      cmd[strlen(cmd) - 1] = 0;
      if (chdir(cmd + 3) < 0)
        fprintf(2, "cannot cd %s\n", cmd + 3);
    } else {
      // Execute other commands in a child process.
      if (fork1() == 0)
        runcmd(parsecmd(cmd));
      wait(0);
    }
  }

  exit(0);
}








void
panic(char *s)
{
  fprintf(2, "%s\n", s);
  exit(1);
}

int
fork1(void)
{
  int pid;

  pid = fork();
  if (pid == -1)
    panic("fork");
  return pid;
}

//PAGEBREAK!
// Constructors

struct cmd *
execcmd(void)
{
  struct execcmd *cmd;

  cmd = malloc(sizeof(*cmd));
  memset(cmd, 0, sizeof(*cmd));
  cmd->type = EXEC;
  return (struct cmd *)cmd;
}

struct cmd *
redircmd(struct cmd *subcmd, char *file, char *efile, int mode, int fd)
{
  struct redircmd *cmd;

  cmd = malloc(sizeof(*cmd));
  memset(cmd, 0, sizeof(*cmd));
  cmd->type = REDIR;
  cmd->cmd = subcmd;
  cmd->file = file;
  cmd->efile = efile;
  cmd->mode = mode;
  cmd->fd = fd;
  return (struct cmd *)cmd;
}

struct cmd *
pipecmd(struct cmd *left, struct cmd *right)
{
  struct pipecmd *cmd;

  cmd = malloc(sizeof(*cmd));
  memset(cmd, 0, sizeof(*cmd));
  cmd->type = PIPE;
  cmd->left = left;
  cmd->right = right;
  return (struct cmd *)cmd;
}

struct cmd *
listcmd(struct cmd *left, struct cmd *right)
{
  struct listcmd *cmd;

  cmd = malloc(sizeof(*cmd));
  memset(cmd, 0, sizeof(*cmd));
  cmd->type = LIST;
  cmd->left = left;
  cmd->right = right;
  return (struct cmd *)cmd;
}


struct cmd *
backcmd(struct cmd *subcmd)
{
  struct backcmd *cmd;

  cmd = malloc(sizeof(*cmd));
  memset(cmd, 0, sizeof(*cmd));
  cmd->type = BACK;
  cmd->cmd = subcmd;
  return (struct cmd *)cmd;
}
//PAGEBREAK!
// Parsing

char whitespace[] = " \t\r\n\v";
char symbols[] = "<|>&;()";

int
gettoken(char **ps, char *es, char **q, char **eq)
{
  char *s;
  int ret;

  s = *ps;
  while (s < es && strchr(whitespace, *s))
    s++;
  if (q)
    *q = s;
  ret = *s;
  switch (*s) {
  case 0:
    break;
  case '|':
  case '(':
  case ')':
  case ';':
  case '&':
  case '<':
    s++;
    break;
  case '>':
    s++;
    if (*s == '>') {
      ret = '+';
      s++;
    }
    break;
  default:
    ret = 'a';
    while (s < es && !strchr(whitespace, *s) && !strchr(symbols, *s))
      s++;
    break;
  }
  if (eq)
    *eq = s;

  while (s < es && strchr(whitespace, *s))
    s++;
  *ps = s;
  return ret;
}

int
peek(char **ps, char *es, char *toks)
{
  char *s;

  s = *ps;
  while (s < es && strchr(whitespace, *s))
    s++;
  *ps = s;
  return *s && strchr(toks, *s);
}

struct cmd *parseline(char **, char *);
struct cmd *parsepipe(char **, char *);
struct cmd *parseexec(char **, char *);
struct cmd *nulterminate(struct cmd *);

struct cmd *
parsecmd(char *s)
{
  char *es;
  struct cmd *cmd;

  es = s + strlen(s);
  cmd = parseline(&s, es);
  peek(&s, es, "");
  if (s != es) {
    fprintf(2, "leftovers: %s\n", s);
    panic("syntax");
  }
  nulterminate(cmd);
  return cmd;
}

struct cmd *
parseline(char **ps, char *es)
{
  struct cmd *cmd;

  cmd = parsepipe(ps, es);
  while (peek(ps, es, "&")) {
    gettoken(ps, es, 0, 0);
    cmd = backcmd(cmd);
  }
  if (peek(ps, es, ";")) {
    gettoken(ps, es, 0, 0);
    cmd = listcmd(cmd, parseline(ps, es));
  }
  return cmd;
}

struct cmd *
parsepipe(char **ps, char *es)
{
  struct cmd *cmd;

  cmd = parseexec(ps, es);
  if (peek(ps, es, "|")) {
    gettoken(ps, es, 0, 0);
    cmd = pipecmd(cmd, parsepipe(ps, es));
  }
  return cmd;
}

struct cmd *
parseredirs(struct cmd *cmd, char **ps, char *es)
{
  int tok;
  char *q, *eq;

  while (peek(ps, es, "<>")) {
    tok = gettoken(ps, es, 0, 0);
    if (gettoken(ps, es, &q, &eq) != 'a')
      panic("missing file for redirection");
    switch (tok) {
    case '<':
      cmd = redircmd(cmd, q, eq, O_RDONLY, 0);
      break;
    case '>':
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE | O_TRUNC, 1);
      break;
    case '+': // >>
      cmd = redircmd(cmd, q, eq, O_WRONLY | O_CREATE, 1);
      break;
    }
  }
  return cmd;
}

struct cmd *
parseblock(char **ps, char *es)
{
  struct cmd *cmd;

  if (!peek(ps, es, "("))
    panic("parseblock");
  gettoken(ps, es, 0, 0);
  cmd = parseline(ps, es);
  if (!peek(ps, es, ")"))
    panic("syntax - missing )");
  gettoken(ps, es, 0, 0);
  cmd = parseredirs(cmd, ps, es);
  return cmd;
}

struct cmd *
parseexec(char **ps, char *es)
{
  char *q, *eq;
  int tok, argc;
  struct execcmd *cmd;
  struct cmd *ret;

  if (peek(ps, es, "("))
    return parseblock(ps, es);

  ret = execcmd();
  cmd = (struct execcmd *)ret;

  argc = 0;
  ret = parseredirs(ret, ps, es);
  while (!peek(ps, es, "|)&;")) {
    if ((tok = gettoken(ps, es, &q, &eq)) == 0)
      break;
    if (tok != 'a')
      panic("syntax");
    cmd->argv[argc] = q;
    cmd->eargv[argc] = eq;
    argc++;
    if (argc >= MAXARGS)
      panic("too many args");
    ret = parseredirs(ret, ps, es);
  }
  cmd->argv[argc] = 0;
  cmd->eargv[argc] = 0;
  return ret;
}

// NUL-terminate all the counted strings.
struct cmd *
nulterminate(struct cmd *cmd)
{
  int i;
  struct backcmd *bcmd;
  struct execcmd *ecmd;
  struct listcmd *lcmd;
  struct pipecmd *pcmd;
  struct redircmd *rcmd;

  if (cmd == 0)
    return 0;

  switch (cmd->type) {
  case EXEC:
    ecmd = (struct execcmd *)cmd;
    for (i = 0; ecmd->argv[i]; i++)
      *ecmd->eargv[i] = 0;
    break;

  case REDIR:
    rcmd = (struct redircmd *)cmd;
    nulterminate(rcmd->cmd);
    *rcmd->efile = 0;
    break;

  case PIPE:
    pcmd = (struct pipecmd *)cmd;
    nulterminate(pcmd->left);
    nulterminate(pcmd->right);
    break;

  case LIST:
    lcmd = (struct listcmd *)cmd;
    nulterminate(lcmd->left);
    nulterminate(lcmd->right);
    break;

  case BACK:
    bcmd = (struct backcmd *)cmd;
    nulterminate(bcmd->cmd);
    break;
  }
  return cmd;
}
