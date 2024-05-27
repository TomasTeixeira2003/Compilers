%{
//-- don't change *any* of these: if you do, you'll break the compiler.
#include <algorithm>
#include <memory>
#include <cstring>
#include <cdk/compiler.h>
#include <cdk/types/types.h>
#include ".auto/all_nodes.h"
#define LINE                         compiler->scanner()->lineno()
#define yylex()                      compiler->scanner()->scan()
#define yyerror(compiler, s)         compiler->scanner()->error(s)
//-- don't change *any* of these --- END!
%}

%parse-param {std::shared_ptr<cdk::compiler> compiler}

%union {
  //--- don't change *any* of these: if you do, you'll break the compiler.
  YYSTYPE() : type(cdk::primitive_type::create(0, cdk::TYPE_VOID)) {}
  ~YYSTYPE() {}
  YYSTYPE(const YYSTYPE &other) { *this = other; }
  YYSTYPE& operator=(const YYSTYPE &other) { type = other.type; return *this; }

  std::shared_ptr<cdk::basic_type> type;        /* expression type */
  //-- don't change *any* of these --- END!

  int                   i;          /* integer value */
  double               d;          /* double value */
  std::string          *s;          /* symbol name or string literal */
  cdk::basic_node      *node;       /* node pointer */
  cdk::sequence_node   *sequence;
  cdk::expression_node *expression; /* expression nodes */
  cdk::lvalue_node     *lvalue;
  std::vector<std::shared_ptr<cdk::basic_type>> *type_vec;
  til::block_node       *block;
};


%token <i> tINTEGER
%token <d> tDOUBLE
%token <s> tIDENTIFIER tSTRING
%token tTYPE_INT tTYPE_DOUBLE tTYPE_STRING tTYPE_VOID
%token tEXTERNAL tFORWARD tPUBLIC tVAR tPRIVATE
%token tBLOCK tIF tLOOP tSTOP tNEXT tRETURN tPRINT tPRINTLN
%token tREAD tNULL tSET tINDEX tOBJECTS tSIZEOF tFUNCTION
%token tPROGRAM
%token tGE tLE tNE tEQ tAND tOR


%type <sequence> declarations  instructions expressions args
%type <node> declaration program  instruction  arg 
%type <type>  data_type func_return_type func_type void_ptr_type type
%type <block> decls_and_instrs 
%type <expression> expression func_definition
%type <lvalue> lval
%type <type_vec> types



%{
//-- The rules below will be included in yyparse, the main parsing function.
%}
%%



file: declarations program                                  { compiler->ast(new cdk::sequence_node(LINE, $2, $1)); }
     | declarations                                         { compiler->ast($1); }        
     | program                                              { compiler->ast(new cdk::sequence_node(LINE, $1)); }
     | /* empty */                                          { compiler->ast(new cdk::sequence_node(LINE)); }
     ;



declarations: declarations  declaration                     {$$ = new cdk::sequence_node(LINE, $2, $1);}
            |  declaration                                  {$$ = new cdk::sequence_node(LINE, $1);}
            ;



declaration: '(' tEXTERNAL type  tIDENTIFIER ')'            { $$ = new  til::variable_declaration_node(LINE, tEXTERNAL, $3, *$4, nullptr);} //eh capaz de ser preciso delete
          | '('tFORWARD type  tIDENTIFIER ')'               { $$ = new til::variable_declaration_node(LINE, tFORWARD, $3, *$4, nullptr);}
          | '('tPUBLIC  type  tIDENTIFIER ')'               { $$ = new til::variable_declaration_node(LINE, tPUBLIC, $3, *$4, nullptr); }
          | '('tPUBLIC  type  tIDENTIFIER  expression ')'   { $$ = new til::variable_declaration_node(LINE, tPUBLIC, $3, *$4, $5); }
          | '('tPUBLIC  tVAR tIDENTIFIER  expression ')'    { $$ = new til::variable_declaration_node(LINE, tPUBLIC, nullptr, *$4, $5); }
          | '('tPUBLIC        tIDENTIFIER  expression  ')'  { $$ = new til::variable_declaration_node(LINE, tPUBLIC, nullptr, *$3, $4); }
          | '(' type tIDENTIFIER')'                   { $$ = new til::variable_declaration_node(LINE, tPRIVATE, $2, *$3, nullptr); }
               | '('type tIDENTIFIER expression')'          { $$ = new til::variable_declaration_node(LINE, tPRIVATE, $2, *$3, $4); }
               | '('tVAR tIDENTIFIER expression')'          { $$ = new til::variable_declaration_node(LINE, tPRIVATE, nullptr, *$3, $4); }
               ;

