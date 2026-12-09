local Players=game:GetService("Players")
local Marketplace=game:GetService("MarketplaceService")
local DSS=game:GetService("DataStoreService")
local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local config=RS:WaitForChild("JumpscareConfig")
local event=RS:WaitForChild("JumpscareEffect")
local receipts=DSS:GetDataStore("LavaJumpscareReceipts_v1")
local productId=0
local rentalIds={}
local rentalNames={["jetpack (1 round)"]={key="Jetpack",price=5},["magic carpet (1 round)"]={key="Carpet",price=10}}
local resolving=false
local function resolve()
 if resolving then return end
 resolving=true
 local found={}
 local ok,err=pcall(function()
  local pages=Marketplace:GetDeveloperProductsAsync()
  repeat
   for _,item in ipairs(pages:GetCurrentPage()) do
    local name=string.lower(tostring(item.Name))
    local rental=rentalNames[name]
    if rental then
     local id=tonumber(item.ProductId or item.DeveloperProductId or item.Id)
     if id and id>0 then
      local info=Marketplace:GetProductInfoAsync(id,Enum.InfoType.Product)
      rentalIds[id]=rental.key
      found[rental.key]=true
      config:SetAttribute("RentalId_"..rental.key,id)
      config:SetAttribute("RentalReady_"..rental.key,info.IsForSale==true and info.PriceInRobux==rental.price)
     end
    end
    if name=="jumpscare all!" then
     local id=tonumber(item.ProductId or item.DeveloperProductId or item.Id)
     if id and id>0 then
      productId=id
      found.Jumpscare=true
      local info=Marketplace:GetProductInfoAsync(id,Enum.InfoType.Product)
      config:SetAttribute("ProductId",id)
      config:SetAttribute("Ready",info.IsForSale==true and info.PriceInRobux==3)
     end
    end
   end
   if pages.IsFinished then break end
   pages:AdvanceToNextPageAsync()
  until false
  if not found.Jumpscare then config:SetAttribute("Ready",false) end
  for _,key in ipairs({"Jetpack","Carpet"}) do if not found[key] then config:SetAttribute("RentalReady_"..key,false) end end
 end)
 if not ok then warn("Jumpscare product unavailable",err);config:SetAttribute("Ready",false) end
 resolving=false
end
local seen={}
local busy={}
local queue={}
local worker=false
local function enqueue(name)
 table.insert(queue,name)
 if worker then return end
 worker=true
 task.spawn(function()
  while #queue>0 do
   local buyer=table.remove(queue,1)
   event:FireAllClients(buyer)
   task.wait(3.2)
  end
  worker=false
 end)
end
Marketplace.ProcessReceipt=function(receipt)
 if productId==0 or (receipt.ProductId~=productId and not rentalIds[receipt.ProductId]) then resolve() end
 local rental=rentalIds[receipt.ProductId]
 if rental then
  local p=Players:GetPlayerByUserId(receipt.PlayerId)
  local grant=game:GetService("ServerScriptService"):FindFirstChild("GrantLavaRental")
  if p and grant then
   local ok,result=pcall(function() return grant:Invoke(p,rental,tostring(receipt.PurchaseId)) end)
   if ok and result then return Enum.ProductPurchaseDecision.PurchaseGranted end
  end
  return Enum.ProductPurchaseDecision.NotProcessedYet
 end
 if productId==0 or receipt.ProductId~=productId then return Enum.ProductPurchaseDecision.NotProcessedYet end
 local player=Players:GetPlayerByUserId(receipt.PlayerId)
 if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
 local key=tostring(receipt.PurchaseId)
 if seen[key] then return Enum.ProductPurchaseDecision.PurchaseGranted end
 if busy[key] then return Enum.ProductPurchaseDecision.NotProcessedYet end
 busy[key]=true
 local token=Http:GenerateGUID(false)
 local ok,result=pcall(function()
  return receipts:UpdateAsync(key,function(old)
   if type(old)=="table" and old.delivered then return old end
   return {delivered=true,token=token,player=receipt.PlayerId,product=receipt.ProductId}
  end)
 end)
 if not ok or type(result)~="table" or not result.delivered then
  busy[key]=nil
  return Enum.ProductPurchaseDecision.NotProcessedYet
 end
 seen[key]=true
 if result.token==token then enqueue(player.Name) end
 busy[key]=nil
 return Enum.ProductPurchaseDecision.PurchaseGranted
end
config:SetAttribute("Ready",false)
task.spawn(function()
 while true do
  resolve()
  task.wait(60)
 end
end)
