local _, guide = ...

-- SavedVariables already scope this ledger to the local WoW account.
-- Shared storage is read live, never copied into a character's personal stock.
local ANIMA = 1813
local trackedItems, trackedCurrencies = {}, { [ANIMA] = true }
local function track(price)
    if price.costItemID then trackedItems[price.costItemID] = true end
    if price.currencyID then trackedCurrencies[price.currencyID] = true end
end

for _, routes in ipairs({ guide.Routes, guide.ReferenceRoutes }) do
    for _, route in pairs(routes) do
        track(route)
        if route.extraPrice then track(route.extraPrice) end
    end
end
for _, profile in pairs(guide.DifficultyWeights) do
    if profile.prices then
        for _, price in ipairs(profile.prices) do track(price) end
    end
    if profile.materials then
        for _, material in ipairs(profile.materials) do trackedItems[material.itemID] = true end
    end
end

local function read(fn, kind, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok then return guide.Read(value, kind) end
end

local function itemCount(id, bank, shared)
    local n = read(C_Item and C_Item.GetItemCount, "number", id, bank, false, bank, shared)
    if n and n >= 0 then return n end
end

-- One pass over equipped bags per change, even when listing the entire journal.
-- A bank or another character's snapshot cannot establish that an item is usable.
local bagItems
local function inBags(id)
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemID) then
        return (itemCount(id, false, false) or 0) > 0
    end
    if not bagItems then
        bagItems = {}
        for bag = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5 do
            local slots = read(C_Container.GetContainerNumSlots, "number", bag) or 0
            for slot = 1, slots do
                local item = read(C_Container.GetContainerItemID, "number", bag, slot)
                if item then bagItems[item] = true end
            end
        end
    end
    return bagItems[id]
end

function guide.MountItemInBags(mount)
    if mount.itemID and inBags(mount.itemID) then return mount.itemID end
    local items = mount.acquisition and mount.acquisition.items
    if items then
        for _, id in ipairs(items) do
            if id ~= mount.itemID and inBags(id) then return id end
        end
    end
end

function guide.ItemStock(id, personalOnly)
    trackedItems[id] = true
    local bags = itemCount(id, false, false)
    local personal = itemCount(id, true, false)
    local stock = { bags = bags }
    if not bags then return stock end
    if personal and personal >= bags then
        stock.bank = personal - bags
        if not personalOnly then
            local all = itemCount(id, true, true)
            if all and all >= personal then stock.shared = all - personal end
        end
    end
    return stock
end

function guide.CurrencyScope(id, info)
    trackedCurrencies[id] = true
    local wide
    if info then wide = guide.Read(info.isAccountWide, "boolean") end
    if wide == nil then
        wide = read(C_CurrencyInfo and C_CurrencyInfo.IsAccountWideCurrency, "boolean", id)
    end
    return wide
end

local function playerID()
    local guid = read(UnitGUID, "string", "player")
    if guid and guid ~= "" then return guid end
end

local function playerLabel()
    local ok, name, realm = pcall(UnitFullName, "player")
    name = ok and guide.Read(name, "string")
    realm = ok and guide.Read(realm, "string")
    if not name or name == "" then name = read(UnitName, "string", "player") end
    if not realm or realm == "" then realm = read(GetRealmName, "string") end
    if name and name ~= "" and realm and realm ~= "" then return name .. "-" .. realm end
end

function guide.SaveInventory(items, currencies)
    local guid, label = playerID(), playerLabel()
    local now = read(GetServerTime or time, "number")
    if not guid or not label or not now or type(MountCollectionGuideDB) ~= "table" then return end
    local db = MountCollectionGuideDB
    if type(db.inventory) ~= "table" then db.inventory = {} end
    local character = db.inventory[guid]
    if type(character) ~= "table" then
        character = {}
        db.inventory[guid] = character
    end
    character.label = label
    if type(character.items) ~= "table" then character.items = {} end
    if type(character.currencies) ~= "table" then character.currencies = {} end
    if items then
        for id in pairs(trackedItems) do
            local stock = guide.ItemStock(id, true)
            if stock.bags then
                stock.updated = now
                character.items[id] = stock
            end
        end
    end
    if currencies then
        for id in pairs(trackedCurrencies) do
            local info = read(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, "table", id)
            local wide = guide.CurrencyScope(id, info)
            local n = info and guide.Read(info.quantity, "number")
            if wide then
                character.currencies[id] = nil
            elseif wide == false and n and n >= 0 then
                character.currencies[id] = { quantity = n, updated = now,
                    covenantID = id == ANIMA and guide.ActiveCovenant() or nil }
            end
        end
    end
end

-- Merge bursts of bag / currency updates, even while the guide is closed.
local pending, itemsDirty, currenciesDirty
local indexedPrices
function guide.InventoryEvent(event)
    if event == "PLAYER_ENTERING_WORLD" or event == "BAG_UPDATE_DELAYED" then bagItems = nil end
    if event == "PLAYER_LOGOUT" then
        guide.SaveInventory(true, true)
        return
    end
    if event == "PLAYER_ENTERING_WORLD" then
        local prices = guide.Read(MCL_GUIDE_CURRENCY_DATA, "table")
        if prices and prices ~= indexedPrices then
            for spellID in pairs(prices) do
                local price = guide.SupplementalPrice(spellID)
                if price then track(price) end
            end
            indexedPrices = prices
        end
        itemsDirty, currenciesDirty = true, true
    elseif event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" or event == "BANKFRAME_CLOSED" then
        itemsDirty = true
    elseif event == "CURRENCY_DISPLAY_UPDATE" or event == "COVENANT_CHOSEN" then
        currenciesDirty = true
    else
        return
    end
    if pending then return end
    pending = true
    C_Timer.After(.5, function()
        pending = false
        guide.SaveInventory(itemsDirty, currenciesDirty)
        itemsDirty, currenciesDirty = false, false
    end)
