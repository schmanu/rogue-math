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
        },
        {
            id = "win_5_games",
            name = "5-Star",
            description = "Win 5 games",
            isConditionMet = function()
                return GAME.stats.global.runsWon >= 5
            end
        },
        {
            id = "win_20_games",
            name = "Genius",
            description = "Win 20 games",
            isConditionMet = function()
                return GAME.stats.global.runsWon >= 20
            end
        },
        {
            id = "lose_5_games",
            name = "Consistency",
            description = "Lose 5 games",
            isConditionMet = function()
                return GAME.stats.global.runsLost >= 5
            end
        },
        {
            id = "valedictorian",
            name = "Valedictorian",
            description = "Win with a grade of A+",
            isConditionMet = function()
                return GAME.game.grade.grade == 16 and GAME.state.gameState == "gameWon"
            end
        },
        {
            id = "graduate",
            name = "Graduate",
            description = "Win with any grade",
            isConditionMet = function()
                return GAME.state.gameState == "gameWon"
            end
        },
        {
            id = "latebloomer",
            name = "Late Bloomer",
            description = "Win with a grade of less than C",
            isConditionMet = function()
                return GAME.game.grade.grade < 9 and GAME.state.gameState == "gameWon"
            end
        },
        {
            id = "infinity",
            name = "Beyond Infinity",
            description = "Reach infinity score",
            isConditionMet = function()
                return GAME.calculator.currentValue == math.huge
            end
        },
        {
            id="chaotic",
            name = "Chaotic",
            description = "Win whilst using the chaos module",
            isConditionMet = function()
                if GAME.state.gameState == "gameWon" then
                    return (GAME.calculator.modules.slot1 ~= nil and GAME.calculator.modules.slot1.id == "chaos") or (GAME.calculator.modules.slot2 ~= nil and GAME.calculator.modules.slot2.id == "chaos")
                end 
                return false
            end
        },
        {
            id="overachiever",
            name = "Overachiever",
            description = "Increase your grade from E- to A+ in one day",
            isConditionMet = function()
                return GAME.game.grade.previousGrade == 1 and GAME.game.grade.grade == 16
            end
        },
        {
            id="numbagoup",
            name = "Numba go up",
            description = "Score an e-score",
            isConditionMet = function()
                return string.find(GAME.calculator.display, "e+") ~= nil or string.find(GAME.calculator.display, "E+") ~= nil
            end
        }
    }
    
    -- Store unlocked achievements
    self.unlocked = {}
    
    -- Animation state
    self.animation = {
        active = false,
        progress = 0,
        duration = 6,  -- seconds
        elapsed = 0
    }

    -- Tooltip state
    self.hoveredAchievement = nil
    self.tooltip = {
        x = 0,
        y = 0,
        width = 400,
        padding = 16
    }

    -- Scrolling state
    self.scroll = {
        offset = 0,
        maxOffset = 0,
        visibleItems = 8,  -- Increased from 6 to 8
        itemHeight = 60,
        scrollbar = {
            width = 10,
            padding = 15  -- Increased from 5 to 15 to move scrollbar further right
        }
    }
    
    return self
end

