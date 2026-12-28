local MAPA = {
    "############",
    "#..........#",
    "#..##......#",
    "#..##...#..#",
    "#.......#..#",
    "#....~..#..#",
    "#....~.....#",
    "############",
}

local LADO = 48 -- cada casa tem 48 pixels

local COR = {
    ["#"] = { 0.16, 0.18, 0.24 }, -- parede
    ["."] = { 0.26, 0.32, 0.28 }, -- chao
    ["~"] = { 0.16, 0.40, 0.68 }, -- agua
}
local VIZINHOS = { {1,0}, {-1,0}, {0,1}, {0,-1} }

local heroi = { nome = "Algo", x = 2, y = 4, hp = 20, hpMax = 20, pa = 5, paMax = 5, atk = 6, alcance = 3 }
local inimigo = { nome = "Orc", x = 8, y = 4, hp = 18, hpMax = 18, vivo = true, pa = 4, paMax = 4, atk = 3, alcance = 2 }
local aviso = "Clique azul para andar (1 PA/casa) ou no Orc para atacar (3 PA). Espaco = novo turno."


local function letraEm(x, y)
    if y < 1 or y > #MAPA or x < 1 or x > #MAPA[y] then return "#" end -- se alguém tentar alcançar fora da borda do mapa, essa função devolve "#" (parede), evitando crash
    return MAPA[y]:sub(x, x)
end
local function chave(x, y) return x .. "," .. y end
local function distancia(x1, y1, x2, y2) return math.abs(x1 - x2) + math.abs(y1 - y2) end

local function temVisao(x0, y0, x1, y1)
    local passos = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 4
    if passos == 0 then return true end
    for i = 1, passos - 1 do
        local t = i / passos
        local x = math.floor(x0 + (x1 - x0) * t + 0.5)
        local y = math.floor(y0 + (y1 - y0) * t + 0.5)
        if (x ~= x0 or y ~= y0) and (x ~= x1 or y ~= y1) and letraEm(x, y) == "#" then
            return false
        end
    end
    return true
end

local function calcularAlcance(ox, oy, maximo)
    local dist = { [chave(ox, oy)] = 0 }
    local fila = { { x = ox, y = oy, p = 0 } }
    local i = 1
    while i <= #fila do
        local atual = fila[i]; i = i + 1
        if atual.p < maximo then
            for _, d in ipairs(VIZINHOS) do
                local nx, ny = atual.x + d[1], atual.y + d[2]
                local k = chave(nx, ny)
                local bloqueadoPorOrc = inimigo.vivo and nx == inimigo.x and ny == inimigo.y
                if not dist[k] and letraEm(nx, ny) == "." and not bloqueadoPorOrc then
                    dist[k] = atual.p + 1
                    fila[#fila + 1] = { x = nx, y = ny, p = atual.p + 1 }
                end
            end
        end
    end
    return dist, fila
end

function love.keypressed(tecla)
    if tecla == "space" then
        heroi.pa = heroi.paMax
        aviso = "Novo turno! PA recarregados para " .. heroi.pa .. "."
    end
end

function love.mousepressed(mx, my, botao)
    if botao ~= 1 then return end
    local cx = math.floor(mx / LADO) + 1
    local cy = math.floor(my / LADO) + 1
    -- 1. Clicou no inimigo? Tenta atacar
    if inimigo.vivo and cx == inimigo.x and cy == inimigo.y then
        if heroi.pa < 3 then aviso = "Sem PA! Precisa de 3 PA (aperte Espaco)." return end
        if distancia(heroi.x, heroi.y, inimigo.x, inimigo.y) > heroi.alcance then
            aviso = "Orc longe demais! Alcance maximo: " .. heroi.alcance .. " casas." return
        end
        if not temVisao(heroi.x, heroi.y, inimigo.x, inimigo.y) then
            aviso = "Tem uma parede na frente!" return
        end
        heroi.pa = heroi.pa - 3
        inimigo.hp = math.max(0, inimigo.hp - heroi.atk)
        if inimigo.hp == 0 then
            inimigo.vivo = false
            aviso = "Orc derrotado! Vitoria!"
        else
            aviso = "Bateu no Orc! -" .. heroi.atk .. " HP (sobraram " .. inimigo.hp .. ")."
        end
        return
    end
    -- 2. Clicou no chao? Anda e desconta os PA
    local dist = calcularAlcance(heroi.x, heroi.y, heroi.pa)
    local custo = dist[chave(cx, cy)]
    if custo and custo > 0 then
        heroi.x, heroi.y = cx, cy
        heroi.pa = heroi.pa - custo
        aviso = "Andou " .. custo .. " casas. Restam " .. heroi.pa .. " PA."
    end
end
function love.draw()
    for y = 1, #MAPA do
        for x = 1, #MAPA[y] do
            love.graphics.setColor(COR[letraEm(x, y)])
            love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO - 2)
        end
    end
    local _, casas = calcularAlcance(heroi.x, heroi.y, heroi.pa)
    for i = 2, #casas do
        love.graphics.setColor(0.20, 0.55, 0.95, 0.35)
        love.graphics.rectangle("fill", (casas[i].x - 1) * LADO, (casas[i].y - 1) * LADO, LADO -
                2, LADO - 2)
    end
    love.graphics.setColor(0.25, 0.60, 0.95)
    love.graphics.circle("fill", (heroi.x - 0.5) * LADO, (heroi.y - 0.5) * LADO, 16)
    if inimigo.vivo then
        love.graphics.setColor(0.88, 0.28, 0.28)
        love.graphics.circle("fill", (inimigo.x - 0.5) * LADO, (inimigo.y - 0.5) * LADO, 16)
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(string.format("Aldo HP: %d/%d | PA: %d/%d", heroi.hp, heroi.hpMax,
        heroi.pa, heroi.paMax), 12, 400)
    love.graphics.print(string.format("Orc HP: %d/%d", inimigo.hp, inimigo.hpMax), 12, 422)
    love.graphics.setColor(0.98, 0.84, 0.30)
    love.graphics.print(aviso, 12, 452)
end
