# Compilador Lugosi → Lua

**Componente curricular:** Projeto de Compiladores — UFPel, Centro de Desenvolvimento Tecnológico
**Aluno:** Bernardo / Marcos
**Ferramenta:** JavaCC (tradução dirigida por sintaxe)
**Linguagem alvo:** Lua 5.4

---

## 1. Objetivo

Implementar um compilador para a linguagem **Lugosi** usando tradução dirigida por sintaxe com o JavaCC. O trabalho tem três partes:

1. Adicionar **ações semânticas** às regras sintáticas para construir uma **árvore sintática abstrata (AST)**.
2. **Percorrer a AST** e gerar código-fonte em uma linguagem alvo (Lua), semanticamente equivalente ao programa Lugosi.
3. Escrever **dois programas de exemplo** que usem boa parte das construções da linguagem, incluindo funções.

O código gerado é um arquivo `.lua` que pode ser executado diretamente com o interpretador Lua.

---

## 2. Arquivos do projeto

| Arquivo | Descrição |
|---|---|
| `Bernardo-MarcosGG.jj` | Compilador completo: análise léxica, sintática, construção da AST e geração de código Lua |
| `exemplo1.lugosi` | Exemplo 1: laços, funções matemáticas, recursão, operadores, números com fração/expoente |
| `exemplo2.lugosi` | Exemplo 2: primos, potência, recursão mútua, Collatz, funções com `bool` |
| `exemplo1.lua`, `exemplo2.lua` | Código Lua gerado para cada exemplo |
| `README.md` | Resumo de uso |
| `DOCUMENTACAO.md` | Este documento |

---

## 3. O que foi usado

| Ferramenta | Para quê |
|---|---|
| **JavaCC 7.x** | Gera o analisador léxico (`TrabalhoCompTokenManager`) e o analisador sintático (`TrabalhoComp`) a partir do `.jj` |
| **Java (JDK)** | Compila as classes geradas pelo JavaCC e executa o compilador. As classes da AST e do gerador são código Java dentro do `.jj` |
| **Lua 5.4** | Linguagem alvo; executa o código gerado |
| `java.util` (`List`, `ArrayList`, `Set`) | Listas de nós da AST e conjunto de palavras reservadas de Lua |
| `java.nio.file` (`Files`, `Paths`) | Escrita do arquivo `.lua` de saída |

---

## 4. Arquitetura do compilador

```
 arquivo.lugosi
       │
       ▼
┌──────────────────┐   tokens   ┌──────────────────────┐   AST   ┌───────────────────┐
│ Analisador       │ ─────────► │ Analisador sintático │ ──────► │ Gerador de código │ ──► arquivo.lua
│ léxico (JavaCC)  │            │ + ações semânticas   │         │ (percorre a AST)  │
└──────────────────┘            └──────────────────────┘         └───────────────────┘
```

O fluxo está no `main` do `.jj`:

1. Abre o arquivo `.lugosi` e chama `parser.Lugosi()`, que faz a análise léxica e sintática e **devolve a raiz da AST** (`Programa`).
2. Se houver `ParseException` (erro sintático) ou `TokenMgrError` (erro léxico), imprime o erro e **não gera código**.
3. Se o programa for válido, chama `ast.gerar(sb)`, que percorre a árvore e monta o texto Lua, e grava em `<nome do arquivo>.lua`.
4. Com a opção `-tokens`, lista também os tokens e suas categorias.

---

## 5. Análise léxica

Definida no próprio `.jj` por blocos `SKIP` e `TOKEN`:

- **SKIP:** espaço, tab, `\n` e `\r`. A linguagem não tem comentários.
- **Palavras reservadas:** `main`, `var`, `int`, `bool`, `if`, `while`, `do`, `return`, `print`, `function`, `true`, `false`.
- **Símbolos:** `{ } ( ) ; , :=`
- **Operadores:** `+ - * / && || < > ==`
- **Identificadores (`ID`):** `letra letraoudigito* finalsublinhado*`, onde `finalsublinhado` é `_` seguido de uma ou mais letras/dígitos.
- **Números (`NUM`):** `digitos (. digitos)? (E (+|-)? digitos)?`

