local Module = require("modules/module")
local AdderalModule = setmetatable({}, {__index = Module})
AdderalModule.__index = AdderalModule

function AdderalModule.new(id, x, y)
    local self = setmetatable(Module.new(id, x, y, "module_adderal"), AdderalModule)
    
    self.tooltip = "Adderal Module\n\nDouble the calculators value when you play a plus operator"
    return self
end

function AdderalModule:onCardPlayed(card)
    print("Adderal Module:onCardPlayed " .. card.id)
    -- if the last cards played were a number and a division card, divide the target number by the same amount
    if card.id == "op_add"
    or card.id == "op_plus1"
    or card.id == "op_plusplus" then
        local doubleValue = GAME.calculator:getResult() * 2
        GAME.calculator:clear()
        GAME.calculator:addInput(doubleValue)

        local operation = function(firstValue, secondValue)
            return firstValue + secondValue
        end
        GAME.calculator:setOperatorMode(operation, "+")
    end
end

return AdderalModule 