end

local function amount(n)
    return n and tostring(n) or "未知"
end

local function personalText(stock)
    return "背包 " .. amount(stock.bags) .. " · 个人银行 " .. amount(stock.bank)
end

-- Keep one active reservoir per character. A partial stack cannot be pooled
-- across characters to buy another Traveler's Anima Cache.
function guide.AnimaOverview()
    local guid = playerID()
    local ledger = MountCollectionGuideDB and MountCollectionGuideDB.inventory
    local result = { rows = {}, total = 0, boxes = 0, known = 0 }
    local function append(label, n, covenantID, updated, current)
        if type(n) ~= "number" or n < 0 then n = nil end
        local boxes = n and math.floor(n / 1000)
        if n then
            result.known = result.known + 1
            result.total = result.total + n
            result.boxes = result.boxes + boxes
        end
        local stamp = type(updated) == "number" and read(date, "string", "%Y-%m-%d %H:%M", updated)
        result.rows[#result.rows + 1] = { label = label, quantity = n, boxes = boxes,
            covenantID = covenantID, current = current, stamp = stamp }
    end
    if guid then
        local info = read(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, "table", ANIMA)
        local n = info and guide.Read(info.quantity, "number")
        append(playerLabel() or "当前角色", n, guide.ActiveCovenant(), nil, true)
        if guide.CurrencyScope(ANIMA, info) then return result end
    end
    if type(ledger) == "table" then
        for other, character in pairs(ledger) do
            if other ~= guid and type(character) == "table" and type(character.label) == "string" then
                local entry = type(character.currencies) == "table" and character.currencies[ANIMA]
                if type(entry) ~= "table" then entry = {} end
                append(character.label, entry.quantity, entry.covenantID, entry.updated)
            end
        end
    end
    table.sort(result.rows, function(a, b)
        if a.quantity ~= b.quantity then return (a.quantity or -1) > (b.quantity or -1) end
        return a.label < b.label
    end)
    return result
end

local function snapshot(entry, label, item)
    if type(entry) ~= "table" then return end
    local n = item and entry.bags or entry.quantity
    if type(n) ~= "number" or n < 0 then return end
    if item and type(entry.bank) == "number" then n = n + entry.bank end
    local stamp = type(entry.updated) == "number" and read(date, "string", "%Y-%m-%d %H:%M", entry.updated)
    stamp = stamp or "时间未知"
    local where = item and (" · " .. personalText(entry)) or ""
    return { label = label, count = n, text = ("%s  %d%s\n%s"):format(label, n, where, stamp) }
end

local function inventoryFor(row, guid)
    local item, id = row.itemID ~= nil, row.itemID or row.currencyID
    local stock = row.stock
    local personal, summary
    if item then
        personal = stock.bags and (stock.bags + (stock.bank or 0))
        summary = "本角色" .. personalText(stock) .. " · 战团银行 " .. amount(stock.shared)
    else
        personal = row.current
        summary = "当前角色 " .. amount(row.current)
    end
    local known = 0
    local others = {}
    local records = MountCollectionGuideDB.inventory
    if guid and type(records) == "table" then
        for other, character in pairs(records) do
            if other ~= guid and type(character) == "table" and type(character.label) == "string" then
                local data = character[item and "items" or "currencies"]
                local record = type(data) == "table" and snapshot(data[id], character.label, item)
                if record then
                    known = known + 1
                    if record.count > 0 then others[#others + 1] = record end
                end
            end
        end
    end
    table.sort(others, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.label < b.label
    end)
    local details, extra = {}, 0
    for _, other in ipairs(others) do
        extra = extra + other.count
        details[#details + 1] = other.text
    end
    local subtotal = personal and (personal + extra)
    local total = subtotal and (subtotal + (stock and stock.shared or 0))
    if known == 0 then
        summary = summary .. "\n其他角色尚无记录"
        details[1] = "用同一子账号的其他角色登录一次，即可记录数量。"
    else
        summary = summary .. ("\n其他角色记录 %d"):format(extra)
        details[#details + 1] = ("已记录其他角色 %d 个，仅列出有库存的角色。离线数量以最后记录为准。"):format(known)
        if extra > 0 then
            details[#details + 1] = "其他角色的库存仅供参考，转移前请核对绑定及转移限制。"
        end
    end
    summary = summary .. " · 已知合计 " .. amount(total)
    if row.warbound and extra > 0 and total and row.current < row.required then
        local gap = row.required - total
        summary = summary .. (gap > 0 and (" · 调齐后还差 %d"):format(gap) or " · 按记录调齐后足够")
    end
    if item and subtotal then
        table.insert(details, 1, ("同子账号个人库存 %d · 战团银行单独计入合计"):format(subtotal))
    end
    return {
        key = (item and "item/" or "currency/") .. id,
        summary = summary, details = table.concat(details, "\n"),
        otherCount = extra, personalTotal = subtotal, knownTotal = total, characters = known,
    }
end

-- Only build character breakdowns for the selected mount, never during list sorting.
function guide.AttachInventory(report)
    local guid = playerID()
    for _, row in ipairs(report.rows) do
        if row.stock or (row.currencyID and row.accountWide == false) then
            row.inventory = inventoryFor(row, guid)
        elseif row.currencyID and row.accountWide then
            row.origin = row.origin .. " · 战团共享"
        end
    end
end
