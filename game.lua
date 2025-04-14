local Grade = require("grade")
local Rewards = require("rewards")
local Tabs = require("tabs")
local Modifiers = require("modifiers")

local Game = {}
Game.__index = Game

function Game.new()
    local self = setmetatable({}, Game)
    self.grade = Grade.new(732, 64)
    self.rewards = Rewards.new()
    self.tabs = Tabs.new(992, 128)
    self.modifiers = {}
    return self
end

function Game:initializeLevel()
    -- Clear previous modifiers
    self.modifiers = {}
    
    -- Check if this is a boss level (every 5th level)
    if GAME.state.level % 5 == 0 then
        -- Select a random modifier
        local modifierKeys = {
            "HitTheNumber",
            "DividableBy",
            "NoDiscards",
            "DecreasedHand",
            "BigNumbers",
            "Wasteful",
            "SignedNumbers"
        }
        local randomModifier = modifierKeys[math.random(#modifierKeys)]
        local modifier = Modifiers[randomModifier].new()

        -- Store the modifier instance
        self.modifiers[modifier.name] = modifier
    end
    
    -- Calculate target number
    GAME.state.targetNumber = self:calculateTargetNumber()
    GAME.state.startNumber = 0
    
    GAME.state.gameState = "playing" -- playing, levelComplete, gameOver
    self.grade:nextRound()
end

function Game:calculateTargetNumber()
    local weekFactor = 2
    local week = math.floor((GAME.state.level - 1) / 5) + 1
    local baseNumber = (10 ^ ((1 + week) / 2)) * (weekFactor) ^ ((week - 1) * weekFactor)

    local dayFactor = 1.3

    return math.ceil(baseNumber * ((dayFactor ^ ((GAME.state.level - 1) % 5 + 1))))
end

function Game:calculateGradeDiff(argResult)
    local result = argResult or GAME.calculator:getResult()
    -- Check if target is reached based on game mode
    local targetReached = false
    local health_diff = 0
    targetReached = result >= GAME.state.targetNumber
    if targetReached then
        -- reaching exactly the target gives 1 health
        if result == GAME.state.targetNumber then
                health_diff = 1
        else
            if self:isModifierActive("HitTheNumber") then
                -- lose lives based on how much percent it was overshot
                health_diff = math.floor((1 - (result / GAME.state.targetNumber)) * 16)
            else
                -- for every time the target was overshot, add 1 health
                health_diff = math.floor((result / GAME.state.targetNumber)) - 1
            end
        end


    else
        local totalDistance = GAME.state.targetNumber - GAME.state.startNumber
        local resultDistance = totalDistance - math.abs(GAME.state.targetNumber - result)
        -- lose lives based on how much percent was reached
        health_diff = math.floor((1 - (resultDistance / totalDistance)) * 16) * -1
    end
    return health_diff
end

function Game:calculateGradeProgress(argResult)
    local startGrade = GAME.game.grade.grade
    local result = argResult or GAME.calculator:getResult()
    local gradeStepSize = (GAME.state.targetNumber - GAME.state.startNumber) / 16


    local steps = {}
    for i = 0, 16 do
        if self:isModifierActive("HitTheNumber") then
            steps[i] = (i * gradeStepSize) 
        else
            steps[i] = GAME.state.startNumber + (i * gradeStepSize) 
        end
    end

    local compare = result
    if self:isModifierActive("HitTheNumber") then
        -- If we need to hit exactly. We use the difference between target and result
        compare = GAME.state.targetNumber - math.abs(GAME.state.targetNumber - result)
    end

    -- find current result in steps
    local currentStep = 0
    for i = 0, 16 do
        if compare >= steps[i] then
            currentStep = i
        else
            break
        end
    end


    if currentStep < 16 then
        -- We didnt make it yet
        local nextVisibleStep = currentStep + 1
        local newGrade = startGrade + (currentStep - 16)
        if newGrade < 0 then
            nextVisibleStep = currentStep - newGrade + 1
            return compare / steps[nextVisibleStep]
        end

        return (compare - steps[currentStep]) / (steps[nextVisibleStep] - steps[currentStep])
    end

    -- We made it
    local stepSize = gradeStepSize * 16
    local increase = math.floor(result / stepSize) - 1
    if GAME.game.grade.grade + increase > 16 then
        return 1
    else
        return (result % stepSize) / stepSize
    end
end

function Game:onTurnEnd()
    if not GAME.state.gameState == "playing" then return end

    -- end of turn modules
    if GAME.calculator.modules.slot1 then
        GAME.calculator.modules.slot1:onEndOfTurn()
    end
    if GAME.calculator.modules.slot2 then
        GAME.calculator.modules.slot2:onEndOfTurn()
    end
    
    -- apply health diff
    local health_diff = self:calculateGradeDiff()
    self.grade:updateGrade(health_diff)

    -- apply potential modifiers
    self:evaluateResult(GAME.calculator:getResult())

    -- Check for game over or victory
    if self.grade.grade <= 1 then
        -- Game over
        GAME.state.gameState = "gameOver"
        GAME.stats.global.runsLost = GAME.stats.global.runsLost + 1

        GAME:saveGame()
    elseif GAME.state.level >= 20 then
        -- Victory!
        GAME.state.gameState = "gameWon"
        GAME.stats.global.runsWon = GAME.stats.global.runsWon + 1
        GAME:saveGame()
    elseif self.grade.grade > 1 then
        -- Level complete
        GAME.state.gameState = "levelComplete"
        GAME.game:startRewardState()
    end
end

function Game:evaluateResult(result)
    -- Apply all active modifiers
    for _, modifier in pairs(self.modifiers) do
        modifier:evaluate(result)
    end
end

function Game:getActiveModifiers()
    local activeModifiers = {}
    for _, modifier in pairs(self.modifiers) do
        table.insert(activeModifiers, {
            name = modifier.name,
            description = modifier:getDescription(self)
        })
    end
    return activeModifiers
end

function Game:startNextLevel()
    -- Increment level and initialize new level
    GAME.state.level = GAME.state.level + 1
    GAME.state.handSize = GAME.state.baseHandSize
    GAME.state.discards = GAME.state.baseDiscards
    self:initializeLevel()
end

function Game:startRewardState()
    self.rewards:prepareRewards()

    -- shuffle all cards into draw pile
    GAME.deck:resetDrawPile()
end

function Game:isModifierActive(modifierId)
    for _, modifier in pairs(self.modifiers) do
        if modifier.id == modifierId then
            return true
        end
    end
    return false
end

function Game:update(dt)
    self.grade:update(dt)
    self.rewards:update(dt)
end

function Game:reset()
    GAME.state.level = 1
    GAME.state.handSize = 5
    GAME.state.discards = 1
    GAME.state.gameState = "playing"
    self:initializeLevel()
    self.grade:reset()
    self.rewards:reset()
end

function Game:draw()
    self.grade:draw()

    -- Draw deck and cards
    GAME.deck:draw()

    if GAME.state.gameState == "levelComplete" then
        self.rewards:draw()
    end

    self.tabs:draw()
end

return Game 