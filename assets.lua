local Assets = {}

-- Card colors and styles
Assets.colors = {
    green = {
        dark = {0, 0.53, 0.318, 1.0},
        light = {0, 0.894, 0.588, 1.0},
    },
    number = {
        background = {0.7, 0.8, 1.0, 1.0},  -- Light blue
        border = {0.3, 0.4, 0.6, 1.0},      -- Darker blue
        text = {0.2, 0.2, 0.2, 1.0}         -- Dark gray
    },
    operator = {
        background = {1.0, 0.8, 0.8, 1.0},  -- Light red
        border = {0.6, 0.3, 0.3, 1.0},      -- Darker red
        text = {0.2, 0.2, 0.2, 1.0}         -- Dark gray
    },
    disabled = {
        background = {0.5, 0.5, 0.5, 1.0},  -- Gray
        border = {0.3, 0.3, 0.3, 1.0},      -- Darker gray
        text = {0.7, 0.7, 0.7, 1.0}         -- Light gray
    }
}
Assets.tabs = {
    expanded = nil,
    collapsed = nil,
}
Assets.cardSprites = {}
Assets.moduleSprites = {}
Assets.backgroundSprite = nil
Assets.gameOverSprite = nil
Assets.calculatorSprites = {
    front = nil,
    back = nil,
    button_flip = nil,
    modules = {
        empty = nil,
    }
}

Assets.gradeSprite = love.graphics.newImage("sprites/grade.png")
Assets.achievementSprite = love.graphics.newImage("sprites/achievement_unlock.png")

-- Card dimensions
Assets.card = {
    width = 60,
    height = 90,
    cornerRadius = 5,
    borderWidth = 2
}

