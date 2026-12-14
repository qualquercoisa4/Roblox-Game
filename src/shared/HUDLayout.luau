local H={}
function H.metrics(w,h,touch,expanded,objectives)
 if not touch then
  local side=math.clamp(math.floor(h*.23),116,190)
  return {top=58,right=13,side=side,width=side+8,height=if expanded then side+34 else 26,goalWidth=190,goalHeight=if objectives then 76 else 30,body=objectives,show=expanded}
 end
 local reserve=if h>=500 then 184 else 145
 local budget=math.max(0,h-6-reserve)
 local goal=if objectives then 53 else 26
 local show=expanded and budget>=34+48+5+26
 if show and budget<34+48+5+goal then goal=26 end
 if not show and budget<26+5+goal then goal=26 end
 local side=math.clamp(math.floor(math.min(w*.15,h*.22,budget-34-5-goal)),48,105)
 return {top=6,right=8,side=side,width=math.max(side+8,86),height=if show then side+34 else 26,goalWidth=math.min(138,math.max(100,math.floor(w*.27))),goalHeight=goal,body=objectives and goal>26,show=show}
end
function H.mobile(w,h)
 local compact=h<420
 return {barWidth=math.clamp(math.floor(w*.19),78,122),barHeight=if compact then 15 else 19,barTop=if compact then 35 else 43,barGap=4,font=if compact then 10 else 12,hotbarHeight=if compact then 40 else 46,hotbarWidth=math.min(570,math.max(180,w-190))}
end
function H.controlBottom(h) return if h>=500 then 136 else 91 end
function H.spans(w,d,aspect,zoom)
 aspect=math.max(.2,aspect)
 local x=math.max(w,d*aspect)/math.max(1,zoom)
 return x,x/aspect
end
return H
