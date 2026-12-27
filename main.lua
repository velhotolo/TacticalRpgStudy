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

local heroi = { x = 2, y = 2 }
local passosMax = 4

local function letraEm(x, y)
    if y < 1 or y > #MAPA or x < 1 or x > #MAPA[y] then return "#" end -- se alguém tentar alcançar fora da borda do mapa, essa função devolve "#" (parede), evitando crash
    return MAPA[y]:sub(x, x)
end
-- transforma {3,5} em texto "3,5" pra usar como etiqueta na tabela
local function chave(x, y) return x .. "," .. y end

-- Breadth-First Search
local function calcularAlcance(ox, oy, maximo)
    local dist = { [chave(ox, oy)] = 0 }  -- quantos passos custa pra chegar
    local fila = { { x = ox, y = oy, p = 0 } } -- casas esperando distribuição
    local i = 1

    while i <= #fila do
        local atual = fila[i]
        i = i + 1
        if atual.p < maximo then
            for _, d in ipairs(VIZINHOS) do
                local nx, ny = atual.x + d[1], atual.y + d[2]
                local k = chave(nx, ny)
                if not dist[k] and letraEm(nx, ny) == "." then
                    dist[k] = atual.p + 1
                    fila[#fila + 1] = { x = nx, y = ny, p = atual.p + 1 }
                end
            end
        end
    end
    return dist, fila
end

function love.mousepressed(mx, my, botao)
    if botao ~= 1 then return end
    local cx = math.floor(mx / LADO) + 1
    local cy = math.floor(my / LADO) + 1
    local dist = calcularAlcance(heroi.x, heroi.y, passosMax)
    -- So anda se o clique caiu dentro da area azul
    if dist[chave(cx, cy)] then
        heroi.x, heroi.y = cx, cy
    end
end


local function podePisar(x, y) -- retorna true só se a letra for .
    return letraEm(x, y) == "."
end

function love.keypressed(tecla)
    -- calcular o destino antes de mexer o personagem
    local nx, ny = heroi.x, heroi.y
    if tecla == "w" or tecla == "up" then ny = ny - 1 end
    if tecla == "s" or tecla == "down" then ny = ny + 1 end
    if tecla == "a" or tecla == "left" then ny = ny -1 end
    if tecla == "d" or tecla == "right" then nx = nx + 1 end

    if podePisar(nx, ny) then
        heroi.x, heroi.y = nx, ny
    end
end


function love.draw()
    for y = 1, #MAPA do
        for x = 1, #MAPA[y] do
            love.graphics.setColor(COR[letraEm(x, y)])
            love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO - 2)
        end
    end
    -- pinta de azul area afetada
    local _, casas = calcularAlcance(heroi.x, heroi.y, passosMax)
    for _, c in ipairs(casas) do
        love.graphics.setColor(0.20, 0.55, 0.95, 0.40)
        love.graphics.rectangle("fill", (c.x - 1) * LADO, (c.y - 1) * LADO, LADO - 2, LADO -2)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print(c.p, (c.x - 1) * LADO + 6, (c.y - 1) * LADO + 4)
    end

    love.graphics.setColor(0.25, 0.60, 0.95)
    love.graphics.circle("fill", (heroi.x - 0.5) * LADO, (heroi.y - 0.5) * LADO, 16)

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Clique numa casa azul para andar. Teclas 1-9 mudam o alcance (" .. passosMax .. ").", 12, 200)
end
