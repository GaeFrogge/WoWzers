-- Setting up frame for addon
local WoWzersFrame = CreateFrame("Frame", "WoWzersFrame", UIParent, "BackdropTemplate")
table.insert(UISpecialFrames, "WoWzersFrame")
WoWzersFrame:SetSize(340, 425)
WoWzersFrame:SetBackdrop({
    bgFile = "Interface\\AddOns\\WoWzers\\assets\\img\\Test.tga"
})
WoWzersFrame:Hide()

-- Close button
local closeButton = CreateFrame("Button", nil, WoWzersFrame, "UIPanelCloseButton")
closeButton:SetPoint("TOPRIGHT", WoWzersFrame, "TOPRIGHT", 0, 0)

-- Setting up keybinds for addon
BINDING_NAME_TOGGLEFRAME = "Toggle WoWzers Menu"

-- Check for addon loaded and set up DB table
WoWzersFrame:RegisterEvent("ADDON_LOADED")
WoWzersFrame:SetScript("OnEvent", function(self, event, ...)
    if ... == "WoWzers" then
        WoWzersDB = WoWzersDB or { favorites = {} }
    end
end)

-- Center frame on start
WoWzersFrame:SetPoint("CENTER", -500, 0)

-- Make draggable
WoWzersFrame:SetMovable(true)
WoWzersFrame:EnableMouse(true)
WoWzersFrame:RegisterForDrag("LeftButton")
WoWzersFrame:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)
WoWzersFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
end)

-- Create tables from categories

-- Button data function
local function PopulateButtons(button, emoteData)
   button.icon:SetTexture(emoteData.icon)
   button:SetScript("OnClick", function(self)
        DoEmote(emoteData.token)
   end)
   button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:SetText(emoteData.name, 1, 1, 1)
        GameTooltip:AddLine(emoteData.description, 1, 0.5, 0)
        GameTooltip:Show()
   end)
   button:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
   end)
end

local generalEmotes = {}
local greetingsEmotes = {}
local expressionsEmotes = {}
local funnyEmotes = {}
local specialEmotes = {}

for i = 1, #EmotesList do
    if EmotesList[i].category == "general" then
        table.insert(generalEmotes, EmotesList[i])
    end

    if EmotesList[i].category == "greetings" then
        table.insert(greetingsEmotes, EmotesList[i])
    end

    if EmotesList[i].category == "expressions" then
        table.insert(expressionsEmotes, EmotesList[i])
    end

    if EmotesList[i].category == "funny" then
        table.insert(funnyEmotes, EmotesList[i])
    end

    if EmotesList[i].category == "special" then
        table.insert(specialEmotes, EmotesList[i])
    end
end

-- tabs for categories
local emoteButtons = {}
local currentCategory = "general"
local currentPage = 1
local RefreshGrid


-- Next and previous page buttons
-- Next button
local nextPageButton = CreateFrame("Button", "NextPageButton", WoWzersFrame)
nextPageButton:SetSize(32, 32)
nextPageButton:SetPoint("BOTTOMRIGHT", WoWzersFrame, "BOTTOMRIGHT", -8, 15)
nextPageButton:SetScript("OnClick", function(self)
    currentPage = currentPage + 1
    RefreshGrid()
end)
nextPageButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Next Page")
    GameTooltip:Show()
end)
nextPageButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)
local nextPageIcon = nextPageButton:CreateTexture(nil, "ARTWORK")
nextPageIcon:SetAllPoints(nextPageButton)
nextPageIcon:SetTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")

-- Previous button
local previousPageButton = CreateFrame("Button", "PreviousPageButton", WoWzersFrame)
previousPageButton:SetSize(32, 32)
previousPageButton:SetPoint("BOTTOMLEFT", WoWzersFrame, "BOTTOMLEFT", 8, 15)
previousPageButton:SetScript("OnClick", function(self)
    currentPage = currentPage - 1
    RefreshGrid()
end)
previousPageButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Previous Page")
    GameTooltip:Show()
end)
previousPageButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)
local previousPageIcon = previousPageButton:CreateTexture(nil, "ARTWORK")
previousPageIcon:SetAllPoints(previousPageButton)
previousPageIcon:SetTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")

