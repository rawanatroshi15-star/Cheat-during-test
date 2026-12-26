--[[ CE TestCheat v7.2 | لعبة CheatExam فقط
     ✦ تلوين بنيوي حر — يعمل على كل الامتحانات incl ICT (شاشة PC)
     ✦ رادار منفصل: نافذة خاصة، سحب/تصغير/دوران/حجم، موقع محفوظ، زر M
     ✦ كل مميزات v7.1 + تلوين فوري عند وصول الإجابة ]]

local genv=(getgenv and getgenv()) or _G
local Players,RS,UIS,HS,RepS,WS=game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),game:GetService("HttpService"),game:GetService("ReplicatedStorage"),game:GetService("Workspace")
local LP=Players.LocalPlayer
local PG=LP:WaitForChild("PlayerGui")
for _,n in ipairs({"__CE_TC72","__CE_TC71","__CE_TC","__CE_CP","__TC63","__TC62","__TC61","__TC6","__TC5"}) do
	local o=genv[n]
	if o~=nil then
		if type(o)=="table" then for _,k in ipairs({"kill","stop","Stop","Kill","Destroy","destroy"}) do if type(o[k])=="function" then pcall(o[k],o) break end end
		elseif type(o)=="function" then pcall(o) end
		genv[n]=nil
	end
