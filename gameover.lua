local Grade = require("grade")
local Assets = require("assets")

local GameOver = {}
GameOver.__index = GameOver

function GameOver.new()
    local self = setmetatable({}, GameOver)
    self.returnButton = {
        x = 0,  -- Will be set in draw
        y = 0,  -- Will be set in draw
        width = 280,
        height = 50,
        hovered = false
    }
    return self
end

function GameOver:update(dt)
    if GAME.state.gameState == "gameWon" then
        -- Update button hover state
        local mouseX, mouseY = love.mouse.getPosition()
        self.returnButton.hovered = (mouseX >= self.returnButton.x and 
                                   mouseX <= self.returnButton.x + self.returnButton.width and 
                                   mouseY >= self.returnButton.y and 
                                   mouseY <= self.returnButton.y + self.returnButton.height)
    end
end

function GameOver:draw()
    if GAME.state.gameState == "gameOver" then
        love.graphics.draw(Assets.gameOverSprite, 0, 0)
        love.graphics.setColor(0,0,0,0.5)
        love.graphics.rectangle("fill", 32, love.graphics.getHeight() / 2 - 32, love.graphics.getWidth() - 64, 196)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("You were sent to boarding school due to your bad grades.", 0, love.graphics.getHeight() / 2, love.graphics.getWidth(), "center")
        love.graphics.printf("Days Survived: " .. GAME.state.level - 1, 0, love.graphics.getHeight() / 2 + 64, love.graphics.getWidth(), "center")
        love.graphics.printf("Press R to restart", 0, love.graphics.getHeight() / 2 + 96, love.graphics.getWidth(), "center")
    elseif GAME.state.gameState == "gameWon" then
        -- Draw victory background
        love.graphics.setColor(0, 0, 0, 0.8)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        
        -- Draw victory text
        love.graphics.setColor(1, 1, 1)
        love.graphics.scale(2, 2)
        love.graphics.printf("Congratulations!", 0, 64, love.graphics.getWidth() / 2, "center", 0)
        love.graphics.scale(0.5, 0.5)
        love.graphics.printf("You survived a month in school", 0, 64 + 128, love.graphics.getWidth(), "center")
        
        -- Draw final grade
        local grade = Grade.new(love.graphics.getWidth() / 2 - 128, 64 + 128 + 64)
        grade.grade = GAME.game.grade.grade
        grade:draw()
        
        -- Draw return to menu button
        self.returnButton.x = love.graphics.getWidth() / 2 - 128
        self.returnButton.y = 64 + 128 + 64 + 256
        
        if self.returnButton.hovered then
            love.graphics.setColor(0.2, 0.8, 0.2)
        else
            love.graphics.setColor(0.1, 0.7, 0.1)
        end
        love.graphics.rectangle("fill", 
            self.returnButton.x, 
            self.returnButton.y, 
            self.returnButton.width, 
            self.returnButton.height)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Return to Menu", 
            self.returnButton.x, 
            self.returnButton.y + 15, 
            self.returnButton.width, "center")
    end
end

function GameOver:mousepressed(x, y, button)
    if GAME.state.gameState == "gameWon" then
        -- Check if return to menu button was clicked
        if x >= self.returnButton.x and x <= self.returnButton.x + self.returnButton.width and
           y >= self.returnButton.y and y <= self.returnButton.y + self.returnButton.height then
            GAME.state.gameState = "menu"
            GAME.seed = nil
            return true
        end
    end
    return false
end

return GameOver 