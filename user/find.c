#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fs.h"
#include "kernel/fcntl.h"

void 
find(char*path, char*target){



}
int
main(int argc, char *argv[])
{
    if(argc < 2){
        // print usage message
    }
    else if(argc == 2){
        // find all files, regardless of name, mydir 
    }
    else if(argc == 3){
        // find files matching argv[2], recursively search for b
    }

    exit(0);
}
