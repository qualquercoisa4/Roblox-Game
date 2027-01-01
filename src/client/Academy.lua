-- Use the real action as the highlighted button, including its original event.
return function(gui,cast,L,db,widget)
    local tip=widget(false,0,0,1,1)
    local arrow=widget(false,0,0,1,1,"→")
    arrow.BackgroundTransparency=1
    arrow.TextColor3=Color3.fromHex("ffda60")
    arrow:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=54
    tip.ZIndex=70 arrow.ZIndex=71
    local target
    local U=UDim2.fromScale
    return function(button,msg,title,mode)
        if target and target~=button then target.Visible=false end
        target=button
        tip.Visible=msg~=nil arrow.Visible=button~=nil
        local portrait=cast.mentor
        if portrait then
            portrait.Visible=mode=="intro" or db.solved
            if portrait.Visible then
                portrait.Parent=gui portrait.Position=U(.06,.31)
                portrait.Size=U(.22,.26) portrait.ZIndex=72
            end
        end
        if not msg then return end
        tip.Text="TORRES  •  "..msg
        if mode=="intro" or db.solved then
            tip.Position=U(portrait and .62 or .5,.44) tip.Size=U(portrait and .66 or .86,.36)
        else
            local y=mode=="wait" and .79 or .884
            tip.Position=U(.269,y) tip.Size=U(.51,.162)
        end
        if not button then return end
        local y=mode=="intro" and .73 or mode=="wait" and .79 or .884
        arrow.Position=U(.574+.009*math.sin(os.clock()*5),y)
        arrow.Size=U(.095,.15)
        button.Position=U(.804,y) button.Size=U(.36,.144)
        button.BackgroundColor3=Color3.fromHex("ffda60")
        button.TextColor3=Color3.fromHex("201e14")
        button.ZIndex=71 button.Visible=true
        if title then button.Text=title end
    end
end
