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
    ["-"] = { 0.16, 0.40, 0.68 },
}

function love.draw()
    for y = 1, #MAPA do
        for x = 1, #MAPA[y] do
            local letra = MAPA[y]:sub(x, x) -- pega uma única letra na linha y, coluna x
            love.graphics.setColor(COR[letra])
            love.graphics.rectangle("fill", (x - 1) * LADO, (y - 1) * LADO, LADO - 2, LADO -2) -- deixa um espaço de 2 pixels entre os quadrados, formando uma grade
        end
    end
end