types : types type                                          { $$ = $1; $$->push_back($2); }
      | type                                                { $$ = new std::vector<std::shared_ptr<cdk::basic_type>>(1, $1); }
      ;

type: data_type { $$ = $1; }
    | void_ptr_type { $$ = $1; }
    ;

data_type:  tTYPE_INT         { $$ = cdk::primitive_type::create(4, cdk::TYPE_INT); }
     | tTYPE_DOUBLE           { $$ = cdk::primitive_type::create(8, cdk::TYPE_DOUBLE); }
     | tTYPE_STRING           { $$ = cdk::primitive_type::create(4, cdk::TYPE_STRING); }
     | func_type              { $$ = $1; }
     | data_type '!'          { $$ = cdk::reference_type::create(4, $1); }
     ;  

func_type: '(' func_return_type')'                          { $$ = cdk::functional_type::create($2); }
          | '(' func_return_type '(' types ')' ')'          { $$ = cdk::functional_type::create(*$4, $2); }



void_ptr_type :  void_ptr_type '!'                          { $$ = $1; }
              |  tTYPE_VOID '!'                             { $$ = cdk::reference_type::create(4, cdk::primitive_type::create(0, cdk::TYPE_VOID)); }
              ;

program: '(' tPROGRAM decls_and_instrs ')'                  { $$ = new til::program_node(LINE, $3); }
       ;


instructions: instructions  instruction                     { $$ = new cdk::sequence_node(LINE, $2, $1); }
            | instruction                                   { $$ = new cdk::sequence_node(LINE, $1); }
            ;

instruction: expression                                     { $$ = new til::evaluation_node(LINE, $1); }
          | '(' tPRINT expressions ')'                      { $$ = new til::print_node(LINE, $3, false); }
          | '(' tPRINTLN expressions ')'                    { $$ = new til::print_node(LINE, $3, true); }
          | '(' tSTOP tINTEGER ')'                          { $$ = new til::stop_node(LINE, $3); }
          | '(' tSTOP ')'                                   { $$ = new til::stop_node(LINE, 1); }
          | '(' tNEXT tINTEGER ')'                          { $$ = new til::next_node(LINE, $3); }
          | '(' tNEXT ')'                                   { $$ = new til::next_node(LINE, 1); }
          | '(' tRETURN expression ')'                      { $$ = new til::return_node(LINE, $3); }
          | '(' tRETURN ')'                                 { $$ = new til::return_node(LINE, nullptr); }
          | '(' tIF expression instruction ')'              { $$ = new til::if_node(LINE, $3, $4); } 
          | '(' tIF expression instruction instruction ')'  { $$ = new til::if_else_node(LINE, $3, $4, $5); }
          | '(' tLOOP expression instruction ')'            { $$ = new til::while_node(LINE, $3, $4); }
          | '(' tBLOCK decls_and_instrs ')'                 { $$ = $3;}
          ;


decls_and_instrs: declarations instructions            { $$ = new til::block_node(LINE, $1, $2); }
                | declarations                              { $$ = new til::block_node(LINE, $1, new cdk::sequence_node(LINE)); }
                | instructions                              { $$ = new til::block_node(LINE, new cdk::sequence_node(LINE), $1); }
                |                                           {$$ = new til::block_node(LINE, new cdk::sequence_node(LINE), new cdk::sequence_node(LINE));}
                ; 


expressions: expressions expression          { $$ = new cdk::sequence_node(LINE, $2, $1); }
           |expression                       { $$ = new cdk::sequence_node(LINE, $1); }
           ;

