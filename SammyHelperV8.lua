-- SAMMY HELPER V8 FINAL
-- Client-side manual helper UI for a Roblox experience you own or are authorized to test.
-- Includes manual fragment collection, pasted-text token suggestions, and riddle notes.
-- Does not read global chat, capture/OCR the live screen, automate purchases, or auto-redeem.
-- Run as a LocalScript in an authorized Roblox Studio experience.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then
    warn("[Sammy Helper V8] LocalPlayer tidak tersedia.")
    return
end

local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "SammyHelperV8"

local previous = playerGui:FindFirstChild(GUI_NAME)
if previous then
    previous:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(18, 24, 37),
    panel = Color3.fromRGB(31, 41, 59),
    panel2 = Color3.fromRGB(40, 52, 73),
    blue = Color3.fromRGB(55, 130, 220),
    green = Color3.fromRGB(48, 145, 105),
    red = Color3.fromRGB(180, 65, 75),
    text = Color3.fromRGB(240, 244, 250),
    muted = Color3.fromRGB(165, 178, 198),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, object)
end

local function addStroke(object, color, thickness)
    create("UIStroke", {
        Color = color or COLORS.blue,
        Thickness = thickness or 1,
        Transparency = 0.15,
    }, object)
end

local function makeLabel(parent, text, size, position, textSize)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Size = size,
        Position = position,
        Font = Enum.Font.Gotham,
        Text = text,
        TextSize = textSize or 12,
        TextColor3 = COLORS.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local function makeButton(parent, text, size, position, color)
    local button = create("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = color or COLORS.blue,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Font = Enum.Font.GothamBold,
        Text = text,
        TextSize = 12,
        TextColor3 = Color3.new(1, 1, 1),
    }, parent)
    addCorner(button, 8)
    return button
end

local function makeTextBox(parent, placeholder, size, position, multiline)
    local box = create("TextBox", {
        Size = size,
        Position = position,
        BackgroundColor3 = COLORS.panel2,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        Text = "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = COLORS.muted,
        TextColor3 = COLORS.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
        TextWrapped = multiline or false,
        MultiLine = multiline or false,
    }, parent)
    addCorner(box, 8)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 9),
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 5),
    }, box)
    return box
end

local gui = create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 340, 0, 480),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
}, gui)
addCorner(main, 12)
addStroke(main, COLORS.blue, 1.5)

local sizeConstraint = create("UISizeConstraint", {
    MinSize = Vector2.new(290, 280),
    MaxSize = Vector2.new(420, 560),
}, main)

local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
addCorner(header, 12)

makeLabel(header, "SAMMY HELPER V8", UDim2.new(1, -100, 1, 0), UDim2.fromOffset(12, 0), 15).Font = Enum.Font.GothamBold
local minimizeButton = makeButton(header, "—", UDim2.fromOffset(30, 28), UDim2.new(1, -70, 0, 8), COLORS.blue)
local closeButton = makeButton(header, "X", UDim2.fromOffset(30, 28), UDim2.new(1, -36, 0, 8), COLORS.red)

local body = create("Frame", {
    Name = "Body",
    Size = UDim2.new(1, -16, 1, -54),
    Position = UDim2.fromOffset(8, 50),
    BackgroundTransparency = 1,
}, main)

local tabs = create("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
}, body)

local collectorTab = makeButton(tabs, "COLLECTOR", UDim2.new(1/3, -5, 1, 0), UDim2.fromOffset(0, 0))
local chatTab = makeButton(tabs, "CHAT TEXT", UDim2.new(1/3, -5, 1, 0), UDim2.new(1/3, 3, 0, 0), COLORS.panel)
local riddleTab = makeButton(tabs, "RIDDLE", UDim2.new(1/3, -5, 1, 0), UDim2.new(2/3, 6, 0, 0), COLORS.panel)

local pages = create("Frame", {
    Size = UDim2.new(1, 0, 1, -42),
    Position = UDim2.fromOffset(0, 42),
    BackgroundTransparency = 1,
}, body)

local collectorPage = create("ScrollingFrame", {
    Name = "CollectorPage",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 420),
}, pages)

makeLabel(collectorPage, "Masukkan fragmen yang kamu peroleh, satu per baris.", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 0), 11)
local countButton = makeButton(collectorPage, "TARGET: 3", UDim2.new(0.38, -4, 0, 32), UDim2.new(0.62, 4, 0, 38), COLORS.panel2)
local countStatus = makeLabel(collectorPage, "0 fragmen tersimpan", UDim2.new(0.62, -4, 0, 32), UDim2.fromOffset(0, 38), 10)
countStatus.TextColor3 = COLORS.muted

