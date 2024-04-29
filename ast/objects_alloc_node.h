#ifndef __TIL_AST_OBJECTS_ALLOC_NODE_H__
#define __TIL_AST_OBJECTS_ALLOC_NODE_H__

#include <cdk/ast/unary_operation_node.h>

namespace til {

  /**
   * Class for describing stack allocation nodes.
   */
  class objects_alloc_node: public cdk::unary_operation_node {
  public:
    inline objects_alloc_node(int lineno, cdk::expression_node *argument) :
        cdk::unary_operation_node(lineno, argument) {
    }

  public:
    void accept(basic_ast_visitor *sp, int level) {
      sp->do_objects_alloc_node(this, level);
    }
  };
} // til

#endif