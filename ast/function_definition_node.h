#ifndef __TIL_AST_FUNCTION_DEFINITION_NODE_H__
#define __TIL_AST_FUNCTION_DEFINITION_NODE_H__

#include <cdk/ast/sequence_node.h>
#include <cdk/ast/expression_node.h>
#include "block_node.h"

namespace til {

  /**
   * Class for describing function definition nodes.
   */
  class function_definition_node: public cdk::expression_node {
    cdk::sequence_node *_args;
    til::block_node *_block;

  public:
    inline function_definition_node(int lineno, std::shared_ptr<cdk::basic_type> type, cdk::sequence_node *args, til::block_node *block) :
        cdk::expression_node(lineno), _args(args), _block(block){
    }

  public:
    inline cdk::sequence_node *args() {
      return _args;
    }

    inline til::block_node *block() {
      return _block;
    }

    void accept(basic_ast_visitor *sp, int level) {
      sp->do_function_definition_node(this, level);
    }
  };
} // til


#endif