function Assets.load()
    print("Loading assets")

    -- background
    Assets.backgroundSprite = love.graphics.newImage("sprites/background.png")

    -- draw pile
    Assets.drawPileSprite = love.graphics.newImage("sprites/drawpile.png")

    -- tabs
    Assets.tabs = {
        expanded = love.graphics.newImage("sprites/module_tab_expanded.png"),
        collapsed = love.graphics.newImage("sprites/module_tab.png"),
    }


    -- calculator
    Assets.calculatorSprite = love.graphics.newImage("sprites/calculator.png")
    Assets.calculatorSprites = {
        front = love.graphics.newImage("sprites/calculator.png"),
        back = love.graphics.newImage("sprites/calculator_back.png"),
        button_flip = love.graphics.newImage("sprites/flip_calc.png"),
        modules = {
            empty = love.graphics.newImage("sprites/modules/module_empty.png"),
        }
    }

    -- game over screen
    Assets.gameOverSprite = love.graphics.newImage("sprites/game_over.png")

    -- Load card sprites
    Assets.cardSprites = {}

    -- Load number sprites
    for i = 0, 9 do
        Assets.cardSprites["num_" .. i] = love.graphics.newImage("sprites/cards/num_" .. i .. ".png")
    end

    Assets.cardSprites["num_rand"] = love.graphics.newImage("sprites/cards/num_rand.png")
    Assets.cardSprites["num_0.001"] = love.graphics.newImage("sprites/cards/num_0001.png")
    Assets.cardSprites["num_100"] = love.graphics.newImage("sprites/cards/num_100.png")
    Assets.cardSprites["num_pow2"] = love.graphics.newImage("sprites/cards/num_pow2.png")
    Assets.cardSprites["num_load"] = love.graphics.newImage("sprites/cards/num_load.png")

    -- Load operator sprites
    Assets.cardSprites["op_plus"] = love.graphics.newImage("sprites/cards/op_plus.png")
    Assets.cardSprites["op_multiply"] = love.graphics.newImage("sprites/cards/op_multiply.png")
    Assets.cardSprites["op_divide"] = love.graphics.newImage("sprites/cards/op_divide.png")
    Assets.cardSprites["op_exp"] = love.graphics.newImage("sprites/cards/op_exp.png")
    Assets.cardSprites["op_sub"] = love.graphics.newImage("sprites/cards/op_sub.png")
    Assets.cardSprites["op_concat"] = love.graphics.newImage("sprites/cards/op_concat.png")
    Assets.cardSprites["op_plus1"] = love.graphics.newImage("sprites/cards/op_plus1.png")
    Assets.cardSprites["op_shift_left"] = love.graphics.newImage("sprites/cards/op_shift_left.png")
    Assets.cardSprites["op_plusplus"] = love.graphics.newImage("sprites/cards/op_plusplus.png")
    Assets.cardSprites["op_exp_diff"] = love.graphics.newImage("sprites/cards/op_exp_diff.png")

    -- Modifiers
    Assets.cardSprites["mod_x2"] = love.graphics.newImage("sprites/cards/mod_x2.png")
    Assets.cardSprites["mod_reverse"] = love.graphics.newImage("sprites/cards/mod_reverse.png")
    Assets.cardSprites["mod_prime"] = love.graphics.newImage("sprites/cards/mod_pN.png")
    Assets.cardSprites["mod_inverse"] = love.graphics.newImage("sprites/cards/mod_inverse.png")
    Assets.cardSprites["mod_store"] = love.graphics.newImage("sprites/cards/mod_store.png")
    Assets.cardSprites["mod_square"] = love.graphics.newImage("sprites/cards/mod_square.png")
    Assets.cardSprites["mod_hex"] = love.graphics.newImage("sprites/cards/mod_hex.png")
    Assets.cardSprites["mod_perfect"] = love.graphics.newImage("sprites/cards/mod_perfect.png")
    Assets.cardSprites["mod_faculty"] = love.graphics.newImage("sprites/cards/mod_faculty.png")
    Assets.cardSprites["mod_cosh"] = love.graphics.newImage("sprites/cards/mod_cosh.png")
    Assets.cardSprites["mod_mirror"] = love.graphics.newImage("sprites/cards/mod_mirror.png")

    -- Special cards
    Assets.cardSprites["sp_draw3"] = love.graphics.newImage("sprites/cards/sp_draw3.png")

    -- Load module sprites
    Assets.moduleSprites = {}
    Assets.moduleSprites["module_infinity"] = love.graphics.newImage("sprites/modules/module_infinity.png")
    Assets.moduleSprites["module_count"] = love.graphics.newImage("sprites/modules/module_count.png")
    Assets.moduleSprites["module_balance"] = love.graphics.newImage("sprites/modules/module_balance.png")
    Assets.moduleSprites["module_less_more"] = love.graphics.newImage("sprites/modules/module_less_more.png")
    Assets.moduleSprites["module_tutoring"] = love.graphics.newImage("sprites/modules/module_tutoring.png")
    Assets.moduleSprites["module_chaos"] = love.graphics.newImage("sprites/modules/module_chaos.png")
    Assets.moduleSprites["module_power_of_two"] = love.graphics.newImage("sprites/modules/module_power_of_two.png")
    Assets.moduleSprites["module_divisor"] = love.graphics.newImage("sprites/modules/module_divisor.png")
    Assets.moduleSprites["module_adderal"] = love.graphics.newImage("sprites/modules/module_adderal.png")
    Assets.moduleSprites["module_times_square"] = love.graphics.newImage("sprites/modules/module_times_square.png")


    -- Card decorators
    Assets.cardDecorators = {}
    Assets.cardDecorators["sticky"] = love.graphics.newImage("sprites/cards/sticky.png")
    Assets.cardDecorators["uncommon"] = love.graphics.newImage("sprites/cards/uncommon.png")
    Assets.cardDecorators["rare"] = love.graphics.newImage("sprites/cards/rare.png")
    Assets.cardDecorators["superrare"] = love.graphics.newImage("sprites/cards/superrare.png")

    return true
end

return Assets 