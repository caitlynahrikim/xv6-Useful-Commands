//import headerfiles
#include "kernel/types.h" //basic xv6 types
#include "kernel/stat.h" //struct stat and file types 
#include "user/user.h" //system calls and library functions


//argc - number of arguments (including program name)
//argv - array of argument strings

int
main(int argc, char *argv[])
{
  if (argc < 2) { //if argc = 1, only program name passed no additional arguments exist
     printf("Error: user forgot to pass an argument.\n");
     return 1; //tells operating system, program failed/ran into an error
  }
  int num = atoi(argv[1]); //convert first argument from string to integer
  pause(num); //system call: put process to sleep for a num of ticks
  exit(0); //process terminates successfully/no errors
}
