local FASE = require("fase")

local LADO = 48
local COR = { ["#"] = { 0.16, 0.18, 0.24 }, ["."] = { 0.26, 0.32, 0.28 }, ["~"] = { 0.16, 0.40, 0.68 } }
local VIZINHOS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local mapa, heroi, inimigo, vez, espera, fim, aviso

local function copiar(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

local function reiniciar()
    mapa = FASE.mapa
    heroi = copiar(FASE.heroi); heroi.hp = heroi.hpMax; heroi.pa = heroi.paMax
    inimigo = copiar(FASE.inimigo); inimigo.hp = inimigo.hpMax; inimigo.pa = inimigo.paMax
    vez, espera, fim = "heroi", 0, nil
    aviso = "Sua vez! Clique azul para andar ou no Orc para atacar. Espaco passa a vez."
end

local function letraEm(x, y)
    if y < 1 or y > #mapa or x < 1 or x > #mapa[y] then return "#" end
    return mapa[y]:sub(x, x)
end
local function chave(x, y) return x .. "," .. y end
local function distManhattan(x1, y1, x2, y2) return math.abs(x1 - x2) + math.abs(y1 - y2) end

local function temVisao(x0, y0, x1, y1)
    local passos = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 4
    if passos == 0 then return true end
    for i = 1, passos - 1 do
        local t = i / passos
        local x = math.floor(x0 + (x1 - x0) * t + 0.5)
        local y = math.floor(y0 + (y1 - y0) * t + 0.5)
        if (x ~= x0 or y ~= y0) and (x ~= x1 or y ~= y1) and letraEm(x, y) == "#" then return false end
    end
    return true
end

local function alcance(ox, oy, maximo, bloquear)
    local dist = { [chave(ox, oy)] = 0 }
    local fila = { { x = ox, y = oy, p = 0 } }
    local i = 1
    while i <= #fila do
        local atual = fila[i]; i = i + 1
        if atual.p < maximo then
            for _, d in ipairs(VIZINHOS) do
                local nx, ny = atual.x + d[1], atual.y + d[2]
                local k = chave(nx, ny)
                if not dist[k] and letraEm(nx, ny) == "." and not (bloquear and bloquear(nx, ny)) then
                    dist[k] = atual.p + 1
                    fila[#fila + 1] = { x = nx, y = ny, p = atual.p + 1 }
                end
            end
        end
    end
    return dist, fila
end

-- IA DO INIMIGO
local function turnoInimigo()
    local ateHeroi = alcance(heroi.x, heroi.y, 999)
    local _, casas = alcance(inimigo.x, inimigo.y, inimigo.pa, function(x, y) return x == heroi.x and y == heroi.y end)

    local melhorCasa, menorDist = casas[1], 9999
    for _, c in ipairs(casas) do
        local d = ateHeroi[chave(c.x, c.y)] or 9999
        if d < menorDist then melhorCasa, menorDist = c, d end
    end
    inimigo.x, inimigo.y = melhorCasa.x, melhorCasa.y

    if distManhattan(inimigo.x, inimigo.y, heroi.x, heroi.y) <= inimigo.alcance then
        heroi.hp = math.max(0, heroi.hp - inimigo.atk)
        aviso = "Orc te acertou! -" .. inimigo.atk .. " HP."
        if heroi.hp == 0 then
            fim = "DERROTA! Aperte R para tentar de novo."
            return
        end
    else
        aviso = "Orc avancou! Sua vez."
    end

    vez = "heroi"
    heroi.pa = heroi.paMax
end

function love.load() reiniciar() end

function love.update(dt)
    if fim or vez ~= "inimigo" then return end
    espera = espera + dt
    if espera >= 0.45 then
        espera = 0; turnoInimigo()
    end
end

function love.keypressed(tecla)
    if tecla == "r" then
        reiniciar()
        return
    end
    if fim or vez ~= "heroi" then return end
    if tecla == "space" then
        vez = "inimigo"; aviso = "Vez do Orc..."
    end
end

function love.mousepressed(mx, my, botao)
    if botao ~= 1 or fim or vez ~= "heroi" then return end
    local cx, cy = math.floor(mx / LADO) + 1, math.floor(my / LADO) + 1

    if cx == inimigo.x and cy == inimigo.y then
        if heroi.pa < 3 then
            aviso = "Precisa de 3 PA! Aperte Espaco."
            return
        end
        if distManhattan(heroi.x, heroi.y, inimigo.x, inimigo.y) > heroi.alcance then
            aviso = "Longe demais!"
            return
        end
        if not temVisao(heroi.x, heroi.y, inimigo.x, inimigo.y) then
            aviso = "Parede na frente!"
            return
        end
        heroi.pa = heroi.pa - 3
        inimigo.hp = math.max(0, inimigo.hp - heroi.atk)
        if inimigo.hp == 0 then
            fim = "VITORIA! Aperte R para jogar de novo."
            return
        end
        aviso = "Acertou o Orc! -" .. heroi.atk .. " HP."
    else
        local dist = alcance(heroi.x, heroi.y, heroi.pa, function(x, y) return x == inimigo.x and y == inimigo.y end)
        local custo = dist[chave(cx, cy)]
        if custo and custo > 0 then
            heroi.x, heroi.y = cx, cy
            heroi.pa = heroi.pa - custo
            aviso = "Restam " .. heroi.pa .. " PA."
        end
    end
    if not fim and heroi.pa == 0 then
        vez = "inimigo"; aviso = "Acabaram os PA. Vez do Orc..."
    end
end

function love.draw()
    for y = 1, #mapa do
        for x = 1, #mapa[y] do
            love.graphics.setColor(COR[letraEm(x, y)])
            love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO - 2)
        end
    end

    if not fim and vez == "heroi" then
        local _, casas = alcance(heroi.x, heroi.y, heroi.pa, function(x, y) return x == inimigo.x and y == inimigo.y end)
        for i = 2, #casas do
            love.graphics.setColor(0.20, 0.55, 0.95, 0.35)
            love.graphics.rectangle("fill", (casas[i].x - 1) * LADO, (casas[i].y - 1) * LADO, LADO - 2, LADO - 2)
        end
    end

    love.graphics.setColor(0.25, 0.60, 0.95)
    love.graphics.circle("fill", (heroi.x - 0.5) * LADO, (heroi.y - 0.5) * LADO, 16)
    if inimigo.hp > 0 then
        love.graphics.setColor(0.88, 0.28, 0.28)
        love.graphics.circle("fill", (inimigo.x - 0.5) * LADO, (inimigo.y - 0.5) * LADO, 16)
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print(string.format("%s | Aldo HP: %d/%d  PA: %d/%d | Orc HP: %d/%d",
        FASE.nome, heroi.hp, heroi.hpMax, heroi.pa, heroi.paMax, inimigo.hp, inimigo.hpMax), 12, 400)
    love.graphics.setColor(0.98, 0.84, 0.30)
    love.graphics.print(fim or aviso, 12, 430)
end
