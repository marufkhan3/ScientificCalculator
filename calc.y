%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define YYSTYPE double

int yylex(void);
void yyerror(char*);

// Symbol table
typedef struct {
    char name[32];
    double value;
} variable;

variable symtab[100];
int symtab_count = 0;

// Current identifier from lexer
char current_id[32];

// Get variable value
double get_var(char* name) {
    for(int i=0; i<symtab_count; i++)
        if(strcmp(symtab[i].name,name)==0)
            return symtab[i].value;
    return 0; // default 0
}

// Set variable value
void set_var(char* name, double val) {
    for(int i=0; i<symtab_count; i++) {
        if(strcmp(symtab[i].name,name)==0) {
            symtab[i].value = val;
            return;
        }
    }
    strcpy(symtab[symtab_count].name, name);
    symtab[symtab_count].value = val;
    symtab_count++;
}

%}

%token T_FLOAT T_INT T_IDEN
%token EOL
%token SYM_PRNL SYM_PRNR
%token FUNC_ABS FUNC_SIN FUNC_COS FUNC_SQRT FUNC_EXP FUNC_COSH FUNC_SINH
%token CMD_EXT
%right OP_EQL
%left OP_ADD OP_SUB
%left OP_MUL OP_DIV
%left OP_POW

%%

strt:
      strt stmt EOL   { printf("= %lf\n", $2); }
    | strt EOL       { printf("\n"); }
    | strt CMD_EXT   { printf(">> Bye!\n"); exit(0); }
    |
;

stmt:
      T_IDEN OP_EQL expr   { set_var(current_id, $3); $$ = $3; }
    | expr                 { $$ = $1; }
;

expr:
      expr OP_ADD term     { $$ = $1 + $3; }
    | expr OP_SUB term     { $$ = $1 - $3; }
    | term                 { $$ = $1; }
;

term:
      term OP_MUL unary    { $$ = $1 * $3; }
    | term OP_DIV unary    { if($3==0){ yyerror("Math error: division by zero"); $$=0; } else $$ = $1/$3; }
    | unary                { $$ = $1; }
;

unary:
      OP_SUB unary         { $$ = -$2; }
    | pow                  { $$ = $1; }
;

pow:
      factor OP_POW pow    { $$ = pow($1,$3); }
    | factor               { $$ = $1; }
;

factor:
      T_IDEN               { $$ = get_var(current_id); }
    | T_INT                { $$ = $1; }
    | T_FLOAT              { $$ = $1; }
    | SYM_PRNL expr SYM_PRNR { $$ = $2; }
    | FUNC_SIN SYM_PRNL expr SYM_PRNR   { $$ = sin($3); }
    | FUNC_COS SYM_PRNL expr SYM_PRNR   { $$ = cos($3); }
    | FUNC_SQRT SYM_PRNL expr SYM_PRNR  { $$ = sqrt($3); }
    | FUNC_ABS SYM_PRNL expr SYM_PRNR   { $$ = fabs($3); }
    | FUNC_EXP SYM_PRNL expr SYM_PRNR   { $$ = exp($3); }
    | FUNC_SINH SYM_PRNL expr SYM_PRNR  { $$ = sinh($3); }
    | FUNC_COSH SYM_PRNL expr SYM_PRNR  { $$ = cosh($3); }
;

%%

void yyerror(char *s)
{
    fprintf(stderr, ">> %s\n", s);
}

int main()
{
    printf("Scientific Calculator (type 'quit' or 'exit' to end)\n");
    yyparse();
    return 0;
}
