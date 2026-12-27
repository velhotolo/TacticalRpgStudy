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
    -- Desenha o heroi no centro da casa dele
    love.graphics.setColor(0.25, 0.60, 0.95)
    love.graphics.circle("fill", (heroi.x - 0.5) * LADO, (heroi.y - 0.5) * LADO, 16) -- acha o centro da casa pra desenhar o círculo no meio

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Use WASD ou setas para andar.", 12, 200)
end
