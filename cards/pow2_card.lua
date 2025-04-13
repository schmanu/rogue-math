local Card = require("cards/card")
local PowerOf2Card = setmetatable({}, {__index = Card})
PowerOf2Card.__index = PowerOf2Card

function PowerOf2Card.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "num_pow2", "number", rarity), PowerOf2Card)
    self.type = "number"
    self.tooltip = "Number Square Card\n\nDoubles its value for every card played this turn."
    self.valueModifier = 2
    self.value = 0
    return self
end

function PowerOf2Card:setModifier(modifier)
    self.valueModifier = modifier
end

function PowerOf2Card:play(calculator)
    Card.play(self)
    if not self.disabled then
        local currentValue = self.valueModifier ^ (GAME.stats.round.cardsPlayed + 1)
        calculator:addInput(tostring(currentValue))
        return true
    end
    return false
end



function PowerOf2Card:draw()
    Card.draw(self)

    local currentValue = self.valueModifier ^ (GAME.stats.round.cardsPlayed + 1)


    love.graphics.push()
    self:translateGraphics()

    love.graphics.setColor(0, 1, 0)
    if (self.valueModifier > 0) then
        love.graphics.printf("=" ..currentValue, self.drawX + 56, self.drawY + 32, self.width - 56, "left")
    end

    love.graphics.pop()
end


return PowerOf2Card 