#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define INITIAL_CAPACITY 10
#define BUFFER_SIZE 1024

// Structure to hold lines
typedef struct {
    char **lines;
    size_t count;
    size_t capacity;
} LineBuffer;

// Function to initialize the LineBuffer
void initLineBuffer(LineBuffer *lb) {
    lb->count = 0;
    lb->capacity = INITIAL_CAPACITY;
    lb->lines = (char **)malloc(lb->capacity * sizeof(char *));
    if (lb->lines == NULL) {
        perror("Memory allocation failed");
        exit(EXIT_FAILURE);
    }
}

// Function to add a line to the LineBuffer
void addLine(LineBuffer *lb, const char *line) {
    if (lb->count >= lb->capacity) {
        lb->capacity *= 2;
        lb->lines = (char **)realloc(lb->lines, lb->capacity * sizeof(char *));
        if (lb->lines == NULL) {
            perror("Memory reallocation failed");
            exit(EXIT_FAILURE);
        }
    }
    lb->lines[lb->count] = strdup(line);
    if (lb->lines[lb->count] == NULL) {
        perror("strdup failed");
        exit(EXIT_FAILURE);
    }
    lb->count++;
}

// Function to free the LineBuffer
void freeLineBuffer(LineBuffer *lb) {
    for (size_t i = 0; i < lb->count; i++) {
        free(lb->lines[i]);
    }
    free(lb->lines);
}

int main(int argc, char *argv[]) {
    FILE *fp = stdin;
    if (argc > 1) {
        fp = fopen(argv[1], "r");
        if (fp == NULL) {
            perror("Error opening file");
            return EXIT_FAILURE;
        }
    }

    LineBuffer lb;
    initLineBuffer(&lb);

    char buffer[BUFFER_SIZE];
    while (fgets(buffer, BUFFER_SIZE, fp) != NULL) {
        // Remove newline character if present (optional, but good for consistent processing)
        // size_t len = strlen(buffer);
        // if (len > 0 && buffer[len - 1] == '\n') {
        //     buffer[len - 1] = '\0';
        // }
        addLine(&lb, buffer);
    }

    if (fp != stdin) {
        fclose(fp);
    }

    // Print lines in reverse order
    for (ssize_t i = lb.count - 1; i >= 0; i--) {
        printf("%s", lb.lines[i]);
         // Verify if the line ends with a newline, if not add one to ensure formatting
        size_t len = strlen(lb.lines[i]);
        if (len > 0 && lb.lines[i][len - 1] != '\n') {
            printf("\n");
        }
    }

    freeLineBuffer(&lb);

    return EXIT_SUCCESS;
}
