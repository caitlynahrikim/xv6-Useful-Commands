#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/fcntl.h"
#include "kernel/fs.h"
#include "user/user.h"
#define MAXFILES 1000

//create a struct to store file information
struct fileinfo {
    char name[512]; //file name
    int size; //file size
};

struct fileinfo files[MAXFILES]; //array to store file information
int fileCount = 0; //counter for number of files

struct fileinfo directories[MAXFILES]; //array to store directory information
int dirCount = 0; //counter for number of directories

// Retrieves the size of a file
int getFileSize(char *path)
{
    struct stat st;

    //get file info using stat()
    if (stat(path, &st) < 0) {
        printf("Error: Cannot get file information for %s\n", path);
        return -1;
    }

    //check if stat() was successful
    if (st.type != T_FILE) {
        printf("Error: %s is not a regular file\n", path);
        return -1;
    } 

    //return file size
    return st.size;
}

// Recursively calculates the total size of a directory
int calculateSize(char *path)
{
    int fd;
    int total = 0;
    struct dirent de;
    struct stat st;
    char buf[512];

    // Check that the path is a directory
    if (stat(path, &st) < 0 || st.type != T_DIR) {
        printf("Error: %s is not a directory\n", path);
        return -1;
    }

    // Open the directory
    fd = open(path, O_RDONLY); 

    // Check if open() was successful
    if (fd < 0) {
        printf("Error: Cannot open directory %s\n", path);
        return -1;
    }

    // Check if path fits in buffer
    if (strlen(path) + 1 + DIRSIZ + 1 > sizeof(buf)) {
        printf("Error: Path too long: %s\n", path);
        close(fd);
        return -1;
    }

    // Copy directory path into buf
    strcpy(buf, path);
    char *p = buf + strlen(buf);
    *p++ = '/'; 


    // Read directory entries
    while (read(fd, &de, sizeof(de)) == sizeof(de)) {

        // Skip invalid entries
        if (de.inum == 0) {
            continue;
        }

        // Skip "." and ".."
        if (strcmp(de.name, ".") == 0 || strcmp(de.name, "..") == 0) {
            continue;
        }

        // Append entry name to path
        *p = '\0'; // Null-terminate the string
        memmove(p, de.name, DIRSIZ); // Append the entry name
        p[DIRSIZ] = '\0';

        // Get information about the entry 
        if (stat(buf, &st) < 0) {
            printf("Error: Cannot get information for %s\n", buf);
            continue;
        }

        if (st.type == T_FILE) {
            //get file size 
            int fileSize = getFileSize(buf);

            if (fileSize >= 0) {
                if (fileCount < MAXFILES) {
                    // Store file information in the array
                    strcpy(files[fileCount].name, buf);
                    files[fileCount].size = fileSize;
                    fileCount++;
                } else {
                    printf("Warning: Maximum file count reached. Some files may not be recorded.\n");
                } 
                total += fileSize; // Add its size to total
            }
            // If entry is a regular file:
            
            
        } else if (st.type == T_DIR) {

            // Recursively call calculateSize()
            int dirSize = calculateSize(buf); 

            if (dirSize >= 0) {
                if (dirCount < MAXFILES) {
                    // Store directory information in the array
                    strcpy(directories[dirCount].name, buf);
                    directories[dirCount].size = dirSize;
                    dirCount++;
                } else {
                    printf("Warning: Maximum directory count reached. Some directories may not be recorded.\n");
                }
                // Add returned size to total
                total += dirSize;
            }
        }
    }

    // Close directory
    close(fd);

    // Return total size
    return total;
}


// Sorts the files array by file size in descending order,
// placing the largest files first.
void sortFiles() {
    // Sort the files array based on file size in descending order
    for (int i = 0; i < fileCount - 1; i++) {
        for (int j = 0; j < fileCount - i - 1; j++) {
            if (files[j].size < files[j + 1].size) {
                struct fileinfo temp = files[j];
                files[j] = files[j + 1];
                files[j + 1] = temp;
            }
        }
    }
}

// Sorts the directories array by directory size in descending order,
// placing the largest directories first.
void sortDirectories() {
    // Sort the directories array based on directory size in descending order
    for (int i = 0; i < dirCount - 1; i++) {
        for (int j = 0; j < dirCount - i - 1; j++) {
            if (directories[j].size < directories[j + 1].size) {
                struct fileinfo temp = directories[j];
                directories[j] = directories[j + 1];
                directories[j + 1] = temp;
            }
        }
    }
}


// Displays all recorded files and their sizes
// after they have been sorted from largest to smallest.
void displayFiles() {
    // Display the sorted files
    printf("\nFiles sorted by size (largest to smallest):\n");
    for (int i = 0; i < fileCount; i++) {
        printf("%s: %d bytes\n", files[i].name, files[i].size);
    }
} 

// Displays all recorded directories and their calculated sizes
// after they have been sorted from largest to smallest.
void displayDirectories() {
    // Display the sorted directories
    printf("\nDirectories sorted by size (largest to smallest):\n");
    for (int i = 0; i < dirCount; i++) {
        printf("%s: %d bytes\n", directories[i].name, directories[i].size);
    }
}

// Main function: Determines the directory to analyze,
// calculates its total storage usage, sorts the files and directories,
// displays the sorted results, and prints the total storage used.
int main(int argc, char *argv[])
{
    char *path;
    int total;

    // Determine directory to analyze
    if (argc < 2) {
        path = "."; // Use current directory if no argument is provided
    } else {
        path = argv[1]; // Use provided directory path
    }

    // Calculate total storage using calculateSize()
    total = calculateSize(path);

    // Sort files by size
    sortFiles();
    // Sort directories by size
    sortDirectories();
    // Display sorted directories
    displayDirectories();
    // Display sorted files
    displayFiles();



    // Print total storage
    if (total >= 0) {
        printf("Total storage used by %s: %d bytes\n", path, total);
    } else {
        printf("Error: Could not calculate total storage for %s\n", path);
    }

    

    exit(0);
}