%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;
void yyerror(const char *s);

// --- Symbol Table / LiveSet Implementation --- //
typedef struct Node {
    char *name;
    struct Node *next;
} Node;

Node *liveSet = NULL;

// Add variable to live set if not present
void addToLiveSet(const char *name) {
    if (name == NULL) return;
    
    Node *curr = liveSet;
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            return; // Already present
        }
        curr = curr->next;
    }
    
    Node *newNode = (Node *)malloc(sizeof(Node));
    newNode->name = strdup(name);
    newNode->next = liveSet;
    liveSet = newNode;
}

// Check if variable is in live set
int isLive(const char *name) {
    if (name == NULL) return 0;
    Node *curr = liveSet;
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            return 1;
        }
        curr = curr->next;
    }
    return 0;
}

// Remove variable from live set
void removeFromLiveSet(const char *name) {
    if (name == NULL) return;
    Node *curr = liveSet;
    Node *prev = NULL;
    
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            if (prev == NULL) {
                liveSet = curr->next;
            } else {
                prev->next = curr->next;
            }
            free(curr->name);
            free(curr);
            return;
        }
        prev = curr;
        curr = curr->next;
    }
}

// Debug function to print live set
void printLiveSet() {
    /*
    // DEBUG: Uncomment to see live set evolution
    printf("DEBUG: LiveSet = { ");
    Node *curr = liveSet;
    while (curr != NULL) {
        printf("%s ", curr->name);
        curr = curr->next;
    }
    printf("}\n");
    */
}

%}

%union {
    int ival;
    char *sval;
}

%token <sval> ID
%token <ival> NUM
%token ASSIGN PLUS MINUS MULT DIV POWER
%token LBRACE RBRACE COMMA SEMICOLON

%type <sval> operand

%%

program:
    live_var_list statements
    ;

live_var_list:
    LBRACE { printf("{"); } var_list RBRACE {
        // First line in reversed input is the { live, set }
        // We print it exactly as is, because it's the last line of the output
        
        // We need to re-construct the output string for the live set to print it
        // Or we can just use the fact that lexer/parser processes it.
        // But wait, the requirements say: "Reverse the code -> Apply DCE -> Reverse"
        // The INPUT to this parser is REVERSED.
        // So the first thing we see is the LAST line of the original code: { r, s }
        // We need to print this line to stdout as is, because after re-reversing (Step 3),
        // it applies to the end of the file.
        
        // Actually, the example shows:
        // Reverse Input:
        // { r, s }
        // s=a;
        // ...
        
        // Output of Step 2:
        // { r, s }
        // ... optimized statements ...
        
        // How do we print the vars inside { ... }?
        // We already captured them in var_list action.
        // But we need to reproduce the text "{ r, s }" to stdout.
        // Since we didn't save the text in var_list, we might have an issue.
        // Let's modify var_list to print as it goes.
        printf(" }\n");
    }
    ;

var_list:
    ID {
        addToLiveSet($1);
        printf(" %s", $1);
        free($1);
    }
    | var_list COMMA ID {
        addToLiveSet($3);
        printf(", %s", $3);
        free($3);
    }
    ;

statements:
    statement statements
    | statement
    ;

statement:
    assignment
    ;

assignment:
    ID ASSIGN operand SEMICOLON {
        // e.g. s = a; or e = 5;
        if (isLive($1)) {
            printf("%s=%s;\n", $1, $3);
            removeFromLiveSet($1);
            // Check if operand matches variable syntax (starts with letter)
            if ($3 != NULL && (($3[0] >= 'a' && $3[0] <= 'z') || ($3[0] >= 'A' && $3[0] <= 'Z'))) {
                addToLiveSet($3);
            }
        }
        free($1);
        if ($3) free($3);
    }
    // We need to handle the OP case correctly to print the operator.
    | ID ASSIGN operand PLUS operand SEMICOLON {
        if (isLive($1)) {
            printf("%s=%s+%s;\n", $1, $3, $5);
            removeFromLiveSet($1);
            // Add operands to live set if they are variables (not numbers)
            // Helper function to check if string is variable or number?
            // For simplicity, assume if it starts with alpha it is variable.
            if ($3[0] >= 'A') addToLiveSet($3);
            if ($5[0] >= 'A') addToLiveSet($5);
        }
        free($1); if($3) free($3); if($5) free($5);
    }
    | ID ASSIGN operand MINUS operand SEMICOLON {
        if (isLive($1)) {
            printf("%s=%s-%s;\n", $1, $3, $5);
            removeFromLiveSet($1);
            if ($3[0] >= 'A') addToLiveSet($3);
            if ($5[0] >= 'A') addToLiveSet($5);
        }
        free($1); if($3) free($3); if($5) free($5);
    }
    | ID ASSIGN operand MULT operand SEMICOLON {
        if (isLive($1)) {
            printf("%s=%s*%s;\n", $1, $3, $5);
            removeFromLiveSet($1);
            if ($3[0] >= 'A') addToLiveSet($3);
            if ($5[0] >= 'A') addToLiveSet($5);
        }
        free($1); if($3) free($3); if($5) free($5);
    }
    | ID ASSIGN operand DIV operand SEMICOLON {
        if (isLive($1)) {
            printf("%s=%s/%s;\n", $1, $3, $5);
            removeFromLiveSet($1);
            if ($3[0] >= 'A') addToLiveSet($3);
            if ($5[0] >= 'A') addToLiveSet($5);
        }
        free($1); if($3) free($3); if($5) free($5);
    }
    | ID ASSIGN operand POWER operand SEMICOLON {
        if (isLive($1)) {
            printf("%s=%s^%s;\n", $1, $3, $5);
            removeFromLiveSet($1);
            if ($3[0] >= 'A') addToLiveSet($3);
            if ($5[0] >= 'A') addToLiveSet($5);
        }
        free($1); if($3) free($3); if($5) free($5);
    }
    ;

operand:
    ID { $$ = $1; }
    | NUM {
        // Convert int to string for simple handling
        char buf[32];
        sprintf(buf, "%d", $1);
        $$ = strdup(buf);
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error: %s at line %d\n", s, yylineno);
}

int main() {
    // Parser reads from stdin (provided by pipe from reverse util)
    // and writes to stdout (which will be piped to reverse util)
    yyparse();
    return 0;
}