local fragmentInput = makeTextBox(collectorPage, "Fragmen kode — satu per baris", UDim2.new(1, 0, 0, 86), UDim2.fromOffset(0, 78), true)
local addButton = makeButton(collectorPage, "ADD FRAGMENTS", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 172), COLORS.green)
local combinedOutput = makeTextBox(collectorPage, "Hasil gabungan muncul di sini", UDim2.new(1, 0, 0, 54), UDim2.fromOffset(0, 214), false)
combinedOutput.TextEditable = false
local copyButton = makeButton(collectorPage, "SELECT OUTPUT", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 278), COLORS.blue)
local resetButton = makeButton(collectorPage, "RESET FRAGMENTS", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 318), COLORS.red)
local collectorInfo = makeLabel(collectorPage, "Helper manual: tidak membaca chat atau menekan tombol game.", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 360), 10)
collectorInfo.TextColor3 = COLORS.muted

local chatPage = create("ScrollingFrame", {
    Name = "ChatTextPage",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 440),
    Visible = false,
}, pages)

makeLabel(chatPage, "TEMPEL TEKS CHAT / PETUNJUK DI BAWAH", UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 0), 11).Font = Enum.Font.GothamBold
local chatInput = makeTextBox(chatPage, "Tempel teks yang kamu salin secara manual...", UDim2.new(1, 0, 0, 120), UDim2.fromOffset(0, 36), true)
local analyzeChatButton = makeButton(chatPage, "ANALYZE TEXT", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 166), COLORS.green)
local chatResult = makeTextBox(chatPage, "Hasil analisis akan tampil di sini", UDim2.new(1, 0, 0, 120), UDim2.fromOffset(0, 208), true)
chatResult.TextEditable = false
local addCandidateButton = makeButton(chatPage, "ADD CANDIDATES TO COLLECTOR", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 336), COLORS.blue)
local clearChatButton = makeButton(chatPage, "CLEAR TEXT", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 378), COLORS.red)
local chatInfo = makeLabel(chatPage, "Manual only: tidak memantau chat global atau membaca layar game.", UDim2.new(1, 0, 0, 38), UDim2.fromOffset(0, 416), 10)
chatInfo.TextColor3 = COLORS.muted

local riddlePage = create("ScrollingFrame", {
    Name = "RiddlePage",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new(0, 0, 0, 470),
    Visible = false,
}, pages)

makeLabel(riddlePage, "RIDDLE WORKSPACE", UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 0), 13).Font = Enum.Font.GothamBold
local riddleQuestion = makeTextBox(riddlePage, "Masukkan pertanyaan atau petunjuk...", UDim2.new(1, 0, 0, 94), UDim2.fromOffset(0, 32), true)
local riddleGuess = makeTextBox(riddlePage, "Tulis dugaan jawaban...", UDim2.new(1, 0, 0, 40), UDim2.fromOffset(0, 136), false)
local riddleNotes = makeTextBox(riddlePage, "Catatan tambahan...", UDim2.new(1, 0, 0, 72), UDim2.fromOffset(0, 186), true)
local combineRiddleButton = makeButton(riddlePage, "COMBINE RIDDLE NOTES", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 270), COLORS.green)
local clearRiddleButton = makeButton(riddlePage, "CLEAR RIDDLE", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 312), COLORS.red)
local riddleOutput = makeTextBox(riddlePage, "Ringkasan riddle akan tampil di sini", UDim2.new(1, 0, 0, 100), UDim2.fromOffset(0, 354), true)
riddleOutput.TextEditable = false

local footer = makeLabel(body, "Status: siap", UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 1, -18), 10)
footer.TextColor3 = COLORS.muted

local fragments = {}
local analyzedCandidates = {}
local targetCount = 3