expression : tINTEGER                             { $$ = new cdk::integer_node(LINE, $1); }
     | tDOUBLE                                    { $$ = new cdk::double_node(LINE, $1); }
     | tSTRING                                    { $$ = new cdk::string_node(LINE, *$1); }
     | tNULL                                      { $$ = new til::nullptr_node(LINE); }
     | '(' '+' expression ')'                     { $$ = new cdk::unary_plus_node(LINE, $3) ;}
     | '(' '-' expression ')'                     { $$ = new cdk::unary_minus_node(LINE, $3); }
     | '(' '~' expression ')'                     { $$ = new cdk::not_node(LINE, $3); }
     | '(' '+'  expression  expression ')'        { $$ = new cdk::add_node(LINE, $3, $4); }
     | '(' '-'  expression  expression ')'        { $$ = new cdk::sub_node(LINE, $3, $4); }
     | '(' '*' expression  expression ')'         { $$ = new cdk::mul_node(LINE, $3, $4); }
     | '(' '/' expression  expression ')'         { $$ = new cdk::div_node(LINE, $3, $4); }
     | '(' '%' expression  expression ')'         { $$ = new cdk::mod_node(LINE, $3, $4); }
     | '(' '<' expression  expression ')'         { $$ = new cdk::lt_node(LINE, $3, $4); }
     | '(' '>' expression  expression ')'         { $$ = new cdk::gt_node(LINE, $3, $4); }
     | '(' tGE expression  expression ')'         { $$ = new cdk::ge_node(LINE, $3, $4); }
     | '(' tLE expression  expression ')'         { $$ = new cdk::le_node(LINE, $3, $4); }
     | '(' tNE expression  expression ')'         { $$ = new cdk::ne_node(LINE, $3, $4); }
     | '(' tEQ expression  expression ')'         { $$ = new cdk::eq_node(LINE, $3, $4); }
     | '(' tAND expression  expression ')'        { $$ = new cdk::and_node(LINE, $3, $4); }
     | '(' tOR expression  expression ')'         { $$ = new cdk::or_node(LINE, $3, $4); }
     | '(' tREAD ')'                              { $$ = new til::read_node(LINE); }
     | '(' tOBJECTS expression ')'                { $$ = new til::objects_alloc_node(LINE, $3); }
     | '(' tSIZEOF expression ')'                 { $$ = new til::sizeof_node(LINE, $3); }
     | lval                                       { $$ = new cdk::rvalue_node(LINE, $1); }
     | '(' tSET lval expression  ')'               { $$ = new cdk::assignment_node(LINE, $3, $4); }
     | '?' lval                                   { $$ = new til::address_of_node(LINE, $2); }
     | '(' expression expressions ')'             { $$ = new til::function_call_node(LINE, $2, $3); }
     | '(' expression ')'                         { $$ = new til::function_call_node(LINE, $2, new cdk::sequence_node(LINE)); }
     | '(' '@' expressions ')'                    { $$ = new til::function_call_node(LINE, nullptr, $3); }
     | '(' '@'  ')'                               { $$ = new til::function_call_node(LINE, nullptr, new cdk::sequence_node(LINE)); }
     | func_definition                            { $$ = $1; }
     ;

lval: tIDENTIFIER                                 { $$ = new cdk::variable_node(LINE, $1); }
     | '(' tINDEX expression expression ')'       { $$ = new til::index_node(LINE, $3, $4); }
    ;

func_definition : '(' tFUNCTION '(' func_return_type ')' decls_and_instrs ')'         { $$ = new til::function_definition_node(LINE, $4, new cdk::sequence_node(LINE), $6); }
                | '(' tFUNCTION '(' func_return_type args')' decls_and_instrs ')'     { $$ = new til::function_definition_node(LINE, $4, $5, $7); }
                ;

args : args  arg         { $$ = new cdk::sequence_node(LINE, $2, $1); }
     |  arg         { $$ = new cdk::sequence_node(LINE, $1); }
          ;

arg : '('type tIDENTIFIER ')' { $$ = new til::variable_declaration_node(LINE, tPRIVATE, $2, *$3, nullptr); delete $3; }
         ;


func_return_type: type { $$ = $1; }
                | tTYPE_VOID            { $$ = cdk::primitive_type::create(0, cdk::TYPE_VOID); }
                ;

                
%%
