--[[
    Вгадай число для Lilka
    UP/DOWN - змінити число  |  A - підтвердити здогадку  |  B - вихід
]]

local BLACK  = display.color565(0, 0, 0)
local WHITE  = display.color565(255, 255, 255)
local GREEN  = display.color565(0, 200, 80)
local YELLOW = display.color565(255, 220, 0)
local GRAY   = display.color565(120, 120, 120)

local facts = {
    [0]  = "Це єдине число, яке не можна записати римськими цифрами. А ще — коли Чак Норріс ділить на нуль, він не отримує помилку.",
    [1] = "Єдине число, яке не є ні простим, ні складеним. А ще — це кількість серць у людини, хоча у восьминога їх три.",
    [2]  = "Єдине парне просте число. Всі інші прості — непарні, тому двійка серед них як білий ворон.",
    [3] = "Перше непарне просте число. А для людського ока — мінімальна кількість точок, щоб розпізнати обличчя.",
    [4]  = "У Китаї, Японії і Кореї «4» вважається нещасливим. Поверхи з «4» просто пропускають.",
    [5]  = "За Піфагором — досконале число людського мікрокосму. Аристотель додав 5-й елемент і назвав його ефіром.",
    [7]  = "Якщо попросити людей швидко назвати число від 1 до 10 — більшість обирає саме 7.",
    [8]  = "В Китаї — найщасливіше число. Його назва звучить як слово «процвітання».",
    [9]  = "Якщо помножити 9 на будь-яке число, цифри результату завжди зведуться до 9. Наприклад, 9×7=63, 6+3=9.",
    [10] = "Основа нашої системи числення лише тому, що у нас 10 пальців. Якби ми були персонажами «Сімпсонів», ми б рахували вісімками.",
    [12] = "Називається «дюжиною». Зручно ділиться на 2, 3, 4 і 6 — тому було основою числення у давніх народів.",
    [13] = "Фобія цього числа має власну назву — трискайдекафобія. У багатьох літаках немає 13-го ряду.",
    [14] = "Кількість рядків у класичному сонеті. А ще — стільки днів триває рівно два тижні (фортнайт).",
    [21] = "Вік повноліття у США. Походить від середньовічного лицарського ритуалу: у 7 — зброєносець, у 14 — пажем, у 21 — лицар.",
    [23] = "У групі з 23 людей шанс що у двох збігається день народження — понад 50%.",
    [24] = "Кількість каратів у чистому золоті. 24 карати — 100% справжнє.",
    [29] = "Кількість днів у лютому у високосний рік.",
    [33] = "Кількість хребців у людському хребті.",
    [35] = "Вік з якого в Україні можна балотуватися в Президенти.",
    [40] = "Замість «чотиридесять» кажуть «сорок». Колись це означало мішок із 40 соболиних шкірок.",
    [42] = "У «Автостопом по Галактиці» — відповідь на головне питання життя, Всесвіту і всього такого.",
    [43] = "Кількість м'язів обличчя у людини. Більшість із них задіяні лише для міміки.",
    [46] = "Кількість хромосом у клітині — 23 від мами і 23 від тата.",
    [50] = "Приблизно стільки відсотків генів у людини збігається з генами... бананa.",
    [52] = "Кількість тижнів у році та карт у стандартній колоді.",
    [54] = "Кількість кольорових квадратів на кубику Рубіка.",
    [55] = "Число Фібоначчі — і до того ж сума всіх чисел від 1 до 10.",
    [60] = "Через вавилонян маємо по 60 хвилин у годині та секунд у хвилині.",
    [71] = "Відсоток поверхні Землі вкритий водою.",
    [73] = "За «Теорією великого вибуху» — єдине офіційно «ідеальне» число.",
    [76] = "Через стільки років комета Галлея повертається до Землі. Наступного разу — у 2061-му.",
    [80] = "За стільки днів Філеас Фоґґ облетів навколо світу у Жуля Верна.",
    [81] = "Квадрат числа 9. У японській мові це число часто асоціюється з грою сьоґі, де дошка має 81 клітинку.",
    [82] = "Кількість років найдовшої війни — між Нідерландами та Іспанією.",
    [85] = "Відсоток людей які є правшами.",
    [88] = "Небо поділене на 88 сузір'їв — 48 знали ще в античності.",
    [95] = "Відсоток океану який досі залишається недослідженим.",
    [97] = "Найбільше двозначне просте число.",
    [100] = "Слово «сто» походить від давньоскандинавського hundrath — яке насправді означало 120.",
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
            hint = secret > guess and "Більше!" or "Менше!"
        end
    end
end

function lilka.draw()
    local W, H = display.width, display.height
    display.fill_screen(BLACK)

    if won then
        display.set_font("10x20")
        display.set_text_color(GREEN)
        local m1 = "Загадане число " .. secret
        local m2 = "Кількість спроб: " .. tries
        display.set_cursor(W/4, H/2 - 80)
        display.print(m1)
        display.set_text_color(WHITE)
        display.set_cursor(W/4, H/2 - 60)
        display.print(m2)

        local fact = facts[secret]
        if fact then
            display.set_font("10x20")
            display.set_text_color(WHITE)
            display.set_cursor(8, H/2 - 15)
            display.print("Число " .. secret .. ":")
            display.set_text_color(YELLOW)
            for i, line in ipairs(wrap_text(fact, 38)) do
                display.set_cursor(8, H/2 + 10 + (i-1) * 18)
                display.print(line)
            end
        end

        display.set_font("10x20")
        display.set_text_color(GREEN)
        display.set_cursor(W - 104, H - 24)
        display.print("A: знову")
        return
    end

    -- Велике число
    display.set_font("10x20")
    display.set_text_size(4)
    display.set_text_color(WHITE)
    local gstr = tostring(guess)
    display.set_cursor(W/2 - #gstr * 20, H/2 - 45)
    display.print(gstr)
    display.set_text_size(1)

    -- Підказка
    if hint ~= "" then
        display.set_font("10x20")
        display.set_text_color(GREEN)
        display.set_cursor(W/2 - (#hint * 5), H/2 + 15)
        display.print(hint)
    end

    -- Нижній текст
    display.set_font("10x20")
    display.set_text_color(GRAY)
    local bottom = "Відгадай число від 0 до 100. Використовуй UP/DOWN для зміни числа."
    for i, line in ipairs(wrap_text(bottom, 42)) do
        display.set_cursor(8, H - 90 + (i-1) * 18)
        display.print(line)
    end

    -- Footer
    display.set_cursor(16, H - 24)
    display.print("B: вихід")
    display.set_text_color(GREEN)
    display.set_cursor(W - 104, H - 24)
    display.print("A:вгадати")
end
