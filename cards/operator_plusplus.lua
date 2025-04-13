local Card = require("cards/card")
local PlusPlusCard = setmetatable({}, {__index = Card})
PlusPlusCard.__index = PlusPlusCard

function PlusPlusCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "op_plusplus", "operator", rarity), PlusPlusCard)
    self.tooltip = "Plus plus Card\n\nApplies the + operator. \nAdds a temporary Add card to your hand."
    return self
end

function PlusPlusCard:play(calculator)
    if not self.disabled then
        local operation = function(firstValue, secondValue)
            return firstValue + secondValue
        end
        calculator:setOperatorMode(operation, "+")

        -- Add a temporary add card to the hand
        local card = GAME:createCard("op_add", self.x, self.y)
        card:setTemporary(true)
        table.insert(GAME.deck.hand, card)
        return true
    end
    return false
end

return PlusPlusCard 