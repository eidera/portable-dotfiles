-- サウンドメニューを Option+クリックで開く
-- macOS 26(Tahoe): Control Center のメニューバー項目
-- macOS 27+: MenuBarAgent 配下（AXGroup でラップされる）

local function attr(el, name)
    if not el then return nil end
    return el:attributeValue(name)
end

local function isSoundItem(el)
    if not el then return false end
    local ident = attr(el, "AXIdentifier")
    if ident == "com.apple.menuextra.sound" then
        return true
    end
    local desc = attr(el, "AXDescription")
    if desc == "サウンド" or desc == "Sound" then
        return true
    end
    local title = attr(el, "AXTitle")
    if title == "サウンド" or title == "Sound" then
        return true
    end
    return false
end

-- MenuBarAgent では AXGroup(AXHostingView) の内側に実体がある
local function findSoundInTree(el, depth)
    if not el or depth > 6 then return nil end
    if isSoundItem(el) then
        return el
    end
    local children = attr(el, "AXChildren") or {}
    for _, child in ipairs(children) do
        local found = findSoundInTree(child, depth + 1)
        if found then return found end
    end
    return nil
end

local function axAppForBundle(bundleID)
    local apps = hs.application.applicationsForBundleID(bundleID)
    if not apps or #apps == 0 then return nil, nil end
    local app = apps[1]
    return app, hs.axuielement.applicationElement(app)
end

local function findSoundItem()
    -- 1) macOS 27+: MenuBarAgent
    local _, mbaAx = axAppForBundle("com.apple.MenuBarAgent")
    if mbaAx then
        local found = findSoundInTree(mbaAx, 0)
        if found then
            return found
        end
    end

    -- 2) Tahoe 以前: Control Center（日本語名 / bundle）
    local ccApp = hs.appfinder.appFromName("コントロールセンター")
        or hs.appfinder.appFromName("Control Center")
    local ccAx = nil
    if ccApp then
        ccAx = hs.axuielement.applicationElement(ccApp)
    else
        local _, ax = axAppForBundle("com.apple.controlcenter")
        ccAx = ax
    end
    if ccAx then
        local found = findSoundInTree(ccAx, 0)
        if found then
            return found
        end
    end

    return nil
end

local function optionClick(point)
    hs.eventtap.event.newMouseEvent(
        hs.eventtap.event.types.leftMouseDown,
        point
    ):setFlags({ alt = true }):post()

    hs.timer.usleep(100000)

    hs.eventtap.event.newMouseEvent(
        hs.eventtap.event.types.leftMouseUp,
        point
    ):setFlags({ alt = true }):post()
end

hs.hotkey.bind({ "alt", "cmd" }, "E", function()
    local soundItem = findSoundItem()
    if not soundItem then
        hs.alert.show("サウンド項目が見つかりません")
        return
    end

    local position = attr(soundItem, "AXPosition")
    local size = attr(soundItem, "AXSize")
    if not position or not size then
        hs.alert.show("サウンド項目の位置が取れません")
        return
    end

    optionClick({
        x = position.x + size.w / 2,
        y = position.y + size.h / 2,
    })
end)
