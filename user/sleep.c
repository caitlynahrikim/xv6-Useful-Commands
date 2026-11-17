#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"

int
main(int argc, char *argv[])
{
    // check that the user gave an argument
	if (argc < 2){
		fprintf(2, "usage: sleep ticks\n");
		exit(1);
	}	
    // convert argv[1] to an integer
	int  ticks = atoi(argv[1]);
    // pause for that many ticks
	pause(ticks);
    // exit
	exit(0);
}
