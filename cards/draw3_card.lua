local Card = require("cards/card")
local Draw3Card = setmetatable({}, {__index = Card})
Draw3Card.__index = Draw3Card

function Draw3Card.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "sp_draw3", "special", rarity), Draw3Card)
    self.type = "special"  -- New type for special cards
    self.tooltip = "Draw 3 Card\n\nDraws 3 cards from the deck"
    return self
end

function Draw3Card:play(calculator, game)
    if not self.disabled then
        game:drawNewCards(3)
        return true
    end
    return false
end

return Draw3Card 