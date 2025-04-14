-- imports
local Assets = require("assets")
local ModuleLibrary = require("modules/module_library")
local CardLibrary = require("cards/card_library")

local Rewards = {}
Rewards.__index = Rewards

function Rewards.new()
    local self = setmetatable({}, Rewards)

    self.moduleLibrary = ModuleLibrary.new()
    self.cardLibrary = CardLibrary.new()
    self.rewardState = {
        active = false,
        cards = {},
        modules = {},
        rewardType = nil, -- cards or modules or special
        specialReward = nil,
    }

    self.specialRewards = {
        {
            name = "choose",
            availableOptions = {
                { 
                    name = "Cheat Card - Create a powerful card and reduce grade to E",
                    apply = function(callback)
                        -- reduce grade to E
                        GAME.game.grade.grade = math.min(GAME.game.grade.grade, 3)
                        GAME.game.rewards:generateSuperRareRewardCards()
                        GAME.game.rewards.rewardState.rewardType = "cards"
                    end,
                },                
                { 
                    name = "Improve your grade by 3 steps",
                    apply = function(callback)
                        GAME.game.grade:updateGrade(3)
                        callback()
                    end,
                },
                { 
                    name = "Hand size +1",
                    apply = function(callback)
                        GAME.state.baseHandSize = GAME.state.baseHandSize + 1
                        callback()
                    end,
                },
                { 
                    name = "Discards +1",   
                    apply = function(callback)
                        GAME.state.baseDiscards = GAME.state.baseDiscards + 1
                        callback()
                    end,
                },
                { 
                    name = "Duplicate a card",
                    apply = function(callback)
                        GAME.deck.cardSelectionCallback = function(card)
                            GAME:addCardToDrawPile(card.id)
                            GAME.deck.cardSelectionCallback = nil
                            GAME.deck.showDrawPile = false
                            self.rewardState.active = false
                            callback()
                        end
                        GAME.deck.showDrawPile = true
                    end,
                },
                { 
                    name = "Destroy a card",
                    apply = function(callback)
                        GAME.deck.cardSelectionCallback = function(card)
                            card:setTemporary(true)
                            GAME.deck:discardCard(card)
                            GAME.deck.cardSelectionCallback = nil
                            GAME.deck.showDrawPile = false
                            self.rewardState.active = false
                            callback()
                        end
                        GAME.deck.showDrawPile = true
                    end,
                },
                { 
                    name = "Double a number card's value",
                    apply = function(callback)
                        GAME.deck.cardSelectionCallback = function(card)
                            local cardValue = card.value + card.valueModifier
                            card:setModifier(cardValue * 2 - card.value)
                            GAME.deck.cardSelectionCallback = nil
                            GAME.deck.showDrawPile = false
                            self.rewardState.active = false
                            callback()
                        end
                        GAME.deck.showDrawPile = true
                    end,
                },
                {
                    name = "Make a card sticky (always in starting hand)",
                    apply = function(callback)
                        GAME.deck.cardSelectionCallback = function(card)
                            card:setSticky(true)
                            GAME.deck.cardSelectionCallback = nil
                            GAME.deck.showDrawPile = false
                            self.rewardState.active = false
                            callback()
                        end
                        GAME.deck.showDrawPile = true
                    end,
                },
            },
            options = {},
            hoveredOption = nil,
            init = function(self)
                -- Pick 2 random distinct options
                local options = {}
                local availableIndices = {}
                for i = 1, #self.availableOptions do
                    table.insert(availableIndices, i)
                end
                for i = 1, 2 do
                    local randomIndex = math.random(1, #availableIndices)
                    local chosenIndex = availableIndices[randomIndex]
                    table.remove(availableIndices, randomIndex)
                    table.insert(options, self.availableOptions[chosenIndex])
                end
                self.options = options
            end,
            update = function(self)
                -- get mouse position
                local mx, my = love.mouse.getPosition()
                local spacing = 64
                for i, option in ipairs(self.options) do
                    -- draw rect around option
                    if mx > 0 and mx < love.graphics.getWidth() and my > 200 + 256 + (i-1) * spacing and my < 200 + 256 + (i-1) * spacing + 32 then
                        self.hoveredOption = option
                    elseif self.hoveredOption == option then
                        self.hoveredOption = nil
                    end
                end
            end,
            draw = function(self)
                love.graphics.printf("Dis or dat", 0, 200 + 32, love.graphics.getWidth(), "center")
                love.graphics.printf("Choose your bonus", 0 + 32, 200 + 96, love.graphics.getWidth(), "center", nil, 1)
                local spacing = 64
                for i, option in ipairs(self.options) do
                    -- option text width
                    local textWidth = love.graphics.getFont():getWidth(option.name)
                    -- draw rect around option
                    if self.hoveredOption == option then
                        love.graphics.setColor(0, 0.529, 0.318)
                    else
                        love.graphics.setColor(1, 1, 1)
                    end
                    love.graphics.printf(option.name, 0, 200 + 256 + (i-1) * spacing, love.graphics.getWidth(), "center")
                    love.graphics.setColor(1, 1, 1)
                end
            end,
        },
    }



    self.commonCards = {
        "op_div",
        "op_mul",
        "op_sub",
        "op_add",
        "num_random",
        "num_0001",
        "op_plus1",
        "mod_prime",
        "mod_double",
        "mod_inverse",  
        "op_plusplus",
    }

    self.uncommonCards = {
        "op_concat",
        "num_100",
        "num_pow2",
        "mod_hex",
        "mod_reverse",
        "mod_square",
        "mod_perfect",
        "mod_store",
        "mod_mirror",
    }  
    self.rareCards = {
        "op_shift_left",
        "sp_draw3",
        "op_exp_diff",
    }
    
    self.superRareCards = {
        "op_exp",
        "mod_faculty",
        "mod_cosh",
    }

    
    self.rewardModules = {
        "infinity",
        "count",
        "balance",
        "less_more",
        "tutoring",
        "chaos",
        "power_of_two",
        "divisor",
        "adderal",
        "times_square",
    }

    return self
end

function Rewards:reset()
    self.rewardState.active = false
    self.rewardState.cards = {}
    self.rewardState.modules = {}
    self.rewardState.rewardType = nil
    self.rewardState.specialReward = nil
end

function Rewards:prepareRewards()
    -- Every 5th level gets a module, otherwise cards
    if GAME.state.level % 5 == 0 then
        self.rewardState.rewardType = "modules"
        self:generateRewardModules()
    else
        -- 20% chance to get a special reward, otherwise cards
        local random = math.random(1, 5)
        if GAME.state.level == 1 or random > 1 then
            self.rewardState.rewardType = "cards"
            self:generateRewardCards()
        else
            self.rewardState.rewardType = "special"
            self:generateSpecialReward()
        end
    end

    self.rewardState.active = true
end

function Rewards:generateSpecialReward()
    local random = math.random(1, #self.specialRewards)
    self.rewardState.cards = {}
    self.rewardState.modules = {}
    self.rewardState.specialReward = self.specialRewards[random]
    self.rewardState.specialReward.init(self.rewardState.specialReward)
end

function Rewards:generateSuperRareRewardCards()
    local available = {}
    for _, card in ipairs(self.superRareCards) do
        table.insert(available, card)
    end

    -- Take first 3 cards
    self.rewardState.cards = {}
    local cardWidth = 120
    local cardHeight = 180
    local spacing = 40
    local startX = (love.graphics.getWidth() - (cardWidth * 3 + spacing * 2)) / 2
    
    for i = 1, 3 do
        local cardId = available[i]
        local card = self.cardLibrary:createCard(cardId, startX + (i-1) * (cardWidth + spacing), 264)
        table.insert(self.rewardState.cards, card)
    end
end

function Rewards:generateRewardCards()
    -- Create a pool of available cards based on rarity
    local available = {}
    local usedCards = {}
    
    -- Helper function to get a unique card based on rarity roll
    local function getCardFromRoll(roll)
        local cardPool
        if roll <= 1 then
            cardPool = self.superRareCards
        elseif roll <= 20 then
            cardPool = self.rareCards
        elseif roll <= 60 then
            cardPool = self.uncommonCards
        else
            cardPool = self.commonCards
        end
        
        -- Filter out already used cards
        local validCards = {}
        for _, card in ipairs(cardPool) do
            if not usedCards[card] then
                table.insert(validCards, card)
            end
        end
        
        -- If no valid cards in rarity, try next rarity down
        if #validCards == 0 then
            if cardPool == self.superRareCards then
                return getCardFromRoll(11) -- Try rare
            elseif cardPool == self.rareCards then
                return getCardFromRoll(41) -- Try uncommon
            elseif cardPool == self.uncommonCards then
                return getCardFromRoll(100) -- Try common
            else
                return nil -- No cards left
            end
        end
        
        local card = validCards[math.random(#validCards)]
        usedCards[card] = true
        return card
    end

    -- Add 3 unique cards based on rarity rolls
    for i = 1, 3 do
        local roll = math.random(200)
        print("Reward card roll: " .. roll)
        local card = getCardFromRoll(roll)
        if card then
            table.insert(available, card)
        end
    end
    
    -- If no cards were selected (unlikely but possible), fallback to common cards
    if #available == 0 then
        available = self.commonCards
    end
    
    -- Shuffle available cards
    for i = #available, 2, -1 do
        local j = math.random(i)
        available[i], available[j] = available[j], available[i]
    end
    
    -- Take first 3 cards
    self.rewardState.cards = {}
    local cardWidth = 120
    local cardHeight = 180
    local spacing = 40
    local startX = (love.graphics.getWidth() - (cardWidth * 3 + spacing * 2)) / 2
    
    for i = 1, 3 do
        local cardId = available[i]
        local card = self.cardLibrary:createCard(cardId, startX + (i-1) * (cardWidth + spacing), 264)
        table.insert(self.rewardState.cards, card)
    end
end

function Rewards:generateRewardModules()
    local available = {}
    for _, module in ipairs(self.rewardModules) do
        table.insert(available, module)
    end

    -- Shuffle available modules    
    for i = #available, 2, -1 do
        local j = math.random(i)
        available[i], available[j] = available[j], available[i]
    end 

    -- Take first two module
    self.rewardState.modules = {}
    local moduleWidth = 68
    local moduleHeight = 64
    local spacing = 40
    local startX = (love.graphics.getWidth() - (moduleWidth + spacing * 2)) / 2
    
    local moduleId = available[1]
    local module = self.moduleLibrary:createModule(moduleId, startX, 264)
    table.insert(self.rewardState.modules, module)

    local moduleId = available[2]
    local module = self.moduleLibrary:createModule(moduleId, startX + moduleWidth + spacing, 264)
    table.insert(self.rewardState.modules, module)

    self.rewardState.cards = {}
end

function Rewards:update(dt)
    if self.rewardState.rewardType == "special" then
        self.rewardState.specialReward:update(self.rewardState.specialReward, dt)
    end
end

function Rewards:draw()
    if not self.rewardState.active then return end
    
    love.graphics.setColor(0, 0, 0, 0.9)
    love.graphics.rectangle("fill", 32, 200 - 16, love.graphics.getWidth() - 64, 480)
    love.graphics.setColor(1, 1, 1)
    if self.rewardState.rewardType == "cards" then
        love.graphics.printf("Choose a card", 0, 200, love.graphics.getWidth(), "center")
        for _, card in ipairs(self.rewardState.cards) do
            card:draw()
        end
    elseif self.rewardState.rewardType == "modules" then
        love.graphics.printf("Choose a module", 0, 200, love.graphics.getWidth(), "center")
        for _, module in ipairs(self.rewardState.modules) do
            module:draw()
        end
    elseif self.rewardState.rewardType == "special" then
        love.graphics.setColor(1, 0.639, 0, 1)
        love.graphics.printf("Special event", 0, 200, love.graphics.getWidth(), "center")
        love.graphics.setColor(1, 1, 1)
        self.rewardState.specialReward.draw(self.rewardState.specialReward)
    end
end


function Rewards:handleRewardClick(x, y)
    if not self.rewardState.active then return false end
    
    local cardWidth = 120
    local cardHeight = 180
    local spacing = 40
    local startX = (love.graphics.getWidth() - (cardWidth * 3 + spacing * 2)) / 2
    
    -- Check if clicking on a card
    if self.rewardState.rewardType == "cards" then
        for i, card in ipairs(self.rewardState.cards) do
            if card:containsPoint(x, y) then
                GAME:addCardToDrawPile(card.id)
                self.rewardState.active = false
                card:setHovered(false)
                card:setSelected(false)
                GAME:prepareNextLevel()
                return true
            end
        end
    elseif self.rewardState.rewardType == "modules" then
        for i, module in ipairs(self.rewardState.modules) do
            if module:containsPoint(x, y) then
                GAME.game.tabs:addModule(module)
                self.rewardState.active = false
                GAME:prepareNextLevel()
                return true
            end
        end
    elseif self.rewardState.rewardType == "special" then
        if self.rewardState.specialReward.hoveredOption then
            self.rewardState.specialReward.hoveredOption.apply(function()
                self.rewardState.active = false
                GAME:prepareNextLevel()
            end)
            return true
        end
    end
    return false
end

return Rewards