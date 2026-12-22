#include "kernel/types.h"
#include "user/user.h"
#include "kernel/param.h" // to use MAXARG

int main(int argc, char *argv[])
{
    char *newargv[MAXARG];
    char buf[2000];
    char whitespace[] = " \t\r\n\v";

    int i = 0;
    int num_bytes = 0;
    int num_args = 0;
    int total = 0;

    if (argc < 2) { // no arguments for xargs command
        fprintf(2, "Usage: no arguments for xargs command \n");
        exit(1);
    }
    if (argc - 1 + 1 + 1 > MAXARG) { // -1 for xargs command, +1 for null terminator, +1 for at least one argument from stdin
        fprintf(2, "Usage: too many arguments for xargs command \n");
        exit(1);
    }

    //read(0, ...) read from standard input
    //buf + total - where to put next chunk of bytes
    //sizeof(buf) - total - 1: max num of bytes to read/saves one byte for null terminator
    //loop ends when read returns 0 (EOF) or negative number
    while ((num_bytes = read(0, buf + total, sizeof(buf) - total - 1)) > 0) {
        total += num_bytes;
    }
    buf[total] = 0; //null terminates string

    //build new array with command line arguments
    for (i = 1; i < argc; i++) {
        newargv[num_args] = argv[i];
        num_args++;
    }

    i = 0; //reset i to 0 to begin parsing through buf
    //buf - strings' whitespace is overwritten with null terminator
    //newargv - contains pointers to start of strings, new pointer added per string
    while (i < total) {
        while (i < total && strchr(whitespace, buf[i])) {
            buf[i] = 0;
            i++;
        }

        if (i >= total) {
            break;
        }

        if (num_args >= MAXARG - 1) {
            fprintf(2, "Usage: too many arguments for xargs command \n");
            exit(1);
        }
        newargv[num_args] = &buf[i];
        num_args++;

        while (i < total && !strchr(whitespace, buf[i])) {
            i++;
        }
    }
    newargv[num_args] = 0; //null terminates array after all arguments are added

    exec(newargv[0], newargv);

    // if exec fails statement is printed out
    fprintf(2, "xargs: exec %s failed\n", newargv[0]);
    exit(1);

}