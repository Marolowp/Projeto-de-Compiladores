# Compilador Lugosi -> Lua (JavaCC)

Arquivos: `Bernardo-MarcosGG.jj` (compilador), `exemplo1.lugosi`, `exemplo2.lugosi`
(`exemplo*.lua` = saida esperada do compilador para cada exemplo).

## Compilar e usar
    javacc Bernardo-MarcosGG.jj
    javac *.java
    java TrabalhoComp exemplo1.lugosi          # gera exemplo1.lua
    java TrabalhoComp exemplo1.lugosi -tokens  # tambem lista os tokens
    lua exemplo1.lua

## Decisoes de traducao
- Variaveis `int`/`bool` viram `local` inicializadas com `0` / `false`.
- Funcoes sao declaradas antecipadamente (`local f, g`) e a `main` vira `local function main()`
  chamada no fim: permite recursao mutua e main antes das funcoes, como em Lugosi.
- `return` vira `do return ... end` (em Lua ele precisa ser o ultimo comando do bloco).
- `do {..} while (c)` vira `repeat .. until not (c)`.
- `&&`/`||` viram `and`/`or`; `/` vira `//` (divisao inteira, pois so ha tipo int).
- Ids Lugosi que sao palavras reservadas de Lua (ex.: `end`) ganham `_` no final.