end
local VER="7.2"
local alive=true
local conns={}
local function conn(sig,fn) local c=sig:Connect(fn) conns[#conns+1]=c return c end
local C={sens=2,src=1,mapOn=true,mRot=true,msz=2,mZoom=55,blockS=true,blockW=true,banner=true,pencil=false,rings=true,win=2,mx=nil,my=nil}
local CFG="CE_TC72_Config.json"
pcall(function() if isfile and isfile(CFG) then local d=HS:JSONDecode(readfile(CFG)) for k,v in pairs(d) do if C[k]~=nil and type(C[k])==type(v) then C[k]=v end end end end)
local function save() pcall(function() if writefile then writefile(CFG,HS:JSONEncode(C)) end end) end
local PRE={{"منخفضة",32,30,35},{"عادية",45,40,50},{"عالية",60,50,70}}
local SRC={"ذكي","رأس","نظر","الأصغر"}
local MS={170,210,250}
local WH={330,400,500}
local K={bg=Color3.fromRGB(14,17,23),pn=Color3.fromRGB(24,28,38),pn2=Color3.fromRGB(38,45,60),tx=Color3.fromRGB(235,240,248),dm=Color3.fromRGB(135,146,166),gr=Color3.fromRGB(60,255,110),rd=Color3.fromRGB(255,70,70),am=Color3.fromRGB(255,185,40),bl=Color3.fromRGB(70,160,255),cy=Color3.fromRGB(80,230,230)}
local LC={[0]=Color3.fromRGB(150,160,175),K.am,K.rd}
-- سجل
local LOG,logDirty,t0={},true,os.clock()
local function log(tag,msg) LOG[#LOG+1]=string.format("[%6.1f] %s %s",os.clock()-t0,tag,tostring(msg)) if #LOG>400 then table.remove(LOG,1) end logDirty=true end
local function ser(v,d)
	d=d or 0 local t=typeof(v)
	if t=="table" then
		if d>2 then return "{…}" end
		local o,n={},0
		for k,x in pairs(v) do n+=1 if n>10 then o[#o+1]="…" break end o[#o+1]=tostring(k).."="..ser(x,d+1) end
		return "{"..table.concat(o,",").."}"
	elseif t=="string" then return v:sub(1,60)
	elseif t=="Vector3" then return string.format("(%.1f,%.1f,%.1f)",v.X,v.Y,v.Z) end
	return tostring(v)
end
-- بنك الأجوبة
local bank,curSheet,dirtyAns={},nil,true
local function bk(id) id=tostring(id) local b=bank[id] if not b then b={ans={},wrong={},ok={}} bank[id]=b end return b end
local function letter(x) if x==nil then return nil end return (tostring(x):upper():match("[A-E]")) end
local snap
local last={}
-- هندسة وكشف
local INFO,ST={},{}
local teachers,students={}, {}
local MP,gLvl,gBest=nil,0,nil
local susp,peak,rate=0,0,0
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true
local function charOf(p) local a=p.Parent while a and a~=WS do if a:IsA("Model") and a:FindFirstChildOfClass("Humanoid") then return a end a=a.Parent end end
local function los(from,to,tm,myc)
	local filter={tm,myc}
	for _=1,6 do
		rp.FilterDescendantsInstances=filter
		local dir=to-from
		if dir.Magnitude<0.05 then return true end
		local r=WS:Raycast(from,dir,rp)
		if not r then return true end
		local p=r.Instance local ch=charOf(p)
		if ch then
			if C.blockS then return false,"طالب" end
			filter[#filter+1]=ch
		else
			local s=p.Size
			if C.blockW and s.Y>=7 and math.max(s.X,s.Z)>=8 and p.Transparency<0.5 and p.CanCollide then return false,"جدار" end
			filter[#filter+1]=p
		end
	end
	return true
end
local function getHead(m) return m:FindFirstChild("Head") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart end
local function gazeDir(m,hp)
	local g=m:GetAttribute("Gaze")
	if typeof(g)~="Vector3" then return nil end
	local mg=g.Magnitude if mg<1e-3 then return nil end
	if mg<=1.5 then return g.Unit end
	local d=g-hp if d.Magnitude<1e-3 then return nil end
	return d.Unit
end
local function yawDiff(a,b)
	local la,lb=math.sqrt(a.X*a.X+a.Z*a.Z),math.sqrt(b.X*b.X+b.Z*b.Z)
	if la<1e-3 or lb<1e-3 then return 0 end
	return math.deg(math.acos(math.clamp((a.X*b.X+a.Z*b.Z)/(la*lb),-1,1)))
end
local function pitDiff(a,b) return math.abs(math.deg(math.asin(math.clamp(a.Y,-1,1))-math.asin(math.clamp(b.Y,-1,1)))) end
local function pts(c)
	local h=c:FindFirstChild("Head") local t=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") local r=c:FindFirstChild("HumanoidRootPart")
	return {h and h.Position,t and t.Position,r and r.Position}
end
local function eval(m,ch,mp)
	local head=getHead(m) if not head then return end
	local Q=PRE[C.sens] local hyT,ptT,dmax=Q[2],Q[3],Q[4]
	local hp=head.Position local look=head.CFrame.LookVector local gz=gazeDir(m,hp)
	local dv=mp-hp local dist=dv.Magnitude if dist<0.1 then return end
	local to=dv/dist
	local hy,hpp=yawDiff(look,to),pitDiff(look,to)
	local gy,gpp if gz then gy,gpp=yawDiff(gz,to),pitDiff(gz,to) end
	local yaw,pit
	if C.src==2 or not gz then yaw,pit=hy,hpp
	elseif C.src==3 then yaw,pit=gy,gpp
	elseif C.src==4 then yaw,pit=math.min(hy,gy),math.min(hpp,gpp)
	else yaw,pit=(hy+gy)/2,(hpp+gpp)/2 end
	local now=os.clock()
	local s=ST[m] if not s then s={lvl=0,up=0,yaw=yaw,t=now,rate=0} ST[m]=s end
	local dt=math.max(now-s.t,0.03)
	s.rate=s.rate*0.6+((s.yaw-yaw)/dt)*0.4 s.yaw=yaw s.t=now
	local tags,vis,why,headClear={},-1,nil,false
	if dist<=dmax*1.4 and yaw<=hyT+45 then
		local pl=pts(ch) vis=0
		for i=1,3 do
			local p=pl[i]
			if p then local ok,w=los(hp,p,m,ch) if ok then vis+=1 if i==1 then headClear=true end else why=why or w end end
		end
		if vis==0 then tags[#tags+1]="محجوب ("..(why or "؟")..")" end
	end
	local raw=0
	local inCone=yaw<=hyT and pit<=ptT
	if dist<=dmax and inCone then
		if vis>=2 or (vis==1 and headClear) then raw=2 elseif vis==1 then raw=1 tags[#tags+1]="جزء منك فقط" end
	end
	if raw<2 and vis>0 and dist<=dmax*1.3 then
		if yaw<=hyT+20 and pit<=ptT+20 then raw=math.max(raw,1) tags[#tags+1]="يقترب"
		elseif s.rate>45 and yaw<=hyT+40 then raw=math.max(raw,1) tags[#tags+1]="يلتفت نحوك" end
	end
	local hrp=m:FindFirstChild("HumanoidRootPart")
	if raw==0 and hrp and dist<=dmax and yaw>hyT and yawDiff(hrp.CFrame.LookVector,to)<40 then tags[#tags+1]="جسمه فقط" end
	if raw>s.lvl then
		s.dn=nil s.up+=1
		if s.up>=(raw==1 and 1 or 2) then s.lvl=raw s.up=0 end
	elseif raw<s.lvl then
		s.up=0 s.dn=s.dn or now
		if now-s.dn>=0.9 then s.lvl=raw s.dn=nil end
	else s.up=0 s.dn=nil end
	local act=m:GetAttribute("Action") act=type(act)=="string" and act:match("^[^@]+") or nil
	return {m=m,name=m.Name,lvl=s.lvl,raw=raw,dist=dist,yaw=yaw,pit=pit,hy=hy,gy=gy,vis=vis,tags=tags,hp=hp,look=look,gz=gz,act=act,rate=s.rate,hyT=hyT,dmax=dmax}
end
local function isT(n) return n:find("Teacher") or n=="PrincipalRIG" end
local function scan()
	local T,S={}, {}
	local function visit(o)
		if o:IsA("Model") then
			if isT(o.Name) then T[#T+1]=o
			elseif o~=LP.Character and o:FindFirstChildOfClass("Humanoid") then S[#S+1]=o end
		end
	end
	for _,o in ipairs(WS:GetChildren()) do
		if o:IsA("Folder") then for _,x in ipairs(o:GetChildren()) do visit(x) end else visit(o) end
	end
	return T,S
end
-- واجهة
local gui=Instance.new("ScreenGui") gui.Name="CE_TC72_UI" gui.ResetOnSpawn=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=999 gui.IgnoreGuiInset=true
do
	local par
	pcall(function() if gethui then par=gethui() end end)
	if not par then pcall(function() par=game:GetService("CoreGui") end) end
	local ok=pcall(function() gui.Parent=par end)
	if not ok or not gui.Parent then gui.Parent=PG end
end
local function mk(c,p,par) local o=Instance.new(c) for k,v in pairs(p) do o[k]=v end o.Parent=par return o end
local function corner(o,r) return mk("UICorner",{CornerRadius=UDim.new(0,r or 8)},o) end
local function stroke(o,c,t,tr) return mk("UIStroke",{Color=c,Thickness=t or 1,Transparency=tr or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o) end
local AL,AR,AC=Enum.TextXAlignment.Left,Enum.TextXAlignment.Right,Enum.TextXAlignment.Center
local function lbl(par,txt,sz,col,pos,size,al)
	return mk("TextLabel",{BackgroundTransparency=1,Text=txt,TextSize=sz,TextColor3=col or K.tx,Font=Enum.Font.SourceSansBold,Position=pos or UDim2.new(),Size=size or UDim2.new(1,0,1,0),TextXAlignment=al or AC},par)
end
local function btn(par,txt,size,pos,cb,col)
	local b=mk("TextButton",{Text=txt,TextSize=14,Font=Enum.Font.SourceSansBold,TextColor3=K.tx,BackgroundColor3=col or K.pn2,Size=size,Position=pos or UDim2.new()},par)
	corner(b,6) if cb then conn(b.MouseButton1Click,cb) end return b
end
--============ النافذة الرئيسية ============
local W=330
local win=mk("Frame",{Size=UDim2.fromOffset(W,400),Position=UDim2.new(0,12,0,50),BackgroundColor3=K.bg,BorderSizePixel=0,Active=true,ClipsDescendants=true},gui)
corner(win,12) stroke(win,K.gr,1.5,0.5)
local hdr=mk("Frame",{Size=UDim2.new(1,0,0,36),BackgroundColor3=K.pn},win) corner(hdr,12)
lbl(hdr,"CE TestCheat  v"..VER,15,K.gr,UDim2.fromOffset(10,0),UDim2.fromOffset(130,36),AL)
local hs=lbl(hdr,"…",13,K.dm,UDim2.fromOffset(136,0),UDim2.fromOffset(110,36),AC)
local collapsed=false
local tabRow=mk("Frame",{Position=UDim2.fromOffset(8,40),Size=UDim2.new(1,-16,0,28),BackgroundTransparency=1},win)
local tabs,tabBtns,tabNow={}, {},1
local function setTab(i)
	if i then tabNow=i end
	tabRow.Visible=not collapsed
	for j,f in ipairs(tabs) do
		f.Visible=(not collapsed) and j==tabNow
		tabBtns[j].BackgroundColor3=(j==tabNow) and K.gr or K.pn2
		tabBtns[j].TextColor3=(j==tabNow) and Color3.new(0,0,0) or K.tx
	end
end
local function applyWin()
	local cam=WS.CurrentCamera
	local vh=(cam and cam.ViewportSize.Y or 600)-70
	win.Size=UDim2.fromOffset(W,collapsed and 36 or math.min(WH[C.win],vh))
	setTab()
end
btn(hdr,"▾",UDim2.fromOffset(28,24),UDim2.new(1,-66,0,6),function() collapsed=not collapsed applyWin() end)
local function scroll()
	local s=mk("ScrollingFrame",{Position=UDim2.fromOffset(8,74),Size=UDim2.new(1,-16,1,-80),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},win)
	mk("UIListLayout",{Padding=UDim.new(0,6),HorizontalAlignment=Enum.HorizontalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},s)
	tabs[#tabs+1]=s return s
end
local T1,T2,T3,T4=scroll(),scroll(),scroll(),scroll()
for i,n in ipairs({"مراقبة","أجوبة","إعدادات","سجل"}) do
	tabBtns[i]=btn(tabRow,n,UDim2.new(0.25,-4,1,0),UDim2.new((i-1)*0.25,2,0,0),function() setTab(i) end)
end
do
	local dragging,start,orig
	conn(hdr.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true start=i.Position orig=win.Position end end)
	conn(UIS.InputChanged,function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-start win.Position=UDim2.new(orig.X.Scale,orig.X.Offset+d.X,orig.Y.Scale,orig.Y.Offset+d.Y) end end)
	conn(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
end
-- تبويب المراقبة
local st=mk("Frame",{Size=UDim2.fromOffset(300,54),BackgroundColor3=K.pn,LayoutOrder=1},T1) corner(st,10)
local stStroke=stroke(st,K.gr,1.5,0.4)
local stT=lbl(st,"…",20,K.gr,UDim2.fromOffset(0,3),UDim2.new(1,0,0,26))
local stS=lbl(st,"",12,K.dm,UDim2.fromOffset(6,31),UDim2.new(1,-12,0,18)) stS.TextTruncate=Enum.TextTruncate.AtEnd
local sc=mk("Frame",{Size=UDim2.fromOffset(300,44),BackgroundColor3=K.pn,LayoutOrder=2},T1) corner(sc,10)
lbl(sc,"مستوى الشك (Suspicion)",13,K.dm,UDim2.fromOffset(10,3),UDim2.new(1,-20,0,16),AR)
local scV=lbl(sc,"0",13,K.tx,UDim2.fromOffset(10,3),UDim2.new(1,-20,0,16),AL)
local barBg=mk("Frame",{Position=UDim2.fromOffset(10,26),Size=UDim2.new(1,-20,0,10),BackgroundColor3=K.pn2},sc) corner(barBg,5)
local bar=mk("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=K.gr},barBg) corner(bar,5)
local leg=lbl(T1,"",12,K.dm,nil,UDim2.fromOffset(300,34)) leg.LayoutOrder=3 leg.RichText=true leg.TextWrapped=true
leg.Text='<font color="#ff4646">●</font> يراك   <font color="#ffb928">●</font> يقترب   <font color="#96a0af">●</font> بعيد   <font color="#46a0ff">●</font> أنت   <font color="#50e6e6">●</font> طالب يحجب   ○ طالب'
--============ نافذة الرادار المنفصلة ============
local mWin=mk("Frame",{Size=UDim2.fromOffset(220,252),Position=UDim2.new(1,-236,0,60),BackgroundColor3=K.bg,BorderSizePixel=0,Active=true,ClipsDescendants=true,Visible=true},gui)
corner(mWin,12)
local mWinStroke=stroke(mWin,K.dm,1.5,0.4)
local mHdr=mk("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=K.pn},mWin) corner(mHdr,12)
local mTitle=lbl(mHdr,"🗺 الرادار",14,K.tx,UDim2.fromOffset(8,0),UDim2.fromOffset(90,30),AL)
local mZoomL=lbl(mHdr,"55م",11,K.dm,UDim2.new(1,-152,0,0),UDim2.fromOffset(40,30),AC)
btn(mHdr,"−",UDim2.fromOffset(22,22),UDim2.new(1,-108,0,4),function() C.mZoom=math.clamp(math.floor(C.mZoom*1.25),15,150) save() end)
btn(mHdr,"+",UDim2.fromOffset(22,22),UDim2.new(1,-82,0,4),function() C.mZoom=math.clamp(math.floor(C.mZoom/1.25),15,150) save() end)
local mRotB=btn(mHdr,"⟲",UDim2.fromOffset(22,22),UDim2.new(1,-56,0,4),function() C.mRot=not C.mRot save() end)
btn(mHdr,"◩",UDim2.fromOffset(22,22),UDim2.new(1,-30,0,4),function() C.msz=C.msz%3+1 buildStatic() save() end)
local mMinB=btn(mHdr,"▾",UDim2.fromOffset(22,22),UDim2.new(1,-130,0,4))
local mCollapsed=false
local mField=mk("Frame",{Position=UDim2.new(0,5,0,35),BackgroundColor3=Color3.fromRGB(10,14,20),ClipsDescendants=true},mWin)
corner(mField,10) stroke(mField,K.dm,2,0.2)
local stat=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ZIndex=1},mField)
local dyn=mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,ZIndex=2},mField)
local ringL,compL={}, {}
local function buildStatic()
	stat:ClearAllChildren()
	local S=MS[C.msz] mField.Size=UDim2.fromOffset(S,S)
	mk("Frame",{Position=UDim2.fromOffset(S/2,0),Size=UDim2.fromOffset(1,S),BackgroundColor3=K.dm,BackgroundTransparency=0.85,BorderSizePixel=0},stat)
	mk("Frame",{Position=UDim2.fromOffset(0,S/2),Size=UDim2.fromOffset(S,1),BackgroundColor3=K.dm,BackgroundTransparency=0.85,BorderSizePixel=0},stat)
	for i=1,3 do
		local r=(S/2-6)*i/3
		local f=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(S/2,S/2),Size=UDim2.fromOffset(r*2,r*2),BackgroundTransparency=1},stat)
		corner(f,r) stroke(f,K.dm,1,0.7)
		ringL[i]=lbl(stat,"",10,K.dm,UDim2.fromOffset(S/2+3,S/2-r),UDim2.fromOffset(40,12),AL)
	end
	for i,n in ipairs({"N","E","S","W"}) do compL[i]=lbl(stat,n,13,i==1 and K.rd or K.dm,nil,UDim2.fromOffset(16,16)) compL[i].AnchorPoint=Vector2.new(.5,.5) end
	local me=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(S/2,S/2),Size=UDim2.fromOffset(10,10),BackgroundColor3=K.bl,BorderSizePixel=0,ZIndex=5},stat)
	corner(me,5) stroke(me,Color3.new(1,1,1),1.5)
	mWin.Size=UDim2.fromOffset(S+10,(mCollapsed and 35 or S+40))
end
mMinB.MouseButton1Click:Connect(function()
	mCollapsed=not mCollapsed
	local S=MS[C.msz]
	mField.Visible=not mCollapsed
	mWin.Size=UDim2.fromOffset(S+10,(mCollapsed and 35 or S+40))
end)
do
	local dragging,start,orig,moved
	conn(mHdr.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true moved=false start=i.Position orig=mWin.Position end end)
	conn(UIS.InputChanged,function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-start if d.Magnitude>6 then moved=true end if moved then mWin.Position=UDim2.new(orig.X.Scale,orig.X.Offset+d.X,orig.Y.Scale,orig.Y.Offset+d.Y) end end end)
	conn(UIS.InputEnded,function(i) if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) and dragging then dragging=false if moved then C.mx=mWin.Position.X.Offset C.my=mWin.Position.Y.Offset save() end end end)
end
if type(C.mx)=="number" and type(C.my)=="number" then mWin.Position=UDim2.fromOffset(C.mx,C.my) end
-- تبويب الأجوبة
local ansHead=lbl(T2,"",13,K.tx,nil,UDim2.fromOffset(300,36)) ansHead.LayoutOrder=1 ansHead.TextWrapped=true
local chips=mk("Frame",{Size=UDim2.fromOffset(300,10),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=2},T2)
mk("UIGridLayout",{CellSize=UDim2.fromOffset(96,28),CellPadding=UDim2.fromOffset(6,6),SortOrder=Enum.SortOrder.LayoutOrder},chips)
local function refreshAns()
	for _,c in ipairs(chips:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
	local b=curSheet and bank[curSheet]
	if not b then ansHead.Text="لا توجد ورقة بعد.\nافتح الورقة والتقط صورة بالهاتف." return end
	local ns={} for n in pairs(b.ans) do ns[#ns+1]=n end table.sort(ns)
	local okc=0 for _,n in ipairs(ns) do if b.ok[n]==b.ans[n] then okc+=1 end end
	ansHead.Text="ورقة "..curSheet.."  •  "..#ns.." جواب  •  مؤكد بعلامة اللعبة: "..okc
	for i,n in ipairs(ns) do
		local conf=b.ok[n]==b.ans[n]
		local c=mk("TextLabel",{LayoutOrder=i,Text=n.."   "..b.ans[n]..(conf and "  ✓" or ""),BackgroundColor3=conf and Color3.fromRGB(20,80,45) or K.pn2,TextColor3=conf and K.gr or K.tx,TextSize=15,Font=Enum.Font.SourceSansBold},chips)
		corner(c,6)
	end
end
-- تبويب الإعدادات
local ro=0
local painted=setmetatable({},{__mode="k"})
local function clearRings()
	for r in pairs(painted) do painted[r]=nil if r.Parent then local st2=r:FindFirstChild("CE_Ring") if st2 then st2:Destroy() end end end
end
local function row(title,desc,get,click)
	ro+=1
	local f=mk("Frame",{Size=UDim2.fromOffset(300,52),BackgroundColor3=K.pn,LayoutOrder=ro},T3) corner(f,8)
	lbl(f,title,15,K.tx,UDim2.fromOffset(104,4),UDim2.fromOffset(190,18),AR)
	local d=lbl(f,desc,11,K.dm,UDim2.fromOffset(104,23),UDim2.fromOffset(190,26),AR) d.TextWrapped=true d.TextYAlignment=Enum.TextYAlignment.Top
	local b b=btn(f,get(),UDim2.fromOffset(92,32),UDim2.fromOffset(6,10),function() click() b.Text=get() save() end,K.pn2)
end
local function onoff(k) return function() return C[k] and "تشغيل ✓" or "إيقاف" end end
local function flip(k,after) return function() C[k]=not C[k] if after then after() end end end
row("حساسية الكشف","تحدد مدى وزاوية رؤية المدرس",function() return PRE[C.sens][1] end,function() C.sens=C.sens%3+1 end)
row("مصدر الاتجاه","ذكي: متوسط الرأس والنظر. رأس. نظر. الأصغر: الأكثر تساهلاً",function() return SRC[C.src] end,function() C.src=C.src%4+1 end)
row("حجب بالطلاب","طالب بينك وبين المدرس = لا يراك",onoff("blockS"),flip("blockS"))
row("حجب بالجدران","جدار كبير معتم بينكما = لا يراك",onoff("blockW"),flip("blockW"))
row("الرادار","إظهار نافذة الرادار المنفصلة (زر M)",function() return C.mapOn and "تشغيل ✓" or "إيقاف" end,function() C.mapOn=not C.mapOn end)
row("اتجاه الرادار","تدور معك أو الشمال ثابت للأعلى",function() return C.mRot and "تدور معك" or "شمال ثابت" end,flip("mRot"))
row("حجم الرادار","صغير / متوسط / كبير",function() return ({"صغير","متوسط","كبير"})[C.msz] end,function() C.msz=C.msz%3+1 buildStatic() end)
row("تنبيه علوي","شريط أعلى الشاشة عند يراك أو يقترب",onoff("banner"),flip("banner"))
row("تلوين الأجوبة","حلقة خضراء حول الإجابة (ورقة + شاشة PC)",onoff("rings"),flip("rings",function() if not C.rings then clearRings() end end))
row("حجم النافذة","صغير / عادي / كبير",function() return ({"صغير","عادي","كبير"})[C.win] end,function() C.win=C.win%3+1 applyWin() end)
row("قلم تلقائي","تجريبي: يبدّل للقلم عند يراك. قد يُعد مخالفة",onoff("pencil"),flip("pencil"))
-- أدوات السجل
local copy=function(s) local ok=pcall(function() setclipboard(s) end) log("📋",ok and ("نُسخ "..#s.." حرف") or "setclipboard غير متاح") end
local function fmt1(n) return string.format("%.1f",n or 0) end
snap=function()
	local ch=LP.Character local tool=ch and ch:FindFirstChildOfClass("Tool")
	local b=gBest and (gBest.name.." L"..gBest.lvl.." "..math.floor(gBest.dist).."م") or "-"
	return string.format("susp=%s lock=%s focus=%s tool=%s best=%s TA=%s LS=%s",fmt1(susp),tostring(LP:GetAttribute("InventoryLocked")),tostring(LP:GetAttribute("GuiFocus")),tool and tool.Name or "-",b,last.TA and ser(last.TA) or "-",last.LS and ser(last.LS) or "-")
end
local function lines()
	local o={}
	for m,i in pairs(INFO) do
		o[#o+1]=string.format("• %s L%d d=%.0f yaw=%.0f(h%.0f/g%s) pit=%.0f vis=%d rate=%.0f act=%s tags=%s",i.name,i.lvl,i.dist,i.yaw,i.hy,i.gy and string.format("%.0f",i.gy) or "-",i.pit,i.vis,i.rate,tostring(i.act),table.concat(i.tags,"،"))
	end
	return o
end
local function report()
	local o={"CE TestCheat v"..VER.." | "..os.date("%H:%M:%S"),"إعدادات: حساسية="..PRE[C.sens][1].." مصدر="..SRC[C.src].." حجب(طلاب="..tostring(C.blockS).." جدران="..tostring(C.blockW)..") قلم="..tostring(C.pencil),"الشك "..fmt1(susp).." ذروة "..fmt1(peak),"snap: "..snap()}
	for _,l in ipairs(lines()) do o[#o+1]=l end
	local b=curSheet and bank[curSheet]
	if b then local p={} for n,a in pairs(b.ans) do p[#p+1]=n..a..(b.ok[n]==a and "✓" or "") end table.sort(p) o[#o+1]="ورقة "..curSheet..": "..table.concat(p," ") end
	o[#o+1]="--- السجل ---"
	for i=math.max(1,#LOG-150),#LOG do o[#o+1]=LOG[i] end
	return table.concat(o,"\n")
end
local function checkPaper()
	local n=0
	for _,g in ipairs(PG:GetChildren()) do
		if g:IsA("ScreenGui") and g.Name:find("Exam$") then
			local p=g:FindFirstChild("Paper",true) local q=0
			if p then for _,x in ipairs(p:GetChildren()) do if x.Name:match("^Q%d+$") then q+=1 end end end
			log("🧾",g.Name.." Enabled="..tostring(g.Enabled).." Paper="..(p and "نعم" or "لا").." Q="..q) n+=1
		end
	end
	if n==0 then log("🧾","لا توجد واجهة امتحان") end
	local b=curSheet and bank[curSheet] local c=0 if b then for _ in pairs(b.ans) do c+=1 end end
	log("🧾","ورقة="..tostring(curSheet).." أجوبة="..c)
end
local gb=mk("Frame",{Size=UDim2.fromOffset(300,68),BackgroundTransparency=1,LayoutOrder=1},T4)
btn(gb,"نسخ التقرير",UDim2.fromOffset(147,32),UDim2.fromOffset(0,0),function() copy(report()) end,Color3.fromRGB(30,100,60))
btn(gb,"حالة الآن",UDim2.fromOffset(147,32),UDim2.fromOffset(153,0),function() log("📍",snap()) for _,l in ipairs(lines()) do log("📍",l) end end)
btn(gb,"فحص الورقة",UDim2.fromOffset(147,32),UDim2.fromOffset(0,36),checkPaper)
btn(gb,"مسح السجل",UDim2.fromOffset(147,32),UDim2.fromOffset(153,36),function() LOG={} logDirty=true end)
local logL=lbl(T4,"",11,K.dm,nil,UDim2.fromOffset(300,10),AL) logL.LayoutOrder=2 logL.TextWrapped=true logL.AutomaticSize=Enum.AutomaticSize.Y logL.Font=Enum.Font.Code
btn(T2,"مسح الأجوبة",UDim2.fromOffset(300,30),nil,function() for k in pairs(bank) do bank[k]=nil end clearRings() dirtyAns=true log("🗑","مُسحت الأجوبة") end).LayoutOrder=3
-- شريط التنبيه
local bn=mk("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,44),Size=UDim2.fromOffset(340,46),BackgroundColor3=Color3.fromRGB(120,10,10),Visible=false},gui) corner(bn,10)
local bnS=stroke(bn,K.rd,2)
local bnT=lbl(bn,"",19,Color3.new(1,1,1),UDim2.fromOffset(0,2),UDim2.new(1,0,0,24))
local bnS2=lbl(bn,"",13,Color3.fromRGB(255,220,220),UDim2.fromOffset(0,26),UDim2.new(1,0,0,18))
-- قلم تلقائي
local lastPen=0
local function toPencil()
	if os.clock()-lastPen<1.5 then return end lastPen=os.clock()
	local ch=LP.Character local hum=ch and ch:FindFirstChildOfClass("Humanoid") if not hum then return end
	local cur=ch:FindFirstChildOfClass("Tool")
	if cur and cur.Name:lower():find("pencil") then return end
	local bp=LP:FindFirstChildOfClass("Backpack") if not bp then return end
	for _,t in ipairs(bp:GetChildren()) do
		if t:IsA("Tool") and (t.Name:lower():find("pencil") or t.Name:find("قلم")) then hum:EquipTool(t) log("✏","تبديل للقلم") return end
	end
end
-- ★★★ تلوين بنيوي حر — يعمل على الورقة وشاشة PC (ICT) ★★★
local surfaceCache,surfaceT={},0
local function getSurfaces()
	if os.clock()-surfaceT<5 then return surfaceCache end
	surfaceT=os.clock() surfaceCache={}
	local ok,desc=pcall(function() return WS:GetDescendants() end)
	if ok then
		for _,d in ipairs(desc) do
			if d:IsA("SurfaceGui") then surfaceCache[#surfaceCache+1]=d end
		end
	end
	return surfaceCache
end
local function ensureRing(inst,on,thick)
	local r=inst:FindFirstChild("CE_Ring")
	if on then
		if not r then r=mk("UIStroke",{Name="CE_Ring",Color=K.gr,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},inst) end
		r.Color=K.gr r.Thickness=thick r.Transparency=0
		painted[r]=true
	elseif r then
		painted[r]=nil r:Destroy()
	end
end
local paintAll
do
	local function scanContainer(t,b)
		local ok,desc=pcall(function() return t:GetDescendants() end)
		if not ok or #desc>5000 then return end
		for _,q in ipairs(desc) do
			if q:IsA("GuiObject") then
				local n=tonumber(q.Name and q.Name:match("^Q(%d+)$"))
				if n then
					local ans=b.ans[n]
					if ans and not (b.wrong[n] and b.wrong[n][ans]) then
						local conf=(b.ok[n]==ans)
						local function check(o)
							if o:IsA("GuiObject") then
								local L=o.Name and o.Name:match("^([A-E])$")
								if L then ensureRing(o,L==ans,conf and 4 or 2.5) end
							end
						end
						for _,o in ipairs(q:GetChildren()) do check(o) end
						local ok2,od=pcall(function() return q:GetDescendants() end)
						if ok2 then for _,o in ipairs(od) do check(o) end end
					end
				end
			end
		end
	end
	paintAll=function()
		for r in pairs(painted) do painted[r]=nil if r.Parent then local st2=r.Parent:FindFirstChild("CE_Ring") if st2 then st2:Destroy() end end end
		if not (C.rings and curSheet) then return end
		local b=bank[curSheet] if not b then return end
		for _,g in ipairs(PG:GetChildren()) do
			if g:IsA("ScreenGui") and g.Enabled and g~=gui then scanContainer(g,b) end
		end
		for _,sg in ipairs(getSurfaces()) do
			local ad=sg:FindFirstAncestorOfClass("ScreenGui") or sg:FindFirstAncestorOfClass("SurfaceGui")
			if ad and ad~=sg then else scanContainer(sg,b) end
		end
	end
end
-- مساعدات الرادار
local lastF={0,-1}
local Fx,Fz=0,-1
local function proj(dx,dz,fx,fz) return -dx*fz+dz*fx, -(dx*fx+dz*fz) end
local function camF()
	local cam=WS.CurrentCamera if not cam then return lastF[1],lastF[2] end
	local l=cam.CFrame.LookVector local m=math.sqrt(l.X*l.X+l.Z*l.Z)
	if m>0.05 then lastF={l.X/m,l.Z/m} end
	return lastF[1],lastF[2]
end
local function dirTxt(hp)
	if not MP then return "" end
	local fx,fz=camF()
	local sx,sy=proj(hp.X-MP.X,hp.Z-MP.Z,fx,fz)
	local a=math.deg(math.atan2(sx,-sy))
	if math.abs(a)<35 then return "أمامك ↑" elseif a>=35 and a<=145 then return "يمينك →" elseif a<=-35 and a>=-145 then return "يسارك ←" end
	return "خلفك ↓"
end
local function cname(n) return (n:gsub("Teacher",""):gsub("RIG","")) end
local function setLine(f,x1,y1,x2,y2,th,col,tr)
	local dx,dy=x2-x1,y2-y1
	f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2) f.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),th) f.Rotation=math.deg(math.atan2(dy,dx))
	f.BackgroundColor3=col f.BackgroundTransparency=tr f.Visible=true
end
local function mkLine(par) return mk("Frame",{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,Visible=false},par) end
local TP,SP,VL={}, {}, {}
for i=1,3 do VL[i]=mkLine(dyn) end
local function tobj(m)
	local o=TP[m] if o then return o end
	o={lines={}}
	for i=1,5 do o.lines[i]=mkLine(dyn) end
	o.pl=mkLine(dyn)
	o.dot=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),ZIndex=4,BorderSizePixel=0},dyn) corner(o.dot,6) stroke(o.dot,Color3.new(1,1,1),1.5)
	o.lb=lbl(dyn,"",10,K.tx,nil,UDim2.fromOffset(84,12)) o.lb.AnchorPoint=Vector2.new(.5,0) o.lb.ZIndex=4
	TP[m]=o return o
end
local function rot2(x,z,deg) local r=math.rad(deg) local c,s=math.cos(r),math.sin(r) return x*c-z*s,x*s+z*c end
local function updMap()
	local S=MS[C.msz] local cx,cy,Rm=S/2,S/2,S/2-8 local k=(S/2-6)/C.mZoom
	mZoomL.Text=C.mZoom.."م"
	mRotB.BackgroundColor3=C.mRot and K.gr or K.pn2
	local cfx,cfz=camF()
	if C.mRot then Fx,Fz=cfx,cfz else Fx,Fz=0,-1 end
	for i=1,3 do ringL[i].Text=math.floor(C.mZoom*i/3).."م" end
	local cd={{0,-1},{1,0},{0,1},{-1,0}}
	for i=1,4 do local sx,sy=proj(cd[i][1],cd[i][2],Fx,Fz) compL[i].Position=UDim2.fromOffset(cx+sx*(S/2-11),cy+sy*(S/2-11)) end
	for i=-1,1 do
		local dx,dz=rot2(cfx,cfz,i*28) local sx,sy=proj(dx,dz,Fx,Fz) local len=S*0.32
		setLine(VL[i+2],cx,cy,cx+sx*len,cy+sy*len,i==0 and 1 or 2,K.bl,i==0 and 0.8 or 0.45)
	end
	local near={}
	for m,i in pairs(INFO) do
		if i.dist<=i.dmax*1.4 then near[#near+1]=i end
	end
	local mx=0
	for m,i in pairs(INFO) do if i.lvl>mx then mx=i.lvl end end
	mTitle.TextColor3=mx==0 and K.gr or LC[mx]
	for m,i in pairs(INFO) do
		local o=tobj(m) local col=LC[i.lvl]
		local dx,dz=i.hp.X-MP.X,i.hp.Z-MP.Z
		local sx,sy=proj(dx,dz,Fx,Fz)
		local px,py=sx*k,sy*k local d=math.sqrt(px*px+py*py) local edge=false
		if d>Rm then px,py=px*Rm/d,py*Rm/d edge=true end
		px,py=cx+px,cy+py
		o.dot.Position=UDim2.fromOffset(px,py) o.dot.BackgroundColor3=col o.dot.Visible=true
		local sz=edge and 9 or (i.lvl==2 and 15 or 12) o.dot.Size=UDim2.fromOffset(sz,sz)
		o.lb.Position=UDim2.fromOffset(px,py+8) o.lb.Text=cname(i.name).." "..math.floor(i.dist).."م"..(edge and " ›" or "") o.lb.TextColor3=col o.lb.Visible=true
		for _,l in ipairs(o.lines) do l.Visible=false end
		o.pl.Visible=false
		if not edge then
			local v=i.look if C.src==3 and i.gz then v=i.gz end
			local len=math.min(i.dmax*k,Rm*1.3)
			for j=1,5 do
				local a=(j-3)*i.hyT/2
				local vx,vz=rot2(v.X,v.Z,a) local m2=math.sqrt(vx*vx+vz*vz)
				if m2>1e-3 then
					local ex,ey=proj(vx/m2,vz/m2,Fx,Fz)
					local edgeL=(j==1 or j==5)
					setLine(o.lines[j],px,py,px+ex*len,py+ey*len,edgeL and 2 or 1,col,edgeL and 0.5 or 0.88)
				end
			end
		end
		if i.lvl>=1 then setLine(o.pl,px,py,cx,cy,2,col,0.15) end
	end
	for m,o in pairs(TP) do if not INFO[m] then for _,l in ipairs(o.lines) do l:Destroy() end o.pl:Destroy() o.dot:Destroy() o.lb:Destroy() TP[m]=nil end end
	for idx,m in ipairs(students) do
		if idx>60 then break end
		local r=m.Parent and m:FindFirstChild("HumanoidRootPart")
		local f=SP[idx]
		if not f then f=mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(7,7),ZIndex=3,BorderSizePixel=0},dyn) corner(f,4) SP[idx]=f end
		if r then
			local dx,dz=r.Position.X-MP.X,r.Position.Z-MP.Z
			local sx,sy=proj(dx,dz,Fx,Fz) local px,py=sx*k,sy*k
			if math.sqrt(px*px+py*py)<=Rm then
				local blk=false
				if C.blockS then
					for _,i in ipairs(near) do
						local tx,tz=i.hp.X,i.hp.Z local vx,vz=MP.X-tx,MP.Z-tz local L2=vx*vx+vz*vz
						if L2>1 then
							local t=((r.Position.X-tx)*vx+(r.Position.Z-tz)*vz)/L2
							if t>0.05 and t<0.95 then
								local qx,qz=tx+vx*t-r.Position.X,tz+vz*t-r.Position.Z
								if qx*qx+qz*qz<6 then blk=true break end
							end
						end
					end
				end
				f.Position=UDim2.fromOffset(cx+px,cy+py) f.BackgroundColor3=blk and K.cy or Color3.fromRGB(190,195,205) f.BackgroundTransparency=blk and 0 or 0.35 f.Visible=true
			else f.Visible=false end
		else f.Visible=false end
	end
	for i=#students+1,#SP do SP[i].Visible=false end
	local p=0.5+0.5*math.sin(os.clock()*6)
	mWinStroke.Color=mx==0 and K.dm or LC[mx] mWinStroke.Thickness=mx==0 and 2 or (2+2*p)
end
-- الحالة والتنبيه
local function updStatus()
	local b,lv=gBest,gLvl local col=LC[lv]
	stT.Text=lv==2 and "⚠ المدرس يراك!" or (lv==1 and "● مدرس يقترب / ينتبه" or "✔ آمن — لا أحد يراك")
	stT.TextColor3=lv==0 and K.gr or col stStroke.Color=lv==0 and K.gr or col
	hs.Text=lv==2 and "⚠ يراك!" or (lv==1 and "● يقترب" or "✔ آمن") hs.TextColor3=lv==0 and K.gr or col
	if b then
		local tg=#b.tags>0 and (" • "..table.concat(b.tags,"، ")) or ""
		stS.Text=cname(b.name).." • "..math.floor(b.dist).."م • "..dirTxt(b.hp)..(b.act and (" • "..b.act) or "")..tg
	else stS.Text="لا يوجد مدرس في المشهد" end
	if C.banner and lv>=1 and b then
		bn.Visible=true bnT.Text=lv==2 and "⚠ تحذير: المدرس يراك!" or "● مدرس يقترب منك"
		bnS2.Text=cname(b.name).." • "..math.floor(b.dist).."م • "..dirTxt(b.hp)
		bn.BackgroundColor3=lv==2 and Color3.fromRGB(120,10,10) or Color3.fromRGB(110,75,0) bnS.Color=col
	else bn.Visible=false end
end
-- ريموتات
local function hookR(name,fn)
	task.spawn(function()
		for _=1,60 do
			if not alive then return end
			local r=RepS:FindFirstChild(name,true)
			if r and r:IsA("BaseRemoteEvent") then
				conn(r.OnClientEvent,function(...) if alive then local ok,e=pcall(fn,...) if not ok then log("❗",name..": "..tostring(e)) end end end)
				log("🔌",name.." مربوط") return
			end
			task.wait(0.5)
		end
		log("🔌",name.." غير موجود")
	end)
end
hookR("PhoneState",function(kind,a,b2)
	if kind=="Answers" and type(a)=="table" then
		local meta=type(b2)=="table" and b2 or {}
		local sid=meta.sheetId or meta[1] or curSheet
		if sid==nil then log("📱","Answers بدون رقم ورقة") return end
		curSheet=tostring(sid) local b=bk(sid) local out={}
		for _,e in ipairs(a) do
			if type(e)=="table" then
				local n=tonumber(e[1] or e.n or e.number or e.q) local l=letter(e[2] or e.a or e.answer)
				if n and l then
					if not (b.wrong[n] and b.wrong[n][l]) then b.ans[n]=l end
					out[#out+1]=n..l
				end
			end
		end
		dirtyAns=true log("📱","Answers S"..curSheet..": "..table.concat(out," ").." | "..snap())
		pcall(paintAll)
	else
		log("📱",tostring(kind).." "..ser(a)..(b2~=nil and (" "..ser(b2)) or "").." | "..snap())
	end
end)
hookR("ExamState",function(p)
	if type(p)~="table" or p.sheetId==nil then return end
	curSheet=tostring(p.sheetId) local b=bk(p.sheetId)
	local a=type(p.answers)=="table" and p.answers or {}
	if type(p.marks)=="table" then
		for k,v in pairs(p.marks) do
			local n=tonumber(k) local mine=letter(a[k]) or letter(a[n])
			if n and mine then
				if v==true then
					if b.ok[n]~=mine then
						if b.wrong[n] and b.wrong[n][mine] then log("⚠","تعارض Q"..n) end
						b.ok[n]=mine b.ans[n]=mine dirtyAns=true
					end
				elseif v==false then
					b.wrong[n]=b.wrong[n] or {}
					if not b.wrong[n][mine] then
						b.wrong[n][mine]=true
						if b.ans[n]==mine then b.ans[n]=nil b.ok[n]=nil dirtyAns=true log("⚠","الهاتف قال "..mine.." لـ Q"..n.." والعلامة خطأ") end
					end
				end
			end
		end
	end
	pcall(paintAll)
end)
hookR("RoundNotice",function(kind,a) log("📢",tostring(kind).." "..ser(a)) end)
local taT,taS=0,""
hookR("TeacherAwareness",function(...)
	last.TA=table.pack(...)
	local now=os.clock() if now-taT<0.25 then return end taT=now
	local s=ser(last.TA) if s~=taS then taS=s log("👁","TeacherAwareness "..s) end
end)
hookR("LookState",function(...) last.LS=table.pack(...) end)
-- مراقبة الواجهات والنصوص
local watchG={SuspicionWarning=1,SuspicionAura=1,SuspicionDetector=1,AnswerTestPrompt=1,CaughtSequence=1,SnitchNotice=1}
local function watchGui(g)
	if g:IsA("ScreenGui") and watchG[g.Name] then
		conn(g:GetPropertyChangedSignal("Enabled"),function() log("🖥",g.Name.." Enabled="..tostring(g.Enabled)) log("📍",snap()) end)
	end
end
for _,g in ipairs(PG:GetChildren()) do watchGui(g) end
conn(PG.ChildAdded,watchGui)
for _,a in ipairs({"InventoryLocked","GuiFocus"}) do conn(LP:GetAttributeChangedSignal(a),function() log("📍",a.."="..tostring(LP:GetAttribute(a))) end) end
local KW={"phone","suspic","teacher","caught","cannot","can't","wait","watch","looking","not allowed","cooldown","spotted","detect","denied","busy","locked","too close"}
local seenTx,rT,rN={},0,0
local function skipG(o) local g=o:FindFirstAncestorOfClass("ScreenGui") return g and (g.Name:find("Exam$") or g.Name=="sheetGUI") end
local function chk(o)
	if not alive then return end
	local t=o.Text if t=="" or seenTx[o]==t then return end
	seenTx[o]=t
	local l=t:lower() local hit=false
	for _,w in ipairs(KW) do if l:find(w,1,true) then hit=true break end end
	if not hit then return end
	local now=os.clock() if now-rT>1 then rT=now rN=0 end
	if rN>=6 then return end rN+=1
	log("💬",(t:gsub("%s+"," ")):sub(1,110).." | vis="..tostring(o.Visible).." | "..snap())
end
local function hookTxt(o,announce)
	if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
	if announce then chk(o) else seenTx[o]=o.Text end
	o:GetPropertyChangedSignal("Text"):Connect(function() chk(o) end)
end
for _,g in ipairs(PG:GetChildren()) do
	if g:IsA("ScreenGui") and not (g.Name:find("Exam$") or g.Name=="sheetGUI") then for _,o in ipairs(g:GetDescendants()) do hookTxt(o,false) end end
end
conn(PG.DescendantAdded,function(o) if (o:IsA("TextLabel") or o:IsA("TextButton")) and not skipG(o) then hookTxt(o,true) end end)
-- اختصارات: M للرادار، P للوحة
conn(UIS.InputBegan,function(i,gp)
	if gp then return end
	if i.UserInputType~=Enum.UserInputType.Keyboard then return end
	if i.KeyCode==Enum.KeyCode.M then mWin.Visible=not mWin.Visible log("⌨","الرادار "..(mWin.Visible and "ظهر" or "اختفى"))
	elseif i.KeyCode==Enum.KeyCode.P then win.Visible=not win.Visible log("⌨","اللوحة "..(win.Visible and "ظهرت" or "اختفت")) end
end)
-- الحلقة الرئيسية
local sh,lastScan={}, 0
local aD,aP,aM=0,0,0
local function detect()
	local now=os.clock()
	if now-lastScan>2 then lastScan=now teachers,students=scan() end
	local ch=LP.Character local hd=ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
	local s=LP:GetAttribute("Suspicion")
	if type(s)=="number" then
		susp=s if s>peak then peak=s end
		sh[#sh+1]={now,s} while #sh>1 and now-sh[1][1]>1 do table.remove(sh,1) end
		rate=(#sh>1) and (s-sh[1][2])/math.max(now-sh[1][1],0.05) or 0
		scV.Text=fmt1(s).."   ("..(rate>=0 and "+" or "")..fmt1(rate).."/ث • الذروة "..fmt1(peak)..")"
		bar.Size=UDim2.new(math.clamp(s/100,0,1),0,1,0) bar.BackgroundColor3=s<30 and K.gr or (s<60 and K.am or K.rd)
	end
	if not hd then return end
	MP=hd.Position
	local best,seenT=nil,{}
	for _,m in ipairs(teachers) do
		if m.Parent then
			seenT[m]=true
			local i=eval(m,ch,MP)
			if i then INFO[m]=i if not best or i.lvl>best.lvl or (i.lvl==best.lvl and i.dist<best.dist) then best=i end end
		end
	end
	for m in pairs(INFO) do if not seenT[m] then INFO[m]=nil ST[m]=nil end end
	local lv=best and best.lvl or 0
	if lv~=gLvl or (best and gBest and lv>0 and best.m~=gBest.m) then
		if best then log("🎯",string.format("L%d %s %.0fم yaw=%.0f pit=%.0f vis=%d [%s] | %s",lv,best.name,best.dist,best.yaw,best.pit,best.vis,table.concat(best.tags,"،"),snap()))
		else log("🎯","L0 | "..snap()) end
	end
	gLvl,gBest=lv,best
	if lv==2 and C.pencil then toPencil() end
	updStatus()
end
conn(RS.Heartbeat,function(dt)
	if not alive then return end
	aD+=dt aP+=dt
	if aD>=0.1 then aD=0 local ok,e=pcall(detect) if not ok then log("❗","detect: "..tostring(e)) end end
	if aP>=0.5 then
		aP=0
		pcall(paintAll)
		if dirtyAns and tabNow==2 then dirtyAns=false pcall(refreshAns) end
		if logDirty and tabNow==4 and not collapsed then
			logDirty=false logL.Text=table.concat(LOG,"\n",math.max(1,#LOG-69))
		end
	end
end)
conn(RS.RenderStepped,function(dt)
	if not alive then return end
	aM+=dt if aM<0.033 then return end aM=0
	if bn.Visible and gLvl==2 then bn.BackgroundTransparency=0.1+0.2*(0.5+0.5*math.sin(os.clock()*8)) else bn.BackgroundTransparency=0.1 end
	local show=C.mapOn and mWin.Visible and not mCollapsed and MP~=nil
	mField.Visible=show
	if show then local ok,e=pcall(updMap) if not ok then log("❗","map: "..tostring(e)) end end
end)
local function kill()
	alive=false
	for _,c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(clearRings) pcall(function() gui:Destroy() end)
	genv.__CE_TC72=nil
end
btn(hdr,"✕",UDim2.fromOffset(28,24),UDim2.new(1,-34,0,6),kill,Color3.fromRGB(120,30,30))
genv.__CE_TC72={kill=kill}
buildStatic() applyWin() setTab(1) refreshAns()
log("✅","CE TestCheat v"..VER.." يعمل — تلوين بنيوي حر + رادار منفصل")
print("CE TestCheat v"..VER.." ✔ | M=الرادار  P=اللوحة  ✕=إغلاق")
