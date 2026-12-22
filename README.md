# xv6-useful-commands
CSC 262 Operating Systems Project: Extending xv6 with useful command-line utilities 
# Directory Storage Analyzer

## Description

This program analyzes the storage usage of a directory in xv6. It recursively goes through the specified directory and its subdirectories, calculates the total size of the files, and keeps track of individual file and directory sizes.

The program then sorts files and directories by size in descending order (largest to smallest) and displays the results.

## Features

- Calculates the size of individual regular files.
- Recursively explores directories and subdirectories.
- Calculates the total storage used by a directory and its contents.
- Stores file and directory names along with their sizes.
- Sorts files and directories from largest to smallest.
- Displays the total storage used by the analyzed directory.
- Handles invalid directory paths and limits the number of stored files and directories to 1,000 each.

## How to Run

1. Add the program to the xv6 `user` directory.
2. Add the program to the `UPROGS` list in the Makefile.
3. Build and run xv6.
4. Execute the program from the xv6 shell.

To analyze the current directory:

```bash
filesize
```

To analyze a specific directory:

```bash
filesize dirname
```

Replace `dirname` with the name or path of the directory you want to analyze.

## Output

The program displays:

1. Directories sorted by size (largest to smallest).
2. Files sorted by size (largest to smallest).
3. The total storage used by the specified directory.

All sizes are displayed in bytes.

## Implementation

The program uses the following functions:

- `getFileSize()`: Retrieves the size of a regular file.
- `calculateSize()`: Recursively traverses directories and calculates their total file sizes.
- `sortFiles()`: Sorts files by size in descending order.
- `sortDirectories()`: Sorts directories by size in descending order.
- `displayFiles()`: Displays the sorted list of files.
- `displayDirectories()`: Displays the sorted list of directories.
- `main()`: Handles the program execution and coordinates the other functions.

## Limitations

- The program stores a maximum of 1,000 files and 1,000 directories.
- File and directory sizes are displayed in bytes.
- Directory sizes represent the combined sizes of regular files within the directory and its subdirectories. Directory metadata is not included.