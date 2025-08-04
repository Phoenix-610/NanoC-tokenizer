all: 220101103.l
	flex 220101103.l
	gcc lex.yy.c -ll
	./a.out test.nc

clean:
	rm -f lex.yy.c a.out tokens.txt symbol_table.txt
