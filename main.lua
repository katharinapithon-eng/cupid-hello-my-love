

local fogos = {}
local fonte

local SUBIDA, EXPLOSAO, VIRAR, FIM = 0.8, 1.8, 3.2, 7.0

local function suave(t)
  t = math.max(0, math.min(1, t))
  return t * t * (3 - 2 * t)
end

local function novoFogo(x, y)
  local f = { x = x, y = y, idade = 0, particulas = {} }
  local total = 700
  for i = 1, total do
    -- ponto em uma esfera (a explosao)
    local u = love.math.random() * 2 - 1
    local a = love.math.random() * math.pi * 2
    local r = math.sqrt(1 - u * u)
    local raio = 170 + love.math.random() * 50

    -- ponto em um coracao com volume (3D)
    local t = love.math.random() * math.pi * 2
    local s = math.sqrt(love.math.random())
    if i <= total / 2 then s = 1 end -- metade forma o contorno
    local hx = 16 * math.sin(t) ^ 3
    local hy = 13 * math.cos(t) - 5 * math.cos(2 * t)
             - 2 * math.cos(3 * t) - math.cos(4 * t)
    local hz = (love.math.random() * 2 - 1) * 5 * math.sqrt(1 - s * s * 0.9)

    f.particulas[i] = {
      ex = r * math.cos(a) * raio, ey = u * raio, ez = r * math.sin(a) * raio,
      hx = hx * s * 12, hy = -hy * s * 12, hz = hz * 12,
      verde = love.math.random() * 0.5,
      azul = 0.2 + love.math.random() * 0.5,
      brilho = love.math.random() * math.pi * 2,
    }
  end
  table.insert(fogos, f)
end

function love.load()
  love.window.setTitle("Fogos de artifício")
  love.window.setMode(900, 700, { resizable = true, msaa = 4 })
  fonte = love.graphics.newFont(32)
end

function love.update(dt)
  for i = #fogos, 1, -1 do
    fogos[i].idade = fogos[i].idade + dt
    if fogos[i].idade > FIM then table.remove(fogos, i) end
  end
end

local function desenharFogo(f)
  local largura, altura = love.graphics.getDimensions()

  -- foguete subindo
  if f.idade < SUBIDA then
    local p = 1 - (1 - f.idade / SUBIDA) ^ 2
    local y = altura + (f.y - altura) * p
    local x = largura / 2 + (f.x - largura / 2) * p
    love.graphics.setColor(1, 0.85, 0.4)
    love.graphics.circle("fill", x, y, 4)
    love.graphics.setColor(1, 0.5, 0.1, 0.4)
    love.graphics.line(x, y, x, y + 40 * (1 - p) + 8)
    return
  end

  local t = f.idade - SUBIDA
  local abrir = 1 - (1 - math.min(1, t / (EXPLOSAO - SUBIDA))) ^ 3
  local virar = suave((f.idade - EXPLOSAO) / (VIRAR - EXPLOSAO))
  local apagar = 1 - suave((f.idade - 5.5) / (FIM - 5.5))
  local queda = math.max(0, f.idade - 5.5) ^ 2 * 40

  local giro = math.sin(t * 1.3) * 0.6
  local cosg, sing = math.cos(giro), math.sin(giro)
  local pulso = 1 + math.sin(t * 6) * 0.04 * virar

  for _, p in ipairs(f.particulas) do
    local x = p.ex * abrir + (p.hx * pulso - p.ex * abrir) * virar
    local y = p.ey * abrir + (p.hy * pulso - p.ey * abrir) * virar
    local z = p.ez * abrir + (p.hz * pulso - p.ez * abrir) * virar

    -- rotacao e perspectiva 3D
    local rx = x * cosg - z * sing
    local rz = x * sing + z * cosg
    local escala = 600 / (600 + rz)
    local tx = f.x + rx * escala
    local ty = f.y + y * escala + queda

    local cintila = 0.75 + 0.25 * math.sin(t * 10 + p.brilho)
    local alfa = apagar * cintila
    love.graphics.setColor(1, p.verde, p.azul, alfa * 0.2)
    love.graphics.circle("fill", tx, ty, 5 * escala)
    love.graphics.setColor(1, p.verde + 0.3, p.azul + 0.2, alfa)
    love.graphics.circle("fill", tx, ty, 1.8 * escala)
  end
end

function love.draw()
  love.graphics.clear(0.02, 0.02, 0.07)
  love.graphics.setBlendMode("add")
  for _, f in ipairs(fogos) do desenharFogo(f) end
  love.graphics.setBlendMode("alpha")

  local largura, altura = love.graphics.getDimensions()
  local alfa = 0.6 + 0.4 * math.sin(love.timer.getTime() * 3)
  love.graphics.setFont(fonte)
  love.graphics.setColor(1, 1, 1, alfa)
  love.graphics.printf("Clique na tela", 0, altura - 70, largura, "center")
end

function love.mousepressed(x, y, botao)
  if botao == 1 then novoFogo(x, y) end
end
