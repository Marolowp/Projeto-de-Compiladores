-- Codigo gerado pelo compilador Lugosi -> Lua

local ehPrimo, potencia, ehParRec, ehImparRec, proximo, passosCollatz, maximo, escolhe

function ehPrimo(n)
  local d = 0
  if (n < 2) then
    do return false end
  end
  d = 2
  while ((d * d) < (n + 1)) do
    if (((n // d) * d) == n) then
      do return false end
    end
    d = (d + 1)
  end
  do return true end
end

function potencia(base, exp)
  local r = 0
  r = 1
  repeat
    r = (r * base)
    exp = (exp - 1)
  until not (exp > 0)
  do return r end
end

function ehParRec(n)
  if (n == 0) then
    do return true end
  end
  do return ehImparRec((n - 1)) end
end

function ehImparRec(n)
  if (n == 0) then
    do return false end
  end
  do return ehParRec((n - 1)) end
end

function proximo(n)
  if (((n // 2) * 2) == n) then
    do return (n // 2) end
  end
  do return ((3 * n) + 1) end
end

function passosCollatz(n)
  local p = 0
  p = 0
  repeat
    n = proximo(n)
    p = (p + 1)
  until not (n > 1)
  do return p end
end

function maximo(a, b)
  if (a > b) then
    do return a end
  end
  do return b end
end

function escolhe(c, a, b)
  if c then
    do return a end
  end
  do return b end
end

local function main()
  local n = 0
  local limite = 0
  local passos = 0
  local achou = false
  local end_ = false
  limite = 30
  n = 2
  while (n < limite) do
    if ehPrimo(n) then
      print(n)
    end
    n = (n + 1)
  end
  print(potencia(2, 10))
  print(passosCollatz(27))
  print(ehParRec(10))
  print(ehImparRec(7))
  print(ehParRec(7))
  achou = (ehPrimo(13) and (13 > 10))
  print(achou)
  end_ = ((achou == false) or (maximo(3, 9) == 9))
  print(end_)
  n = 5
  repeat
    n = (n - 2)
    print(n)
  until not (n > 0)
  print(escolhe(true, 11, 22))
  print(escolhe(false, 11, 22))
  print(((1 + 2) * ((3 + 4) - (10 // 5))))
end

main()
