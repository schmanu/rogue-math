local Card = require("cards/card")
local CoshCard = setmetatable({}, {__index = Card})
CoshCard.__index = CoshCard

function CoshCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "mod_cosh", "modifier", rarity), CoshCard)
    self.type = "modifier"
    self.tooltip = "Cosh(x) Card\n\nComputes and sets calculator to the hyperbolic cosine of the current value."
    return self
end

function CoshCard:play(calculator)
    Card.play(self)

    if not self.disabled then
        local currentValue = calculator.currentValue

        local coshValue = math.cosh(currentValue)
        calculator:clear()
        calculator:addInput(coshValue)
        return true
    end
    return false
end

return CoshCard 