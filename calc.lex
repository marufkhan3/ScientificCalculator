%{
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "y.tab.h"

extern YYSTYPE yylval;
extern char current_id[32];
void yyerror(char*);
%}

%%

"quit"|"exit"           { return CMD_EXT; }

"sin"|"SIN"             { return FUNC_SIN; }
"cos"|"COS"             { return FUNC_COS; }
"sqrt"|"SQRT"           { return FUNC_SQRT; }
"exp"|"EXP"             { return FUNC_EXP; }
"sinh"|"SINH"           { return FUNC_SINH; }
"cosh"|"COSH"           { return FUNC_COSH; }
"abs"|"fabs"|"ABS"|"FABS" { return FUNC_ABS; }

"+"                     { return OP_ADD; }
"-"                     { return OP_SUB; }
"*"                     { return OP_MUL; }
"/"                     { return OP_DIV; }
"^"                     { return OP_POW; }
"="                     { return OP_EQL; }
"("                     { return SYM_PRNL; }
")"                     { return SYM_PRNR; }

[0-9]+(\.[0-9]+)?([eE]-?[0-9]+)? {
    sscanf(yytext, "%lf", &yylval);
    return T_FLOAT;
}

[a-zA-Z]([a-zA-Z0-9])* {
    strncpy(current_id, yytext, 31);
    current_id[31] = '\0';
    return T_IDEN;
}

[ \t]+                   {}   // skip whitespace
\n                       { return EOL; }

. {
    yyerror("ERROR: Unrecognized input!");
}

%%

int yywrap() { return 1; }
