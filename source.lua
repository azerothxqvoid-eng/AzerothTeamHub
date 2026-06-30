local Library = {}
local TweenService = game:GetService("TweenService")

-- 🔒 الإشعار المحمي جوه قلب المكتبة ومستحيل حد يشيله
pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "SYSTEM INFO",
        Text = "This library from Azeroth team",
        Duration = 5,
        Button1 = "OK"
    })
end)

function Library:CreateWindow(title, customTheme)
    -- إعداد الألوان الافتراضية لو المستخدم مغيرهاش من بره
    local Theme = {
        BackgroundColor = Color3.fromRGB(20, 20, 20),
        HeaderColor = Color3.fromRGB(30, 30, 30),
        TextColor = Color3.fromRGB(255, 255, 255),
        AccentColor = Color3.fromRGB(0, 170, 255)
    }
    
    -- دمج الألوان المخصصة لو المستخدم بعتها من بره
    if customTheme then
        for k, v in pairs(customTheme) do
            Theme[k] = v
        end
    end

    -- إنشاء الـ GUI الرئيسي
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AzerothEngineUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- حماية الـ GUI من الحذف أو الكشف (تشتغل على مشغلات الموبايل المحترمة)
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
        ScreenGui.Parent = game.CoreGui
    elseif gethui then
        ScreenGui.Parent = gethui()
    else
        ScreenGui.Parent = game.CoreGui
    end

    -- 🔳 زر الفتح والإغلاق (أبيض شفاف، في أعلى منتصف الشاشة)
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Name = "ToggleMenuBtn"
    ToggleButton.Parent = ScreenGui
    ToggleButton.Size = UDim2.new(0, 120, 0, 30)
    ToggleButton.Position = UDim2.new(0.5, -60, 0, 5) -- أعلى المنتصف تماماً
    ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.BackgroundTransparency = 0.75 -- شفافية بيضاء ناعمة
    ToggleButton.Text = title or "MENU"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleButton.Font = Enum.Font.GothamBold
    ToggleButton.TextSize = 13
    
    -- تنعيم حواف الزرار
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = ToggleButton

    -- 🖥️ اللوحة الرئيسية (المنيو)
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Parent = ScreenGui
    MainFrame.Size = UDim2.new(0, 340, 0, 240)
    -- بتبدأ مخفية فوق الشاشة تماماً عشان الأنيميشن
    MainFrame.Position = UDim2.new(0.5, -170, 0, -250)
    MainFrame.BackgroundColor3 = Theme.BackgroundColor
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim.new(0, 8)
    MainCorner.Parent = MainFrame

    -- الهيدر (العنوان العلوي للمنيو)
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Parent = MainFrame
    Header.Size = UDim2.new(1, 0, 0, 35)
    Header.BackgroundColor3 = Theme.HeaderColor
    Header.BorderSizePixel = 0

    local HeaderCorner = Instance.new("UICorner")
    HeaderCorner.CornerRadius = UDim.new(0, 8)
    HeaderCorner.Parent = Header

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Parent = Header
    TitleLabel.Size = UDim2.new(1, -20, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = title or "Azeroth Hub"
    TitleLabel.TextColor3 = Theme.TextColor
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 16
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

    -- قائمة العناصر (الـ Containers للـ Sliders)
    local Container = Instance.new("ScrollingFrame")
    Container.Parent = MainFrame
    Container.Size = UDim2.new(1, -20, 1, -45)
    Container.Position = UDim2.new(0, 10, 0, 40)
    Container.BackgroundTransparency = 1
    Container.BorderSizePixel = 0
    Container.ScrollBarThickness = 2
    Container.CanvasSize = UDim2.new(0, 0, 0, 0)

    local UIListLayout = Instance.new("UIListLayout")
    UIListLayout.Parent = Container
    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Padding = UDim.new(0, 8)

    -- 🎬 أنيميشن النزول والطلوع السلس جداً (Toggle Mechanics)
    local isOpen = false
    ToggleButton.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetPosition
        if isOpen then
            targetPosition = UDim2.new(0.5, -170, 0, 45) -- هتنزل تقف تحت الزرار بشكل شيك
        else
            targetPosition = UDim2.new(0.5, -170, 0, -250) -- تطلع تختفي فوق الشاشة
        end
        
        TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingStyle.Out), {Position = targetPosition}):Play()
    end)

    -- لجعل المنيو قابلة للسحب بالإصبع أو الماوس (Draggable) للكمبيوتر والموبايل
    local dragging, dragInput, dragStart, startPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- الدوال الفرعية للمكتبة
    local Window = {}
    
    function Window:CreateTab(tabName)
        local Tab = {}
        
        function Tab:AddSlider(text, optionName, maxValue, callback)
            callback = callback or function() end
            
            local SliderFrame = Instance.new("Frame")
            SliderFrame.Parent = Container
            SliderFrame.Size = UDim2.new(1, 0, 0, 45)
            SliderFrame.BackgroundColor3 = Theme.HeaderColor
            SliderFrame.BorderSizePixel = 0
            
            local SliderCorner = Instance.new("UICorner")
            SliderCorner.CornerRadius = UDim.new(0, 6)
            SliderCorner.Parent = SliderFrame
            
            local SliderLabel = Instance.new("TextLabel")
            SliderLabel.Parent = SliderFrame
            SliderLabel.Size = UDim2.new(1, -60, 0, 20)
            SliderLabel.Position = UDim2.new(0, 10, 0, 2)
            SliderLabel.BackgroundTransparency = 1
            SliderLabel.Text = text .. ": 0"
            SliderLabel.TextColor3 = Theme.TextColor
            SliderLabel.Font = Enum.Font.Gotham
            SliderLabel.TextSize = 12
            SliderLabel.TextXAlignment = Enum.TextXAlignment.Left

            local SliderBarBg = Instance.new("TextButton")
            SliderBarBg.Name = "SliderBarBg"
            SliderBarBg.Parent = SliderFrame
            SliderBarBg.Size = UDim2.new(1, -20, 0, 6)
            SliderBarBg.Position = UDim2.new(0, 10, 0, 28)
            SliderBarBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            SliderBarBg.Text = ""
            SliderBarBg.AutoButtonColor = false
            
            local BarCorner = Instance.new("UICorner")
            BarCorner.CornerRadius = UDim.new(0, 3)
            BarCorner.Parent = SliderBarBg

            local SliderBarFill = Instance.new("Frame")
            SliderBarFill.Parent = SliderBarBg
            SliderBarFill.Size = UDim2.new(0, 0, 1, 0)
            SliderBarFill.BackgroundColor3 = Theme.AccentColor
            SliderBarFill.BorderSizePixel = 0
            
            local FillCorner = Instance.new("UICorner")
            FillCorner.CornerRadius = UDim.new(0, 3)
            FillCorner.Parent = SliderBarFill

            -- برمجة عمل السلايدر باللمس أو الماوس بدقة
            local slideDragging = false
            local function updateSlider(input)
                local location = input.Position.X
                local startPos = SliderBarBg.AbsolutePosition.X
                local width = SliderBarBg.AbsoluteSize.X
                local percentage = math.clamp((location - startPos) / width, 0, 1)
                
                SliderBarFill.Size = UDim2.new(percentage, 0, 1, 0)
                local value = math.round(percentage * maxValue)
                SliderLabel.Text = text .. ": " .. tostring(value)
                
                -- تشغيل الوظيفة (مثل تغيير السرعة) فوراً
                pcall(callback, value)
            end

            SliderBarBg.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    slideDragging = true
                    updateSlider(input)
                end
            end)

            game:GetService("UserInputService").InputChanged:Connect(function(input)
                if slideDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    updateSlider(input)
                end
            end)

            game:GetService("UserInputService").InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    slideDragging = false
                end
            end)
            
            Container.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
        end
        
        return Tab
    end
    
    return Window
end

return Library

