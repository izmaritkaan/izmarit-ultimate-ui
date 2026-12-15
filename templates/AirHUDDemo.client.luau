-- Place the ScreenGui under StarterGui in a blank Studio test place.
-- Simulated values only. No remotes, purchases, avatar edits or external assets.
local gui=script.Parent
local HUD=require(script:WaitForChild("AirHUD"))
local input=game:GetService("UserInputService")
local kits={
	{"Kor","Ember Rush","Ash Hook","Fault Line","Crimson Ruin"},
	{"Seren","Phase Step","Arc Line","Storm Link","Sky Verdict"},
	{"Vex","Shadow Bind","Night Seed","Black Crescent","Eclipse Throne"},
	{"Tala","Frost Fan","Ice Slide","Rime Seal","Crystal Palace"},
}
local durations={3,5,7}
local untilTime={0,0,0}
local meter,health,index=60,80,1
local hud
local function activate(i)
	if i==4 then
		if meter<100 then return end
		hud:press(4)
		meter=0
	elseif os.clock()>=untilTime[i] then
		hud:press(i)
		untilTime[i]=os.clock()+durations[i]
		meter=math.min(100,meter+20)
	end
end
local function resize()
	local vp=gui.AbsoluteSize
	hud:fit(vp,math.clamp(math.min(vp.X/1280,vp.Y/720),0.75,1.35))
end
local function build()
	if hud then hud:destroy() end
	hud=HUD.mount(gui,{icons=gui:GetAttribute("UseAbilityIcons")==true,onActivate=activate})
	local k=kits[index]
	hud:setKit(k[1],{k[2],k[3],k[4],k[5]})
	hud:setHealth(health,100,true)
	resize()
end
build()
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
gui:GetAttributeChangedSignal("UseAbilityIcons"):Connect(build)
local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.G]=4}
local connection=input.InputBegan:Connect(function(ev,handled)
	if handled or not gui.Enabled then return end
	local key=ev.KeyCode
	if keys[key] then activate(keys[key])
	elseif key==Enum.KeyCode.H then
		health=if health<=20 then 100 else health-20
		hud:setHealth(health,100)
	elseif key==Enum.KeyCode.K then index=index%#kits+1 build()
	elseif key==Enum.KeyCode.I then gui:SetAttribute("UseAbilityIcons",not gui:GetAttribute("UseAbilityIcons")) end
end)
gui.Destroying:Once(function() connection:Disconnect() end)
while gui.Parent do
	if gui.Enabled then
		for i=1,3 do hud:update(i,untilTime[i]-os.clock(),durations[i]) end
		hud:update(4,meter)
	end
	task.wait(0.05)
end
