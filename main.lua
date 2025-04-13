local NumberCard = require("cards/number_card")
local OperatorCard = require("cards/operator_card")
local DoubleCard = require("cards/double_card")
local RandomCard = require("cards/random_card")
local ReverseCard = require("cards/reverse_card")
local Calculator = require("calculator")
local Card = require("cards/card")
local Assets = require("assets")
local Shaders = require("shaders")
local CardLibrary = require("cards/card_library")
local Game = require("game")
local Deck = require("deck")
local Menu = require("menu")
local Achievements = require("achievements")
local GameOver = require("gameover")
local lume = require("libs/lume")

GAME = {
    stats = {
        round = {
            cardsPlayed = 0,
            lastCardsPlayed = {},
        },
        global = {
            runsWon = 0,
            runsLost = 0,
        }
    },
    state = {
        gameState = "menu",
        baseDiscards = 1,
        discards = 1,
        baseHandSize = 5,
        handSize = 5,
        startNumber = 0,
        targetNumber = 0,
        level = 0,
    },
    uiState = {
        hoveredElement = nil,
    },
    deck = Deck.new(),
    cardLibrary = CardLibrary.new(),
    calculator = nil,
    draggedElement = nil,
    font = nil,
    seed = nil,
    game = nil,  -- Will be initialized in love.load
    endTurnButton = {
        x = 800,  -- Align with discard pile
        y = 516,  -- Move up above the cards
        width = 144,
        height = 48,
        hovered = false,
        updateHoverState = function(self, x, y)
            self.hovered = x >= self.x and x <= self.x + self.width and
                          y >= self.y and y <= self.y + self.height
        end,
        containsPoint = function(self, x, y)
            return x >= self.x and x <= self.x + self.width and
                   y >= self.y and y <= self.y + self.height
        end
    },
    discardButton = {
        x = 800,  -- Align with discard pile
        y = 580,  -- Move down below the cards
        width = 144,
        height = 48,
        hovered = false,
        enabled = true,
        updateHoverState = function(self, x, y)
            self.hovered = x >= self.x and x <= self.x + self.width and
                          y >= self.y and y <= self.y + self.height
        end,
        containsPoint = function(self, x, y)
            return x >= self.x and x <= self.x + self.width and
                   y >= self.y and y <= self.y + self.height
        end,
        draw = function(self)
            if self.enabled then
                love.graphics.setColor(0.3, 0.9, 0.3)
            else
                love.graphics.setColor(0.5, 0.5, 0.5)
            end
            love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
            love.graphics.setColor(1, 1, 1)
            love.graphics.printf("Discard", self.x, self.y + 10, self.width, "center")
        end
    },
    menu = nil,
    achievements = nil,
    gameOver = nil,  -- Will be initialized in love.load
}

function GAME:createCard(cardId, x, y)    
    return self.cardLibrary:createCard(cardId, x, y)
end

function GAME:drawNewCards(count)
   GAME.deck:drawCards(count)
end

function GAME:removeCard(card)
    GAME.deck:discardCard(card)
end

function GAME:discardSelectedCards()
    GAME.deck:discardSelectedCards()
    
    -- Decrease discards
    GAME.state.discards = GAME.state.discards - 1
    if (GAME.state.discards == 0) then
        GAME.discardButton.enabled = false
    end
end

function GAME:addCardToDrawPile(cardId)
    GAME.deck:addToDrawPile(GAME:createCard(cardId, GAME.deck.drawPilePosition.x, GAME.deck.drawPilePosition.y - 200))
end

function GAME:resetGame()
    -- reset some state
    GAME.state.baseHandSize = 5
    GAME.state.baseDiscards = 1
    GAME.state.handSize = 5
    GAME.state.discards = 1

    math.randomseed(os.time())
    GAME.seed = math.random(34 ^ 6 - 1)
    GAME.seedBase32 = GAME:numberToBase32(GAME.seed)
    math.randomseed(GAME.seed)
    GAME.calculator:reset(true)
    GAME.game:reset()
    GAME.deck:reset()


end

