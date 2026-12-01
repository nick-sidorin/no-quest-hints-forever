-- Shared, read-only quest title policy. No caches, native format overrides or UI.
local api = NoQuestHintsForeverAPI
if not api then return end

local function read(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok then return value end
end

function api.GetQuestTitleMetadata(owner)
    local id = type(owner) == "number" and owner or owner and (owner.questID or owner.id)
    if type(id) ~= "number" or id <= 0 then return end
    local info = type(owner) == "table" and type(owner.info) == "table" and owner.info or nil
    if info and info.isHeader then return end
    local log = C_QuestLog or {}
    local title = info and info.title or read(log.GetTitleForQuestID, id)
    local level = info and info.difficultyLevel or read(log.GetQuestDifficultyLevel, id)
    if type(title) == "string" then return id, title, level end
end

function api.FormatQuestTitle(text, owner, levels, difficulty)
    if type(text) ~= "string" then return text end
    if levels == nil then levels = api.IsQuestLevelsHidden and api.IsQuestLevelsHidden() end
    if difficulty == nil then difficulty = api.IsQuestDifficultyHidden and api.IsQuestDifficultyHidden() end
    local _, title, level = api.GetQuestTitleMetadata(owner)
    local titleStart = title and text:find(title, 1, true)
    if levels and titleStart and type(level) == "number" then
        -- Only remove the rightmost matching decoration BEFORE the real title.
        -- Keep party counts, elite tags and numbers inside the actual title.
        local prefix = text:sub(1, titleStart - 1)
        local pattern = "%[" .. tostring(math.floor(level)) .. "%+?%]%s*"
        local start, finish, from = nil, nil, 1
        while true do
            local a, b = prefix:find(pattern, from)
            if not a then break end
            start, finish, from = a, b, b + 1
        end
        if start then prefix = prefix:sub(1, start - 1) .. prefix:sub(finish + 1) end
        text = prefix .. text:sub(titleStart)
    end
    if difficulty then
        -- Only the whole-title wrapper; keep internal links/icons/colors intact.
        text = text:match("^|c%x%x%x%x%x%x%x%x(.-)|r$") or text
    end
    return text
end

function api.BuildQuestTooltipTitle(id)
    local _, title, level = api.GetQuestTitleMetadata(id)
    if not title then return end
    local text = title
    if type(level) == "number" and level > 0 then
        local elite = read((C_QuestLog or {}).IsEliteQuest, id) == true and "+" or ""
        text = "[" .. math.floor(level) .. elite .. "] " .. text
    end
    text = api.FormatQuestTitle(text, id)
    local tint = NORMAL_FONT_COLOR or { r=1, g=0.82, b=0 }
    if not (api.IsQuestDifficultyHidden and api.IsQuestDifficultyHidden()) and type(level) == "number" then
        local value = read(GetQuestDifficultyColor, level)
        if type(value) == "table" then tint = value end
    end
    return text, tint.r, tint.g, tint.b
end
