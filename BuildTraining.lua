local world=workspace.ChromaticWorld
local old=world:FindFirstChild("Training")
if old then old:Destroy() end
local training=Instance.new("Folder",world); training.Name="Training"
local function part(parent,name,size,position,color,collidable,material)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=position
    p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
    p.Anchored=true; p.CanCollide=collidable; p.CanTouch=false; p.CanQuery=collidable; p.Parent=parent
    return p
end
local deep=Color3.fromRGB(35,54,77)
local mint=Color3.fromRGB(89,220,198)
for i,x in {-24,-10,4,18} do
    local model=Instance.new("Model",training); model.Name="Treadmill_"..i
    local z=36
    part(model,"Chassis",Vector3.new(8,.8,12),Vector3.new(x,.4,z),deep,true)
    local deck=part(model,"Deck",Vector3.new(6.8,.16,10.5),Vector3.new(x,.9,z),Color3.fromRGB(52,81,101),true)
    model.PrimaryPart=deck
    for j=1,6 do
        local stripe=part(model,"BeltStripe_"..j,Vector3.new(6.3,.045,.15),Vector3.new(x,1.02,z-4.5+(j-1)*1.5),mint,false,Enum.Material.Neon)
        stripe:SetAttribute("BeltOffset",(j-1)*1.5)
    end
    for _,side in {-1,1} do
        part(model,"SideRail",Vector3.new(.46,.5,11.4),Vector3.new(x+side*3.7,1.03,z),mint,false)
        part(model,"Handle",Vector3.new(.35,2.7,.35),Vector3.new(x+side*3.3,2.15,z-4.3),deep,false)
    end
    local display=part(model,"Display",Vector3.new(7,1.4,.65),Vector3.new(x,3.45,z-4.4),deep,false)
    local gui=Instance.new("BillboardGui",display); gui.Size=UDim2.fromOffset(140,42); gui.StudsOffset=Vector3.new(0,1.3,0); gui.MaxDistance=55; gui.AlwaysOnTop=true
    local text=Instance.new("TextLabel",gui); text.Size=UDim2.fromScale(1,1); text.BackgroundColor3=deep; text.TextColor3=mint; text.Font=Enum.Font.GothamBold; text.TextScaled=true; text.Text="ESTEIRA  "..i.."\nXP + PIGMENTO"
    local corner=Instance.new("UICorner",text); corner.CornerRadius=UDim.new(0,8)
end
return #training:GetChildren()
