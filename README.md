# TIL Compiler Project (2023/2024)

This repository contains the implementation of a compiler for the **TIL**, developed for the **Compiladores** (Compilers) course at LEIC, Instituto Superior Técnico (2023/2024). See the original requirements [here](https://web.tecnico.ulisboa.pt/~david.matos/w/pt/index.php?title=Compiladores/Projecto_de_Compiladores/Projecto_2023-2024/Manual_de_Refer%C3%AAncia_da_Linguagem_TIL)

## Language Overview

**TIL** is a weakly-typed programming language designed for pedagogical purposes in compiler construction. It features a C-like memory alignment (32-bit) and supports fundamental procedural programming constructs.

### Data Types
* **int**: 4-byte two's complement integers.
* **double**: 8-byte IEEE 754 floating-point numbers.
* **string**: Null-terminated character vectors.
* **pointers**: 4-byte memory addresses (supports pointer arithmetic and indexing).
* **void**: Used for functions with no return value or generic pointers.

## Project Architecture

The compiler is built using a structured pipeline that moves from raw source code to executable machine code:

1.  **Lexical Analysis**: Tokenization of source code, handling comments (nested `/* */` and line-based `;`), keywords, and literals.
2.  **Syntactic Analysis**: Parsing based on the TIL grammar using a tree-based structure.
3.  **Semantic Analysis**: Type checking, name resolution (global and local scopes), and verification of function signatures.
4.  **Code Generation**: Production of assembly code targeting the specified architecture, leveraging the provided Run-Time System (RTS).


---

## Technologies & Tools

* **Language**: C++
* **Frameworks**:
    * **CDK19 (Compiler Development Kit)**: A specialized toolkit for building compilers at IST.
    * **RTS5 (Run-Time System)**: The support library for the target language's execution environment.
* **Tools**: `flex` (Scanner), `byacc` (Parser), `make`, `git`.

---

## Language Features

### Memory Management
TIL supports dynamic memory allocation through the `objects` keyword and provides a `sizeof` operator to determine the size of types or expressions.

### Control Flow
The language uses a parenthesized prefix-style syntax for its control structures:
* **Conditionals**: `(if condition then-instruction [else-instruction])`
* **Iteration**: `(loop condition instruction)`
* **Functions**: Declared with return types and arguments. The entry point of any program is defined by the `program` keyword.

### Pointers and Functions
Functions in TIL are handled via named pointers. The language distinguishes between data pointers and function pointers, the latter of which do not support standard pointer arithmetic.
