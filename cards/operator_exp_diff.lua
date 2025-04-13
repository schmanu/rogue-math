local Card = require("cards/card")
local ExpDiffCard = setmetatable({}, {__index = Card})
ExpDiffCard.__index = ExpDiffCard

function ExpDiffCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "op_exp_diff", "operator", rarity), ExpDiffCard)
    self.tooltip = "Exponential difference Card\n\nApplies x ^ (y - x)"
    return self
end

function ExpDiffCard:play(calculator)
    if not self.disabled then
        local operation = function(firstValue, secondValue)
            return firstValue ^ (secondValue - firstValue)
        end
        calculator:setOperatorMode(operation, "^")

        return true
    end
    return false
end

return ExpDiffCard 