As palavras reservadas são declaradas **antes** de `ID`. Quando uma palavra reservada e um identificador casam com o mesmo texto, o JavaCC escolhe o token declarado primeiro, então `while` é `WHILE` e não `ID`.

Os tokens auxiliares (`LETRA`, `DIGITO`, `DIGITOS`, `LETRAOUDIGITO`, `FRACAO`, `EXPOENTE`, `FINALSUBLINHADO`) são privados (`#`) e só servem para compor `NUM` e `ID`.

---

## 6. Análise sintática

A gramática da especificação tem recursão à esquerda e prefixos comuns, o que não funciona com o JavaCC (analisador descendente LL(1)). Duas transformações foram aplicadas:

### 6.1 Eliminação de recursão à esquerda → iteração

| Gramática original | No JavaCC |
|---|---|
| `VARDECL -> VARDECL "var" TIPO id ";" \| vazio` | `( <VAR> Tipo() <ID> <PTVIRGULA> )*` |
| `SEQCOMANDOS -> SEQCOMANDOS COMANDO \| vazio` | `( Comando() )*` |
| `FUNC -> FUNC "function" ... \| "function" ...` | `Func()` trata uma função; `( Func() )*` em `Lugosi()` |
| `LISTAEXP -> EXP \| LISTAEXP "," EXP` | `Exp() ( <VIRGULA> Exp() )*` |
| `LISTAARG -> TIPO id \| LISTAARG "," TIPO id` | `Tipo() <ID> ( <VIRGULA> Tipo() <ID> )*` |

### 6.2 Fatoração à esquerda

Duas regras tinham alternativas começando por `id`, o que impede decidir com um único token de lookahead. Os prefixos foram fatorados:

- **`COMANDO`:** `id ":=" EXP ";"` e `id "(" LISTAEXP? ")" ";"` viram `<ID> ( <ATRIBUICAO> Exp() | <APARENTESES> (ListaExp())? <FPARENTESES> ) <PTVIRGULA>`.
- **`FATOR`:** `id` e `id "(" LISTAEXP? ")"` viram `<ID> ( <APARENTESES> (ListaExp())? <FPARENTESES> )?`.

### 6.3 Produções

`Lugosi`, `Main`, `VarDecl`, `Tipo`, `SeqComandos`, `Comando`, `Exp`, `Fator`, `Op`, `ListaExp`, `Func`, `ListaArg` — uma para cada não terminal da gramática.

Observação: a gramática obriga que toda operação binária seja **totalmente parentesada** (`EXP -> "(" EXP OP EXP ")"`). Por isso não existe precedência de operadores a tratar.

---

## 7. Árvore sintática abstrata (AST)

As classes da AST são classes aninhadas (`static class`) dentro de `TrabalhoComp`, no trecho entre os marcadores `AST + GERADOR LUA: INICIO/FIM` do `.jj`.

### 7.1 Classes

| Classe | Corresponde a | Campos |
|---|---|---|
| `Programa` | `LUGOSI` / `MAIN` | variáveis da main, comandos da main, lista de `Funcao` |
| `Funcao` | `FUNC` | tipo, nome, parâmetros, variáveis locais, comandos |
| `Decl` | `var TIPO id` e parâmetros | tipo, nome |
| `Cmd` (abstrata) | `COMANDO` | — |
| `CmdAtrib` | `id := EXP;` | nome, expressão |
| `CmdChamada` | `id(LISTAEXP?);` | nome, argumentos |
| `CmdIf` | `if (EXP) { ... };` | condição, corpo |
| `CmdWhile` | `while (EXP) do { ... };` | condição, corpo |
| `CmdDoWhile` | `do { ... } while (EXP);` | condição, corpo |
| `CmdReturn` | `return EXP;` | expressão |
| `CmdPrint` | `print(EXP);` | expressão |
| `Expr` (abstrata) | `EXP` / `FATOR` | — |
| `ExprBin` | `( EXP OP EXP )` | esquerda, operador, direita |
| `ExprId` | `id` | nome |
| `ExprChamada` | `id(LISTAEXP?)` | nome, argumentos |
| `ExprNum` | `numliteral` | texto do número |
| `ExprBool` | `true` / `false` | valor |

### 7.2 Exemplo

Para `x := (a + fat(3));` a AST construída é:

```
CmdAtrib(x)
 └─ ExprBin(+)
     ├─ ExprId(a)
     └─ ExprChamada(fat)
         └─ ExprNum(3)
```

