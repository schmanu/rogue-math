local Module = require("modules/module")
local PowerOfTwoModule = setmetatable({}, {__index = Module})
PowerOfTwoModule.__index = PowerOfTwoModule

function PowerOfTwoModule.new(id, x, y)
    local self = setmetatable(Module.new(id, x, y, "module_power_of_two"), PowerOfTwoModule)
    
    self.tooltip = "Hip two be squared\n\nIf your end of day score is a power of two, square it."
    return self
end

function PowerOfTwoModule:onEndOfTurn()
    -- if the end of day score is a power of two, double it
    local currentValue = GAME.calculator:getResult()
    if 2 ^ math.floor(math.log(currentValue, 2) + 0.5) == currentValue then
        GAME.calculator:clear()
        GAME.calculator:addInput(currentValue * currentValue)
    end
end

return PowerOfTwoModule 