local function refreshCollector(message)
    combinedOutput.Text = table.concat(fragments, "")
    countStatus.Text = string.format("%d fragmen tersimpan / target %d", #fragments, targetCount)
    footer.Text = "Status: " .. (message or "siap")
end

countButton.Activated:Connect(function()
    targetCount = (targetCount % 8) + 1
    countButton.Text = "TARGET: " .. targetCount
    refreshCollector("target diubah")
end)

addButton.Activated:Connect(function()
    local added = 0
    for line in fragmentInput.Text:gmatch("[^\r\n]+") do
        local value = line:match("^%s*(.-)%s*$") or ""
        value = value:gsub("%s+", "")
        if #value > 0 and #value <= 40 and value:match("^[%w]+$") then
            table.insert(fragments, value)
            added += 1
        end
    end
    fragmentInput.Text = ""
    refreshCollector(added .. " fragmen ditambahkan")
end)

copyButton.Activated:Connect(function()
    combinedOutput:CaptureFocus()
    combinedOutput.CursorPosition = #combinedOutput.Text + 1
    footer.Text = "Status: pilih teks output untuk menyalin"
end)

resetButton.Activated:Connect(function()
    table.clear(fragments)
    refreshCollector("fragmen direset")
end)

combineRiddleButton.Activated:Connect(function()
    local sections = {}
    if riddleQuestion.Text:gsub("%s", "") ~= "" then
        table.insert(sections, "RIDDLE:\n" .. riddleQuestion.Text)
    end
    if riddleGuess.Text:gsub("%s", "") ~= "" then
        table.insert(sections, "DUGAAN:\n" .. riddleGuess.Text)
    end
    if riddleNotes.Text:gsub("%s", "") ~= "" then
        table.insert(sections, "CATATAN:\n" .. riddleNotes.Text)
    end
    riddleOutput.Text = #sections > 0 and table.concat(sections, "\n\n") or "Isi petunjuk, dugaan, atau catatan terlebih dahulu."
    footer.Text = "Status: catatan riddle digabung"
end)

local function analyzePastedText(text)
    local found = {}
    local seen = {}
    -- Candidate tokens are intentionally suggestions only; review them before adding.
    for token in text:gmatch("[%w]+") do
        if #token >= 2 and #token <= 40 and token:match("%d") and not seen[token] then
            seen[token] = true
            table.insert(found, token)
        end
    end
    return found
end

analyzeChatButton.Activated:Connect(function()
    analyzedCandidates = analyzePastedText(chatInput.Text)
    if #analyzedCandidates == 0 then
        chatResult.Text = "Tidak ditemukan kandidat token berisi angka. Coba tempel teks yang lebih lengkap."
    else
        chatResult.Text = "KANDIDAT (periksa secara manual):\n" .. table.concat(analyzedCandidates, "\n")
    end
    footer.Text = "Status: analisis teks manual selesai"
end)

addCandidateButton.Activated:Connect(function()
    local added = 0
    for _, candidate in ipairs(analyzedCandidates) do
        if #fragments < 50 then
            table.insert(fragments, candidate)
            added += 1
        end
    end
    refreshCollector(added .. " kandidat ditambahkan dari teks")
end)

clearChatButton.Activated:Connect(function()
    chatInput.Text = ""
    chatResult.Text = ""
    analyzedCandidates = {}
    footer.Text = "Status: teks analyzer dibersihkan"
end)

clearRiddleButton.Activated:Connect(function()
    riddleQuestion.Text = ""
    riddleGuess.Text = ""
    riddleNotes.Text = ""
    riddleOutput.Text = ""
    footer.Text = "Status: riddle dibersihkan"
end)

local function showPage(pageName)
    collectorPage.Visible = pageName == "collector"
    chatPage.Visible = pageName == "chat"
    riddlePage.Visible = pageName == "riddle"
    collectorTab.BackgroundColor3 = pageName == "collector" and COLORS.blue or COLORS.panel
    chatTab.BackgroundColor3 = pageName == "chat" and COLORS.blue or COLORS.panel
    riddleTab.BackgroundColor3 = pageName == "riddle" and COLORS.blue or COLORS.panel
end

collectorTab.Activated:Connect(function()
    showPage("collector")
end)

chatTab.Activated:Connect(function()
    showPage("chat")
end)

riddleTab.Activated:Connect(function()
    showPage("riddle")
end)

local minimized = false
minimizeButton.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    main.Size = minimized and UDim2.new(0, 340, 0, 44) or UDim2.new(0, 340, 0, 480)
    minimizeButton.Text = minimized and "+" or "—"
end)

closeButton.Activated:Connect(function()
    gui:Destroy()
end)

-- Touch-friendly drag support for the title bar.
local dragging = false
local dragInput
local dragStart
local startPosition

header.InputBegan:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inputObject.Position
        startPosition = main.Position
        dragInput = inputObject
    end
end)

header.InputChanged:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseMovement
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragInput = inputObject
    end
end)

UserInputService.InputChanged:Connect(function(inputObject)
    if dragging and (inputObject == dragInput or inputObject.UserInputType == Enum.UserInputType.Touch) then
        local delta = inputObject.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

refreshCollector("GUI berhasil dibuat")
print("[Sammy Helper V8] GUI siap. Chat Text Analyzer manual aktif.")