---

## 8. Ações semânticas (construção da AST)

Cada produção do JavaCC passou a **devolver um nó da AST**. Variáveis Java são declaradas no bloco inicial da produção e recebem o resultado das chamadas às sub-produções; ao final, um bloco `{ return ...; }` monta o nó.

Exemplo, `Exp()`:

```java
Expr Exp() :
{ Expr a, b; String o; }
{
  <APARENTESES> a=Exp() o=Op() b=Exp() <FPARENTESES>
  { return new ExprBin(a, o, b); }
| a=Fator()
  { return a; }
}
```

Resumo do que cada produção devolve:

| Produção | Tipo de retorno | O que constrói |
|---|---|---|
| `Lugosi` | `Programa` | chama `Main()` e acrescenta cada `Func()` à lista de funções |
| `Main` | `Programa` | raiz com as variáveis e comandos da main (lista de funções vazia) |
| `VarDecl` | `List<Decl>` | uma `Decl` por `var` |
| `Tipo` | `String` | `"int"` ou `"bool"` |
| `SeqComandos` | `List<Cmd>` | os comandos em ordem |
| `Comando` | `Cmd` | o nó específico de cada comando |
| `Exp`, `Fator` | `Expr` | `ExprBin`, `ExprId`, `ExprChamada`, `ExprNum`, `ExprBool` |
| `Op` | `String` | o operador **já traduzido para Lua** |
| `ListaExp` | `List<Expr>` | argumentos de uma chamada |
| `Func` | `Funcao` | nome, tipo, parâmetros, variáveis, comandos |
| `ListaArg` | `List<Decl>` | parâmetros formais |

O texto dos tokens vem de `Token t = <ID>` e do campo `t.image`.

---

## 9. Geração de código Lua

A geração é feita por **percurso recursivo da AST**: cada nó tem um método de geração (`gerar` nos comandos e na raiz, `lua()` nas expressões) que escreve o seu trecho de código e chama o dos filhos. A indentação é controlada por um parâmetro de nível.

### 9.1 Tabela de tradução

| Lugosi | Lua |
|---|---|
| `var int x;` | `local x = 0` |
| `var bool b;` | `local b = false` |
| `x := e;` | `x = e` |
| `f(a, b);` | `f(a, b)` |
| `if (c) { ... };` | `if c then ... end` |
| `while (c) do { ... };` | `while c do ... end` |
| `do { ... } while (c);` | `repeat ... until not c` |
| `return e;` | `do return e end` |
| `print(e);` | `print(e)` |
| `(a + b)`, `(a - b)`, `(a * b)` | `(a + b)`, `(a - b)`, `(a * b)` |
| `(a / b)` | `(a // b)` |
| `(a && b)`, `(a \|\| b)` | `(a and b)`, `(a or b)` |
| `(a < b)`, `(a > b)`, `(a == b)` | iguais em Lua |
| `true`, `false`, `2.5E2` | iguais em Lua |
| `function int f(int a, bool b) { ... }` | `function f(a, b) ... end` |
| `main { ... }` | `local function main() ... end` seguido de `main()` |

### 9.2 Estrutura do arquivo gerado

```lua
-- Codigo gerado pelo compilador Lugosi -> Lua

local fatorial, fib, ehPar, mdc, imprimeQuadrado   -- declaração antecipada

function fatorial(n)
  local r = 0
  r = 1
  ...
end

...

local function main()
  local i = 0
  ...
end

main()
```

### 9.3 Decisões e o motivo de cada uma