function Achievements:update(dt)
    -- Check for new achievements
    for _, achievement in ipairs(self.achievements) do
        if not self.unlocked[achievement.id] and achievement.isConditionMet() then
            self.unlocked[achievement.id] = true
            self:startAnimation(achievement)
            GAME:saveGame()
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

    -- Update max scroll offset
    self.scroll.maxOffset = math.max(0, (#self.achievements - self.scroll.visibleItems) * self.scroll.itemHeight)
    self.scroll.offset = math.min(self.scroll.maxOffset, math.max(0, self.scroll.offset))

    -- Check if achievement is being hovered
    local mouseX, mouseY = love.mouse.getPosition()
    self.hoveredAchievement = nil
    
    for i, achievement in ipairs(self.achievements) do
        local achievementY = self.y + (i-1) * self.scroll.itemHeight + 96 - self.scroll.offset
        
        if mouseX >= self.x and 
           mouseX <= self.x + 400 and 
           mouseY >= achievementY and 
           mouseY <= achievementY + 50 then
            if self.unlocked[achievement.id] then
                self.hoveredAchievement = achievement
            end
            break
        end
    end

    -- Update tooltip position
    if self.hoveredAchievement then
        self.tooltip.x = mouseX + 20
        self.tooltip.y = mouseY + 20
        
        -- Keep tooltip on screen
        if self.tooltip.x + self.tooltip.width > love.graphics.getWidth() then
            self.tooltip.x = mouseX - self.tooltip.width - 20
        end
        if self.tooltip.y + 100 > love.graphics.getHeight() then
            self.tooltip.y = mouseY - 100 - 20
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
        love.graphics.rectangle("fill", self.x, self.y, 512 + 32, 128 + 32)
        
        -- Draw achievement sprite
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.draw(Assets.achievementSprite, self.x + 16, self.y + 16)
        
        -- Draw text
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.printf("Achievement Unlocked!", self.x + 100 + 24, self.y + 24, 512 - 88, "left")
        love.graphics.setColor(Assets.colors.green.dark[1], Assets.colors.green.dark[2], Assets.colors.green.dark[3], alpha)
        love.graphics.printf(self.currentAchievement.name, self.x + 100 + 24, self.y + 68, 512 - 88, "left")

        -- Draw description in half size
        love.graphics.setColor(1, 1, 1, alpha)  
        love.graphics.printf(self.currentAchievement.description, self.x + 100 + 24, self.y + 100, (512 - 88) * 1.25, "left", 0, 0.75, 0.75)

    end
end

function Achievements:wheelmoved(x, y)
    if y ~= 0 then
        self.scroll.offset = self.scroll.offset - y * 30  -- Scroll speed
        return true
    end
    return false
end

function Achievements:drawMenu()
    local offsetY = 96
    -- Draw title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Achievements", self.x, self.y - 50 + offsetY, 400, "center")
    
    -- Enable scissor to clip achievements list
    love.graphics.setScissor(self.x, self.y + offsetY, 400, self.scroll.visibleItems * self.scroll.itemHeight)
    
    -- Draw achievements
    for i, achievement in ipairs(self.achievements) do
        local isUnlocked = self.unlocked[achievement.id]
        local achievementY = self.y + (i-1) * self.scroll.itemHeight + offsetY - self.scroll.offset
        
        -- Draw achievement background
        if isUnlocked then
            love.graphics.setColor(0.2, 0.8, 0.2)
        else
            love.graphics.setColor(0.3, 0.3, 0.3)
        end
        love.graphics.rectangle("fill", self.x, achievementY, 400 - self.scroll.scrollbar.width - self.scroll.scrollbar.padding, 50)  -- Adjusted width to account for scrollbar
        
        -- Draw achievement text
        love.graphics.setColor(1, 1, 1)
        if isUnlocked then
            love.graphics.printf(achievement.name, self.x + 20, achievementY + 15, 360 - self.scroll.scrollbar.width - self.scroll.scrollbar.padding, "left")  -- Adjusted width
        else
            love.graphics.printf("???", self.x + 20, achievementY + 15, 360 - self.scroll.scrollbar.width - self.scroll.scrollbar.padding, "left")  -- Adjusted width
        end
    end
    
    -- Disable scissor
    love.graphics.setScissor()

    -- Draw scrollbar if needed
    if self.scroll.maxOffset > 0 then
        local scrollbarHeight = (self.scroll.visibleItems * self.scroll.itemHeight) * 
                              (self.scroll.visibleItems * self.scroll.itemHeight / 
                              (#self.achievements * self.scroll.itemHeight))
        local scrollbarY = self.y + offsetY + 
                         (self.scroll.offset / self.scroll.maxOffset) * 
                         (self.scroll.visibleItems * self.scroll.itemHeight - scrollbarHeight)
        
        -- Draw scrollbar track
        love.graphics.setColor(0.2, 0.2, 0.2)
        love.graphics.rectangle("fill", 
            self.x + 400 - self.scroll.scrollbar.width - self.scroll.scrollbar.padding,
            self.y + offsetY,
            self.scroll.scrollbar.width,
            self.scroll.visibleItems * self.scroll.itemHeight)
        
        -- Draw scrollbar thumb
        love.graphics.setColor(0.4, 0.4, 0.4)
        love.graphics.rectangle("fill", 
            self.x + 400 - self.scroll.scrollbar.width - self.scroll.scrollbar.padding,
            scrollbarY,
            self.scroll.scrollbar.width,
            scrollbarHeight)
    end

    -- Draw tooltip if hovering over an unlocked achievement
    if self.hoveredAchievement then
        -- Draw tooltip background
        love.graphics.setColor(0, 0, 0, 0.9)
        love.graphics.rectangle("fill", 
            self.tooltip.x, 
            self.tooltip.y, 
            self.tooltip.width, 
            100)
        
        -- Draw tooltip border
        love.graphics.setColor(0.2, 0.8, 0.2)
        love.graphics.rectangle("line", 
            self.tooltip.x, 
            self.tooltip.y, 
            self.tooltip.width, 
            100)
        
        -- Draw achievement description
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf(self.hoveredAchievement.description,
            self.tooltip.x + self.tooltip.padding,
            self.tooltip.y + self.tooltip.padding,
            self.tooltip.width - self.tooltip.padding * 2,
            "left")
    else
        self.hoveredAchievement = nil
    end
end

return Achievements 