function RefreshGrid()
    local activeEmotes = {}

    if currentCategory == "general" then
        activeEmotes = generalEmotes
    elseif currentCategory == "greetings" then
        activeEmotes = greetingsEmotes
    elseif currentCategory == "expressions" then
        activeEmotes = expressionsEmotes
    elseif currentCategory == "funny" then
        activeEmotes = funnyEmotes
    elseif currentCategory == "special" then
        activeEmotes = specialEmotes
    end

    local maxPages = math.ceil(#activeEmotes / 15)
    local minPage = 1

    if currentPage > maxPages then
        currentPage = maxPages
    end

    if currentPage < minPage then
        currentPage = minPage
    end

    if currentPage >= maxPages then
        nextPageButton:Hide()
    else
        nextPageButton:Show()
    end

if currentPage <= minPage then
    previousPageButton:Hide()
else
    previousPageButton:Show()
end


    local pageIndex = (currentPage -1) * 15

    for i = 1, 15 do
        if activeEmotes[pageIndex + i] then
            PopulateButtons(emoteButtons[i], activeEmotes[pageIndex + i])
            emoteButtons[i]:Show()
        else
            emoteButtons[i]:Hide()
        end
    end
end

-- Create buttons for categories
-- General Button
local generalButton = CreateFrame("Button", "GeneralButton", WoWzersFrame)
local generalicon = generalButton:CreateTexture(nil, "ARTWORK")
generalButton:SetSize(48, 48)
generalButton:SetPoint("TOPRIGHT", WoWzersFrame, "TOPLEFT")
generalicon:SetAllPoints(generalButton)
generalicon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
generalButton:SetScript("OnClick", function(self)
    currentCategory = "general"
    currentPage = 1
    RefreshGrid()
end)
generalButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("General")
    GameTooltip:Show()
end)
generalButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Greetings Button
local greetingsButton = CreateFrame("Button", "GreetingsButton", WoWzersFrame)
local greetingsicon = greetingsButton:CreateTexture(nil, "ARTWORK")
greetingsButton:SetSize(48, 48)
greetingsButton:SetPoint("TOPLEFT", generalButton, "BOTTOMLEFT")
greetingsicon:SetAllPoints(greetingsButton)
greetingsicon:SetTexture("Interface\\Icons\\INV_Letter_15")
greetingsButton:SetScript("OnClick", function(self)
    currentCategory = "greetings"
    currentPage = 1
    RefreshGrid()
end)
greetingsButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Greetings")
    GameTooltip:Show()
end)
greetingsButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Expressions Button
local expressionsButton = CreateFrame("Button", "ExpressionsButton", WoWzersFrame)
local expressionsicon = expressionsButton:CreateTexture(nil, "ARTWORK")
expressionsButton:SetSize(48, 48)
expressionsButton:SetPoint("TOPLEFT", greetingsButton, "BOTTOMLEFT")
expressionsicon:SetAllPoints(expressionsButton)
expressionsicon:SetTexture("Interface\\Icons\\Spell_Shadow_ShadowWordPain")
expressionsButton:SetScript("OnClick", function(self)
    currentCategory = "expressions"
    currentPage = 1
    RefreshGrid()
end)
expressionsButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Expressions")
    GameTooltip:Show()
end)
expressionsButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Funny Button
local funnyButton = CreateFrame("Button", "FunnyButton", WoWzersFrame)
local funnyicon = funnyButton:CreateTexture(nil, "ARTWORK")
funnyButton:SetSize(48, 48)
funnyButton:SetPoint("TOPLEFT", expressionsButton, "BOTTOMLEFT")
funnyicon:SetAllPoints(funnyButton)
funnyicon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10_Blue")
funnyButton:SetScript("OnClick", function(self)
    currentCategory = "funny"
    currentPage = 1
    RefreshGrid()
end)
funnyButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Funny")
    GameTooltip:Show()
end)
funnyButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Special Button
local specialButton = CreateFrame("Button", "SpecialButton", WoWzersFrame)
local specialicon = specialButton:CreateTexture(nil, "ARTWORK")
specialButton:SetSize(48, 48)
specialButton:SetPoint("TOPLEFT", funnyButton, "BOTTOMLEFT")
specialicon:SetAllPoints(specialButton)
specialicon:SetTexture("Interface\\Icons\\Spell_Holy_Fanaticism")
specialButton:SetScript("OnClick", function(self)
    currentCategory = "special"
    currentPage = 1
    RefreshGrid()
end)
specialButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    GameTooltip:SetText("Special")
    GameTooltip:Show()
end)
specialButton:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- Creates grid of buttons
for i = 1, 15 do
   local emoteButton = CreateFrame("Button", "EmoteButton" .. i, WoWzersFrame)
   emoteButton:SetSize(48, 48)
   local icon = emoteButton:CreateTexture(nil, "ARTWORK")
   icon:SetAllPoints(emoteButton)
   emoteButton.icon = icon
   PopulateButtons(emoteButton, EmotesList[i])
   
   if i == 1 then
        emoteButton:SetPoint("TOPLEFT", WoWzersFrame, "TOPLEFT", 48, -32)
   else

        if (i - 1) % 3 == 0 then
            emoteButton:SetPoint("TOPLEFT", emoteButtons[i - 3], "BOTTOMLEFT", 0, -32)
        else
            emoteButton:SetPoint("TOPLEFT", emoteButtons[i - 1], "TOPRIGHT", 48, 0)
        end
   end
   emoteButtons[i] = emoteButton
end

-- OpenClose function for keybind
function OpenCloseFrame()
    if WoWzersFrame:IsShown() then
        WoWzersFrame:Hide()
    else
        RefreshGrid()
        WoWzersFrame:Show()
    end
end

--Slash command
SLASH_WOWZERS1= "/wowzers"
SlashCmdList["WOWZERS"] = function(msg)
    OpenCloseFrame()
end