| Decisão | Motivo |
|---|---|
| **Funções declaradas antes** (`local f, g`) e depois definidas com `function f(...)` | Em Lugosi a `main` vem antes das funções e elas podem se chamar mutuamente. Sem a declaração antecipada, a recursão mútua falharia em Lua |
| **`main` vira função local chamada no fim** | As funções já existem quando ela roda. Também evita que variáveis da main fiquem visíveis nas funções, como em Lugosi, onde cada função tem só suas variáveis |
| **`return` vira `do return e end`** | Em Lua o `return` precisa ser o último comando do bloco. Lugosi permite comandos depois dele (por exemplo `if (...) { return x; }; return y;`). Dentro de `do ... end` o código fica válido em qualquer posição |
| **`do-while` vira `repeat ... until not (c)`** | Lua só tem `repeat-until`, que sai quando a condição é **verdadeira**; o `do-while` de Lugosi repete enquanto ela é verdadeira. Por isso a condição é negada |
| **`/` vira `//`** | O único tipo numérico declarável é `int`; em Lua `/` sempre devolve ponto flutuante (`6/2` imprime `3.0`). A divisão inteira mantém os resultados inteiros |
| **Valores iniciais `0` e `false`** | Lugosi declara variáveis sem valor inicial; Lua precisa de um valor definido para o tipo |
| **Identificadores que são palavras reservadas de Lua ganham `_`** | Ids como `end`, `then`, `local`, `nil` são válidos em Lugosi e quebrariam o Lua. Como `_` só pode ser seguido de letra/dígito em Lugosi, `end_` nunca colide com outro identificador |
| **Parênteses mantidos nas expressões** | A gramática já exige parênteses em toda operação binária, então a precedência é preservada sem esforço |

---

## 10. Programas de exemplo

### Exemplo 1 (`exemplo1.lugosi`)

Funções: `fatorial` (iterativa), `fib` (recursiva), `ehPar`, `mdc` (Euclides), `imprimeQuadrado`.
Construções usadas: `var int/bool`, `:=`, `while`, `do-while`, `if`, chamada como comando e como expressão, operadores `+ - * / && || < > ==`, `true/false`, número com fração e expoente (`2.5E2`), identificador com sublinhado (`soma_total`).

Saída esperada: `55, 120, 55, false, 1, 1, 4, 9, 61, 100, 200, 251.5, 18`

### Exemplo 2 (`exemplo2.lugosi`)

Funções: `ehPrimo`, `potencia` (com `do-while`), `ehParRec` / `ehImparRec` (**recursão mútua**), `proximo`, `passosCollatz`, `maximo`, `escolhe` (parâmetro `bool`).
Também testa uma variável chamada `end` e um parâmetro chamado `exp`, para verificar o tratamento de nomes.

Saída esperada: `2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 1024, 111, true, true, false, true, true, 3, 1, -1, 11, 22, 15`

---

## 11. Como compilar e executar

Veja também o `README.md`.

```
java -cp javacc.jar javacc Bernardo-MarcosGG.jj     # gera os .java do analisador
javac *.java                                         # compila
java TrabalhoComp exemplo1.lugosi                    # gera exemplo1.lua
java TrabalhoComp exemplo1.lugosi -tokens            # idem + lista de tokens
lua exemplo1.lua                                     # executa o código gerado
```

Em Linux, com JavaCC instalado pelo gerenciador de pacotes, o primeiro comando é `javacc Bernardo-MarcosGG.jj`.

---

## 12. Tratamento de erros

- **Erro léxico** (caractere que não pertence à linguagem, por exemplo `@`): o `TokenMgrError` é capturado, a mensagem `Erro lexico: ...` é impressa e nenhum arquivo é gerado.
- **Erro sintático** (programa fora da gramática): o `ParseException` é capturado, a mensagem `Erro sintatico: ...` é impressa e nenhum arquivo é gerado.

---

## 13. Limitações

Seguindo a orientação de não implementar o que não existe na sintaxe de Lugosi, **não há análise semântica** (verificação de tipos, de declaração de variáveis, de número de argumentos). Consequências:

- Atribuir a uma variável não declarada gera, em Lua, uma variável global silenciosamente, sem erro.
- Condições de `if`/`while` não são verificadas como `bool`. Em Lua, o valor `0` conta como verdadeiro.
- Uma variável local com o mesmo nome de uma função a esconde dentro daquele escopo.
- `//` em Lua arredonda para baixo; para números negativos o resultado difere da divisão com truncamento de C/Java (por exemplo, `-7 // 2` dá `-4`).
- A linguagem não tem comentários, então os exemplos não os possuem.
- Recursão muito profunda que não seja chamada em cauda pode estourar a pilha do Lua (as chamadas `return f(...)` do exemplo 2 são chamadas em cauda e não sofrem disso).

---

## 14. Verificação

Os dois exemplos foram compilados para Lua e executados; as saídas conferem com os valores esperados da seção 10, calculados de forma independente.
