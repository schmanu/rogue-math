local Card = require("cards/card")
local HexCard = setmetatable({}, {__index = Card})
HexCard.__index = HexCard

function HexCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "mod_hex", "modifier", rarity), HexCard)
    self.type = "modifier" 
    self.tooltip = "Hex Card\n\nInterprets your number as hexadecimal to create a larger decimal value."
    return self
end

function HexCard:play(calculator)
    if not self.disabled then
        -- Get the current display value
        local currentValue = calculator.currentValue
        if currentValue ~= "" then
            -- Convert to number
            -- Clear the display and add the reversed value
            calculator:clear()
            -- Split into integer and decimal parts using math operations
            local intPart = math.floor(currentValue)
            local decPart = currentValue - intPart
            
            -- Convert integer part to hex
            local intValue = tonumber(intPart, 16) or 0
            
            -- Convert decimal part to hex if it exists
            local decValue = 0
            if decPart ~= "" then
                decValue = tonumber(decPart, 16) or 0
            end
            
            -- Combine the parts
            calculator:addInput(tonumber(intValue .. "." .. decValue))
            return true
        end
    end
    return false
end

return HexCard