-- Place RIFT in StarterGui. Cooldowns and reactions are local previews.
local gui=script.Parent
local input=game:GetService("UserInputService")
local core=game:GetService("StarterGui")
local Arena=require(script:WaitForChild("RiftArena"))
local Dock=require(script:WaitForChild("RiftDock"))
local audio=require(script:WaitForChild("InterfaceAudio")).mount(gui)
local prefs={scale=1,volume=1}
local current,open="Kor",false
local durations={3,5,7}
local readyAt={0,0,0}
local charge=60
local hud,overlay
local function activate(i)
	if open or not gui.Enabled then return end
	local now=os.clock()
	if i==5 then
		overlay.record(3)
		audio.play("press")
		return
	elseif i==4 then
		if charge<100 then return end
		charge=0
		overlay.record(2)
		audio.play("enter")
	else
		if readyAt[i]>now then return end
		readyAt[i]=now+durations[i]
		charge=math.min(100,charge+20)
		overlay.record(1)
		audio.play("press")
	end
	hud:press(i)
end
hud=Dock.mount(gui,activate)
local function fit()
	local vp=gui.AbsoluteSize
	hud:fit(vp,math.clamp(math.min(vp.X/1280,vp.Y/720)*0.87,0.92,1.16)*prefs.scale)
end
local function pick(name)
	if current~=name then charge=60 readyAt={0,0,0} end
	current=name
	hud:setKit(name,Arena.moves[name])
end
overlay=Arena.mount(gui,{
	sound=audio,settings=prefs,resize=fit,demo=true,
	current=function() return current end,pick=pick,
	onOpen=function(v) open=v hud:resetFocus() end,
})
local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.G]=4}
local con=input.InputBegan:Connect(function(io,used)
	if used or open or not gui.Enabled then return end
	if keys[io.KeyCode] then activate(keys[io.KeyCode])
	elseif io.UserInputType==Enum.UserInputType.MouseButton1 then hud.pressBasic() activate(5) end
end)
local previous=core:GetCoreGuiEnabled(Enum.CoreGuiType.Health)
local function coreHealth()
	pcall(core.SetCoreGuiEnabled,core,Enum.CoreGuiType.Health,previous and not gui.Enabled)
end
gui.Destroying:Once(function()
	con:Disconnect()
	pcall(core.SetCoreGuiEnabled,core,Enum.CoreGuiType.Health,previous)
end)
gui:GetPropertyChangedSignal("Enabled"):Connect(coreHealth)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
coreHealth()
fit()
pick(current)
while gui.Parent do
	if gui.Enabled then
		for i=1,3 do hud:update(i,readyAt[i]-os.clock(),durations[i]) end
		hud:update(4,charge)
	end
	task.wait(0.05)
end
