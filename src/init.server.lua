local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("Studio Inspector")
local button = toolbar:CreateButton("Inspector", "Inspect your project", "")
local widget = plugin:CreateDockWidgetPluginGui("StudioInspectorV1", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 380, 520, 280, 300))
widget.Title = "Studio Inspector"
local root = Instance.new("Frame", widget)
root.Size = UDim2.fromScale(1,1)
root.BackgroundColor3 = Color3.fromRGB(30,33,39)
local function label(parent, text, height, class)
 local x = Instance.new(class or "TextLabel", parent)
 x.Size = UDim2.new(1,0,0,height)
 x.BackgroundColor3 = Color3.fromRGB(43,48,57)
 x.TextColor3 = Color3.fromRGB(240,242,246)
 x.Font = Enum.Font.Gotham
 x.TextSize = 14
 x.TextWrapped = true
 x.Text = text
 return x
end
local scan = label(root,"Scan project",40,"TextButton")
local status = label(root,"Ready to scan",48)
status.Position = UDim2.fromOffset(0,44)
local list = Instance.new("ScrollingFrame",root)
list.Position = UDim2.fromOffset(0,96)
list.Size = UDim2.new(1,0,1,-96)
list.BackgroundTransparency = 1
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.ScrollBarThickness = 6
local layout = Instance.new("UIListLayout",list)
layout.Padding = UDim.new(0,4)
local busy = false
local function run()
 if busy then return end
 busy = true
 for _, child in list:GetChildren() do if child:IsA("TextButton") then child:Destroy() end end
 status.Text = "Scanning..."
 local ok, err = pcall(function()
  local count, scripts, issues, shown, unreadable = 0,0,0,0,0
  local assets = {}
  local function report(obj, message)
   issues += 1
   if shown >= 300 then return end
   shown += 1
   local row = label(list,message .. "\n" .. obj:GetFullName(),56,"TextButton")
   row.Activated:Connect(function() if obj:IsDescendantOf(game) then Selection:Set({obj}) end end)
  end
  for _, serviceName in {"Workspace","ReplicatedStorage","ServerStorage","ServerScriptService","StarterGui","StarterPack","StarterPlayer","Lighting","SoundService"} do
   for _, obj in game:GetService(serviceName):GetDescendants() do
    count += 1
    if obj:IsA("LuaSourceContainer") then
     scripts += 1
     local readable, source = pcall(function() return obj.Source end)
     if readable then if source:match("^%s*$") then report(obj,"Empty script") end else unreadable += 1 end
    end
    if obj:IsA("BasePart") and not obj.Anchored and obj:IsDescendantOf(workspace) then report(obj,"Review unanchored part") end
    local asset
    if obj:IsA("MeshPart") then asset = obj.MeshId elseif obj:IsA("Sound") then asset = obj.SoundId elseif obj:IsA("Decal") then asset = obj.Texture end
    if asset and asset ~= "" then
     local key = obj.ClassName .. ":" .. asset
     if assets[key] then report(obj,"Repeated asset reference") else assets[key] = true end
    end
    if count % 250 == 0 then task.wait() end
   end
  end
  status.Text = string.format("%d instances | %d scripts\n%d findings (%d shown); %d unreadable scripts",count,scripts,issues,shown,unreadable)
 end)
 if not ok then status.Text = "Scan failed: " .. tostring(err) end
 busy = false
end
scan.Activated:Connect(run)
button.Click:Connect(function() widget.Enabled = not widget.Enabled end)