function GAME:prepareNextLevel()
    GAME.stats.round.cardsPlayed = 0
    GAME.stats.round.lastCardsPlayed = {}
    GAME.calculator:reset(false)
    GAME.game:startNextLevel()

    -- Combine piles, shuffle and draw new hand
    GAME.deck:resetDrawPile()
    GAME.deck:shuffleDrawPile()
    -- first add all sticky cards to the hand
    for i, card in ipairs(GAME.deck.drawPile) do
        if card:isSticky() and #GAME.deck.hand < GAME.state.handSize then
            table.insert(GAME.deck.hand, card)
            table.remove(GAME.deck.drawPile, i)
        end
    end
    
    -- then draw the rest
    GAME.deck:drawCards(GAME.state.handSize - #GAME.deck.hand)

    -- apply modifiers  
    for _, modifier in pairs(GAME.game.modifiers) do
        modifier:onDayStart()
    end
    
    -- Apply modules that trigger on round start
    if GAME.calculator.modules.slot1 then GAME.calculator.modules.slot1:onStartOfTurn() end
    if GAME.calculator.modules.slot2 then GAME.calculator.modules.slot2:onStartOfTurn() end

    -- Enable discard button
    GAME.discardButton.enabled = true

    -- Save game
    GAME:saveGame()
end

function love.load()
    -- Load pixel font
    local pixelFont = love.graphics.newFont("sprites/PixelFont.ttf", 16)
    love.graphics.setFont(pixelFont)

    -- Initialize game state
    GAME.game = Game.new()
    GAME.game.cardLibrary = GAME.cardLibrary  -- Pass card library reference

    -- Initialize menu
    GAME.menu = Menu.new()

    -- Initialize deck
    GAME.deck = Deck.new()
    
    -- Initialize calculator
    GAME.calculator = Calculator.new(392, 64, GAME.game)
    
    -- Initialize achievements
    GAME.achievements = Achievements.new()

    -- Load save game
    GAME:loadGame()
    
    -- Initialize game over screen
    GAME.gameOver = GameOver.new()
    
    -- Load assets
    Assets.load()
    Shaders.load()
end

function GAME:startGame()
    GAME.game:initializeLevel()
    GAME:prepareNextLevel()
    GAME:resetGame()
end

function love.update(dt)
    -- Always Update achievements
    GAME.achievements:update(dt)

    if GAME.state.gameState == "menu" then
        GAME.menu:update(dt)
        return
    end


    if GAME.state.gameState == "gameOver" or GAME.state.gameState == "gameWon" then
        GAME.gameOver:update(dt)
        return
    end

    if GAME.state.gameState == "gameWon" then
        -- Update button hover state
        local buttonX = love.graphics.getWidth() / 2 - 128
        local buttonY = love.graphics.getHeight() / 2 + 100
        local mouseX, mouseY = love.mouse.getPosition()
        GAME.menu.buttons[1].hovered = (mouseX >= buttonX and mouseX <= buttonX + 256 and 
                                      mouseY >= buttonY and mouseY <= buttonY + 50)
        return
    end

    -- Get mouse position
    local mx, my = love.mouse.getPosition()

    -- combine all possible shown modules: modules in tabs and modules in calculator
    local allModules = {}
    for _, module in ipairs(GAME.game.tabs.modules) do
        table.insert(allModules, module)
    end
    if (GAME.calculator.flipped) then
        if (GAME.calculator.modules.slot1) then
            table.insert(allModules, GAME.calculator.modules.slot1)
        end
        if (GAME.calculator.modules.slot2) then
            table.insert(allModules, GAME.calculator.modules.slot2)
        end
    end
    if (GAME.game.rewards.rewardState.active) then
        for _, module in ipairs(GAME.game.rewards.rewardState.modules) do
            table.insert(allModules, module)
        end
    end

    -- Update all modules (tabs and calculator)
    for _, module in ipairs(allModules) do
        module:update(dt)
    end

    -- Update deck and cards
    if GAME.state.gameState == "playing" or GAME.state.gameState == "levelComplete" then
        GAME.deck:update(dt)
    end
    
    -- Update calculator
    GAME.calculator:update(dt)

    -- Update game
    GAME.game:update(dt)

    -- Update tabs
    GAME.game.tabs:update(dt)
    
    -- Update button hover states
    GAME.endTurnButton:updateHoverState(mx, my)
    GAME.discardButton:updateHoverState(mx, my)
    
    -- Update card disabled state based on calculator state
    for _, card in ipairs(GAME.deck.hand) do
        if GAME.state.gameState == "playing" then
            -- Disable cards based on expected input type
            if GAME.calculator:getExpectedInputType() == "number" then
                card:setDisabled(card.type == "operator" or card.type == "modifier")
            else
                card:setDisabled(card.type == "number")
            end
        else
            -- Disable all cards when not in playing state
            card:setDisabled(true)
        end
    end
end

function love.draw()

    if GAME.state.gameState == "menu" then
        GAME.menu:draw()
        -- Always draw achievements
        GAME.achievements:draw()
        return
    end

    if GAME.state.gameState == "gameOver" or GAME.state.gameState == "gameWon" then
        GAME.gameOver:draw()
        -- Always draw achievements
        GAME.achievements:draw()
        return
    end
    
    -- Draw background
    love.graphics.setColor(1, 1, 1)
    love.graphics.setShader()
    if Assets.backgroundSprite then
        love.graphics.draw(Assets.backgroundSprite, 0, 0)
    end

    -- Draw calculator
    GAME.calculator:draw()
    
    
    -- Draw end turn button
    if GAME.endTurnButton.hovered then
        love.graphics.setColor(0.3, 0.9, 0.3)
    else
        love.graphics.setColor(0.2, 0.8, 0.2)
    end
    love.graphics.rectangle("fill", GAME.endTurnButton.x, GAME.endTurnButton.y,
                          GAME.endTurnButton.width, GAME.endTurnButton.height)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("End Turn", GAME.endTurnButton.x, GAME.endTurnButton.y + 10,
                        GAME.endTurnButton.width, "center")
    
    -- Draw discard button
    GAME.discardButton:draw()
    love.graphics.printf("(" .. GAME.state.discards .. ")", GAME.discardButton.x + GAME.discardButton.width + 8, GAME.discardButton.y + GAME.discardButton.height / 2 - 8, 64, "left")
    
    -- Draw seed (for debugging)
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.printf("Seed: " .. GAME.seedBase32, love.graphics.getWidth() - 300, love.graphics.getHeight() - 50, 300, "right")

    -- Draw game state
    GAME.game:draw()

    if GAME.uiState.hoveredElement then
        GAME.uiState.hoveredElement:draw()
    end

    -- Draw dragged element again such that it is on top of everything
    if GAME.draggedElement then
        GAME.draggedElement:draw()
    end

    -- Draw achievements
    GAME.achievements:draw()
end

function love.mousepressed(x, y, button)
    if GAME.state.gameState == "menu" then
        GAME.menu:mousepressed(x, y, button)
        return
    end

    if GAME.state.gameState == "gameOver" or GAME.state.gameState == "gameWon" then
        if GAME.gameOver:mousepressed(x, y, button) then
            return
        end
    end

    if button == 1 then  -- Left click 
        -- Check if clicking discard button
        if GAME.state.discards > 0 and GAME.discardButton:containsPoint(x, y) then
            GAME:discardSelectedCards()
            return
        end

        -- Check if clicking flip button
        if GAME.calculator:flipButtonContainsPoint(x, y) then
            GAME.calculator:flip()
            return
        end

        -- Check if clicking module
        for _, module in ipairs(GAME.game.tabs.modules) do
            if module:containsPoint(x, y) then
                module:startDragging()
                GAME.draggedElement = module
                return
            end
        end

        -- Check if clicking tabs
        if GAME.game.tabs:containsPoint(x, y) then
            GAME.game.tabs:toggle()
            return
        end
        
        -- Check if clicking reward cards
        if GAME.game.rewards.rewardState.active then
            if GAME.game.rewards:handleRewardClick(x, y) then
                return
            end
        end
        
        -- Check if clicking on a card in hand
        for i = #GAME.deck.hand, 1, -1 do
            local card = GAME.deck.hand[i]
            if card:containsPoint(x, y) then
                if not card:isDisabled() then
                    card:startDragging()
                    GAME.draggedElement = card
                end
                card:setSelected(not card:isSelected())
                break
            end
        end

        -- Check if clicking end turn button
        if GAME.endTurnButton:containsPoint(x, y) then
            GAME.game:onTurnEnd()
            return
        end

        -- Check if clicking draw pile
        if GAME.deck:handleClick(x, y) then
            return
        end
    end
end

function GAME:playCard(card)
    if (card:play(GAME.calculator, GAME)) then
        -- Record that a card was played
        GAME.stats.round.cardsPlayed = GAME.stats.round.cardsPlayed + 1
        table.insert(GAME.stats.round.lastCardsPlayed, card)

        -- Remove card from hand and discard it
        GAME:removeCard(card)

        -- trigger onCardPlayed on calculator
        print("onCardPlayed " .. card.id)
        GAME.calculator:onCardPlayed(card)

        card.drawX = GAME.deck.drawPilePosition.x
        card.drawY = GAME.deck.drawPilePosition.y - 200
    end
end

function love.mousereleased(x, y, button)
    if button == 1 and GAME.draggedElement then
        -- Check if dropped on calculator
        if GAME.calculator:containsPoint(x, y) then
            if GAME.draggedElement.objectName == "Card" then
                GAME:playCard(GAME.draggedElement)
            elseif GAME.draggedElement.objectName == "Module" then
                -- add to calculator
                GAME.calculator:installModule(GAME.draggedElement, x, y)
                -- remove from tabs
                GAME.game.tabs:removeModule(GAME.draggedElement)
            end
        else
            -- Return card to hand
            local index = 1
            for i, card in ipairs(GAME.deck.hand) do
                if card == GAME.draggedElement then
                    index = i
                    break
                end
            end
            GAME.draggedElement.x = 130 + (index-1) * 65
            GAME.draggedElement.y = 500
        end
        GAME.draggedElement:stopDragging()
        GAME.draggedElement = nil
    end
end

function love.keypressed(key)
    if key == "escape" then
       -- Go back to menu
       GAME.state.gameState = "menu"
    elseif key == "r" then
        GAME:resetGame()
    end
end

function love.wheelmoved(x, y)
    if GAME.state.gameState == "menu" and GAME.menu.showingAchievements then
        if GAME.achievements:wheelmoved(x, y) then
            return
        end
    end
end

-- Add base32 conversion function
function GAME:numberToBase32(num)
    local chars = "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ"  -- Removed I, O to avoid confusion
    local result = ""
    while num > 0 do
        local remainder = num % 34
        num = math.floor(num / 34)
        result = chars:sub(remainder + 1, remainder + 1) .. result
    end
    result = result == "" and "0" or result
    -- Zero pad to 6 characters
    while #result < 6 do
        result = "0" .. result
    end
    return result
end

function GAME:base32ToNumber(str)
    local chars = "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ"
    local result = 0
    for i = 1, #str do
        local char = str:sub(i,i)
        local value = chars:find(char) - 1
        result = result + value * 34 ^ (i-1)
    end
    return result
end

function GAME:saveGame()
    local saveData = {
        unlockedAchievements = GAME.achievements.unlocked,
        stats = GAME.stats.global
    }

    print("trying to save " .. lume.serialize(saveData))

    local success, message =love.filesystem.write("save.txt", lume.serialize(saveData))
    if success then 
        print ('file created in' .. love.filesystem.getIdentity())
    else 
        print ('file not created: '..message)
    end
end

function GAME:loadGame()
    local saveFile = love.filesystem.read("save.txt")
    if saveFile == nil then
        return
    end
    local saveData = lume.deserialize(saveFile)

    if saveData then
        GAME.achievements.unlocked = saveData.unlockedAchievements
        GAME.stats.global = saveData.stats
    end
end

