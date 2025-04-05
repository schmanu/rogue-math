local Assets = require("assets")

local Achievements = {}
Achievements.__index = Achievements

function Achievements.new()

    local self = setmetatable({}, Achievements)
    
    -- Store all achievements

    self.x = 512 - 200
    self.y = 16
    self.achievements = {
        {
            id = "survive_5_days",
            name = "Survivor",
            description = "Survive 5 days in the game",
            isConditionMet = function()
                return GAME.state.level >= 5 and GAME.state.gameState == "levelComplete"
            end
        }
    }
    
    -- Store unlocked achievements
    self.unlocked = {}
    
    -- Animation state
    self.animation = {
        active = false,
        progress = 0,
        duration = 5,  -- seconds
        elapsed = 0
    }
    
    return self
end

function Achievements:update(dt)
    -- Check for new achievements
    for _, achievement in ipairs(self.achievements) do
        if not self.unlocked[achievement.id] and achievement.isConditionMet() then
            self.unlocked[achievement.id] = true
            self:startAnimation(achievement)
        end
    end
    
    -- Update animation if active
    if self.animation.active then
        self.animation.elapsed = self.animation.elapsed + dt
        if self.animation.elapsed <= 0.5 then
            -- Fade in
            self.animation.progress = self.animation.elapsed / 0.5
        elseif self.animation.elapsed >= self.animation.duration - 0.5 then
            -- Fade out
            self.animation.progress = (self.animation.duration - self.animation.elapsed) / 0.5
        else
            -- Fully visible
            self.animation.progress = 1
        end
        
        if self.animation.elapsed >= self.animation.duration then
            self.animation.active = false
        end
    end
end

function Achievements:startAnimation(achievement)
    self.animation.active = true
    self.animation.elapsed = 0
    self.animation.progress = 0
    self.currentAchievement = achievement
end

function Achievements:draw()
    -- Draw achievement popup if active
    if self.animation.active then
        local alpha = self.animation.progress
        
        -- Draw background
        love.graphics.setColor(0, 0, 0, 0.8 * alpha)
        love.graphics.rectangle("fill", self.x, self.y, 384 + 32, 128 + 32)
        
        -- Draw achievement sprite
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.draw(Assets.achievementSprite, self.x + 16, self.y + 16)
        
        -- Draw text
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.printf("Achievement Unlocked!", self.x + 100 + 48, self.y + 32, 280, "left")
        love.graphics.setColor(Assets.colors.green.dark[1], Assets.colors.green.dark[2], Assets.colors.green.dark[3], alpha)
        love.graphics.printf(self.currentAchievement.name, self.x + 100 + 48, self.y + 80, 280, "left")

        -- Draw description in half size
        love.graphics.setColor(1, 1, 1, alpha)  
        love.graphics.printf(self.currentAchievement.description, self.x + 100 + 48, self.y + 112, 280, "left", 0, 0.75, 0.75)

    end
end

function Achievements:drawMenu()
    -- Draw title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Achievements", self.x, self.y - 50, 400, "center")
    
    -- Draw achievements
    for i, achievement in ipairs(self.achievements) do
        local isUnlocked = self.unlocked[achievement.id]
        
        -- Draw achievement background
        if isUnlocked then
            love.graphics.setColor(0.2, 0.8, 0.2)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
        end
        love.graphics.rectangle("fill", self.x, self.y + (i-1) * 60, 400, 50)
        
        -- Draw achievement text
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(achievement.name, self.x + 20, self.y + (i-1) * 60 + 15, 360, "left")
    end
end

return Achievements 