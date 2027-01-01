-- A passive overlay. The existing control remains in its own layout slot.
return function(gui,cast,L,db,widget)
    local tip=widget(false,0,0,1,1)
    local arrow=widget(false,0,0,1,1,"↓")
    arrow.BackgroundTransparency=1
    arrow.TextColor3=Color3.fromHex("ffda60")
    arrow:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=32
    tip.ZIndex=70 arrow.ZIndex=71
    tip.Active=false arrow.Active=false
    local ring=Instance.new("Frame",gui)
    ring.BackgroundTransparency=1 ring.BorderSizePixel=0
    ring.AnchorPoint=Vector2.new(.5,.5) ring.ZIndex=69 ring.Visible=false ring.Active=false
    Instance.new("UICorner",ring).CornerRadius=UDim.new(0,6)
    local stroke=Instance.new("UIStroke",ring)
    stroke.Color=Color3.fromHex("ffda60") stroke.Thickness=3
    local U=UDim2.fromScale
    return function(button,msg,title,mode,rect,w,h,wide)
        tip.Visible=msg~=nil
        arrow.Visible=button~=nil and rect~=nil and not db.solved
        ring.Visible=arrow.Visible
        local portrait=cast.mentor
        if portrait then
            portrait.Visible=mode=="intro" or db.solved
            if portrait.Visible then
                portrait.Parent=gui portrait.Position=U(.06,.31)
                portrait.Size=U(.22,.26) portrait.ZIndex=72
            end
        end
        if not msg then return end
        tip.Text=(db.config and not db.config.tutorial and "" or "TORRES  •  ")..msg
        if mode=="intro" or db.solved then
            tip.Position=U(portrait and .62 or .5,.44) tip.Size=U(portrait and .66 or .86,.31)
        else
            -- At the top, above the physical paper or face; in landscape talk
            -- the right side is reserved for the real dialogue controls.
            local width=math.min(w*.90,650)
            if wide and mode=="talk" then width=math.min(w*.39,360) end
            tip.Position=UDim2.fromOffset(wide and mode=="talk" and w*.22 or w*.5,56+math.min(38,h*.055))
            tip.Size=UDim2.fromOffset(width,math.min(77,math.max(47,h*.115)))
        end
        if not arrow.Visible then return end
        local x,y,bw,bh=table.unpack(rect)
        ring.Position=UDim2.fromOffset(x+bw/2,y+bh/2)
        ring.Size=UDim2.fromOffset(bw+4,bh+4)
        local pulse=math.sin(os.clock()*5)
        arrow.Text=mode=="conclude" and "→" or "↓"
        if mode=="conclude" then
            arrow.Position=UDim2.fromOffset(x+13+2*pulse,y+bh/2)
            arrow.Size=UDim2.fromOffset(22,24)
        else
            arrow.Position=UDim2.fromOffset(x+bw/2,y-17+3*pulse)
            arrow.Size=UDim2.fromOffset(36,30)
        end
        stroke.Transparency=.13+.12*pulse
    end
end
