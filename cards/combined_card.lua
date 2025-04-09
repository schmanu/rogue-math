local Card = require("cards/card")
local Assets = require("assets")

local CombinedCard = setmetatable({}, {__index = Card})
CombinedCard.__index = CombinedCard

function CombinedCard.new(firstSprite, secondSprite, x, y, playEffect, cardType)
    local self = setmetatable(Card.new("combined", x, y, firstSprite, cardType), CombinedCard)
    self.playEffect = playEffect
    self.firstSprite = firstSprite
    self.secondSprite = secondSprite
    self.firstHalf = love.graphics.newQuad(0, 0, 64, 192, Assets.cardSprites[firstSprite])
    self.secondHalf = love.graphics.newQuad(64, 0, 64, 192, Assets.cardSprites[secondSprite])

    self.type = "modifier"  -- New type for special cards
    self.tooltip = "Combined Card:\n\nHas a combined effect depending on the cards it consists of."
    return self
end

function CombinedCard:play(calculator)
    if not self.disabled then
       self.playEffect(calculator)
       return true
    end
    return false
end

function CombinedCard:drawCardFront()
    local middle = self.drawX + 64
    local stepSize = 16

    love.graphics.draw(Assets.cardSprites[self.firstSprite], self.firstHalf, self.drawX, self.drawY)
    love.graphics.draw(Assets.cardSprites[self.secondSprite], self.secondHalf, self.drawX + 64, self.drawY)
    love.graphics.setColor(0, 0, 0)
    love.graphics.line(
        middle, self.drawY, 
        middle + 4, self.drawY + stepSize, 
        middle - 4, self.drawY + stepSize * 2,
        middle, self.drawY + stepSize * 3,
        middle + 4, self.drawY + stepSize * 4,
        middle - 4, self.drawY + stepSize * 5,
        middle, self.drawY + stepSize * 6,
        middle + 4, self.drawY + stepSize * 7,
        middle - 4, self.drawY + stepSize * 8,
        middle, self.drawY + stepSize * 9,
        middle + 4, self.drawY + stepSize * 10,
        middle - 4, self.drawY + stepSize * 11,
        middle, self.drawY + 192
    )
    love.graphics.setColor(1, 1, 1)
end

return CombinedCard 