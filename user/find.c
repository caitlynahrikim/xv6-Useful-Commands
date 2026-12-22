//importing headerfiles
#include "kernel/types.h" //basic xv6 types
#include "kernel/stat.h" //struct stat
#include "kernel/fs.h" //for T_DIR, T_FILE, T_DEVICE, struct dirent, DIRSIZ
#include "kernel/fcntl.h" //for O_RDONLY
#include "user/user.h" //system calls and library functions

char *fmtname(char *path); //prototype - extracts last component of path
void find(char *path, char *name); //prototype - recursive search function for a path for a given filename

//check if command-line arguments are valid
int main(int argc, char *argv[])
{
  if (argc < 2) { //if argc = 1, only program name passed no additional arguments exist
     fprintf(2, "Usage: find path [name]\n"); //standard error output stream, message goes to stderr
     exit(1); //exit with failure status
  }
  if (argc == 2) { //only path passed
     find(argv[1], 0); //no name given, print all files
  }
  if (argc == 3) { //path and filename passed
     find(argv[1], argv[2]); //begin search at argv[1], match file name argv[2]
  }
  exit(0);
}

//returns last component of a path
//main structure from ls.c file
char *
fmtname(char *path)
{
  static char buf[DIRSIZ + 1];
  char *p; //pointer used to move backwards through path

   // Find first character after last slash.
  for (p = path + strlen(path); p >= path && *p != '/'; p--)
    ;
  p++;

   // Return blank-padded name.
  if (strlen(p) >= DIRSIZ){
    return p;
  }
  memmove(buf, p, strlen(p));
  memset(buf + strlen(p), ' ', DIRSIZ - strlen(p));
  buf[sizeof(buf) - 1] = '\0';
  return buf;
}

void
find(char *path, char *name)
{
  char buf[512], *p; 
    //buf - has the full path built for each directory entry
    //p - pointer into buf marking where entry's name gets written
  int fd; //file descriptor for currently open path (file or directory)
  struct dirent de; //a directory entry read from a directory (inode num + name)
  struct stat st; //file status info (type, inode num, size) for currently open path

  if ((fd = open(path, O_RDONLY)) < 0) { //catches if directory from main doesn't exist or if subdirectory can't be opened
    fprintf(2, "find: %s: No such file or directory\n", path);
    return; //give up on this path, continue with program
  }

  if (fstat(fd, &st) < 0) { //directory is opened, but can't get its metadata
    fprintf(2, "find: cannot stat %s\n", path);
    close(fd); //close file descriptor
    return;
  }

//stat - identifies file by its string pathname
//fstat - identifies file by its opened file descriptor

  switch (st.type) { //different actions based on if path is a file or directory
  case T_DEVICE: //devices treated as files
  case T_FILE:
    if (name == 0 || strcmp(fmtname(path), name) == 0) //no name entered, or file matches name
	printf("%s\n", path); //print full path
    break;

  case T_DIR:
    if (strlen(path) + 1 + DIRSIZ + 1 > sizeof buf) {
      printf("find: path too long\n");
      break;
    }

    strcpy(buf, path); //copy directory path into buf
    p = buf + strlen(buf); //p points past the end of path
    *p++ = '/'; //append '/' to end of path and p points right after the '/'
    
    while (read(fd, &de, sizeof(de)) == sizeof(de)) { //read each directory entry in the directory 
      if (de.inum == 0) //means entry slot is empty
        continue;
      if (strcmp(de.name, ".") == 0 || strcmp(de.name, "..") == 0) //skip '.' and '..' --> infinite loop
        continue;
      
      memmove(p, de.name, DIRSIZ); //copies raw bytes from de.name (ignores if de.name is null-terminated) into buf - copies entry name into buf
      p[DIRSIZ] = 0; //null-terminates string after DIRSIZ bytes

      if (stat(buf, &st) < 0) { //looks up file's metadata and stores in st, if fails - print error and read next iter
        printf("find: cannot stat %s\n", buf);
        continue;
      }
      
      if (st.type == T_DIR) { //entry is a subdirectory - recurse into it
        find(buf, name); //buf has full path of subdirect
      } else { //entry is a file
        if (name == 0 || strcmp(de.name, name) == 0) { //no target name, or entry's name equals target name
          printf("%s\n", buf);
        }
      }
    }
    break;  //exit out of T_DIR case, leave switch
 }
 close(fd); //close file descriptor
}
