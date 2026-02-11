local Players = game:GetService("Players")
local player = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = "Weapon Intelligence System",
    SubTitle = "v19 (Stat Editor)",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 520), -- 입력창 공간 확보를 위해 높이 조절
    Acrylic = true,
    Theme = "Dark"
})

local MainTab = Window:AddTab({ Title = "Intelligence", Icon = "crosshair" })

-- [핵심] 물리적 강제 삭제 함수 (v17 방식)
local function forceCleanup()
    pcall(function()
        local scrollContent = MainTab.Container and MainTab.Container:FindFirstChild("ScrollContent", true)
        if scrollContent then
            for _, child in ipairs(scrollContent:GetChildren()) do
                if child:IsA("GuiObject") and child.Name ~= "UIListLayout" then
                    -- 리프레시 버튼은 보호
                    local isRefreshBtn = child:FindFirstChild("Title") and child.Title.Text == "Refresh Inventory"
                    if not isRefreshBtn then
                        child:Destroy()
                    end
                end
            end
        end
    end)
    if MainTab.Elements then table.clear(MainTab.Elements) end
end

-- 무기 분석 및 에디터 생성
local function updateWeaponList()
    forceCleanup()
    task.wait(0.05)

    local locations = {player:FindFirstChild("Backpack"), player.Character}
    
    for _, loc in ipairs(locations) do
        if not loc then continue end
        for _, tool in ipairs(loc:GetChildren()) do
            if not tool:IsA("Tool") then continue end

            local fireScript = tool:FindFirstChild("FireScript", true)
            if not fireScript then continue end

            local attachFolder = tool:FindFirstChild("AttachmentFolder", true) or tool:FindFirstChild("attachments", true) or tool:FindFirstChild("Attachments", true)
            
            -- [판정] Tagged 여부는 오직 Skeleton Grip과 Oil Filter로만
            local hasSkeleton = attachFolder and attachFolder:FindFirstChild("Skeleton Grip")
            local hasOil = attachFolder and attachFolder:FindFirstChild("Oil Filter")
            local isTagged = (hasSkeleton ~= nil and hasOil ~= nil)

            local sectionTitle = isTagged and "⭐ [Tagged] " .. tool.Name or "🔫 " .. tool.Name
            local NewSection = MainTab:AddSection(sectionTitle)

            if attachFolder then
                for _, att in ipairs(attachFolder:GetChildren()) do
                    if att.Name == "Stats" then continue end -- Stats 폴더 자체는 제외

                    -- 부착물 이름 표시
                    NewSection:AddParagraph({ Title = "📦 " .. att.Name })

                    -- 부착물 내의 Stats 폴더 탐색
                    local statsFolder = att:FindFirstChild("Stats", true)
                    if statsFolder then
                        for _, stat in ipairs(statsFolder:GetChildren()) do
                            if stat:IsA("NumberValue") or stat:IsA("IntValue") then
                                -- [수정 기능] 입력창 추가
                                NewSection:AddInput(att.Name .. stat.Name, {
                                    Title = "      ㄴ " .. stat.Name,
                                    Default = tostring(stat.Value),
                                    Placeholder = "Enter value...",
                                    Numeric = true, -- 숫자만 입력 가능
                                    Finished = true, -- 엔터 칠 때만 실행
                                    Callback = function(Value)
                                        local numValue = tonumber(Value)
                                        if numValue then
                                            stat.Value = numValue
                                            Fluent:Notify({
                                                Title = "Stat Updated",
                                                Content = att.Name .. " -> " .. stat.Name .. " : " .. Value,
                                                Duration = 2
                                            })
                                        end
                                    end
                                })
                            end
                        end
                    end
                end
            end
        end
    end
end

-- 리프레시 버튼 (v17 방식대로 보호됨)
MainTab:AddButton({
    Title = "Refresh Inventory",
    Description = "모든 섹션을 밀어버리고 다시 스캔합니다.",
    Callback = function()
        updateWeaponList()
        Fluent:Notify({ Title = "Hard Reset", Content = "스캔 완료 및 에디터 갱신", Duration = 2 })
    end
})

-- 초기 실행
updateWeaponList()
