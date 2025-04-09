local Menu = {}
Menu.__index = Menu

function Menu.new()
    local self = setmetatable({}, Menu)
    self.showingAchievements = false
    self.showingStats = false
    self.buttons = {
        {
            text = "New Game",
            x = 512 - 128,
            y = 384 - 128,
            width = 256,
            height = 50,
            isVisible = function()
                return GAME.seed == nil and not self.showingAchievements and not self.showingStats
            end,
            action = function()
                GAME:startGame()
            end
        },
        {
            text = "Continue",
            x = 512 - 128,
            y = 384 - 128,
            width = 256,
            height = 50,
            isVisible = function()
                return GAME.seed ~= nil and not self.showingAchievements and not self.showingStats
            end,
            action = function()
                GAME.state.gameState = "playing"
            end
        },
        {
            text = "Achievements",
            x = 512 - 128,
            y = 384,
            width = 256,
            height = 50,
            enabled = false,
            isVisible = function()
                return not self.showingAchievements and not self.showingStats
            end,
            action = function()
                self.showingAchievements = true
            end
        },
        {
            text = "Stats",
            x = 512 - 128,
            y = 384 + 64,
            width = 256,
            height = 50,
            isVisible = function()
                return not self.showingAchievements and not self.showingStats
            end,
            action = function()
                self.showingStats = true
            end
        },
        {
            text = "Quit",
            x = 512 - 128,
            y = 384 + 128,
            width = 256,
            height = 50,
            isVisible = function()
                return not self.showingAchievements and not self.showingStats
            end,
            action = function()
                love.event.quit()
            end
        },
        {
            text = "Back",
            x = 512 - 128,
            y = 384 + 256,
            width = 256,
            height = 50,
            isVisible = function()
                return self.showingAchievements or self.showingStats
            end,
            action = function()
                self.showingAchievements = false
                self.showingStats = false
            end
        }
    }
    return self
end

function Menu:update(dt)
    -- Get mouse position
    local mx, my = love.mouse.getPosition()
    
    -- Update button hover states
    for _, button in ipairs(self.buttons) do
        if button.isVisible() then
            button.hovered = mx >= button.x and mx <= button.x + button.width and
                            my >= button.y and my <= button.y + button.height
        end
    end
end

function Menu:draw()
    love.graphics.setColor(1, 1, 1)

    -- Draw title
    if not self.showingAchievements and not self.showingStats then
        love.graphics.printf("Rogue Math", 0, 100, 512, "center", 0, 2, 2)
    end
    
    if self.showingAchievements then
        GAME.achievements:drawMenu()
    elseif self.showingStats then
        self:drawStats()
    end

    -- Draw buttons
    for _, button in ipairs(self.buttons) do
        if button.isVisible() then
            -- Button background
            if button.hovered then
                love.graphics.setColor(0.2, 0.8, 0.2)
            else
                love.graphics.setColor(0.1, 0.7, 0.1)
            end
            love.graphics.rectangle("fill", button.x, button.y, button.width, button.height)
            
            -- Button text
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf(button.text, button.x, button.y + 15, button.width, "center")
        end
    end
end

function Menu:drawStats()
    local x = 512 - 200
    local y = 100
    local width = 400
    local lineHeight = 30
    local totalGames = GAME.stats.global.runsWon + GAME.stats.global.runsLost
    local winRate = totalGames > 0 and (GAME.stats.global.runsWon / totalGames * 100) or 0

    -- Draw title
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Game Statistics", x, y, width, "center", 0, 1, 1)
    y = y + 50

    -- Draw stats labels
    love.graphics.printf("Total Games:", x, y, 250, "right")
    love.graphics.printf(tostring(totalGames), x + 250, y, width, "left")
    y = y + lineHeight
    
    love.graphics.printf("Games Won:", x, y, 250, "right")
    love.graphics.printf(tostring(GAME.stats.global.runsWon), x + 250, y, width, "left")
    y = y + lineHeight
    
    love.graphics.printf("Games Lost:", x, y, 250, "right")
    love.graphics.printf(tostring(GAME.stats.global.runsLost), x + 250, y, width, "left")
    y = y + lineHeight
    
    love.graphics.printf("Win Rate:", x, y, 250, "right")
    love.graphics.printf(string.format("%.1f%%", winRate), x + 250, y, width, "left")
end

function Menu:mousepressed(x, y, button)
    if button == 1 then  -- Left click
        for _, menuButton in ipairs(self.buttons) do
            if menuButton.hovered and menuButton.isVisible() then
                menuButton.action()
                return true
            end
        end
    end
    return false
end

return Menu 