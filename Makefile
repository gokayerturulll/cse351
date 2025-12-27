CC = gcc
CFLAGS = -Wall -g
LFLAGS = -lfl

# If -lfl is not found on mac (sometimes in -ll), we might need to adjust. 
# On standard ubuntu it is -lfl. On Mac often lex is flex.
# Let's try to detect or just use standards.
# Actually, since I used %option noyywrap, I might not need -lfl or -ll at all if I don't use yywrap.

all: bin/reverse bin/dce_optimizer

bin/reverse: src/reverse.c
	mkdir -p bin
	$(CC) $(CFLAGS) -o bin/reverse src/reverse.c

bin/dce_optimizer: src/lex.yy.c src/y.tab.c
	mkdir -p bin
	$(CC) $(CFLAGS) -o bin/dce_optimizer src/y.tab.c src/lex.yy.c

src/lex.yy.c: src/scanner.l src/y.tab.h
	flex -o src/lex.yy.c src/scanner.l

src/y.tab.c src/y.tab.h: src/parser.y
	bison -d -o src/y.tab.c src/parser.y

clean:
	rm -rf bin/* src/lex.yy.c src/y.tab.c src/y.tab.h

.PHONY: all clean
