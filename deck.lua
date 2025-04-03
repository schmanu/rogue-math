local CardLibrary = require("cards/card_library")
local Assets = require("assets")
local Shaders = require("shaders")

local Deck = {}
Deck.__index = Deck

function Deck.new()
    local self = setmetatable({}, Deck)
    self.autoPlayStack = {}
    self.drawPile = {}
    self.discardPile = {}
    self.hand = {}
    self.drawPilePosition = {
        x = 12,
        y = 516,
        width = 128,
        height = 188,
        isHovered = false,
    }
    self.cardLibrary = CardLibrary.new()
    self.lastCardPlayedTime = 0
    self.showDrawPile = false
    self.cardSelectionCallback = nil
    self.autoPlaySpeed = 0.5 -- every .5 seconds a crad is played from the stack
    return self
end

function Deck:reset()
    self.drawPile = {}
    self.discardPile = {}
    self.hand = {}

    -- Create initial cards
    for i = 1, #self.cardLibrary.initialCardIds do
        local cardId = self.cardLibrary.initialCardIds[i]
        table.insert(self.drawPile, GAME:createCard(cardId, self.drawPilePosition.x, self.drawPilePosition.y - 200)) -- Position will be set by updateHandPosition
    end

    self:shuffleDrawPile()

    -- then draw the rest
    self:drawCards(GAME.state.handSize - #self.hand)
end

function Deck:getCardCount()
    return #self.drawPile + #self.discardPile + #self.hand
end

function Deck:addToDrawPile(card)
    table.insert(self.drawPile, card)
end

function Deck:drawCards(numCards)
    for i = 1, numCards do
        if #self.drawPile > 0 then
            local nextCard = table.remove(self.drawPile)
            table.insert(self.hand, nextCard)
        end
    end
end

function Deck:discardCards(numCards)
    print("Draw pile before discarding: " .. #self.drawPile)
    for i = 1, numCards do
        if #self.drawPile > 0 then
            local nextCard = table.remove(self.drawPile)
            print("Discarding card " .. nextCard.id)
            table.insert(self.discardPile, nextCard)
        end
    end
    print("Draw pile before discarding: " .. #self.drawPile)
end    

function Deck:discardCard(card)
    -- only temporary cards get discarded
    if (not card:isTemporary()) then
        table.insert(self.discardPile, card)
    end

    -- remove card from hand
    for i, handCard in ipairs(self.hand) do
        if handCard == card then
            table.remove(self.hand, i)
            break
        end
    end

    -- remove card from draw pile
    for i, drawPileCard in ipairs(self.drawPile) do
        if drawPileCard == card then
            table.remove(self.drawPile, i)
            break
        end
    end
end

function Deck:shuffleDrawPile()
    for i = #self.drawPile, 2, -1 do
        local j = math.random(i)
        self.drawPile[i], self.drawPile[j] = self.drawPile[j], self.drawPile[i]
    end
end

function Deck:discardSelectedCards()
    local selectedCount = 0
    for i = #self.hand, 1, -1 do
        if self.hand[i]:isSelected() then
            -- Add card to discard pile before removing from hand
            if (not self.hand[i]:isTemporary()) then
                table.insert(self.discardPile, self.hand[i])
            end
            table.remove(self.hand, i)
            selectedCount = selectedCount + 1
        end
    end
    
    if selectedCount > 0 then
        -- Reposition remaining cards
        for i, card in ipairs(self.hand) do
            card.x = 130 + (i-1) * 65
        end
        
        -- Draw new cards
        self:drawCards(selectedCount)
    end
end

function Deck:resetDrawPile()
    -- merged hand and discard pile into draw pile
    for _, card in ipairs(self.hand) do
        if (not card:isTemporary()) then
            table.insert(self.drawPile, card)
        end
        card:setSelected(false)
    end
    for _, card in ipairs(self.discardPile) do
        if (not card:isTemporary()) then
            table.insert(self.drawPile, card)
        end
        card:setSelected(false)
    end
    self.discardPile = {}
    self.hand = {}
end

function Deck:updateHandPosition()
    local centerX = love.graphics.getWidth() / 2 - 100
    local baseY = 500
    local maxWith = 450
    local maxRotation = 10  -- Maximum rotation in degrees
    
    -- Handle single card case
    if #self.hand == 1 then
        self.hand[1].x = centerX
        self.hand[1].y = baseY
        self.hand[1].rotation = 0
        return
    end
    
    -- Calculate hand width and spacing for multiple cards
    local cardSpacing = math.min(100, maxWith / (#self.hand - 1))
    local handWidth = cardSpacing * (#self.hand - 1)


    for i, card in ipairs(self.hand) do
        -- Calculate position along a curve
        local t = (i - 1) / (#self.hand - 1)  -- 0 to 1
        local curveOffset = math.sin(t * math.pi) * 20  -- Creates a slight curve
        local x = centerX - handWidth/2 + (i-1) * cardSpacing
        local y = baseY - curveOffset
        
        -- Calculate rotation (cards on edges are rotated more)
        local rotation = (t - 0.5) * 2 * maxRotation  -- -maxRotation to maxRotation
        
        card.x = x
        card.y = y
        card.rotation = rotation
    end
end

function Deck:handleClick(x,y)
    -- if the draw pile is clicked, show the remaining cards
    if self.drawPilePosition.isHovered then
        self.showDrawPile = not self.showDrawPile

        if not self.showDrawPile then
            -- iterate over all cards in the draw pile and set them to be temporary
            for _, card in ipairs(self.drawPile) do
                card.drawX = self.drawPilePosition.x
                card.drawY = self.drawPilePosition.y
                card.x = self.drawPilePosition.x
                card.y = self.drawPilePosition.y
            end
        end
        return true
    end

    if self.cardSelectionCallback then
        -- find a card in the draw pile that contains the point
        for _, card in ipairs(self.drawPile) do
            if card:containsPoint(x,y) then
                self.cardSelectionCallback(card)
                return true
            end
        end
    end
    return false
end

function Deck:update(dt)
    self:updateHandPosition()

    -- Get mouse position
    local mx, my = love.mouse.getPosition()
    -- check if mouse is hovering draw pile
    if mx > self.drawPilePosition.x and mx < self.drawPilePosition.x + self.drawPilePosition.width and my > self.drawPilePosition.y and my < self.drawPilePosition.y + self.drawPilePosition.height then
        self.drawPilePosition.isHovered = true
    else
        self.drawPilePosition.isHovered = false
    end

    -- combine all possible shown cards: hand and reward cards
    local allCards = {}
    -- if showDrawPile is true, add all cards from the draw pile to the allCards table
    if self.showDrawPile then
        for _, card in ipairs(self.drawPile) do
            table.insert(allCards, card)
        end
    elseif GAME.state.gameState == "playing" then
        for _, card in ipairs(self.hand) do
            table.insert(allCards, card)
        end
    end
    if (GAME.game.rewards.rewardState.active) then
        for _, card in ipairs(GAME.game.rewards.rewardState.cards) do
            table.insert(allCards, card)
        end
    end

    -- Update all cards (hand and rewards) in reverse order
    for _, card in ipairs(allCards) do
        card:update(dt)
    end

    -- if lastCardPlayedTime + autoPlaySpeed is less than current time, play a card from the auto play stack
    if self.lastCardPlayedTime + self.autoPlaySpeed < love.timer.getTime() then
        if #self.autoPlayStack > 0 then
            print("Playing card from auto play stack" .. self.autoPlayStack[1].id)
            self.autoPlayStack[1]:setDisabled(false)
            GAME:playCard(table.remove(self.autoPlayStack, 1))
            self.lastCardPlayedTime = love.timer.getTime()
        end
    end

    -- Display the top card of the auto play stack in the middle of ther screen
    if #self.autoPlayStack > 0 then
        self.autoPlayStack[1].x = love.graphics.getWidth() / 2 - 128
        self.autoPlayStack[1].y = love.graphics.getHeight() / 2 - 100
        self.autoPlayStack[1].rotation = 0
        self.autoPlayStack[1]:update(dt)
    end
    
end

function Deck:draw()
    -- Draw pile
    local mx, my = love.mouse.getPosition()
    love.graphics.setColor(1, 1, 1)
    -- use same shader as cards
    love.graphics.setShader(Shaders.cardShader)
    local borderColor = {1, 1, 1}
    Shaders.cardShader:send("borderColor", borderColor)
    Shaders.cardShader:send("modifierColor", {1, 1, 1, 1})
    if self.drawPilePosition.isHovered then
        Shaders.cardShader:send("mousePos", {mx, my})
    else
        Shaders.cardShader:send("mousePos", {0, 0})
    end

    love.graphics.draw(Assets.drawPileSprite, self.drawPilePosition.x, self.drawPilePosition.y)
    love.graphics.setShader()


    local drawPileCount = self.drawPile and #self.drawPile or 0
    local discardPileCount = self.discardPile and #self.discardPile or 0
    local handCount = self.hand and #self.hand or 0
    love.graphics.printf(drawPileCount .. "/" .. discardPileCount + drawPileCount + handCount, self.drawPilePosition.x, self.drawPilePosition.y + self.drawPilePosition.height + 8, self.drawPilePosition.width, "center")

    -- Hand cards
    for i, card in ipairs(self.hand) do
        card:draw()
    end

    -- Draw a tooltip if the draw pile is hovered
    if self.drawPilePosition.isHovered then
        love.graphics.setColor(0, 0, 0, 0.8)
        local padding = 32
        local tooltipWidth = 512
        local tooltipHeight = love.graphics.getFont():getHeight() * 4 + padding
        local tooltipX = self.drawPilePosition.x
        local tooltipY = self.drawPilePosition.y - 64

        love.graphics.rectangle("fill", tooltipX, tooltipY, tooltipWidth, tooltipHeight)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("Draw Pile\n\nClick to toggle", tooltipX + 8, tooltipY + padding/2, tooltipWidth, "left")
    end

    -- Auto play stack
    if #self.autoPlayStack > 0 then
        self.autoPlayStack[1]:draw()
    end

    -- Draw all cards of draw pile in a grid layout in the center of the screen
    if self.showDrawPile then
        -- Draw cards in the top area of the screen with a 64 pixel padding
        local cardSpacing = 100
        local cardWidth = 60
        local cardHeight = 90
        local numCards = #self.drawPile
        local numRows = math.ceil(numCards / 3)
        local numCols = 6
        local padding = 48
        -- Draw black background
        love.graphics.setColor(0, 0, 0, 0.8)
        love.graphics.rectangle("fill", 32, 32, love.graphics.getWidth() - 64, love.graphics.getHeight() - 64)
        love.graphics.setColor(1, 1, 1, 1)
        local x = padding
        local y = padding
        for i, card in ipairs(self.drawPile) do
            card.rotation = 0
            card.drawX = x
            card.x = x
            card.drawY = y
            card.y = y
            card:draw()
            x = x + cardWidth + cardSpacing
            if i % numCols == 0 then
                x = padding
                y = y + cardHeight + cardSpacing + padding
            end

        end
    end
end

return Deck