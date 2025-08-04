%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>

    // Symbol table structure
    struct Symbol {
        char *name;
        char *type;
        int line;
    };

    // Symbol table
    struct Symbol symbol_table[1000];
    int symbol_count = 0;

    // Files for output
    FILE *token_file;
    FILE *symbol_file;
    
    int line_number = 1;

    // Function to add to symbol table
    void add_to_symbol_table(char *name, char *type) {
        // Check if the symbol already exists
        for(int i = 0; i < symbol_count; i++) {
            if(strcmp(symbol_table[i].name, name) == 0) {
                return; // Symbol already exists
            }
        }

        // Add new symbol
        symbol_table[symbol_count].name = strdup(name);
        symbol_table[symbol_count].type = strdup(type);
        symbol_table[symbol_count].line = line_number;
        symbol_count++;
    }

    // Function to handle newlines in comments and strings
    void count_newlines(char *text) {
        for(int i = 0; text[i] != '\0'; i++) {
            if(text[i] == '\n') line_number++;
        }
    }
%}

%option noyywrap
%option nounput
%option noinput
%x COMMENT
%x SINGLE_COMMENT

/* Regular Definitions */
DIGIT       [0-9]
NONZERO     [1-9]
LETTER      [a-zA-Z]
IDENTIFIER  {LETTER}({LETTER}|{DIGIT})*
INTEGER     [+-]?{NONZERO}{DIGIT}*|"0"
CHAR        \'[^\'\\]\'|\'\\[abfnrtv\\\'\"]\'
STRING      \"([^\"\\]|\\.)*\"
WHITESPACE  [ \t]+

%%

"//"            { BEGIN(SINGLE_COMMENT); }
<SINGLE_COMMENT>{
    \n          { BEGIN(INITIAL); line_number++; }
    .           { /* Ignore comment content */ }
}

"/*"            { BEGIN(COMMENT); }
<COMMENT>{
    "*/"        { BEGIN(INITIAL); }
    \n          { line_number++; }
    .           { /* Ignore comment content */ }
}


"char"      { fprintf(token_file, "<KEYWORD, char>\n"); add_to_symbol_table("char", "KEYWORD"); }
"else"      { fprintf(token_file, "<KEYWORD, else>\n"); add_to_symbol_table("else", "KEYWORD"); }
"for"       { fprintf(token_file, "<KEYWORD, for>\n"); add_to_symbol_table("for", "KEYWORD"); }
"if"        { fprintf(token_file, "<KEYWORD, if>\n"); add_to_symbol_table("if", "KEYWORD"); }
"int"       { fprintf(token_file, "<KEYWORD, int>\n"); add_to_symbol_table("int", "KEYWORD"); }
"return"    { fprintf(token_file, "<KEYWORD, return>\n"); add_to_symbol_table("return", "KEYWORD"); }
"void"      { fprintf(token_file, "<KEYWORD, void>\n"); add_to_symbol_table("void", "KEYWORD"); }


{IDENTIFIER} { 
    fprintf(token_file, "<IDENTIFIER, %s>\n", yytext);
    add_to_symbol_table(yytext, "IDENTIFIER");
}


{INTEGER}   { fprintf(token_file, "<INTEGER_CONSTANT, %s>\n", yytext); add_to_symbol_table(yytext, "INTEGER_CONSTANT"); }
{CHAR}      { fprintf(token_file, "<CHAR_CONSTANT, %s>\n", yytext); add_to_symbol_table(yytext, "CHAR_CONSTANT"); }
{STRING}    { 
    fprintf(token_file, "<STRING_LITERAL, %s>\n", yytext);
    add_to_symbol_table(yytext, "STRING_LITERAL");
    count_newlines(yytext);
}


"["         { fprintf(token_file, "<PUNCTUATOR, [>\n"); }
"]"         { fprintf(token_file, "<PUNCTUATOR, ]>\n"); }
"("         { fprintf(token_file, "<PUNCTUATOR, (>\n"); }
")"         { fprintf(token_file, "<PUNCTUATOR, )>\n"); }
"{"         { fprintf(token_file, "<PUNCTUATOR, {>\n"); }
"}"         { fprintf(token_file, "<PUNCTUATOR, }>\n"); }
"->"        { fprintf(token_file, "<PUNCTUATOR, ->>\n"); }
"&"         { fprintf(token_file, "<PUNCTUATOR, &>\n"); }
"*"         { fprintf(token_file, "<PUNCTUATOR, *>\n"); }
"+"         { fprintf(token_file, "<PUNCTUATOR, +>\n"); }
"-"         { fprintf(token_file, "<PUNCTUATOR, ->\n"); }
"/"         { fprintf(token_file, "<PUNCTUATOR, />\n"); }
"%"         { fprintf(token_file, "<PUNCTUATOR, %%>\n"); }
"!"         { fprintf(token_file, "<PUNCTUATOR, !>\n"); }
"?"         { fprintf(token_file, "<PUNCTUATOR, ?>\n"); }
"<"         { fprintf(token_file, "<PUNCTUATOR, <>\n"); }
">"         { fprintf(token_file, "<PUNCTUATOR, >>\n"); }
"<="        { fprintf(token_file, "<PUNCTUATOR, <=>\n"); }
">="        { fprintf(token_file, "<PUNCTUATOR, >=>\n"); }
"=="        { fprintf(token_file, "<PUNCTUATOR, ==>\n"); }
"!="        { fprintf(token_file, "<PUNCTUATOR, !=>\n"); }
"&&"        { fprintf(token_file, "<PUNCTUATOR, &&>\n"); }
"||"        { fprintf(token_file, "<PUNCTUATOR, ||>\n"); }
"="         { fprintf(token_file, "<PUNCTUATOR, =>\n"); }
":"         { fprintf(token_file, "<PUNCTUATOR, :>\n"); }
";"         { fprintf(token_file, "<PUNCTUATOR, ;>\n"); }
","         { fprintf(token_file, "<PUNCTUATOR, ,>\n"); }


{WHITESPACE} { /* Ignore whitespace */ }
\n          { line_number++; }
.           { printf("Lexical Error on line %d: Unexpected character %s\n", line_number, yytext); }

%%

int main(int argc, char **argv) {
    if(argc != 2) {
        printf("Usage: %s <input_file.nc>\n", argv[0]);
        return 1;
    }
    
    // Open input file
    yyin = fopen(argv[1], "r");
    if(!yyin) {
        printf("Could not open file %s\n", argv[1]);
        return 1;
    }
    
    // Open output files
    token_file = fopen("tokens.txt", "w");
    symbol_file = fopen("symbol_table.txt", "w");
    
    // Perform lexical analysis
    yylex();
    
    // Write symbol table to file
    fprintf(symbol_file, "Symbol Table:\n");
    fprintf(symbol_file, "Line\tName\t\tType\n");
    fprintf(symbol_file, "--------------------------------\n");
    for(int i = 0; i < symbol_count; i++) {
        fprintf(symbol_file, "%d\t%-16s%s\n", 
                symbol_table[i].line,
                symbol_table[i].name,
                symbol_table[i].type);
    }
    
    // Close files
    fclose(yyin);
    fclose(token_file);
    fclose(symbol_file);
    
    return 0;
}

