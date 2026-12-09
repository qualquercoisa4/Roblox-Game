-- Extract only static UI elements from the original licensed template.
local fs=require("@lune/fs")
local roblox=require("@lune/roblox")
local roots=roblox.deserializeModel(fs.readFile("vendor/steal-egg-kit.rbxm"))
local function find(name,class)
 for _,root in ipairs(roots) do
  if root.Name==name and root.ClassName==class then return root end
  for _,obj in ipairs(root:GetDescendants()) do
   if obj.Name==name and obj.ClassName==class then return obj end
  end
 end
 error("Missing original template "..name)
end
local allowed={Folder=true,Frame=true,ImageLabel=true,ImageButton=true,TextLabel=true,TextButton=true,UIStroke=true,UIGradient=true,UICorner=true,UIAspectRatioConstraint=true,UISizeConstraint=true,UITextSizeConstraint=true,UIScale=true,UIListLayout=true,UIGridLayout=true,UIPadding=true,UIFlexItem=true}
local out=roblox.Instance.new("Folder")
out.Name="ShopTemplates"
local function keep(source,name)
 assert(source,"Missing template "..name)
 local copy=source:Clone()
 -- No scripts, remotes, values, sounds, executable code or gameplay objects may ship.
 for _,obj in ipairs(copy:GetDescendants()) do
  if obj.Parent and not allowed[obj.ClassName] then obj:Destroy() end
 end
 copy.Name=name
 copy.Parent=out
 return copy
end
local trail=find("TrailShop","ScreenGui"):FindFirstChild("Frame")
local paid=find("RobuxShop","ScreenGui"):FindFirstChild("Frame")
local trailList=trail:FindFirstChild("ScrollingFrame")
local paidList=paid:FindFirstChild("ScrollingFrame")
local panel=keep(trail,"Panel")
for _,child in ipairs(panel:GetChildren()) do
 if child.Name=="ScrollingFrame" or child.Name=="Header" or child.Name=="Close" or child.ClassName=="UIAspectRatioConstraint" or child.ClassName=="UISizeConstraint" then child:Destroy() end
end
keep(trail:FindFirstChild("Header"),"CoinHeader")
keep(paid:FindFirstChild("Header"),"RobuxHeader")
keep(trail:FindFirstChild("Close"),"Close")
local names={Red="RedTrail",Blue="BlueTrail",Green="GreenTrail",Yellow="GoldenTrail",Purple="PurpleTrail",Rainbow="GalaxyTrail"}
for name,source in pairs(names) do keep(trailList:FindFirstChild(source),name) end
local gear=paidList:FindFirstChild("Passes"):FindFirstChild("Growth")
keep(gear,"Gear")
keep(trailList:FindFirstChild("RedTrail"):FindFirstChild("LockedControls"):FindFirstChild("BuyCash"),"CoinButton")
keep(gear:FindFirstChild("Btns"):FindFirstChild("Buy"),"RobuxButton")
for _,obj in ipairs(out:GetDescendants()) do assert(allowed[obj.ClassName],"Unexpected imported class "..obj.ClassName) end
fs.writeFile("vendor/ShopTemplates.rbxm",roblox.serializeModel({out}))
print("Original template extracted; static UI instances:",#out:GetDescendants())
