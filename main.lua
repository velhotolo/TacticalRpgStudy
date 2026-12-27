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

local heroi = { x = 2, y = 2 }

local function letraEm(x, y)
    if y < 1 or y > #MAPA or x < 1 or x > #MAPA[y] then return "#" end -- se alguém tentar alcançar fora da borda do mapa, essa função devolve "#" (parede), evitando crash
    return MAPA[y]:sub(x, x)
end

-- line of sight
-- se um passo bater numa parede "#", a visão pode estar obstruída
-- água ~ não tampa visão

local function temVisao(x0, y0, x1, y1)
    local passos = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 4
    if passos == 0 then return true end
    for i = 1, passos - 1 do
        local t = i / passos
        local x = math.floor(x0 + (x1 - x0) * t + 0.5)
        local y = math.floor(y0 + (y1 - y0) * t + 0.5)
        if (x ~= x0 or y ~= y0) and (x ~= x1 or y ~= y1) then
            if letraEm(x, y) == "#" then return false end
        end
    end
    return true
end

function love.mousepressed(mx, my, botao)
    if botao ~= 1 then return end
    local cx = math.floor(mx / LADO) + 1
    local cy = math.floor(my / LADO) + 1
    if letraEm(cx, cy) == "." then heroi.x, heroi.y = cx, cy end
end

function love.draw()
    for y = 1, #MAPA do
        for x = 1, #MAPA[y] do
            love.graphics.setColor(COR[letraEm(x, y)])
            love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO - 2)
            -- Pinta de amarelo tudo que o heroi enxerga
            if letraEm(x, y) ~= "#" and temVisao(heroi.x, heroi.y, x, y) then
                love.graphics.setColor(0.95, 0.85, 0.25, 0.35)
                love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO -
                        2)
            end
        end
    end
    love.graphics.setColor(0.25, 0.60, 0.95)
    love.graphics.circle("fill", (heroi.x - 0.5) * LADO, (heroi.y - 0.5) * LADO, 16)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Amarelo = o que o heroi enxerga. Clique no chao para mover ele.", 12, #MAPA * LADO + 12)
end
