local Card = require("cards/card")
local FacultyCard = setmetatable({}, {__index = Card})
FacultyCard.__index = FacultyCard

function FacultyCard.new(id, x, y, rarity)
    local self = setmetatable(Card.new(id, x, y, "mod_faculty", "modifier", rarity), FacultyCard)
    self.type = "modifier"
    self.tooltip = "Faculty Card\n\nComputes and sets calculator to the factorial of the current value."
    return self
end

function FacultyCard:play(calculator)
    Card.play(self)

    if not self.disabled then
        local currentValue = calculator.currentValue

        local facultyValue = 1
        for i = 1, currentValue do
            if facultyValue == math.huge then
                break
            end
            facultyValue = facultyValue * i
        end
        calculator:clear()
        calculator:addInput(facultyValue)
        return true
    end
    return false
end

return FacultyCard 