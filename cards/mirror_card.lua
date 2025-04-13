local Card = require("cards/card")
local MirrorCard = setmetatable({}, {__index = Card})
MirrorCard.__index = MirrorCard

function MirrorCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "mod_mirror", "modifier", rarity), MirrorCard)
    self.type = "modifier"
    self.tooltip = "Mirror Card\n\nConcatenates the current number with its reverse (e.g. 123 -> 123321)"
    return self
end

function MirrorCard:play(calculator)
    if not self.disabled then
        -- Get the current display value
        local currentValue = calculator:getResult()
        calculator:clear()
        -- Split into integer and decimal parts using math operations
        local intPart = math.floor(currentValue)
        local decPart = tostring(currentValue - intPart)
        
        -- Mirror the integer part using mod 10
        local num = intPart
        local mirror = ""
        local temp = num
        while temp > 0 do
            local digit = temp % 10
            mirror = mirror .. digit
            temp = math.floor(temp / 10)
        end
        
        -- Combine original and mirrored parts
        local result = num .. mirror
        if decPart ~= "0" then
            -- If there was a decimal, include it and its mirror
            local decMirror = decPart:reverse()
            result = result .. decPart.sub(1) .. decMirror:sub(2) -- Skip the extra decimal point
        end
        
        calculator:addInput(tonumber(result))
        return true
    end
    return false
end

return MirrorCard 