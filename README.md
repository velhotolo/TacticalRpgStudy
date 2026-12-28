# Estudo de Engine Tática (Lua + LÖVE 11.5)

![Lua](https://img.shields.io/badge/Lua-5.1%20%2F%20LuaJIT-2C2D72?style=for-the-badge&logo=lua&logoColor=white)
![LÖVE](https://img.shields.io/badge/L%C3%96VE-11.5-EA316E?style=for-the-badge&logo=love&logoColor=white)
![Status](https://img.shields.io/badge/Status-Em%20Estudo-2EA043?style=for-the-badge)

Repositório pessoal de estudos sobre os fundamentos de **RPG Tático em grade**, feito do zero em **Lua** com **LÖVE 11.5**.

A ideia aqui não é fazer um motor gigante nem reinventar a roda — é entender de verdade, passo a passo e sem atalhos mágicos, como funcionam as peças básicas de um jogo tático: grade, colisão, alcance de movimento, linha de visão, turnos e IA simples.

---

## The road so far

O que foi praticado:

1. Desenho da grade/tabuleiro a partir de um mapa em texto |
2. Movimento em grade e checagem de colisão antes de mover |
3. Cálculo de alcance de movimento com **BFS** (contornando obstáculos) |
4. **Linha de visão** (raycast/interpolação simples) |
5. Sistema de turnos, **Pontos de Ação (PA)** e combate básico |
---

## Como rodar

Você só precisa ter o **[LÖVE 11.5](https://love2d.org/)** instalado.

Clone o repositório e rode qualquer passo pelo terminal:

```bash
git clone [https://github.com/SEU-USUARIO/SEU-REPOSITORIO.git](https://github.com/SEU-USUARIO/SEU-REPOSITORIO.git)
cd SEU-REPOSITORIO

love .
