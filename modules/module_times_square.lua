local Module = require("modules/module")
local TimesSquareModule = setmetatable({}, {__index = Module})
TimesSquareModule.__index = TimesSquareModule

function TimesSquareModule.new(id, x, y)
    local self = setmetatable(Module.new(id, x, y, "module_times_square"), TimesSquareModule)
    
    self.tooltip = "Times square module\n\nWhenever you multiply, square the result"
    return self
end

function TimesSquareModule:onCardPlayed(card)
    if card.type == "number" then
        -- search for last played operator card
        for i = #GAME.stats.round.lastCardsPlayed, 1, -1 do
            if GAME.stats.round.lastCardsPlayed[i].type == "operator" then
                -- if the operator is a multiply, square the result
                if GAME.stats.round.lastCardsPlayed[i].id == "op_mul" then
                    local squareValue = GAME.calculator:getResult() * GAME.calculator:getResult()
                    GAME.calculator:clear()
                    GAME.calculator:addInput(squareValue)
                end
                -- break after the last operator card
            break
            end
        end
    end

    -- double card technically also multiplies. So lets add some synergy
    if card.id == "mod_double" then
        local squareValue = GAME.calculator:getResult() * GAME.calculator:getResult()
        GAME.calculator:clear()
        GAME.calculator:addInput(squareValue)
    end
end

return TimesSquareModule 