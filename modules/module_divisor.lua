local Module = require("modules/module")
local DivisorModule = setmetatable({}, {__index = Module})
DivisorModule.__index = DivisorModule

function DivisorModule.new(id, x, y)
    local self = setmetatable(Module.new(id, x, y, "module_divisor"), DivisorModule)
    
    self.tooltip = "Divisor Module\n\nWhen dividing a number, divide the target number by the same amount."
    return self
end

function DivisorModule:onCardPlayed(card)
    -- if the last cards played were a number and a division card, divide the target number by the same amount
    if #GAME.stats.round.lastCardsPlayed >= 2 
    and string.sub(GAME.stats.round.lastCardsPlayed[#GAME.stats.round.lastCardsPlayed].id, 1, 4) == "num_" 
    and GAME.stats.round.lastCardsPlayed[#GAME.stats.round.lastCardsPlayed-1].id == "op_div" then
        GAME.state.targetNumber = GAME.state.targetNumber / GAME.stats.round.lastCardsPlayed[#GAME.stats.round.lastCardsPlayed].value
    end
end

return DivisorModule 