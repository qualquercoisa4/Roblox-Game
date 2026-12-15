if game.PlaceId~=132722897772613 and not game:GetService("RunService"):IsStudio() then return end
local R=game:GetService("RunService")
local S=game:GetService("StarterGui")
local P=game:GetService("Players")
local camera=workspace.CurrentCamera
while not camera do R.RenderStepped:Wait();camera=workspace.CurrentCamera end
local gui=Instance.new("ScreenGui");gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=P.LocalPlayer:WaitForChild("PlayerGui")
local frame=Instance.new("TextLabel");frame.Size=UDim2.fromScale(1,1);frame.BackgroundColor3=Color3.fromRGB(18,24,20);frame.TextColor3=Color3.new(1,1,1);frame.Text="Montando a cena...";frame.TextScaled=true;frame.Parent=gui
local function hide()
 pcall(function() S:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
 pcall(function() S:SetCore("TopbarEnabled",false) end)
end
hide()
local function lock()
 camera.CameraType=Enum.CameraType.Scriptable
 camera.FieldOfView=38
 camera.CFrame=CFrame.lookAt(Vector3.new(0,6.4,20.5),Vector3.new(0,5.0,-3))
 camera.Focus=CFrame.new(0,4,-3)
end
R:BindToRenderStep("PhotoCamera",Enum.RenderPriority.Camera.Value+10,lock)
while not workspace:GetAttribute("PhotoReady") do task.wait(.15) end
for _=1,5 do hide();task.wait(.1) end
gui:Destroy()
