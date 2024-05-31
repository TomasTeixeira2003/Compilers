%option c++ prefix="til_scanner_" outfile="til_scanner.cpp"
%option stack noyywrap yylineno 8bit debug
%{ 
// make relevant includes before including the parser's tab file
#include <string>
#include <cdk/ast/sequence_node.h>
#include <cdk/ast/expression_node.h>
#include <cdk/ast/lvalue_node.h>
#include "til_parser.tab.h"

// don't change this
#define yyerror LexerError


#define CHECK_INT(base) { \
  try { \
    yylval.i = std::stoi(yytext, nullptr, base); \
    if((base == 16) && (yylval.i == 0)) yyerror("0x0 not allowed"); \
    return tINTEGER; \
  } catch (const std::out_of_range&) { \
    yyerror("integer overflow"); \
  } \
}

#define CHECK_DOUBLE { \
  try { \
    yylval.d = std::stod(yytext); \
    return tDOUBLE; \
  } catch (const std::out_of_range&) { \
    yyerror("double overflow"); \
  } \
}

%}

%x X_STRING X_STRING_EXTRA X_COMMENT X_HEXADECIMAL 

%%
  yydebug=1; set_debug(1);



";".*                 ; /* ignore comments */

"/*"                   yy_push_state(X_COMMENT);
<X_COMMENT>"*/"        yy_pop_state();
<X_COMMENT>"/*"        yy_push_state(X_COMMENT);
<X_COMMENT>.|\n        ; /* ignore */



">="                    return tGE;
"<="                    return tLE;
"=="                    return tEQ;
"!="                    return tNE;
"&&"                    return tAND;
"||"                    return tOR;


"int"                   return tTYPE_INT;
"double"                return tTYPE_DOUBLE;
"string"                return tTYPE_STRING;
"void"                  return tTYPE_VOID;

"external"              return tEXTERNAL;
"forward"               return tFORWARD;
"public"                return tPUBLIC;
"var"                   return tVAR;

"block"                 return tBLOCK;
"if"                    return tIF;
"loop"                  return tLOOP;
"stop"                  return tSTOP;
"next"                  return tNEXT;
"return"                return tRETURN;
"print"                 return tPRINT;
"println"               return tPRINTLN;

"read"                  return tREAD;
"null"                  return tNULL;
"set"                   return tSET;
"index"                 return tINDEX;
"objects"               return tOBJECTS;
"sizeof"                return tSIZEOF;
"function"              return tFUNCTION;
  
"program"               return tPROGRAM;



[A-Za-z][A-Za-z0-9]*  yylval.s = new std::string(yytext); return tIDENTIFIER;



\"                     yy_push_state(X_STRING); yylval.s = new std::string("");
<X_STRING>\"           yy_pop_state(); return tSTRING;
<X_STRING>\\\"         *yylval.s += yytext + 1;
<X_STRING>\\\\         *yylval.s += yytext + 1;
<X_STRING>\\t          *yylval.s += '\t';
<X_STRING>\\n          *yylval.s += '\n';
<X_STRING>\\r          *yylval.s += '\r';
<X_STRING>\\0          yy_push_state(X_STRING_EXTRA);
<X_STRING>\\[0-7]{1,3} {
                          int i = std::stoi(yytext + 1, nullptr, 8);
                          if (i > 255) yyerror("octal escape sequence out of range");
                          *yylval.s += (char) i;
                       }
<X_STRING>\\.          *yylval.s += yytext + 1;
<X_STRING>\n           yyerror("newline in string");
<X_STRING>\0           yyerror("null byte in string");
<X_STRING>.            *yylval.s += yytext;

<X_STRING_EXTRA>\"       yy_pop_state(); yy_pop_state(); return tSTRING;
<X_STRING_EXTRA>\\\"     ;
<X_STRING_EXTRA>\\\\     ;
<X_STRING_EXTRA>\n       yyerror("newline in string");
<X_STRING_EXTRA>\0       yyerror("null byte in string");
<X_STRING_EXTRA>.        ;



0|[1-9][0-9]*          CHECK_INT(10);

"0x"                   yy_push_state(X_HEXADECIMAL);

<X_HEXADECIMAL>[[:xdigit:]]+       yy_pop_state(); CHECK_INT(16);
<X_HEXADECIMAL>.|\n               std::cerr << "WARNING: line " << lineno() << ": bad hexadecimal data!" << std::endl; exit(1);


([0-9]*\.[0-9]+|[0-9]+\.[0-9]*)([eE][-+]?[0-9]+)?     CHECK_DOUBLE;
[0-9]+[Ee][+-]?[0-9]+   CHECK_DOUBLE;



[+-?*/%<>~@!()]       return *yytext;

[ \t\n\r]+               ; /* ignore whitespace */

.                      yyerror("Unknown character");

%%
