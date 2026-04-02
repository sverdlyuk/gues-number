-[[
    Guess the number for Lilka
    UP/DOWN - change number  |  A - confirm guess  |  B - exit
]]

local BLACK  = display.color565(0, 0, 0)
local WHITE  = display.color565(255, 255, 255)
local GREEN  = display.color565(0, 200, 80)
local YELLOW = display.color565(255, 220, 0)
local GRAY   = display.color565(120, 120, 120)

local facts = {
    [7]  = "If you ask people to pick a number from 1 to 10, most will choose 7.",
    [42] = "In 'The Hitchhiker's Guide to the Galaxy' — the answer to life, the universe and everything.",
    [100] = "The word 'hundred' comes from Old Norse 'hundrath' — which actually meant 120.",
}

local secret = math.random(0, 100)
local guess  = 0
local tries  = 0
local won    = false
local hint   = ""

local function wrap(val)
    if val > 100 then return 0 end
    if val < 0   then return 100 end
    return val
end

local function wrap_text(text, max)
    local lines, line = {}, ""
    for word in text:gmatch("%S+") do
        if #line + #word + 1 > max then
            table.insert(lines, line); line = word
        else
            line = line == "" and word or line .. " " .. word
        end
    end
    if line ~= "" then table.insert(lines, line) end
    return lines
end

function lilka.update()
    local btn = controller.get_state()
    if btn.b.just_pressed then util.exit() end

    if won then
        if btn.a.just_pressed then
            secret = math.random(0, 100)
            guess = 0; tries = 0; won = false; hint = ""
        end
        return
    end

    if btn.up.just_pressed   then guess = wrap(guess + 1); hint = "" end
    if btn.down.just_pressed then guess = wrap(guess - 1); hint = "" end

    if btn.a.just_pressed then
        tries = tries + 1
        if guess == secret then
            won = true; hint = ""
        else
            hint = secret > guess and "Higher!" or "Lower!"
        end
    end
end

function lilka.draw()
    local W, H = display.width, display.height
    display.fill_screen(BLACK)

    if won then
        display.set_font("10x20")
        display.set_text_color(GREEN)
        local m1 = "The number was " .. secret
        local m2 = "Tries: " .. tries
        display.set_cursor(W/4, H/2 - 60)
        display.print(m1)
        display.set_text_color(WHITE)
        display.set_cursor(W/4, H/2 - 40)
        display.print(m2)

        local fact = facts[secret]
        if fact then
            display.set_font("10x20")
            display.set_text_color(WHITE)
            display.set_cursor(8, H/2 - 15)
            display.print("Number " .. secret .. ":")
            display.set_text_color(YELLOW)
            for i, line in ipairs(wrap_text(fact, 38)) do
                display.set_cursor(8, H/2 + 10 + (i-1) * 18)
                display.print(line)
            end
        end

        display.set_font("10x20")
        display.set_text_color(GREEN)
        display.set_cursor(W/2 - 52, H - 24)
        display.print("A: play again")
        return
    end

    -- Big number
    display.set_font("10x20")
    display.set_text_size(4)
    display.set_text_color(WHITE)
    local gstr = tostring(guess)
    display.set_cursor(W/2 - #gstr * 20, H/2 - 45)
    display.print(gstr)
    display.set_text_size(1)

    -- Hint
    if hint ~= "" then
        display.set_font("10x20")
        display.set_text_color(GREEN)
        display.set_cursor(W/2 - (#hint * 5), H/2 - 5)
        display.print(hint)
    end

    -- Bottom text
    display.set_font("10x20")
    display.set_text_color(GRAY)
    local bottom = "Guess a number from 0 to 100. Use UP/DOWN to change."
    local max_chars = math.floor((W - 16) / 10)
    for i, line in ipairs(wrap_text(bottom, max_chars)) do
        display.set_cursor(8, H - 90 + (i-1) * 18)
        display.print(line)
    end

    -- Footer
    display.set_cursor(16, H - 24)
    display.print("B: exit")
    display.set_text_color(GREEN)
    display.set_cursor(W - 104, H - 24)
    display.print("A: guess")
end
