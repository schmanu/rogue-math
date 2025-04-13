local Card = require("cards/card")
local InverseCard = setmetatable({}, {__index = Card})
InverseCard.__index = InverseCard

function InverseCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "mod_inverse", "modifier", rarity), InverseCard)
    self.type = "modifier"
    self.tooltip = "Inverse Card\n\nTurns the current number into its reciprocal (1/x)"
    return self
end

function InverseCard:play(calculator)
    if not self.disabled then
        -- Get the current display value
        local currentValue = calculator:getResult()
        -- Convert to number and double it
        if currentValue then
            -- Clear the display and add the doubled value
            calculator:clear()
            calculator:addInput(1 / currentValue)
            return true
        end
    end
    return false
end

return InverseCard 