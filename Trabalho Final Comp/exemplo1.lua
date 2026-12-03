-- Codigo gerado pelo compilador Lugosi -> Lua

local fatorial, fib, ehPar, mdc, imprimeQuadrado

function fatorial(n)
  local r = 0
  r = 1
  while (n > 1) do
    r = (r * n)
    n = (n - 1)
  end
  do return r end
end

function fib(n)
  if (n < 2) then
    do return n end
  end
  do return (fib((n - 1)) + fib((n - 2))) end
end

function ehPar(n)
  do return (((n // 2) * 2) == n) end
end

function mdc(a, b)
  local t = 0
  while (b > 0) do
    t = (a - ((a // b) * b))
    a = b
    b = t
  end
  do return a end
end

function imprimeQuadrado(x)
  print((x * x))
  do return 0 end
end

local function main()
  local i = 0
  local soma = 0
  local ok = false
  local soma_total = 0
  i = 1
  soma = 0
  while (i < 11) do
    soma = (soma + i)
    i = (i + 1)
  end
  print(soma)
  print(fatorial(5))
  print(fib(10))
  ok = ehPar(soma)
  print(ok)
  if (ok == false) then
    print(1)
  end
  i = 0
  repeat
    i = (i + 1)
    imprimeQuadrado(i)
  until not (i < 3)
  soma_total = (soma + mdc(48, 18))
  print(soma_total)
  if ((soma > 50) and (soma < 100)) then
    print(100)
  end
  if ((soma < 0) or (soma == 55)) then
    print(200)
  end
  print((2.5E2 + 1.5))
  print(((7 // 2) * (10 - 4)))
end

main()
